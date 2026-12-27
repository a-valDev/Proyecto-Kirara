# Project Kirara

## Architecture

- Blood is the authoritative simulation engine.
- Godot .NET and C# provide rendering and integration.
- SQLite provides local persistence.
- Ollama provides optional local strategic intelligence.
- Use separate contexts and memory for every colony.

## Invariants

- 24 active real hours correspond to 10 biological years.
- Death is permanent within a simulation run.
- Never reuse organism identities.
- Reproduction creates new individuals.
- Alpha is herbivorous.
- Beta is carnivorous.
- Gamma starts with a 50/50 population.
- Do not predetermine which colony wins.
- Do not let the model execute OS commands or write world state.
- Validate every strategic proposal in Blood.

## Development

- Target native Windows 11 x64.
- Preserve deterministic simulation behavior.
- Verify Blood language features against the installed compiler.
- Run blood check, blood test and blood lint after changes.
- Do not claim successful tests unless executed.
- Keep generated binaries, databases and model weights out of Git.
- Do not push, force push or overwrite user files without permission.
- Follow ADR-001 over outdated Genesis rules.