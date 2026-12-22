"""Static Forever symbol audit against Ketho's build 71139 and FrameXML 71542."""
from pathlib import Path
import re, subprocess
root=Path(__file__).resolve().parents[1]
src='\n'.join(f.read_text() for f in (root/'ArachnophobiaShield').glob('*.lua'))
def fetch(url):
    return subprocess.check_output(['curl','-fsSL','--max-time','60','https://raw.githubusercontent.com/'+url]).decode()
ketho='Ketho/BlizzardInterfaceResources/bac27281b3eefc8d1cce526c96ad63a2039d41ad/Resources/'
blizz='Gethe/wow-ui-source/d3c9f5a2632e742b0314bd01ac547abf30d4b8f5/Interface/AddOns/'
def check(label,used,reference):
    missing={f for f in used if '"'+f+'"' not in reference}
    assert not missing,(label,missing)
    print(label,len(used))
api=set(re.findall(r'\b(?:C_\w+\.\w+|(?:Unit|Get|Play|Create|InCombat|Mute|Unmute|UpdateAddOn)[A-Z]\w*|issecretvalue|debugprofilestop)\b',src))
api-={'GetUnit','GetWidth','GetHeight','GetCenter','GetEffectiveScale','CreateTexture','CreateFontString'}
check('API symbols',api,fetch(ketho+'GlobalAPI.lua'))
check('Events',set(re.findall(r'\b(?:ADDON|CVAR|PLAYER|UNIT|NAME_PLATE|ZONE|UPDATE|LOOT|DISPLAY|UI)_[A-Z_]+\b',src)),fetch(ketho+'Events.lua'))
check('CVars',set(re.findall(r'"(nameplateShow\w+|nameplateMaxDistance|farclip|RAIDfarclip|cameraFov|cameraDistanceMaxZoomFactor|test_cameraOverShoulder|graphicsViewDistance|arachnophobiaMode)"',src)),fetch(ketho+'CVars.lua'))
widgets=set(re.findall(r':([A-Z]\w*)\(',src))-{'GetUnit','AddLine','SetOwner'}
check('Widget methods',widgets,fetch(ketho+'WidgetAPI.lua'))
assert 'function NamePlateBaseMixin:GetUnit()' in fetch(blizz+'Blizzard_NamePlates/Blizzard_NamePlateBase.lua')
assert 'TargetFrameContainer.Portrait' in fetch(blizz+'Blizzard_UnitFrame/Mainline/TargetFrame.lua')
assert 'PetPortrait' in fetch(blizz+'Blizzard_UnitFrame/Mainline/PetFrame.lua')
assert re.search(r'CreateArachnophobiaSetting\(category, layout\)\s+end',fetch(blizz+'Blizzard_SettingsDefinitions_Frame/Camelot/AccessibilityOverrides.lua'))
print('FrameXML probes OK')
