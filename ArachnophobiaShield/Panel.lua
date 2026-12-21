local name,A=...
local L=A.L
local panel,mini
local tab,controls=1,{}
local gold={.95,.80,.52}
local mint={.53,.92,.82}
local pale={.90,.94,.97}
local function color(t,c)
    t:SetTextColor(unpack(c))
end
local function rect(f,r,g,b)
    local t=f:CreateTexture(nil,"BACKGROUND")
    t:SetAllPoints()
    t:SetColorTexture(r,g,b,1)
    return t
end
local function label(f,x,y,w,font)
    local t=f:CreateFontString(nil,"OVERLAY",font or "GameFontHighlight")
    t:SetPoint("TOPLEFT",x,-y)
    t:SetWidth(w)
    t:SetJustifyH("LEFT")
    color(t,pale)
    return t
end
local function button(f,x,y,w,h,caption,click)
    local b=CreateFrame("Button",nil,f)
    b:SetSize(w,h)
    b:SetPoint("TOPLEFT",x,-y)
    b.fill=rect(b,.1,.20,.26)
    local hover=b:CreateTexture(nil,"HIGHLIGHT")
    hover:SetAllPoints()
    hover:SetColorTexture(.5,.88,.86,.15)
    b.text=b:CreateFontString(nil,"OVERLAY","GameFontHighlight")
    b.text:SetPoint("CENTER")
    b.text:SetWidth(w-4)
    b.text:SetText(caption)
    b:SetScript("OnClick",click)
    return b
end
local function state(v)
    if v=="1" then return L.on end
    if v=="0" then return L.off end
    return L.unknown
end

local function diagnosis()
    local s,d=A.stats,A.db
    local v,b,_,iface=GetBuildInfo()
    local row=A.active.target
    return L.diag:format(v.."."..b,iface,GetLocale(),A.total,s.peak,s.masks,s.checks,s.restricted,
        s.errors,s.last or "–",s.muted,s.cues,A.audioOK and L.on or L.off,state(A.cvar("arachnophobiaMode")),
        state(A.cvar("nameplateShowEnemies")),state(A.cvar("nameplateShowAll")),s.events,
        s.ms/math.max(1,s.events),s.worst,A.read(GetAddOnMemoryUsage,name) or 0,
        row and row.id or "–",A.count(d.rules),A.count(d.spells))
end
local function measure()
    A.read(UpdateAddOnMemoryUsage)
    panel.report:SetText(diagnosis())
end
local function move()
    local a=math.rad(A.db.angle)
    mini:ClearAllPoints()
    mini:SetPoint("CENTER",Minimap,"CENTER",math.cos(a)*(Minimap:GetWidth()/2+5),math.sin(a)*(Minimap:GetHeight()/2+5))
end

function A.refreshPanel()
    if mini then mini:SetShown(A.db.minimap); move() end
    if not panel or not panel:IsShown() then return end
    A.style(panel)
    for i,b in ipairs(panel.tabs) do
        color(b.text,i==tab and gold or pale)
        if i==tab then b.fill:SetColorTexture(.17,.28,.32) else b.fill:SetColorTexture(.08,.15,.21) end
    end
    panel.hint:SetText(L.hints[tab])
    for _,c in ipairs(controls) do
        c:SetShown(c.tab==tab)
        if c.tab==tab and c.draw then c.draw() end
    end
    if tab==5 then panel.report:SetText(diagnosis()) end
end

local function row(page,i,key)
    local f=CreateFrame("Frame",nil,panel)
    f:SetPoint("TOPLEFT",22,-122-39*(i-1))
    f:SetSize(596,36)
    f.tab=page
    controls[#controls+1]=f
    if i%2==1 then rect(f,.074,.14,.19) end
    label(f,11,11,342):SetText(L[key])
    return f
end
local function toggle(page,i,key,cvar)
    local f=row(page,i,key)
    local b=button(f,423,3,162,30,"",function()
        if cvar then
            if not A.toggleCVar(cvar) then A.print(L.blocked) end
            A.refreshPanel()
        else
            A.db[key]=not A.db[key]
            A.apply()
        end
    end)
    f.draw=function()
        local v
        if cvar then v=A.cvar(cvar) else v=A.db[key] and "1" or "0" end
        b.text:SetText(state(v))
        color(b.text,v=="1" and mint or pale)
        if v=="1" then b.fill:SetColorTexture(.09,.31,.31) else b.fill:SetColorTexture(.14,.20,.26) end
    end
end
local function selectValue(page,i,key,options,step,preview)
    local f=row(page,i,key)
    local function adjust(delta)
        local range=A.bounds[key]
        local v=A.db[key]+delta*(step or 1)
        if options then
            if v>range[2] then v=range[1] elseif v<range[1] then v=range[2] end
        end
        A.db[key]=math.min(range[2],math.max(range[1],v))
        if preview then A.db.sound=4 end
        A.apply()
    end
    button(f,391,3,32,30,"–",function() adjust(-1) end)
    button(f,553,3,32,30,"+",function() adjust(1) end)
    local t=label(f,425,11,126)
    t:SetJustifyH("CENTER")
    color(t,gold)
    if preview then button(f,310,3,70,30,L.play,function() if A.db.sound>=3 then A.cue(key,true) end end) end
    f.draw=function()
        local v=A.db[key]
        if preview and A.db.sound~=4 then
            v=A.db.sound==3 and ({appear=1,hit=2,death=3})[key] or 0
        end
        t:SetText(options and options[v+1-A.bounds[key][1]] or tostring(v))
    end
end

-- A harmless, local plate with the same geometry as normal world masks.
local preview
local function showPreview()
    if preview then preview:Show(); preview.draw(); return end
    local f=CreateFrame("Frame","ArachnophobiaShieldPreview",UIParent)
    preview=f
    f:SetSize(640,826)
    f:SetScale(math.min(1,UIParent:GetWidth()/660,UIParent:GetHeight()/846))
    f:SetPoint("CENTER")
    f:SetFrameStrata("FULLSCREEN_DIALOG")
    f:EnableMouse(true)
    rect(f,.035,.065,.105)
    table.insert(UISpecialFrames,"ArachnophobiaShieldPreview")
    local plate=CreateFrame("Frame",nil,f)
    plate:SetSize(130,12)
    plate:SetPoint("TOP",0,-197)
    rect(plate,.35,.72,.56)
    local title=label(f,18,14,585,"GameFontNormalLarge")
    title:SetText(L.preview)
    color(title,gold)
    local value=label(f,25,704,590)
    value:SetJustifyH("CENTER")
    f.draw=function()
        A.mask(plate,nil,nil)
        value:SetText(L.size.."   "..A.db.size.."      /      "..L.offset.."   "..A.db.offset)
    end
    local function step(key,n)
        local range=A.bounds[key]
        A.db[key]=math.min(range[2],math.max(range[1],A.db[key]+n))
        f.draw()
        A.apply()
    end
    button(f,20,735,142,32,L.size.." –",function() step("size",-10) end)
    button(f,170,735,142,32,L.size.." +",function() step("size",10) end)
    button(f,328,735,142,32,L.offset.." –",function() step("offset",-5) end)
    button(f,478,735,142,32,L.offset.." +",function() step("offset",5) end)
    button(f,20,778,600,32,L.back,function() f:Hide() end)
    f.draw()
end

local function build()
    panel=CreateFrame("Frame","ArachnophobiaShieldOptions",UIParent)
    panel:SetSize(640,512)
    panel:SetScale(math.min(1,UIParent:GetWidth()/660,UIParent:GetHeight()/530))
    panel:SetPoint("CENTER")
    panel:SetFrameStrata("DIALOG")
    panel:SetClampedToScreen(true)
    panel:SetMovable(true)
    panel:EnableMouse(true)
    panel:RegisterForDrag("LeftButton")
    panel:SetScript("OnDragStart",panel.StartMoving)
    panel:SetScript("OnDragStop",panel.StopMovingOrSizing)
    panel:Hide()
    table.insert(UISpecialFrames,"ArachnophobiaShieldOptions")
    rect(panel,.043,.088,.135)
    local edge=panel:CreateTexture(nil,"BORDER")
    edge:SetSize(640,2)
    edge:SetPoint("TOP")
    edge:SetColorTexture(.82,.65,.38)
    panel.icon=panel:CreateTexture(nil,"ARTWORK")
    panel.icon:SetSize(54,54)
    panel.icon:SetPoint("TOPLEFT",22,-11)
    local title=label(panel,90,18,415,"GameFontNormalLarge")
    title:SetText("Arachnophobia Shield")
    color(title,gold)
    local sub=label(panel,91,43,415,"GameFontHighlightSmall")
    sub:SetText("W O W   F O R E V E R     /     1.0.0")
    color(sub,mint)
    button(panel,581,19,36,32,"X",function() panel:Hide() end)
    panel.tabs={}
    for i,text in ipairs(L.tabs) do
        panel.tabs[i]=button(panel,22+(i-1)*120,76,116,34,text,function()
            tab=i
            A.refreshPanel()
        end)
    end
    panel.hint=label(panel,29,448,580)
    panel.hint:SetSpacing(4)
    color(panel.hint,gold)
    toggle(1,1,"enabled")
    toggle(1,2,"enemy","nameplateShowEnemies")
    toggle(1,3,"always","nameplateShowAll")
    toggle(1,4,"native","arachnophobiaMode")
    toggle(1,5,"minimap")
    toggle(1,8,"pets","nameplateShowEnemyPets")
    local binding=row(1,6,"key")
    local shortcut=label(binding,340,11,235)
    shortcut:SetJustifyH("RIGHT")
    binding.draw=function() shortcut:SetText(GetBindingKey("ASH_PANIC") or L.unbound) end
    local test=row(1,7,"test")
    button(test,423,3,162,30,"/ash panic",A.panic)
    selectValue(2,1,"style",L.styles)
    selectValue(2,2,"size",nil,10)
    selectValue(2,3,"offset",nil,5)
    toggle(2,4,"portraits")
    toggle(2,5,"permanent")
    toggle(2,6,"fallback")
    toggle(2,7,"curtain")
    local example=row(2,8,"preview")
    button(example,423,3,162,30,L.open,showPreview)
    selectValue(3,1,"sound",L.modes)
    selectValue(3,2,"appear",L.tones,nil,true)
    selectValue(3,3,"hit",L.tones,nil,true)
    selectValue(3,4,"death",L.tones,nil,true)
    selectValue(3,5,"cooldown")
    toggle(3,6,"steps")
    toggle(3,7,"ambient")
    for i,k in ipairs({"spider","kin","scorpion","names","cautious","mounts"}) do toggle(4,i,k) end
    local rule=row(4,7,"rule")
    local function targetID() return A.active.target and A.active.target.id end
    local change=button(rule,388,3,197,30,"",function()
        local id=targetID()
        if not id then return end
        local rules=A.db.rules
        if rules[id]==nil then rules[id]=true elseif rules[id] then rules[id]=false else rules[id]=nil end
        A.apply()
    end)
    rule.draw=function()
        local id=targetID()
        local v=A.db.rules[id]
        change.text:SetText(id and (id.." · "..L.rules[v==nil and 1 or v and 2 or 3]) or L.unknown)
    end
    A.refreshTarget=rule.draw
    toggle(5,1,"profile")
    local region=row(5,2,"refresh")
    button(region,290,3,126,30,L.reset,function()
        for k,v in pairs(A.stats) do
            if k~="masks" and k~="muted" then A.stats[k]=type(v)=="number" and 0 or nil end
        end
        measure()
    end)
    button(region,423,3,162,30,L.refresh,measure)
    panel.report=label(region,11,57,572)
    panel.report:SetSpacing(11)
end
function ArachnophobiaShield_Panel()
    if not panel then build() end
    panel:SetShown(not panel:IsShown())
    A.refreshPanel()
end
function ArachnophobiaShield_Panic() if A.ready then A.panic() end end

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
    if cmd=="diag" then
        if not panel then build() end
        tab=5
        panel:Show()
        A.refreshPanel()
        return measure()
    end
    if cmd=="on" or cmd=="off" then d.enabled=cmd=="on"
    elseif cmd=="clear" then d.curtain=false; d.fallback=false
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
