from pathlib import Path as P
from pglast import ast,parse_sql
from pglast.stream import RawStream
import json,hashlib,subprocess,re
D=P('docs/database-initialization/review');D.mkdir(exist_ok=True)
B=P('docs/database-initialization')
R=json.loads((B/'migration-manifest.json').read_text())['entries']
def md(file,title,columns,rows):
 def safe(v):return str(v).replace('|','&#124;').replace('\n',' ')
 (D/file).write_text('# '+title+'\n\n| '+' | '.join(columns)+' |\n|'+'---|'*len(columns)+'\n'+''.join('| '+' | '.join(map(safe,row))+' |\n' for row in rows))
def line(s,i):return s[:i].count('\n')+1
history=[];funcs=[];acl=[];active={};pols=[];owners=[];tbl=set();rls=set();ed=[];graph=['flowchart TD'];defs={};deltas={1:'Allowlist non-admin signup roles and tighten profile insert.',3:'Use invoker context and explicit role-change authorization.',8:'Remove future vector dependency, allowlist signup roles and deny profile inserts.',9:'Rework role guard and remove duplicate trigger.',10:'Omit hardcoded promotion. Retain storage changes.',15:'Replace mass email confirmation with a harmless SELECT. Historical effect intentionally omitted.',23:'Omit sample community posts.',32:'Defer pg_cron and omit unused pg_net.',38:'Retire owner trigger and function. Replace auto-promotion with audit table and privilege restrictions.',43:'Remove service-role direct access and scope policies to gateway membership.'}
changes={8:'Caller-scoped admin lookup.',9:'Private uploads require matching owner and UUID prefix.',25:'Remove nonexistent category comparison.',34:'Reject duplicate or invalid reservations, restrict consumption and refunds, bind grant replays.',35:'Check organization authority, replay identity, purchase key and amounts.',37:'Bound restoration by draws, cap allocation, serialize grants and compare source and expiry.',43:'Column-scoped gateway writes and explicit actor lookup.'}
for n in [1,8,21,22,25,27,34,35,37,39,40,41,42,43]:
 changes[n]=changes.get(n,'')+' Pin search path and qualify relations where needed.'
for r in R:
 n=r['order']; p=P(r['file']);s=p.read_text();t=(B/(r['stage']+'.sql')).read_text()
 marker='-- %s: %s\n'%(n,p);start=t.index(marker)+len(marker);end=t.index('INSERT INTO verifai_init.baseline_v411(position',start);last=t.index(';',end)
 orig=subprocess.check_output(['git','show','0d3420d:'+r['historical']])
 before=hashlib.sha256(orig).hexdigest();assert (before!=r['candidate'])==(n in deltas),n
 effective=t[start:end].strip()
 history.append([n,r['historical'],p,r['stage']+'.sql L%d–%d'%(line(t,start),line(t,last)),r['version'] if n<=28 or n>38 else 'Drizzle '+str(r['when']),before,r['candidate'],r['sha256'],hashlib.sha256(effective.encode()).hexdigest(),deltas.get(n,'V1 unchanged.')+' '+changes.get(n,'')+(' Outer transaction folded into group.' if n>=39 else '')])
 refs={**r['objectDependencies']}
 ed.append([n,r['previous'] or 'Start',', '.join(k+' → '+str(v) for k,v in refs.items()),', '.join(r['managedReferences']),', '.join(r['creates']),', '.join(r['replaces'])])
 graph.append(f'  M{n}["{n} · {r["version"]} · {r["stage"]}"]')
 if n>1:graph.append(f'  M{n-1} --> M{n}')
 for k in sorted(set(refs.values())-{n-1}):graph.append(f'  M{k} -.-> M{n}')
 assert before==r['original']
 if n in [28,38,39,42,43]:
  s+='\n'+(B/'controls'/(r['stage']+'.sql')).read_text()
  s+='\n'+next(x for x in t.splitlines() if x.startswith('REVOKE TRUNCATE,REFERENCES'))
 for a in parse_sql(s):
  q=a.stmt; raw=RawStream()(q);loc=str(n)+' L'+str(line(s.encode(),a.stmt_location)) if False else str(n)+' @ byte '+str(a.stmt_location)
  typ=type(q).__name__
  if typ=='CreateStmt':tbl.add(q.relation.relname)
  if typ=='AlterTableStmt' and 'ENABLE ROW LEVEL SECURITY' in raw:rls.add(q.relation.relname)
  if typ=='CreateFunctionStmt':
   name=q.funcname[-1].sval
   if name in defs:defs[name][-1]='Replaced by #'+str(n)
   entry=[loc,name,'DEFINER' if 'SECURITY DEFINER' in raw else 'INVOKER',re.search(r'SET search_path (?:TO|=) ([^\n]*?)(?= AS | LANGUAGE | SECURITY |$)',raw,re.I).group(1)[:48] if 'SET search_path' in raw else 'check source','Final']
   funcs.append(entry);defs[name]=entry
  if typ=='CreatePolicyStmt':
   key=(q.table.schemaname,q.table.relname,q.policy_name)
   assert key not in active,key
   row=[loc,'.'.join(key[:2]),'Final',raw];active[key]=row;pols.append(row)
  if typ=='DropStmt' and 'DROP POLICY' in raw:
   key=tuple(x.sval for x in q.objects[0])
   if key in active:active.pop(key)[2]='Dropped #'+str(n)
  if typ.startswith('Grant') or 'DefaultPrivileges' in typ:acl.append([loc,raw])
  if typ!='SelectStmt' and typ!='TransactionStmt':
   owners.append([loc,typ,('Role creator' if typ=='CreateRoleStmt' else 'Auth/Storage owner or delegated rights' if re.search(r'ON (?:auth\.users|storage\.objects)|INTO storage\.buckets|UPDATE storage\.buckets',raw,re.I) else 'Object owner or grant option' if typ.startswith('Grant') else 'Schema CREATE and referenced object rights' if typ in ('CreateStmt','ViewStmt','CreateFunctionStmt') else 'Data writer subject to RLS' if typ in ('InsertStmt','UpdateStmt') else 'Object owner or delegated DDL rights'),raw.split(' AS $$')[0][:120]])
md('01-lineage.md','Source and grouped SQL mapping · candidate against 0d3420d',['#','Original','V2 input','Body to ledger marker','Native version or created_at','Git HEAD SHA-256','V1 SHA-256','V2 SHA-256','Grouped body SHA-256 (trimmed)','Change'],history)
md('02-graph.md','Execution and object edges · arrows in the table point to prerequisites',['#','Previous required','Referenced definitions','Managed names','Introduces','Replaces'],ed)
(D/'dependencies.mmd').write_text('\n'.join(graph)+'\n')
md('03-routines.md','Every routine definition · source positions in UTF-8 bytes',['Source','Function','Context','Search path','Status'],funcs)
md('04-policies.md','All CREATE POLICY statements in order · includes policies later dropped',['Source','Object','Status','PostgreSQL deparse'],pols)
md('05-grants.md','Explicit grants and revokes in order · inherited and automatic grants require a live catalog',['Source','Statement'],acl)
md('06-owner.md','Source statement privilege review · minimum categories, additional dependencies may apply',['Source','Type','Authority','Statement prefix'],owners)
md('07-tables.md','Final source-level policy counts · zero means default deny for RLS-bound roles',['Table','RLS enabled','Policies'],[[k,k in rls,sum(t[1]==k for t in active)] for k in sorted(tbl)])
print(len(history),len(funcs),len(defs),len(pols),len(active),len(acl),len(tbl),tbl-rls)
print('final definer',sum(x[2]=='DEFINER' for x in defs.values()))
