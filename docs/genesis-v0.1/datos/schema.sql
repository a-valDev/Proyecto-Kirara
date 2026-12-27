-- Project Kirara | save format 1 | SQLite
PRAGMA foreign_keys = ON;
BEGIN;
CREATE TABLE world (
  world_id TEXT PRIMARY KEY NOT NULL,
  name TEXT NOT NULL CHECK(length(name) BETWEEN 1 AND 80),
  config_json TEXT NOT NULL CHECK(json_valid(config_json)),
  created_utc TEXT NOT NULL
);
CREATE TABLE run (
  run_id TEXT PRIMARY KEY NOT NULL,
  world_id TEXT NOT NULL REFERENCES world(world_id),
  seed TEXT NOT NULL CHECK(length(seed) BETWEEN 1 AND 20 AND seed NOT GLOB '*[^0-9]*'),
  engine_version TEXT NOT NULL,
  rules_version TEXT NOT NULL,
  rng_version TEXT NOT NULL,
  protocol_version INTEGER NOT NULL CHECK(protocol_version=1),
  save_format INTEGER NOT NULL CHECK(save_format=1),
  config_json TEXT NOT NULL CHECK(json_valid(config_json)),
  model_digest TEXT,
  source_run_id TEXT,
  source_tick INTEGER,
  created_utc TEXT NOT NULL,
  CHECK((source_run_id IS NULL AND source_tick IS NULL) OR
        (source_run_id IS NOT NULL AND source_run_id<>run_id AND source_tick>=0 AND source_tick IS NOT NULL)),
  FOREIGN KEY(source_run_id,source_tick) REFERENCES checkpoint(run_id,tick)
);
CREATE TABLE colony (
  run_id TEXT NOT NULL REFERENCES run(run_id),
  colony_id INTEGER NOT NULL CHECK(colony_id>0),
  name TEXT NOT NULL,
  founded_tick INTEGER NOT NULL CHECK(founded_tick>=0),
  extinct_tick INTEGER CHECK(extinct_tick>=founded_tick),
  PRIMARY KEY(run_id,colony_id)
);
CREATE TABLE organism (
  run_id TEXT NOT NULL,
  organism_id INTEGER NOT NULL CHECK(organism_id>0),
  colony_id INTEGER NOT NULL,
  parent_id INTEGER,
  generation INTEGER NOT NULL CHECK(generation>=0),
  diet TEXT NOT NULL CHECK(diet IN ('herbivore','carnivore','omnivore')),
  genome_json TEXT NOT NULL CHECK(json_valid(genome_json)),
  born_tick INTEGER NOT NULL CHECK(born_tick>=0),
  died_tick INTEGER CHECK(died_tick>=born_tick),
  CHECK((generation=0 AND parent_id IS NULL) OR (generation>0 AND parent_id IS NOT NULL AND parent_id<>organism_id)),
  PRIMARY KEY(run_id,organism_id),
  FOREIGN KEY(run_id,colony_id) REFERENCES colony(run_id,colony_id),
  FOREIGN KEY(run_id,parent_id) REFERENCES organism(run_id,organism_id)
);
CREATE TRIGGER organism_parent_integrity BEFORE INSERT ON organism WHEN NEW.parent_id IS NOT NULL
BEGIN
  SELECT CASE WHEN NOT EXISTS(SELECT 1 FROM organism p WHERE p.run_id=NEW.run_id
    AND p.organism_id=NEW.parent_id AND p.colony_id=NEW.colony_id
    AND p.generation+1=NEW.generation AND p.born_tick<NEW.born_tick
    AND (p.died_tick IS NULL OR p.died_tick>NEW.born_tick))
    THEN RAISE(ABORT,'invalid ancestry') END;
END;
CREATE TRIGGER organism_identity_immutable BEFORE UPDATE OF run_id,organism_id,colony_id,parent_id,generation,diet,genome_json,born_tick ON organism
BEGIN SELECT RAISE(ABORT,'immutable organism identity'); END;
CREATE TABLE checkpoint (
  run_id TEXT NOT NULL REFERENCES run(run_id),
  tick INTEGER NOT NULL CHECK(tick>=0),
  state BLOB NOT NULL CHECK(typeof(state)='blob' AND length(state) BETWEEN 1 AND 67108864),
  sha256 TEXT NOT NULL CHECK(length(sha256)=64 AND sha256 NOT GLOB '*[^0-9a-f]*'),
  event_seq INTEGER NOT NULL CHECK(event_seq>=0),
  created_utc TEXT NOT NULL,
  PRIMARY KEY(run_id,tick)
);
CREATE TABLE event (
  run_id TEXT NOT NULL REFERENCES run(run_id),
  seq INTEGER NOT NULL CHECK(seq>0),
  tick INTEGER NOT NULL CHECK(tick>=0),
  type TEXT NOT NULL,
  colony_id INTEGER,
  organism_id INTEGER,
  payload_json TEXT NOT NULL CHECK(json_valid(payload_json)),
  PRIMARY KEY(run_id,seq),
  FOREIGN KEY(run_id,colony_id) REFERENCES colony(run_id,colony_id),
  FOREIGN KEY(run_id,organism_id) REFERENCES organism(run_id,organism_id)
);
CREATE INDEX event_tick_idx ON event(run_id,tick,seq);
CREATE TABLE decision (
  run_id TEXT NOT NULL,
  event_seq INTEGER NOT NULL,
  colony_id INTEGER NOT NULL,
  request_id TEXT NOT NULL,
  observed_tick INTEGER NOT NULL CHECK(observed_tick>=0),
  expires_tick INTEGER NOT NULL CHECK(expires_tick>observed_tick),
  provider TEXT NOT NULL CHECK(provider IN ('model','rules')),
  status TEXT NOT NULL CHECK(status IN ('applied','rejected','expired')),
  observation_sha256 TEXT NOT NULL CHECK(length(observation_sha256)=64 AND observation_sha256 NOT GLOB '*[^0-9a-f]*'),
  proposal_json TEXT CHECK(proposal_json IS NULL OR json_valid(proposal_json)),
  reason TEXT NOT NULL,
  PRIMARY KEY(run_id,event_seq),
  FOREIGN KEY(run_id,event_seq) REFERENCES event(run_id,seq),
  FOREIGN KEY(run_id,colony_id) REFERENCES colony(run_id,colony_id)
);
CREATE UNIQUE INDEX decision_applied_once ON decision(run_id,request_id) WHERE status='applied';
CREATE TABLE metric (
  run_id TEXT NOT NULL REFERENCES run(run_id),
  tick INTEGER NOT NULL CHECK(tick>=0),
  population INTEGER NOT NULL CHECK(population BETWEEN 0 AND 100),
  births INTEGER NOT NULL CHECK(births>=0),
  deaths INTEGER NOT NULL CHECK(deaths>=0),
  plant_energy INTEGER NOT NULL CHECK(plant_energy>=0),
  organism_energy INTEGER NOT NULL CHECK(organism_energy>=0),
  PRIMARY KEY(run_id,tick)
);
PRAGMA user_version=1;
COMMIT;
-- Hash de bytes, coherencia de ticks de evento y decisión, rango u64, límites de
-- población/recursos y validez de JSON Schema: controles extra en la aplicación.
