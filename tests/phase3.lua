local function button(text,n)
    for _,b in ipairs(ArachnophobiaShieldOptions.children) do
        if b.kind=="Button" and b:IsVisible() and b.text.value==text and b.scripts.OnClick then
            if not n or n==1 then return b end
            n=n-1
        end
    end
    error("missing button "..text)
end
local function press(key) click(button(A.L[key])) end
local function contains(text)
    for _,b in ipairs(ArachnophobiaShieldOptions.children) do
        if b.text and b:IsVisible() and b.text.value==text then return true end
    end
end
combat=true
login()
check(not ArachnophobiaShieldOptions,"wizard deferred")
combat=false
fire("PLAYER_REGEN_ENABLED")
local panel,d=ArachnophobiaShieldOptions,A.db
check(A.lang==expected and contains(A.L.welcome),"locale")
for key,values in pairs(A.words) do
    check(#values==6,"incomplete "..key)
    for _,idx in ipairs({3,4,6}) do
        local box=A.labels[values[idx]]
        check(box and box[1]==idx and box[2]+box[4]<1024 and box[3]+box[5]<1024,"atlas "..key)
    end
end
press("audio");press("next")
click(button("+",1))
check(d.language==1,"draft only")
press("next")
check(contains(A.L.sound) and not contains(A.L.size),"audio route")
click(button("+"))
press("play")
check(#plays==1 and plays[1]:find("Drop"),"safe sample")
press("next");press("save")
check(d.language==2 and A.lang=="en" and not d.visual and d.audio and d.sound==3,"save")
command("setup");press("visual");press("next");press("next")
check(contains(A.L.size),"visual route")
click(button("+",2))
press("skip")
check(d.size==165 and not d.visual,"skip keeps live settings")
command("setup");press("neither");press("next");press("next")
check(contains(A.L.summary),"neither skips both")
press("back");press("back");press("both");press("next");press("next");press("next");press("next");press("save")
check(d.visual and d.audio and d.setupDone,"both")
command("feedback")
press("bug")
check(panel.edit.value:find("github.com/Pandakrieger12") and panel.edit.value:find("Bug"),"bug link")
click(button("CurseForge"))
check(panel.edit.value=="https://www.curseforge.com/wow/addons/arachnophobia-shield","real project")
units.target={id=30,name="Sensitive",guid="SecretID"}
fire("PLAYER_TARGET_CHANGED")
press("report")
check(panel.edit.value:find("71542") and not panel.edit.value:find("Sensitive") and not panel.edit.value:find("SecretID"),"consent")
click(panel.tabs[5])
for i=1,4 do click(button(A.L[({"classic","dark","light","contrast"})[i]])); check(d.theme==i,"theme") end
for i=1,7 do click(button("+")); check(contains(A.L.theme),"switch live") end
command("")
d.lastVersion="0.9"
combat=true;fire("PLAYER_ENTERING_WORLD")
check(not panel:IsShown(),"update deferred")
combat=false;fire("PLAYER_REGEN_ENABLED")
check(panel:IsShown() and contains(A.L.new),"new version")
click(button(A.version.."  /  "..A.history[1].date))
check(contains(A.L.initial),"history")
command("")
fire("PLAYER_ENTERING_WORLD")
check(not panel:IsShown(),"once")
d.news=false;d.lastVersion="0.8";fire("PLAYER_ENTERING_WORLD")
check(not panel:IsShown(),"disabled updates")
units.target=nil
fire("PLAYER_TARGET_CHANGED")
local function tick()
    local t=timers
    timers={}
    for _,fn in ipairs(t) do fn() end
end
d.sound=2
A.apply()
local p=add(1,{id=30,guid="A"})
local mask=A.active.nameplate1.frame
local info=units.nameplate1
info.dead=true;info.loot=true;info.id=nil
fire("UNIT_DIED","A")
fire("UNIT_FLAGS","nameplate1")
check(mask:IsShown() and A.active.nameplate1.dead,"death without cues")
fire("LOOT_OPENED")
info.loot=false;fire("LOOT_CLOSED");tick()
check(mask:IsShown(),"looted but still anchored")
units.nameplate1=nil;tick()
check(not mask:IsShown(),"despawn")
add(1,{id=30,dead=true,guid="B"})
units.nameplate1={id=22,dead=true,guid="C"}
tick()
check(not mask:IsShown(),"same token another GUID")
add(1,{id=30,guid="D",dead=true,plate="nameplate1"})
units.target=units.nameplate1
fire("PLAYER_TARGET_CHANGED")
fire("NAME_PLATE_UNIT_REMOVED","nameplate1")
tick()
check(not mask:IsShown() and not A.center,"stale target")
d.corpse=true; A.updateCover()
check(A.notice:IsShown(),"explicit unanchored corpse protection")
command("clear");check(not A.notice:IsShown(),"clear corpse protection")
add(1,{id=30,guid="E"})
units.player=units.nameplate1
fire("UNIT_MODEL_CHANGED","nameplate1")
check(not mask:IsShown(),"never cover self")
units.player=nil
p.unitToken="nameplate7"
fire("UNIT_MODEL_CHANGED","nameplate1")
check(not mask:IsShown(),"wrong owner")
add(1,{id=30,behind=true})
check(not mask:IsShown(),"behind camera")
units.nameplate1.behind=false
fire("NAME_PLATE_UNIT_BEHIND_CAMERA_CHANGED","nameplate1",false)
check(mask:IsShown(),"back in view")
plates.nameplate2=p
add(2,{id=22})
check(not mask:IsShown(),"recycled frame before removal")
remove(1)
add(8,{id=30,guid="Corpse8"})
fire("UNIT_DIED","Corpse8")
remove(8)
units.mouseover={guid="Corpse8",dead=true,loot=true}
fire("UPDATE_MOUSEOVER_UNIT")
check(A.active.mouseover.match,"recover corpse by public GUID")
units.mouseover={guid="Other",dead=true,loot=true}
fire("UPDATE_MOUSEOVER_UNIT")
check(not A.active.mouseover.match,"do not transfer recognition")
units.mouseover=nil
local q=add(3,{id=30,dist=10000,checked=true})
local other=A.active.nameplate3.frame
d.range=25;A.apply()
check(not other:IsShown(),"manual range")
units.nameplate3.checked=false;tick()
check(other:IsShown(),"unknown distance preserves protection")
local presets={
    RenderTuner={farclip="7000",graphicsViewDistance="10",cameraFov="90",RAIDfarclip="7000"},
    ForeverGraphicsEnhanced={cameraDistanceMaxZoomFactor="2.6",test_cameraOverShoulder="0.5"},
    VisualEnhancer={farclip="14000",graphicsViewDistance="7",nameplateMaxDistance="45"},
}
for source,preset in pairs(presets) do
    for key,v in pairs(preset) do
        cvars[key]=v
        fire("CVAR_UPDATE",key,v)
        fire("UI_SCALE_CHANGED");fire("DISPLAY_SIZE_CHANGED")
        tick()
        check(other:IsShown() and cvars[key]==v,source.." simulated change")
    end
end
for _,visual in ipairs({true,false}) do
    for _,audio in ipairs({true,false}) do
        d.visual,d.audio=visual,audio
        A.apply()
        check(other:IsShown()==visual and (A.stats.muted>0)==audio,"independent")
    end
end
d.audio=true;d.sound=3;d.volume=1;A.apply()
A.cue("death",true)
check(plays[#plays]:find("Rest1.ogg"),"low volume")
check(A.stats.errors==0,"unexpected "..tostring(A.stats.last))
d.audio=false;d.visual=true;d.range=0;A.apply()
local delayed=CreateFrame("Frame")
units.nameplate10={id=30,guid="Deferred"}
plates.nameplate10=delayed
fire("NAME_PLATE_UNIT_ADDED","nameplate10")
check(not A.active.nameplate10.frame,"no owner")
delayed.unitToken="nameplate10"
tick()
check(A.active.nameplate10.frame.parent==delayed,"late owner")
remove(10)
for i=11,90 do add(i,{id=30,guid="Dead"..i,dead=true}) end
local allocated=A.stats.masks
for _=1,20 do tick() end
check(A.stats.masks==allocated and A.stats.errors==0,"stable corpse pool")
fire("PLAYER_LEAVING_WORLD")
tick()
check(not next(A.active) and not next(timers),"no timer after leaving")
