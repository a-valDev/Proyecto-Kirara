"""Validate the phase-1 design. Does not implement or certify Kirara."""
from pathlib import Path
import csv, hashlib, json, sqlite3, copy
from jsonschema import Draft202012Validator
P=Path(__file__).resolve().parents[1]
def load(x): return json.loads((P/x).read_text(encoding='utf-8'))
checks=0
def check(name, result):
    global checks
    assert result,name
    checks+=1
    print('PASS:',name)
schemas={n:load('contratos/'+n+'.schema.json') for n in ['world-config','ai-proposal','protocol']}
validators={}
for n,s in schemas.items():
    Draft202012Validator.check_schema(s)
    check(n+' schema valid',True)
    validators[n]=Draft202012Validator(s)
w=load('ejemplos/world.json'); a=load('ejemplos/ai-proposal.json')
check('world example',validators['world-config'].is_valid(w))
check('world population and bounds semantic fixture',sum(c['population'] for c in w['colonies'])<=w['population_limit'] and all(z['position']['x']<=1000*w['width'] and z['position']['y']<=1000*w['height'] for z in w['food_zones']) and int(w['seed'])<=2**64-1)
check('AI example',validators['ai-proposal'].is_valid(a))
for line in (P/'ejemplos/session.ndjson').read_text().splitlines():
    m=json.loads(line);check('IPC '+m['type'], validators['protocol'].is_valid(m))
bad=copy.deepcopy(w);bad['population_limit']=101
check('world rejects excessive cap',not validators['world-config'].is_valid(bad))
bad=copy.deepcopy(a);bad['execute']='cmd.exe'
check('AI rejects extra property',not validators['ai-proposal'].is_valid(bad))
bad=copy.deepcopy(a);bad['budget_units']=11
check('AI rejects budget overflow',not validators['ai-proposal'].is_valid(bad))
bad=copy.deepcopy(m);bad['schema_version']=2
check('protocol rejects version mismatch',not validators['protocol'].is_valid(bad))
bad=copy.deepcopy(m);bad['payload']['organisms']=[{}]*101
check('snapshot rejects excessive/malformed organisms',not validators['protocol'].is_valid(bad))
c=sqlite3.connect(':memory:')
c.executescript((P/'datos/schema.sql').read_text())
check('SQLite version / foreign keys',c.execute('pragma user_version').fetchone()==(1,) and c.execute('pragma foreign_keys').fetchone()==(1,))
c.execute('INSERT INTO world VALUES(?,?,?,?)',('w','World',json.dumps(w),'2026-12-26T00:00:00Z'))
for run in ['r1','r2']:
    c.execute('INSERT INTO run VALUES(?,?,?,?,?,?,?,?,?,?,?,?,?)',(run,'w','42','fixture','rules-v1','pcg32-v1',1,1,json.dumps(w),None,None,None,'2026-12-26T00:00:00Z'))
c.execute('INSERT INTO colony VALUES(?,?,?,?,?)',('r1',1,'A',0,None))
c.execute('INSERT INTO organism VALUES(?,?,?,?,?,?,?,?,?)',('r1',1,1,None,0,'herbivore','{}',0,None))
c.execute('INSERT INTO organism VALUES(?,?,?,?,?,?,?,?,?)',('r1',2,1,1,1,'herbivore','{}',2,None))
state=b'fixture';h=hashlib.sha256(state).hexdigest()
c.execute('INSERT INTO checkpoint VALUES(?,?,?,?,?,?)',('r1',2,state,h,0,'2026-12-26T00:00:00Z'))
c.commit()
check('SQLite inserts world/run/lineage/checkpoint',c.execute('select count(*) from organism').fetchone()==(2,))
def rejected(name,sql,args):
    try: c.execute(sql,args)
    except sqlite3.IntegrityError: c.rollback();check(name,True)
    else: c.rollback();check(name,False)
rejected('cross-run colony rejected','INSERT INTO organism VALUES(?,?,?,?,?,?,?,?,?)',('r2',1,1,None,0,'herbivore','{}',0,None))
rejected('invalid generation rejected','INSERT INTO organism VALUES(?,?,?,?,?,?,?,?,?)',('r1',3,1,1,4,'herbivore','{}',3,None))
rejected('invalid metric rejected','INSERT INTO metric VALUES(?,?,?,?,?,?,?)',('r1',1,101,0,0,0,0))
c.execute('INSERT INTO metric VALUES(?,?,?,?,?,?,?)',('r1',2,2,1,0,20,200));c.rollback()
check('rollback preserves committed checkpoint',c.execute('select state,sha256 from checkpoint').fetchone()==(state,h) and c.execute('select count(*) from metric').fetchone()==(0,))
check('SQLite integrity',c.execute('pragma integrity_check').fetchone()==('ok',) and not c.execute('pragma foreign_key_check').fetchall())
def rows(n):
    with (P/'validacion'/n).open(encoding='utf-8-sig',newline='') as f: return list(csv.DictReader(f))
reqs=rows('RF.csv')+rows('RNF.csv');qa=rows('matriz-QA.csv')
check('all 66 requirements covered exactly once',len(reqs)==66 and len(qa)==66 and {r['id'] for r in reqs}=={r['requisito'] for r in qa})
print(f'\n{checks} checks passed. Design artifacts only; Windows and implementation QA pending.')
