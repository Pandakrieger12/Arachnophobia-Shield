local proto={}
frames,units,plates,muted,plays,timers={},{},{},{},{},{}
secret={}
function issecretvalue(v) return rawequal(v,secret) end
function CreateFrame(kind,name,parent)
    local f=setmetatable({kind=kind,parent=parent,visible=true,events={},scripts={},children={}}, {__index=proto})
    if name then _G[name]=f end
    if parent then table.insert(parent.children,f) end
    table.insert(frames,f)
    return f
end
function proto:CreateTexture() return CreateFrame("Texture",nil,self) end
function proto:CreateFontString() return CreateFrame("FontString",nil,self) end
function proto:SetScript(e,fn) self.scripts[e]=fn end
function proto:SetShown(v) self.visible=not not v end
function proto:Show() self.visible=true end
function proto:IsShown() return self.visible end
function proto:IsVisible() return self.visible and (not self.parent or self.parent:IsVisible()) end
function proto:IsForbidden() return self.forbidden or false end
function proto:GetWidth() return self.width or 1600 end
function proto:GetHeight() return self.height or 900 end
function proto:SetSize(w,h) self.width=w;self.height=h end
function proto:SetText(s) assert(s);self.value=s end
function proto:SetTexture(s) self.file=s end
function proto:SetPoint(...) self.anchor={...} end
function proto:SetAllPoints(t) self.target=t end
local listeners={}
function proto:RegisterEvent(e) self.events[e]=true;listeners[self]=true end
function proto:UnregisterEvent(e) self.events[e]=nil end
function proto:EnableMouse(v) self.mouse=v end
function proto:GetUnit() return self.unitToken end
function proto:GetCenter() return 100,100 end
function proto:GetEffectiveScale() return 1 end
for method in string.gmatch([[SetWidth SetNormalTexture SetIgnoreParentAlpha SetColorTexture SetFrameStrata
    SetFrameLevel SetJustifyH SetTextColor SetScale SetClampedToScreen SetMovable RegisterForDrag RegisterForClicks
    StartMoving StopMovingOrSizing SetSpacing ClearAllPoints SetOwner AddLine]],"%S+") do proto[method]=function() end end
function fire(event,...)
    for f in pairs(listeners) do
        if f.events[event] then f.scripts.OnEvent(f,event,...) end
    end
end
function click(f,btn) f.scripts.OnClick(f,btn or "LeftButton") end
UIParent,Minimap,GameTooltip=CreateFrame(),CreateFrame(),CreateFrame()
TargetFrame,FocusFrame,PetFrame=CreateFrame(),CreateFrame(),CreateFrame()
for _,f in ipairs({TargetFrame,FocusFrame}) do
    f.TargetFrameContainer=CreateFrame("Frame",nil,f)
    f.TargetFrameContainer.Portrait=f.TargetFrameContainer:CreateTexture()
end
PetPortrait=PetFrame:CreateTexture()
UISpecialFrames,SlashCmdList={},{}
now=0
function GetTime() return now end
function GetCursorPosition() return 120,140 end
function GetBindingKey() return nil end
function GetBuildInfo() return "1.60.1","71542","mock",16001 end
function GetLocale() return locale end
function GetAddOnMemoryUsage() return 99 end
function UpdateAddOnMemoryUsage() end
function debugprofilestop() return os.clock()*1000 end
function InCombatLockdown() return combat end
function MuteSoundFile(id) muted[id]=true end
function UnmuteSoundFile(id) muted[id]=nil end
function PlaySoundFile(file,channel) assert(channel=="SFX"); plays[#plays+1]=file;return true end
function UnitExists(u) return units[u]~=nil end
function UnitIsPlayer(u) return units[u].player end
function UnitCreatureID(u) return units[u].id end
function UnitGUID(u) return units[u].guid end
function UnitCreatureFamily(u) return units[u].family,units[u].fid end
function UnitName(u) return units[u].name end
function UnitClassification(u) return units[u].class end
function UnitIsDead(u) return units[u].dead end
C_Secrets={ShouldUnitIdentityBeSecret=function(u) return units[u].hidden end}
C_UnitAuras={GetUnitAuraBySpellID=function(u,id) if id==units[u].aura then return {} end end}
C_Timer={After=function(t,fn) timers[#timers+1]=fn end}
C_NamePlate={
    GetNamePlateForUnit=function(u) return plates[u] or (units[u] and plates[units[u].plate]) end,
    GetNamePlates=function() local t={}; for _,p in pairs(plates) do t[#t+1]=p end; return t end,
}
cvars={nameplateShowEnemies="1",nameplateShowAll="1",nameplateShowEnemyPets="0",arachnophobiaMode="0"}
C_CVar={GetCVar=function(k) return cvars[k] end,SetCVar=function(k,v) cvars[k]=v;return true end}
function add(i,info)
    local u="nameplate"..i
    plates[u]=plates[u] or CreateFrame("Frame")
    plates[u].unitToken=u
    units[u]=info
    fire("NAME_PLATE_UNIT_ADDED",u)
    return plates[u]
end
function remove(i)
    local u="nameplate"..i
    units[u]=nil
    fire("NAME_PLATE_UNIT_REMOVED",u)
end
function login()
    fire("ADDON_LOADED","Other")
    fire("ADDON_LOADED","ArachnophobiaShield")
    fire("PLAYER_LOGIN")
    fire("PLAYER_ENTERING_WORLD")
end
function command(s) SlashCmdList.ARACHNOPHOBIASHIELD(s) end
function check(value,msg)
    assert(value,msg)
    checks=checks+1
end
checks=0
function print(...) end
STANDARD_TEXT_FONT="mock"
function UnitIsUnit(a,b) return units[a]~=nil and units[a]==units[b] end
function UnitHasLootInteraction(u) return units[u] and units[u].loot end
function UnitDistanceSquared(u) return units[u].dist,units[u].checked end
C_NamePlateManager={IsNamePlateUnitBehindCamera=function(u) return units[u].behind end}
function GetCameraZoom() return 12 end
function proto:SetAlpha(v) self.alpha=v end
for method in string.gmatch([[SetTexCoord SetVertexColor SetFont SetShadowOffset SetMultiLine SetAutoFocus SetFontObject ClearFocus SetFocus HighlightText]],"%S+") do proto[method]=function() end end
function proto:Hide()
    local shown=self.visible
    self.visible=false
    if shown and self.scripts.OnHide then self.scripts.OnHide(self) end
end

function proto:SetHeight(h) self.height=h end
function proto:SetIgnoreParentScale(v) self.ignoreScale=v end
function proto:SetScale(v) self.scale=v end
function UnitIsCorpse(u) return units[u].corpse end
