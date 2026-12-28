local _, A = ...
local masks,portraits={},{}
local veil,notice
local function decorate(parent)
    local f=CreateFrame("Frame",nil,parent)
    f:EnableMouse(false)
    f.bg=f:CreateTexture(nil,"BACKGROUND")
    f.bg:SetAllPoints()
    f.bg:SetColorTexture(.048,.104,.158,1)
    f.icon=f:CreateTexture(nil,"ARTWORK")
    f.icon:SetPoint("CENTER")
    return f
end

function A.style(f,settings)
    f.icon:SetTexture(A.media..A.styles[(settings or A.db).style]..".tga")
end

local function cover(parent)
    local f=decorate(parent)
    f:SetAllPoints(UIParent)
    f:SetFrameStrata("FULLSCREEN_DIALOG")
    f.icon:SetSize(112,112)
    f.text=f:CreateFontString(nil,"OVERLAY","GameFontNormalLarge")
    f.text:SetPoint("TOP",f.icon,"BOTTOM",0,-18)
    f.help=f:CreateFontString(nil,"OVERLAY","GameFontHighlight")
    f.help:SetPoint("TOP",f.text,"BOTTOM",0,-12)
    f:Hide()
    return f
end

function A.initVisual()
    veil=cover(UIParent)
    veil:SetFrameStrata("TOOLTIP")
    veil:EnableMouse(true)
    veil.text:SetText(A.L.panicTitle)
    veil.help:SetText(A.L.panicHelp)
    local dismiss=CreateFrame("Button",nil,veil)
    dismiss:SetSize(216,38)
    dismiss:SetPoint("TOP",veil.help,"BOTTOM",0,-24)
    local bg=dismiss:CreateTexture(nil,"BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(.12,.28,.32)
    local caption=dismiss:CreateFontString(nil,"OVERLAY","GameFontHighlight")
    caption:SetPoint("CENTER")
    caption:SetText(A.L.dismiss)
    dismiss:SetScript("OnClick",function() A.panic() end)
    -- Automated screen sits behind the standard HUD so options remain reachable.
    notice=cover(UIParent)
    notice:SetFrameStrata("BACKGROUND")
    notice.text:SetText(A.L.autoTitle)
    notice.help:SetText(A.L.autoHelp)
    A.notice=notice
    function A.skinCover()
        local t=A.themes[A.db.theme]
        for _,f in ipairs({veil,notice}) do
            f.bg:SetColorTexture(unpack(t.bg))
            A.paint(f,f.text,f==veil and A.L.panicTitle or A.L.autoTitle,t.accent,21,540)
            A.paint(f,f.help,f==veil and A.L.panicHelp or A.L.autoHelp,t.text,A.db.font,600)
        end
        bg:SetColorTexture(unpack(t.button))
        A.paint(dismiss,caption,A.L.dismiss,t.text,A.db.font,206)
    end
    A.skinCover()
    A.veil=veil
    A.style(veil)
    veil:SetShown(A.db.panic)
end

function A.panic()
    A.db.panic=not A.db.panic
    veil:SetShown(A.db.panic)
end

-- Keep the icon centred on the original mask. Expand the opaque area on
-- every side so a safety margin never moves the icon toward the player.
function A.geometry(d,w)
    local pad=w*d.padding/100
    return w+2*pad,w*.78+2*pad,d.offset+pad
end

-- Cache one mouse-transparent child per native plate. Never resize its hitbox.
function A.retire(plate)
    local f=masks[plate]
    if f and f.unit then
        local old=A.active[f.unit]
        if old then old.frame=nil end
        f.unit=nil
        f:Hide()
    end
end

function A.mask(plate,unit,id,settings)
    local d=settings or A.db
    if not plate or plate:IsForbidden() then return end
    local f=masks[plate]
    if not f then
        f=decorate(plate)
        f:Hide()
        f:SetIgnoreParentAlpha(true)
        masks[plate]=f
        if unit then A.stats.masks=A.stats.masks+1 end
    end
    local class=unit and A.read(UnitClassification,unit)
    local boss=class=="worldboss" or id==15952 or id==15956 or id==14510
    local w=d.size*(boss and 1.65 or (class=="elite" and 1.22 or 1))
    local width,height,top=A.geometry(d,w)
    if f.SetIgnoreParentScale then
        f:SetIgnoreParentScale(d.padding>0)
        f:SetScale(d.padding>0 and UIParent:GetEffectiveScale() or 1)
    end
    f:SetSize(width,height)
    f:ClearAllPoints()
    f:SetPoint("TOP",plate,"BOTTOM",0,top)
    f.icon:SetSize(w*.73,w*.73)
    f:SetAlpha(d.opacity/100)
    A.style(f,d)
    f.unit=unit
    f:Show()
    return f
end

function A.portrait(unit,show)
    local f=portraits[unit]
    if not show then
        if f then f:Hide() end
        return
    end
    local frame=unit=="target" and TargetFrame or unit=="focus" and FocusFrame or unit=="pet" and PetFrame
    if not frame or frame:IsForbidden() then return end
    local container=frame.TargetFrameContainer
    local region=(container and container.Portrait) or frame.portrait or (unit=="pet" and PetPortrait)
    if not region then return end
    if not f then
        f=decorate(container or frame)
        f:SetAllPoints(region)
        f.icon:ClearAllPoints()
        f.icon:SetAllPoints(f)
        portraits[unit]=f
    end
    A.style(f)
    f:Show()
end

function A.updateCover()
    local d=A.db
    local full=d.enabled and d.visual and d.curtain and A.total>0
    -- Only a deliberately enabled full-screen layer may cover a lost anchor.
    if d.enabled and d.visual and d.corpse and not full then
        for unit,row in pairs(A.active) do
            if row.match and row.dead and row.guid and A.read(UnitExists,unit)
                and A.read(UnitGUID,unit)==row.guid then
                local plate=A.read(C_NamePlate and C_NamePlate.GetNamePlateForUnit,unit)
                local mask=plate and masks[plate]
                local owner=mask and mask.unit and A.active[mask.unit]
                if not owner or owner.guid~=row.guid or not mask:IsVisible() then
                    full=true
                    break
                end
            end
        end
    end
    if full then A.style(notice) end
    notice:SetShown(full)
end
