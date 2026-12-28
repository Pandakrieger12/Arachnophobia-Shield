local name,A=...
local L=A.L
A.version="1.1.0-beta.2"
local panel,mini,autoOpened
local pages={"protection","visual","audio","detect","design","diag","updates","feedback","setup"}
local page,step,history=1,nil,1
local draft,original,used,theme,font,width,settings
local pool={}
local move,build
local options={
    style={"dew","hare","ward"},sound={"original","mute","cute","custom"},
    theme={"classic","dark","light","contrast","forever"},volume={"off","25%","50%","100%"},
    language={"game",unpack(A.words.languageName)},
}
local tones={"off","drop","bloom","rest","own"}
local gh="https://github.com/Pandakrieger12/Arachnophobia-Shield/issues"
local cf="https://www.curseforge.com/wow/addons/arachnophobia-shield"
local function rect(f)
    local t=f:CreateTexture(nil,"BACKGROUND")
    t:SetAllPoints()
    return t
end
local function cell(x,y,w,h,caption,click,fill,ink,size)
    used=used+1
    local b=pool[used]
    if not b then
        b=CreateFrame("Button",nil,panel)
        pool[used]=b
        b.fill=rect(b)
        local hover=b:CreateTexture(nil,"HIGHLIGHT")
        hover:SetAllPoints()
        hover:SetColorTexture(.5,.8,.86,.19)
        b.text=b:CreateFontString(nil,"OVERLAY","GameFontHighlight")
        b.text:SetPoint("CENTER")
    end
    b:ClearAllPoints()
    b:SetPoint("TOPLEFT",x,-y)
    b:SetSize(w,h)
    b:EnableMouse(click~=nil)
    b:SetScript("OnClick",click)
    b.fill:SetColorTexture(unpack(fill or (click and theme.button or theme.card)))
    A.trim(b,theme,click~=nil)
    b.text:SetWidth(w-8)
    A.paint(b,b.text,caption,ink or theme.text,size or font,w-10)
    b:Show()
    return b
end
local function icon(x,y,w,h,file,alpha)
    local b=cell(x,y,w,h,"",nil,theme.bg)
    b.image=b.image or b:CreateTexture(nil,"ARTWORK")
    b.image:SetAllPoints()
    b.image:SetTexture(A.media..file..".tga")
    b.image:Show()
    b:SetAlpha(alpha or 1)
end
local function refresh() A.refreshPanel() end
local function go(i)
    page=i
    history=1
    refresh()
end
local function changed(key,value)
    settings[key]=value
    if key=="language" then A.translate(value) end
    if draft or key=="language" or key=="theme" or key=="font" or key=="width" or key=="scale" or key=="news" then
        if not draft then A.skinCover() end
        refresh()
    else A.apply() end
end
local function adjust(key,n,choices)
    local range=A.bounds[key]
    local v=settings[key]+n
    if key=="range" and n>0 then
        local limit=tonumber((A.read(C_CVar and C_CVar.GetCVar,"nameplateMaxDistance")))
        if limit and limit>0 then v=math.max(settings.range,math.min(v,math.floor(limit))) end
    end
    if choices then
        if v>range[2] then v=range[1] elseif v<range[1] then v=range[2] end
    end
    if choices==tones then settings.sound=4 end
    if key=="sound" and not draft then settings.audio=v~=1 end
    changed(key,math.min(range[2],math.max(range[1],v)))
end
local function value(key,choices)
    local v=settings[key]
    if key=="range" and v==0 then return L.auto end
    if key=="padding" then return v.."%" end
    if not choices then return tostring(v) end
    if choices==tones and settings.sound~=4 then
        v=settings.sound==3 and ({appear=1,hit=2,death=3})[key] or 0
    end
    local code=choices[v+1-A.bounds[key][1]]
    return L[code] or code
end
local x=192
local function y(i) return 85+(i-1)*45 end
local function bar(i,label,action)
    return cell(x,y(i),width-x-20,40,label,action)
end
local function pair(i,title,v,action)
    cell(x,y(i),width-x-310,40,title)
    return cell(width-306,y(i),286,40,v,action,nil,theme.accent)
end
local function toggle(i,key,cvar)
    local v=settings[key]
    if cvar then v=A.cvar(cvar) end
    local label=(v==true or v=="1") and L.on or (v==false or v=="0") and L.off or L.unknown
    pair(i,L[key],label,function()
        if cvar then
            if not A.toggleCVar(cvar) then A.print(L.blocked) end
            refresh()
        else
            if key=="audio" and not v and settings.sound==1 then settings.sound=2 end
            changed(key,not v)
        end
    end)
end
local function selectRow(i,key,n,choices)
    local t=y(i)
    choices=choices or options[key]
    n=n or 1
    cell(x,t,width-x-310-(choices==tones and 84 or 0),40,L[key])
    if choices==tones then
        cell(width-390,t,80,40,L.play,function()
            if settings.sound>=3 then A.cue(key,true,settings) end
        end)
    end
    cell(width-306,t,38,40,"–",function() adjust(key,-n,choices) end)
    cell(width-264,t,202,40,value(key,choices),nil,nil,theme.accent)
    cell(width-58,t,38,40,"+",function() adjust(key,n,choices) end)
end
local function visuals()
    selectRow(1,"style")
    selectRow(2,"size",10)
    selectRow(3,"offset",5)
    selectRow(4,"opacity",5)
end
local function sample()
    visuals()
    local mid=x+(width-x-20)/2
    selectRow(5,"padding",5)
    local w,h,top=A.geometry(settings,settings.size)
    local factor=math.min(.45,112/math.max(1,top),133/math.max(1,h-top))
    local iconSize=settings.size*.73*factor
    local y0=425-top*factor
    local b=cell(mid-w*factor/2,y0,w*factor,h*factor,"",nil,A.themes[2].card)
    b:SetAlpha(settings.opacity/100)
    icon(mid-iconSize/2,y0+(h*factor-iconSize)/2,iconSize,iconSize,A.styles[settings.style],settings.opacity/100)
    cell(mid-45,418,90,7,"",nil,theme.accent)
end
local function audio()
    selectRow(1,"sound")
    if settings.sound>=3 then
        selectRow(2,"volume")
        for i,k in ipairs({"appear","hit","death"}) do selectRow(i+2,k,1,tones) end
        selectRow(6,"cooldown")
    end
    if settings.sound>1 then toggle(7,"steps"); toggle(8,"ambient") end
    bar(9,L.helpAudio)
end
local function design()
    pair(1,L.client,GetLocale())
    selectRow(2,"language")
    selectRow(3,"theme")
    local w=(width-x-24)/2
    for i,t in ipairs(A.themes) do
        local left=x+((i-1)%2)*(w+4)
        local top=y(4)+math.floor((i-1)/2)*45
        cell(left,top,w,40,L[options.theme[i]],function() changed("theme",i) end,t.bg,t.accent)
        cell(left,top,5,40,"",nil,t.accent)
    end
    selectRow(7,"scale",5)
    selectRow(8,"font")
    selectRow(9,"width",30)
end
local function diagnostics()
    local s=A.stats
    local version,buildID,_,iface=GetBuildInfo()
    toggle(1,"profile")
    pair(2,"WoW Forever",version.."."..buildID.." / "..iface)
    pair(3,L.coverage,("%d / %d / %d"):format(A.total,s.peak,s.masks))
    pair(4,L.errors,("%d / %d / %d"):format(s.checks,s.restricted,s.errors))
    pair(5,L.mutes,s.muted.." / "..s.cues)
    pair(6,L.timing,("%d / %.3f / %.3f"):format(s.events,s.ms/math.max(1,s.events),s.worst))
    pair(7,L.memory,("%.1f"):format(A.read(GetAddOnMemoryUsage,name) or 0))
    local function cv(key) return A.read(C_CVar and C_CVar.GetCVar,key) or "-" end
    pair(8,L.distance,("%s / %s / %.1f"):format(cv("nameplateMaxDistance"),cv("farclip"),A.read(GetCameraZoom) or 0))
    pair(10,L.totals,
        (A.active.target and A.active.target.id or "-").." / "..A.count(A.db.rules).." / "..A.count(A.db.spells))
    cell(x,y(9),width-x-310,40,L.reset,function()
        for k,v in pairs(s) do if k~="masks" and k~="muted" then s[k]=type(v)=="number" and 0 or nil end end
        refresh()
    end)
    cell(width-306,y(9),286,40,L.refresh,function() A.read(UpdateAddOnMemoryUsage); refresh() end)
end

-- Construct only after an explicit click. Never include player, target or account fields.
function A.report()
    local v,b=GetBuildInfo()
    local d,s=A.db,A.stats
    local lines={"ASH "..A.version.." / "..v.."."..b.." / "..GetLocale().." / "..A.lang}
    for _,k in ipairs({"enabled","visual","audio","sound","size","offset","padding","range","corpse","curtain","opacity","theme","spider","kin","scorpion"}) do
        lines[#lines+1]=k.."="..tostring(d[k])
    end
    local shown,dead=0,0
    for _,row in pairs(A.active) do
        if row.frame and row.frame:IsVisible() then shown=shown+1 end
        if row.match and row.dead then dead=dead+1 end
    end
    lines[#lines+1]="masksVisible="..shown.." deadTokens="..dead.." full="..tostring(A.notice:IsShown())
    lines[#lines+1]="plateLimit="..(A.read(C_CVar and C_CVar.GetCVar,"nameplateMaxDistance") or "-").." zoom="..(A.read(GetCameraZoom) or "-")
    lines[#lines+1]="errors="..s.errors.." last="..(s.last or "-").." restricted="..s.restricted
    lines[#lines+1]="native="..(A.cvar("arachnophobiaMode") or "-").." plates="..(A.cvar("nameplateShowEnemies") or "-").." always="..(A.cvar("nameplateShowAll") or "-")
    lines[#lines+1]="MuteSoundFile="..tostring(A.audioOK).." C_NamePlate="..tostring(C_NamePlate~=nil).." UnitGUID="..type(UnitGUID)
    return table.concat(lines,"  ")
end
local function copy(text)
    local edit=panel.edit
    edit:SetTextColor(unpack(theme.text))
    edit:Show()
    edit:SetText(text)
    edit:SetFocus()
    edit:HighlightText()
end
local function feedback()
    local links={gh.."/new?title=%5BBug%5D%20",gh.."/new?title=%5BIdea%5D%20",gh.."/new?title=%5BFeedback%5D%20",gh,cf}
    for i,label in ipairs({L.bug,L.idea,L.general,"GitHub Issues","CurseForge"}) do
        bar(i,label,function() copy(links[i]) end)
    end
    bar(6,L.privacy)
    bar(7,L.report,function() copy(A.report()) end)
    bar(8,L.copy)
end
local function news()
    local entry=A.history[history]
    pair(1,L.history,(entry.version or A.version).."  /  "..entry.date,function()
        history=history%#A.history+1
        refresh()
    end)
    for i,key in ipairs(entry.keys) do bar(i+1,L[key]) end
    toggle(7,"news")
    bar(8,L.feedback,function() go(8) end)
end
local function finish(commit)
    if draft then
        if commit then
            if draft.sound==1 then draft.audio=false end
            for key,v in pairs(draft) do if v~=original[key] then A.db[key]=v end end
        end
        A.db.setupDone=true
        A.db.lastVersion=A.version
        step,draft,original=nil,nil,nil
        A.translate(A.db.language)
    end
    panel:Hide()
    if commit then A.apply() end
end
local function wizard()
    draft,original={},{}
    for k in pairs(A.defaults) do
        if k~="panic" then draft[k],original[k]=A.db[k],A.db[k] end
    end
    step=1
    go(9)
end
local function route()
    local path={"welcome","design"}
    if draft.enabled and draft.visual then path[#path+1]="visual" end
    if draft.enabled and draft.audio then path[#path+1]="audio" end
    path[#path+1]="summary"
    return path
end
local function guide()
    local path=route()
    local title=path[step]
    cell(16,87,160,40,step.." / "..#path,nil,theme.bg,theme.accent)
    cell(16,135,160,50,L[title])
    icon(46,235,100,100,A.styles[draft.style])
    if title=="welcome" then
        bar(1,L.intro)
        bar(2,L.limit)
        bar(4,L.choose)
        for i,label in ipairs({L.both,L.visual,L.audio,L.neither}) do
            local v,a=i==1 or i==2,i==1 or i==3
            local active=(draft.enabled and draft.visual)==v and (draft.enabled and draft.audio and draft.sound~=1)==a
            cell(x,y(4+i),width-x-20,40,label,function()
                draft.enabled,draft.visual,draft.audio=v or a,v,a
                if a and draft.sound==1 then draft.sound=2 end
                refresh()
            end,active and theme.selected or theme.button,active and theme.accent or theme.text)
        end
    elseif title=="design" then design()
    elseif title=="visual" then sample()
    elseif title=="audio" then audio()
    else
        pair(1,L.language,value("language",options.language))
        pair(2,L.theme,value("theme",options.theme))
        pair(3,L.visual,draft.enabled and draft.visual and value("style",options.style) or L.off)
        if draft.enabled and draft.visual then
            pair(4,L.size,draft.size.." / "..draft.offset.." / "..draft.opacity.."%")
        end
        pair(5,L.audio,draft.enabled and draft.audio and value("sound",options.sound) or L.off)
        bar(7,L.limit)
        bar(8,L.helpPlate)
    end
    cell(16,570,160,40,L.skip,function() finish(false) end)
    if step>1 then cell(x,570,164,40,L.back,function() step=step-1; refresh() end) end
    cell(width-190,570,170,40,step==#path and L.save or L.next,function()
        if step==#path then finish(true) else step=step+1; refresh() end
    end,theme.selected,theme.accent)
end
local function main()
    panel.tabs={}
    for i,k in ipairs(pages) do
        panel.tabs[i]=cell(16,y(i),160,40,L[k],function()
            if i==9 then wizard() else go(i) end
        end,i==page and theme.selected or theme.button,i==page and theme.accent or theme.text)
    end
    if page==1 then
        toggle(1,"enabled"); toggle(2,"visual"); toggle(3,"audio")
        toggle(4,"enemy","nameplateShowEnemies")
        toggle(5,"always","nameplateShowAll")
        toggle(6,"pets","nameplateShowEnemyPets")
        toggle(7,"native","arachnophobiaMode")
        toggle(8,"minimap")
        pair(9,L.key,GetBindingKey("ASH_PANIC") or L.unbound,A.panic)
        bar(10,L.helpPlate)
    elseif page==2 then
        visuals()
        toggle(5,"portraits"); toggle(6,"permanent"); toggle(7,"curtain")
        selectRow(8,"range",5)
        bar(9,L.preview,function() go(10) end)
        toggle(10,"corpse")
    elseif page==3 then audio()
    elseif page==4 then
        for i,k in ipairs({"spider","kin","scorpion","names","cautious","mounts"}) do toggle(i,k) end
        local id=A.active.target and A.active.target.id
        local rules=A.db.rules
        local rule=rules[id]
        pair(7,L.rule,id and (rule==nil and L.auto or rule and L.mask or L.ignore) or L.unknown,function()
            if not id or not A.active.target or id~=A.active.target.id then return end
            if rule==nil then rules[id]=true elseif rule then rules[id]=false else rules[id]=nil end
            A.apply()
        end)
        pair(8,"NPC ID",tostring(id or "-"))
        bar(9,L.helpRules)
    elseif page==5 then design()
    elseif page==6 then diagnostics()
    elseif page==7 then news()
    elseif page==8 then feedback()
    elseif page==10 then sample() end
    if page==10 then
        cell(x,570,width-x-210,40,L.helpRange,nil,theme.bg,theme.accent,13)
        cell(width-200,570,180,40,L.back,function() go(2) end)
    elseif page==2 then
        selectRow(11,"padding",5)
    elseif page~=8 then
        cell(x,565,width-x-20,48,L.limit,nil,theme.bg,theme.accent)
    end
end
function A.refreshPanel()
    if mini then mini:SetShown(A.db.minimap); move() end
    if not panel or not panel:IsShown() then return end
    for i=1,used do
        local b=pool[i]
        b:Hide()
        if b.image then b.image:Hide() end
        b:SetAlpha(1)
    end
    panel.edit:ClearFocus()
    panel.edit:Hide()
    used=0
    settings=draft or A.db
    theme,font,width=A.themes[settings.theme],settings.font,settings.width
    panel:SetSize(width,630)
    panel:SetScale(math.min(settings.scale/100,UIParent:GetWidth()/(width+20),UIParent:GetHeight()/650))
    panel.fill:SetColorTexture(unpack(theme.bg))
    A.trim(panel,theme,true)
    cell(0,0,width,3,"",nil,theme.accent)
    icon(20,14,54,54,"Ward")
    cell(86,12,310,32,"Arachnophobia Shield",nil,theme.bg,theme.accent,font+5)
    cell(86,45,310,22,"WoW Forever   /   "..A.version,nil,theme.bg,theme.text,14)
    cell(width-67,19,44,40,"X",function() finish(false) end)
    if step then guide() else main() end
end
function A.refreshTarget()
    if page==4 then refresh() end
end
build=function()
    if panel then return end
    used=0
    panel=CreateFrame("Frame","ArachnophobiaShieldOptions",UIParent)
    panel:SetPoint("CENTER")
    panel:SetFrameStrata("DIALOG")
    panel:SetClampedToScreen(true)
    panel:SetMovable(true)
    panel:EnableMouse(true)
    panel:RegisterForDrag("LeftButton")
    panel:SetScript("OnDragStart",panel.StartMoving)
    panel:SetScript("OnDragStop",panel.StopMovingOrSizing)
    panel:Hide()
    panel:SetScript("OnHide",function()
        if draft then
            draft,step,original=nil,nil,nil
            A.translate(A.db.language)
        end
        panel.edit:ClearFocus()
        panel.edit:SetText("")
    end)
    table.insert(UISpecialFrames,"ArachnophobiaShieldOptions")
    panel.fill=rect(panel)
    panel.edit=CreateFrame("EditBox",nil,panel)
    panel.edit:SetPoint("TOPLEFT",x+8,-450)
    panel.edit:SetSize(566,152)
    panel.edit:SetMultiLine(true)
    panel.edit:SetAutoFocus(false)
    panel.edit:SetFontObject(GameFontHighlight)
    panel.edit:SetScript("OnEscapePressed",function(self) self:ClearFocus(); self:Hide() end)
    panel.edit:Hide()
end
function A.startup()
    if InCombatLockdown() or A.db.panic or (panel and panel:IsShown()) then return end
    if not A.db.setupDone then
        if autoOpened then return end
        autoOpened=true
        build(); panel:Show(); wizard()
    elseif A.db.lastVersion~=A.version then
        autoOpened=true
        A.db.lastVersion=A.version
        if A.db.news then build(); panel:Show(); go(7) end
    end
end
function ArachnophobiaShield_Panel()
    build()
    if panel:IsShown() then finish(false) else panel:Show(); go(1) end
end
function ArachnophobiaShield_Panic() if A.ready then A.panic() end end
move=function()
    local a=math.rad(A.db.angle)
    mini:ClearAllPoints()
    mini:SetPoint("CENTER",Minimap,"CENTER",math.cos(a)*(Minimap:GetWidth()/2+5),math.sin(a)*(Minimap:GetHeight()/2+5))
end

function A.setupPanel()
    if not Minimap then return end
    mini=CreateFrame("Button",nil,Minimap)
    mini:SetSize(35,35)
    mini:SetFrameStrata("MEDIUM")
    mini:SetFrameLevel(20)
    mini:SetNormalTexture(A.media.."Ward.tga")
    mini:RegisterForClicks("LeftButtonUp","RightButtonUp")
    mini:SetScript("OnClick",function(_,key)
        if key=="RightButton" then A.panic() else ArachnophobiaShield_Panel() end
    end)
    mini:RegisterForDrag("LeftButton")
    mini:SetScript("OnDragStart",function(self)
        self:SetScript("OnUpdate",function()
            local x,y=GetCursorPosition()
            local cx,cy=Minimap:GetCenter()
            local s=Minimap:GetEffectiveScale()
            A.db.angle=math.floor(math.deg(math.atan2(y/s-cy,x/s-cx)))%360
            move()
        end)
    end)
    mini:SetScript("OnDragStop",function(self) self:SetScript("OnUpdate",nil) end)
    mini:SetScript("OnEnter",function(self)
        GameTooltip:SetOwner(self,"ANCHOR_LEFT")
        GameTooltip:SetText("Arachnophobia Shield")
        GameTooltip:AddLine(L.mini,1,1,1)
        GameTooltip:Show()
    end)
    mini:SetScript("OnLeave",function() GameTooltip:Hide() end)
end

SLASH_ARACHNOPHOBIASHIELD1="/ash"
SLASH_ARACHNOPHOBIASHIELD2="/ashield"
SlashCmdList.ARACHNOPHOBIASHIELD=function(input)
    local cmd,num=input:lower():match("^%s*(%a*)%s*(%d*)%s*$")
    local d=A.db
    if cmd=="" and num=="" then return ArachnophobiaShield_Panel() end
    if cmd=="panic" then return A.panic() end
    if cmd=="diag" or cmd=="setup" or cmd=="news" or cmd=="feedback" then
        build()
        if draft then finish(false) end
        panel:Show()
        if cmd=="setup" then return wizard() end
        if cmd=="diag" then A.read(UpdateAddOnMemoryUsage) end
        return go(cmd=="diag" and 6 or cmd=="news" and 7 or 8)
    end
    if cmd=="on" or cmd=="off" then d.enabled=cmd=="on"
    elseif cmd=="clear" then d.curtain=false; d.corpse=false
    else
        local id=tonumber(num)
        if not id or id<1 or id>=100000000 then return A.print(L.help) end
        if cmd=="add" then d.rules[id]=true
        elseif cmd=="ignore" then d.rules[id]=false
        elseif cmd=="remove" then d.rules[id]=nil
        elseif cmd=="mount" then
            if d.spells[id] then d.spells[id]=nil
            elseif A.count(d.spells)<32 then d.spells[id]=true
            else return A.print("32 / 32") end
        else return A.print(L.help) end
        A.print(L.saved.." · "..id)
    end
    A.apply()
end
