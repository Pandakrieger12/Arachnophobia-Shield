from pathlib import Path
from lupa.lua51 import LuaRuntime
import xml.etree.ElementTree as ET
import csv
root=Path(__file__).resolve().parents[1]
addon=root/'ArachnophobiaShield'
toc=(addon/'ArachnophobiaShield_Forever.toc').read_text()
assert '## Interface: 16001' in toc
files=[s for s in toc.splitlines() if s.endswith('.lua')]
assert set(files)=={p.name for p in addon.glob('*.lua')}
bindings=ET.parse(addon/'Bindings.xml')
def runtime(locale):
    lua=LuaRuntime()
    lua.globals().locale=locale
    lua.execute((root/'tests/mock.lua').read_text())
    lua.execute('A={}')
    for file in files:
        lua.execute((addon/file).read_text(),'ArachnophobiaShield',lua.globals().A,name=file)
    for binding in bindings.findall('Binding'):
        assert lua.globals()['BINDING_NAME_'+binding.attrib['name']]
    return lua
for loc in ('deDE','enUS'):
    vm=runtime(loc)
    vm.execute((root/'tests/suite.lua').read_text(), name='suite')
    g=vm.globals()
    print(f'{loc}: {g.checks} assertions, 40000 plate events in {g.elapsed:.3f}s, retained delta {g.delta:.2f} KiB')
    # Transfer actual SavedVariables and mutes, discarding all Lua/UI state.
    def transfer(lua,table):
        return lua.table_from({k:transfer(lua,v) if hasattr(v,'items') else v for k,v in table.items()})
    prev=runtime(loc)
    prev.execute("login(); A.db.style=3; command('ignore 30'); command('panic'); add(1,{id=43})")
    for session in ('reload','character switch','restart'):
        v=runtime(loc)
        v.globals().ArachnophobiaShieldDB=transfer(v,prev.globals().ArachnophobiaShieldDB)
        if session!='restart':
            v.globals().muted=transfer(v,prev.globals().muted)
        v.execute('login()')
        assert v.eval('A.db.style==3 and A.veil:IsShown() and A.db.rules[30]==false and A.total==0 and A.stats.errors==0')
        assert v.eval('A.count(muted)==63')
        prev=v
        print(session,'OK')
    v.execute("command('off')")
    assert v.eval('not next(muted) and not next(A.db.muted)')
    v=runtime(loc)
    v.execute("MuteSoundFile=function(id) if id==561421 then error('unavailable') end; muted[id]=true end;login()")
    assert v.eval('A.stats.errors>0 and A.count(muted)==62 and not A.db.muted[561421]')
    v.execute("command('off')")
    assert v.eval('not next(muted)')
    print('partial mute failure OK')
for r in csv.DictReader((root/'docs/Sounds.csv').open()):
    assert r['path'].endswith('.ogg')
for path in addon.glob('Media/*'):
    raw=path.read_bytes()
    if path.suffix=='.ogg': assert raw.startswith(b'OggS') and b'vorbis' in raw
    elif path.stem.startswith("Text"): assert raw[2]==2 and raw[12:17]==bytes([0,4,0,4,32])
    else: assert raw[2]==2 and raw[12:17]==bytes([0,1,0,1,32])
print('TOC, bindings, media OK')

# Compare source data against the actual Lua arrays in both the checkout and ZIP.
for attribute, filename, field in [('npcs','NPC.csv','NPC'), ('files','Sounds.csv','FileDataID')]:
    with (root/'docs'/filename).open(encoding='utf-8') as stream:
        records = list(csv.DictReader(stream))
    expected = {int(r[field]): r['category'] for r in records}
    actual = [(value, category) for category, group in g.A[attribute].items() for value in group.values()]
    assert len(records) == len(expected) == len(actual) and dict(actual) == expected, filename
print('CSV and Lua category mappings OK')
for locale, expected in [('deDE','de'),('enUS','en'),('zhCN','zh'),('zhTW','zh'),('hiIN','hi'),
                         ('esES','es'),('esMX','es'),('arSA','ar'),('frFR','en')]:
    vm=runtime(locale)
    vm.globals().expected=expected
    vm.execute((root/'tests/phase3.lua').read_text(), name='phase3')
    print(locale, vm.globals().checks, "phase 3 checks")

legacy=runtime("deDE")
legacy.execute("""
ArachnophobiaShieldDB={style=2,size=190,offset=-15,enabled=true,curtain=true,
  fallback=true,sound=1,rules={[44]=false},spells={[123]=true},minimap=false}
login()
assert(A.db.schema==2 and A.db.setupDone and A.db.lastVersion==A.version)
assert(A.db.style==2 and A.db.size==190 and A.db.offset==-15 and A.db.curtain)
assert(A.db.rules[44]==false and A.db.spells[123] and not A.db.minimap)
assert(not A.db.audio and A.db.visual and not next(muted) and not A.center)
assert(ArachnophobiaShieldOptions:IsShown())
""")
after=runtime("deDE")
after.globals().ArachnophobiaShieldDB=transfer(after,legacy.globals().A.db)
after.execute("login(); assert(not ArachnophobiaShieldOptions and A.db.sound==1)")
print("1.0 migration and one-time update OK")
