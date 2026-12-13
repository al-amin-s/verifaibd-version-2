"""Offline packager. Never opens a database. Run from repository root."""
from pathlib import Path
from hashlib import sha256
import json,re,sys
out=Path('docs/database-initialization')
def save(path,body):
    if '--check' in sys.argv:
        if path.read_text()!=body: raise ValueError('Stale output: '+str(path))
    else: path.write_text(body)
def digest(p): return sha256(p.read_bytes()).hexdigest()
s=sorted(Path('supabase/migrations').glob('*.sql'))
d=sorted(Path('drizzle/migrations').glob('*.sql'))
j=json.loads((d[0].parent/'meta/_journal.json').read_text())['entries']
assert (len(s),len(d))==(33,10)
assert [(e['idx'],e['tag']) for e in j]==[(i,f.stem) for i,f in enumerate(d)]
assert all(a['when']<b['when'] for a,b in zip(j,j[1:]))
lock=json.loads((out/'history.lock.json').read_text())
source={}
def resolve(path):
    assert digest(path)==lock[str(path)]['original'], path
    overlay=out/'baseline'/path.name
    selected=overlay if overlay.exists() else path
    source[selected]=str(path)
    return selected
s=list(map(resolve,s))
d=list(map(resolve,d))
groups={'02-foundation':s[:-5],'03-drizzle':d,'04-verification':s[-5:-4],'05-agent':s[-4:-1],'06-mcp':s[-1:]}
files=sum(groups.values(),[])
assert len({f.name.split('_')[0] for f in files})==len({digest(f) for f in files})==43
def plain(f):return re.sub(r'--[^\n]*','',f.read_text().lower())
def created(f):
    return re.findall(r'create\s+(or replace\s+)?(table|function|view)\s+(?:if not exists\s+)?public\.(\w+)',plain(f))
names={name for f in files for _,_,name in created(f)}
last={};rows=[];tables=[]
def guard(rows):
    expected=','.join("(%d,'%s','%s')"%(r['order'],r['file'],r['sha256']) for r in rows)
    expected='VALUES\n'+expected if rows else 'SELECT NULL::int,NULL::text,NULL::text WHERE false'
    return f"""DO $guard$
BEGIN
 IF current_database()<>'postgres' OR current_user<>'postgres' OR session_user<>'postgres'
 OR to_regclass('supabase_migrations.schema_migrations') IS NOT NULL
 OR to_regclass('drizzle.__drizzle_migrations') IS NOT NULL
 OR EXISTS (WITH expected(position,source,checksum) AS ({expected})
 SELECT FROM expected FULL JOIN verifai_init.baseline_v411 USING(position,source,checksum)
 WHERE expected.position IS NULL OR baseline_v411.position IS NULL)
 THEN RAISE EXCEPTION 'Unexpected migration history. Stop and reconcile'; END IF;
END;
$guard$;"""
for group,paths in groups.items():
    start=len(rows)
    sql=['-- Generated fresh target only: sikrksokimfhnocfamqe. Review manifest before running.',"BEGIN;","SET LOCAL lock_timeout='5s';","SELECT pg_advisory_xact_lock(4120042);"]
    sql.append(guard(rows))
    for f in paths:
        pos=len(rows)+1
        introduced=[];replaces=[]
        refs={x for x in names if re.search(r'\b'+x+r'\b',plain(f))}
        deps={k:last[k] for k in sorted(refs) if k in last}
        for replace,kind,name in created(f):
            if name in last:
                if not replace:raise ValueError('Duplicate definition '+name)
                replaces.append(name)
            else:introduced.append(name)
            if kind=='table':tables.append(name)
            last[name]=pos
        version,title=f.stem.split('_',1)
        h=digest(f)
        engine='drizzle' if f in d else 'supabase'
        stamp=j[d.index(f)]['when'] if f in d else None
        row=dict(order=pos,historical=source[f],**lock[source[f]],file=str(f),engine=engine,version=version,when=stamp,sha256=h,stage=group,
            previous=pos-1 or None,objectDependencies=deps,creates=introduced,replaces=replaces,
            managedReferences=sorted(set(re.findall(r'\b(?:auth|storage)\.\w+',plain(f)))),remote='UNKNOWN')
        rows.append(row)
        body=re.sub(r'(?im)^\s*(begin|commit);\s*$', '\n',f.read_text()).strip()
        assert not re.search(r'(?im)^\s*(?:begin|commit|rollback)\s*;',body)
        sql.extend([f'-- {pos}: {f}',body if body.endswith(';') else body+'\n;'])
        sql.append(f"INSERT INTO verifai_init.baseline_v411(position,source,checksum) VALUES ({pos},'{f}','{h}');")
    extra=out/'controls'/(group+'.sql')
    if extra.exists(): sql.append(extra.read_text())
    stage_tables=[x for r in rows[start:] for x in r['creates'] if x in tables]
    if stage_tables:
        sql.append("REVOKE TRUNCATE,REFERENCES,TRIGGER ON "+','.join('public.'+x for x in stage_tables)+" FROM PUBLIC,anon,authenticated,service_role;")
    sql.append(guard(rows))
    sql.append(f"SELECT position,source,checksum FROM verifai_init.baseline_v411 WHERE position>{start} ORDER BY position;\nCOMMIT;")
    save(out/(group+'.sql'),'\n'.join(sql)+'\n')
assert all(x in rows[38]['objectDependencies'] for x in ['verification_receipts','reserve_credits','refund_credits','consume_credits'])
assert 'reserve_verification' in rows[41]['objectDependencies'] and 'agent_messages' in rows[42]['objectDependencies']
save(out/'09-validation.sql',"BEGIN READ ONLY;\n"+guard(rows)+"""
DO $rls$
BEGIN
 IF (SELECT count(*) FROM verifai_init.storage_v411)<>3 OR EXISTS (
    SELECT id,public,file_size_limit,allowed_mime_types FROM verifai_init.storage_v411
    EXCEPT SELECT id,public,file_size_limit,allowed_mime_types FROM storage.buckets)
 THEN RAISE EXCEPTION 'Storage drift'; END IF;
 IF EXISTS(SELECT FROM unnest(ARRAY["""+','.join("'"+n+"'" for n in sorted(tables))+"""]) AS expected(name)
 WHERE NOT EXISTS (SELECT FROM pg_class WHERE oid=to_regclass('public.'||name) AND relrowsecurity))
 THEN RAISE EXCEPTION 'Missing table or RLS'; END IF;
END;
$rls$;
SELECT * FROM verifai_init.baseline_v411 ORDER BY position;
ROLLBACK;
""")
manifest=dict(controls={p.name:digest(p) for p in sorted((out/"controls").glob("*.sql"))},baseline="v411",nativeHistoryWrites=False,project='sikrksokimfhnocfamqe',entries=rows,scripts={p.name:digest(p) for p in sorted(out.glob('*.sql'))})
save(out/'migration-manifest.json',json.dumps(manifest,indent=2)+'\n')
save(Path('docs/supabase-init-inventory.md'),'# Fresh project migration dependencies\n\nEach row requires the previous row. References link to the most recent definition. Remote status is unknown. See database-initialization/README.md before use.\n\n| Order | File | SHA-256 | Earlier object definitions | Remote |\n|---|---|---|---|---|\n'+''.join("| %d | `%s` | `%s` | %s | UNKNOWN |\n"%(r['order'],r['file'],r['sha256'],', '.join('%s #%s'%i for i in r['objectDependencies'].items())) for r in rows))
print('43 sources and',len(tables),'tables checked.')
