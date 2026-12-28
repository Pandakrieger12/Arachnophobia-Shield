"""Export real panel positions from the Lua mock as neutral SVG previews."""
import base64
from html import escape
from pathlib import Path
from lupa.lua51 import LuaRuntime

root=Path(__file__).resolve().parents[1]
addon=root/'ArachnophobiaShield'
preview=root/'preview'
toc=(addon/'ArachnophobiaShield_Forever.toc').read_text()
files=[line for line in toc.splitlines() if line.endswith('.lua')]


def color(values):
    return '#' + ''.join(f'{round(values[i]*255):02x}' for i in range(1,4))


def scene(title,theme,command):
    lua=LuaRuntime()
    lua.globals().locale='deDE'
    lua.execute((root/'tests/mock.lua').read_text())
    lua.execute('''
        A={}
        local p=getmetatable(UIParent).__index
        function p:SetColorTexture(...) self.color={...} end
        function p:SetTextColor(...) self.color={...} end
        function p:SetFont(_,size) self.size=size end
    ''')
    for file in files:
        lua.execute((addon/file).read_text(),'ArachnophobiaShield',lua.globals().A,name=file)
    lua.execute(f'ArachnophobiaShieldDB={{theme={theme},news=false}}; login(); command("{command}")')
    panel=lua.globals().ArachnophobiaShieldOptions
    assert panel.visible and lua.globals().A.stats.errors==0
    body=['<svg xmlns="http://www.w3.org/2000/svg" width="840" height="630" viewBox="0 0 840 630">',
          f'<title>Simulation · {title}</title>',
          f'<rect width="840" height="630" fill="{color(panel.fill.color)}"/>',
          '<g font-family="system-ui, sans-serif" text-anchor="middle" dominant-baseline="central">']
    for b in panel.children.values():
        if not b.visible or not b.text:
            continue
        x,y=b.anchor[2],-b.anchor[3]
        w,h=b.width,b.height
        assert x>=0 and y>=0 and x+w<=840 and y+h<=630
        body.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="{color(b.fill.color)}"/>')
        if b.rim and b.rim[1].visible:
            body.append(f'<path d="M{x} {y+h}V{y}H{x+w}" stroke="#d1a357" stroke-width="2" fill="none"/>')
            body.append(f'<path d="M{x} {y+h}H{x+w}V{y}" stroke="#6b4721" stroke-width="2" fill="none"/>')
        if b.image and b.image.visible:
            file=b.image.file.split('\\')[-1].replace('.tga','.png')
            png=base64.b64encode((preview/file).read_bytes()).decode()
            body.append(f'<image x="{x}" y="{y}" width="{w}" height="{h}" href="data:image/png;base64,{png}"/>')
        if b.text.value:
            body.append(f'<text x="{x+w/2}" y="{y+h/2}" font-size="{b.text.size}" fill="{color(b.text.color)}">{escape(b.text.value)}</text>')
    body.append('</g></svg>')
    (preview/f'{title}.svg').write_text('\n'.join(body)+'\n',encoding='utf-8')


for name,theme,cmd in [('Setup',2,'setup'),('News',1,'news'),('Feedback',3,'feedback'),('Contrast',4,''),('Forever',5,'')]:
    scene(name,theme,cmd)
