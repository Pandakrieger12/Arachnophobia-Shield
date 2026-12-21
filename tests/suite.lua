ArachnophobiaShieldDB={size=-5,profile="no",style=50,spells="bad",rules={bad=true}}
login()
local d,s=A.db,A.stats
check(A.ready and d.size==165 and not d.profile and d.style==1 and not next(d.rules),"sanitize")
check(s.errors==0 and s.muted==63 and A.count(muted)==63,"initial mutes")
check(muted[561421] and muted[549870] and not muted[537395] and not muted[560304],"file filters")
check(cvars.arachnophobiaMode=="0","no automatic CVar write")
combat=true
check(not A.toggleCVar("arachnophobiaMode"),"combat CVar")
combat=false
check(A.toggleCVar("arachnophobiaMode") and cvars.arachnophobiaMode=="1","readback")
local function detects(info,expected)
    units.target=info
    check(A.detect("target")==expected,"detect "..tostring(info.id or info.name))
end
for cat,ids in pairs(A.npcs) do
    for _,id in ipairs(ids) do detects({id=id},cat~="scorpion") end
end
detects({id=999,fid=3},true)
detects({family="Spinne"},true)
detects({name="Moon Spider"},true)
detects({name="Felsenspinne"},true)
detects({id=123456,name="Waldwolf"},false)
detects({guid="Creature-0-42-0-8-15952-ABC"},true)
detects({guid="Pet-0-42-0-8-15952-ABC",fid=3},true)
detects({player=true,name="Spider"},false)
detects({hidden=true,id=15952},false)
detects({name=secret,id=secret,fid=secret},false)
d.cautious=true
detects({hidden=true},true)
detects({id=secret},true)
d.cautious=false
d.scorpion=true
detects({fid=20},true)
d.ambient=true
A.apply()
check(A.count(muted)==73,"all mutes")
command("ignore 15952")
detects({id=15952,fid=3},false)
command("remove 15952")
detects({id=15952},true)
command("add 987654")
detects({id=987654},true)
command("mount 424242")
detects({player=true,aura=424242},true)
command("mount 424242")
detects({player=true,aura=424242},false)
units.target={id=30}
fire("PLAYER_TARGET_CHANGED")
local portrait=TargetFrame.TargetFrameContainer.children[2]
check(portrait:IsShown() and A.center:IsShown(),"portrait + missing plate")
local p=add(1,{id=30})
units.target.plate="nameplate1"
fire("PLAYER_TARGET_CHANGED")
local mask=A.active.nameplate1.frame
check(mask.parent==p and mask:IsVisible() and not A.center:IsShown() and mask.mouse==false,"anchored")
p:Hide()
check(not mask:IsVisible(),"native visibility")
p:Show()
units.target={id=1}
fire("PLAYER_TARGET_CHANGED")
check(not portrait:IsShown() and mask:IsShown(),"switch")
d.permanent=true
A.apply()
check(portrait:IsShown() and FocusFrame.TargetFrameContainer.children[2]:IsShown(),"permanent")
d.permanent=false
remove(1)
check(not mask:IsShown(),"release")
add(1,{id=15952})
check(A.active.nameplate1.frame==mask and mask.width>d.size,"boss and reuse")
d.offset=15;d.style=2;d.curtain=true
A.apply()
check(mask.anchor[5]==15 and mask.icon.file:find("Hare") and A.notice:IsShown(),"visual prefs")
remove(1)
check(not A.notice:IsShown(),"curtain release")
units.mouseover={fid=3}
fire("UPDATE_MOUSEOVER_UNIT")
units.mouseover=nil
table.remove(timers,1)()
check(not A.notice:IsShown(),"mouse out")
d.sound=3
A.apply()
add(2,{id=15952})
add(3,{id=43})
check(#plays==1 and plays[1]:find("Drop"),"throttle")
now=3
fire("UNIT_COMBAT","nameplate2","WOUND",nil,secret)
check(#plays==2 and plays[2]:find("Bloom"),"hit")
now=6
units.nameplate2.dead=true
fire("UNIT_FLAGS","nameplate2")
check(#plays==3 and plays[3]:find("Rest"),"death")
now=9
d.sound=4;d.appear=4
add(4,{fid=3,guid="Creature-0-42-0-8-30-ABC"})
check(plays[4]:find("Custom_appear.ogg"),"custom")
d.hit=0
now=12
fire("UNIT_COMBAT","nameplate4","WOUND")
check(#plays==4,"custom silent")
fire("UNIT_DIED",secret)
check(#plays==4,"hidden death")
fire("UNIT_DIED","Creature-0-42-0-8-30-ABC")
check(#plays==5,"public death")
d.sound=1
A.apply()
check(not next(muted),"restore original")
d.sound=2
A.apply()
combat=true
fire("PLAYER_REGEN_DISABLED")
check(A.total==3 and A.notice:IsShown(),"combat")
ArachnophobiaShield_Panic()
check(A.veil:IsShown() and d.panic,"panic")
command("off")
check(A.total==0 and not mask:IsShown() and not next(muted) and A.veil:IsShown(),"disabled")
command("panic")
check(not A.veil:IsShown(),"panic release disabled")
command("on")
combat=false
fire("PLAYER_REGEN_ENABLED")
fire("PLAYER_LEAVING_WORLD")
check(A.total==0 and not A.notice:IsShown(),"zone cleanup")
fire("PLAYER_ENTERING_WORLD")
check(A.total==3,"rebuild")
plates.nameplate2.forbidden=true
fire("ZONE_CHANGED_NEW_AREA")
check(A.total==2,"forbidden")
plates.nameplate2.forbidden=false
command("")
local panel=ArachnophobiaShieldOptions
for i,b in ipairs(panel.tabs) do
    click(b)
    check(panel:IsShown() and panel.hint.value==A.L.hints[i],"tab "..i)
end
command("diag")
check(panel.report.value:find("71542") and panel.report.value:find("16001"),"report")
local mini=Minimap.children[1]
mini.scripts.OnDragStart(mini)
mini.scripts.OnUpdate(mini)
mini.scripts.OnDragStop(mini)
check(not mini.scripts.OnUpdate and d.angle<90,"idle")
click(mini,"RightButton")
check(A.veil:IsShown(),"right click")
command("panic")
command("clear")
check(not A.notice:IsShown(),"clear")
check(s.errors==0,"unexpected error "..tostring(s.last))
-- Exercise all panel actions with the game globals above.
for i,b in ipairs(panel.tabs) do
    click(b)
    for _,row in ipairs(panel.children) do
        if row.tab==i then
            for _,f in ipairs(row.children) do
                if f.kind=="Button" then click(f) end
            end
        end
    end
end
local demo=ArachnophobiaShieldPreview
check(demo:IsShown(),"demo")
local oldSize=d.size
for _,child in ipairs(demo.children) do
    if child.kind=="Button" then click(child) end
end
check(oldSize==d.size and not demo:IsShown(),"demo controls")
check(s.errors==0,"panel errors")
command("on")
d.spider=true;d.profile=true;d.sound=2;d.curtain=false;d.scorpion=false
A.apply()
for i=1,80 do add(i,{fid=3}) end
local allocated=s.masks
check(A.total==80,"80 plates")
collectgarbage()
local before=collectgarbage("count")
local start=os.clock()
for round=1,250 do
    for i=1,80 do remove(i);add(i,{fid=3}) end
end
elapsed=os.clock()-start
collectgarbage()
delta=collectgarbage("count")-before
check(A.total==80 and s.masks==allocated and s.errors==0,"stable pool")
check(s.events>=40000 and s.ms>0,"profile")
local old=UnitCreatureID
UnitCreatureID=function() error("simulated failure") end
detects({fid=3},true)
check(s.errors>0,"API error")
UnitCreatureID=old
C_NamePlate=nil; C_CVar=nil; MuteSoundFile=nil
A.apply()
check(not A.audioOK and A.cvar("arachnophobiaMode")==nil and A.center:IsShown(),"missing APIs")
