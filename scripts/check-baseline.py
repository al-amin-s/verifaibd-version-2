"""Run from extracted ZIP root. Parser only. Requires Python 3 and pglast 8.9."""
import json,hashlib,re,collections
from pathlib import Path as P
import pglast as pg
from pglast import ast
from pglast.stream import RawStream
base=P('docs/database-initialization')
m=json.loads((base/'migration-manifest.json').read_text())
rows=m['entries']
h=lambda b:hashlib.sha256(b).hexdigest()
stmt=lambda x:RawStream()(x.stmt)
assert len(rows)==len({v['version'] for v in rows})==len({v['sha256'] for v in rows})==43
assert len(m['scripts'])==12 and set(m['scripts'])=={x.name for x in base.glob('*.sql')}
lock=json.loads((base/'history.lock.json').read_text())
assert len(lock)==43 and set(lock)=={r['historical'] for r in rows}
assert sum(v['candidate']!=v['original'] for v in lock.values())==10
assert sum(v['engine']=='supabase' for v in rows)==33
assert m['nativeHistoryWrites'] is False and m['baseline']=='v411'
for r in rows:
 assert lock[r['historical']]=={k:r[k] for k in ('candidate','original')}
 if P(r['historical']).exists():assert h(P(r['historical']).read_bytes())==r['original']
 assert r['remote']=='UNKNOWN'
for name,digest in m['controls'].items():
 assert h((base/'controls'/name).read_bytes())==digest

j=json.loads(P('drizzle/migrations/meta/_journal.json').read_text())['entries']
assert [(x['tag'],x['when']) for x in j]==[(P(r['file']).stem,r['when']) for r in rows if r['engine']=='drizzle']
blocks=0; total=0;parts={};bundle={};seen=set()
def read(p):
 global total,blocks
 s=p.read_text();parsed=pg.parse_sql(s);total+=len(parsed)
 for a in parsed:
  sql=stmt(a)
  if isinstance(a.stmt,ast.DoStmt) or isinstance(a.stmt,ast.CreateFunctionStmt) and 'language plpgsql' in sql.lower():
   pg.parse_plpgsql(sql)
   blocks+=1
 return parsed
for f,d in sorted(m['scripts'].items()):
 p=base/f;assert h(p.read_bytes())==d
 assert not re.search(r'(?i)(insert into|update|delete from|create table)\s+(drizzle|supabase_migrations)\.',p.read_text())
 t=read(p);ts=[stmt(a) for a in t if isinstance(a.stmt,ast.TransactionStmt)]
 assert len(ts)==2 and ts[0].startswith('BEGIN')
 assert ts[-1]==('ROLLBACK' if f[:2] in ('00','07','09') else 'COMMIT')
 print(f,len(t),'statements',ts)
 bundle[p.stem]=t
for n,r in enumerate(rows,1):
 assert r['order']==n and r['previous']==(n-1 or None)
 assert all(0<k<n for k in r['objectDependencies'].values())
 p=P(r['file']);assert h(p.read_bytes())==r['sha256']
 src=read(p)
 core=[stmt(a) for a in src if not isinstance(a.stmt,ast.TransactionStmt)]
 if len(core)!=len(src):assert stmt(src[0])=='BEGIN' and stmt(src[-1])=='COMMIT' and len(core)==len(src)-2
 assert core
 t=bundle[r['stage']];items=list(map(stmt,t));idx=parts.get(r['stage'],4)
 assert isinstance(t[3].stmt,ast.DoStmt) and items[idx:idx+len(core)]==core, n
 end=idx+len(core)
 v=r['version'];digest=r['sha256'];name=p.stem.split('_',1)[1]
 marker=f"INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES ({n},'{p}','{digest}')"
 assert items[end]==stmt(pg.parse_sql(marker)[0])
 assert digest not in seen;seen.add(digest)
 parts[r['stage']]=end+1
for group,index in parts.items():
 t=bundle[group]
 extra=pg.parse_sql((base/'controls'/(group+'.sql')).read_text())
 assert list(map(stmt,t[index:index+len(extra)]))==list(map(stmt,extra))
 idx=index+len(extra)
 assert len(t)==idx+4 and isinstance(t[idx].stmt,ast.GrantStmt) and not t[idx].stmt.is_grant
 assert isinstance(t[idx+1].stmt,ast.DoStmt) and isinstance(t[idx+2].stmt,ast.SelectStmt)
print('PASS 43/43 verified body streams, controls and baseline markers. No native history writes.')
print('PASS 55 files,',total,'top-level statements and',blocks,'PL/pgSQL units including duplicate package copies. pglast',pg.__version__)
print('No SQL was run. Checks cover original bundle bytes and complete transactions, not runtime catalog resolution, ledger state or privileges.')
