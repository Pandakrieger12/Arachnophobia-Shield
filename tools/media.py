"""Compile the addon's original UI glyphs and three soft notification tones."""
from pathlib import Path
from PIL import Image, ImageDraw
import numpy as np
import soundfile as sf

media = Path(__file__).resolve().parents[1]/'ArachnophobiaShield/Media'
media.mkdir(exist_ok=True)
ink, gold, snow = '#112237', '#ecc88a', '#fff2cd'

def glyph(key, tint, deep):
    img = Image.new('RGBA',(1024,1024))
    pen = ImageDraw.Draw(img)
    def shape(fn, points, color):
        fn([round(p*4) for p in points], fill=color)
    def oval(x,y,w,h,c):
        shape(pen.ellipse,(x-w,y-h,x+w,y+h),c)
    def polygon(points,c):
        shape(pen.polygon,points,c)
    def glint(x,y,r):
        polygon((x,y-r,x+r*.24,y-r*.25,x+r*.8,y,x+r*.24,y+r*.25,x,y+r,x-r*.24,y+r*.25,x-r*.8,y,x-r*.24,y-r*.25),snow)
    for r,c in [(127,ink),(123,gold),(119,'#152c41'),(111,deep),(109,'#19374c')]:
        oval(128,128,r,r,c)
    if key=='Ward':
        for s,c in [(1,gold),(.93,ink),(.84,deep)]:
            polygon([128+(p-128)*s for p in (128,41,203,72,194,144,171,180,128,214,85,180,62,144,53,72)],c)
        polygon((128,57,191,81,183,140,165,170,128,199),tint)
        glint(128,120,49)
    else:
        if key=='Hare':
            for x in [98,158]:
                oval(x,85,21,55,ink)
                oval(x,85,17,51,tint)
                oval(x,90,9,38,'#f3abaf')
        else:
            oval(128,80,54,30,ink)
            oval(128,81,50,27,tint)
        for w,h,y,c in [(89,65,146,ink),(85,61,146,deep),(80,54,140,tint)]:
            oval(128,y,w,h,c)
        for x in (94,162):
            oval(x,143,8,12,ink)
            oval(x-2,138,3,3,snow)
            oval(x+(-14 if x<128 else 14),161,12,6,'#fa9e96')
        pen.arc((449,594,575,678),5,175,ink,width=16)
        oval(98,108,13,6,'#ffffff')
        glint(195,83,14)
    glint(47,103,10)
    glint(184,210,7)
    img.resize((256,256),Image.Resampling.LANCZOS).save(media/(key+'.tga'))

glyph('Dew','#6de3d5','#398ca6')
glyph('Hare','#fff3d3','#daa57e')
glyph('Ward','#61c9b0','#317886')
for key,notes in [('Drop',[659,988]),('Bloom',[523,659,784]),('Rest',[784,523])]:
    t=np.arange(26460)/44100
    y=np.zeros_like(t)
    for i,f in enumerate(notes):
        u=np.maximum(0,t-i*.11)
        y+=.13*np.sin(2*np.pi*f*u)*(1-np.exp(-150*u))*np.exp(-12*u)
    sf.write(media/(key+'.ogg'),y*np.minimum(1,(.6-t)*50),44100,subtype='VORBIS')
    # PlaySoundFile has no per-clip gain. Encode two quieter SFX variants.
    original,rate=sf.read(media/(key+'.ogg'))
    for level,gain in ((1,.25),(2,.5)):
        sf.write(media/(key+str(level)+'.ogg'),original*gain,rate,subtype='VORBIS')
