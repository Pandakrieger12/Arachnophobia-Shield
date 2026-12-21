"""Build and smoke-test the exact archive contents in a temporary directory."""
from pathlib import Path
import tempfile, hashlib, subprocess, sys, zipfile, shutil
root=Path(__file__).resolve().parents[1]
folder='ArachnophobiaShield'
out=root/'dist'
out.mkdir(exist_ok=True)
archive=out/'ArachnophobiaShield-1.0.0-Forever.zip'
entries={p.relative_to(root).as_posix():p for p in (root/folder).rglob('*')
         if p.suffix in {'.toc','.lua','.xml','.tga','.ogg'} and not p.name.startswith('Custom_')}
entries[folder+'/README.md']=root/'README.md'
for p in (root/'docs').glob('*'):
    if p.suffix in {'.md','.csv'}:
        entries[folder+'/docs/'+p.name]=p
def contents(path):
    data=path.read_bytes()
    if path == root/'README.md' and b'<!-- gitlab-only -->' in data:
        start=data.index(b'<!-- gitlab-only -->')
        end=data.index(b'<!-- /gitlab-only -->\n',start)
        data=data[:start]+data[end+len(b'<!-- /gitlab-only -->\n'):]
    return data

with zipfile.ZipFile(archive,'w',compression=zipfile.ZIP_DEFLATED,compresslevel=9) as z:
    for dest,path in sorted(entries.items()):
        z.writestr(zipfile.ZipInfo(dest,(2026,12,21,0,0,0)),contents(path),compress_type=zipfile.ZIP_DEFLATED)
with tempfile.TemporaryDirectory() as tmp, zipfile.ZipFile(archive) as z:
    assert z.testzip() is None
    z.extractall(tmp)
    tmp=Path(tmp)
    for dest,path in entries.items():
        assert contents(path)==(tmp/dest).read_bytes()
    assert (tmp/folder/(folder+'_Forever.toc')).exists()
    shutil.copytree(root/'tests',tmp/'tests')
    shutil.copytree(tmp/folder/'docs',tmp/'docs')
    subprocess.run([sys.executable,str(tmp/'tests'/'run.py')],check=True,cwd=tmp)
digest=hashlib.sha256(archive.read_bytes()).hexdigest()
archive.with_suffix('.zip.sha256').write_text(digest+'  '+archive.name+'\n')
print(archive.name,len(entries),'files,',archive.stat().st_size,'bytes',digest)
