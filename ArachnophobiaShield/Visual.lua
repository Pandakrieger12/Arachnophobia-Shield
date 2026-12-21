local _, A = ...
local masks,portraits={},{}
local veil,notice,center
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

function A.style(f)
    f.icon:SetTexture(A.media..A.styles[A.db.style]..".tga")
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
    center=decorate(UIParent)
    center:SetFrameStrata("LOW")
    center:SetPoint("CENTER",UIParent,"CENTER",0,-45)
    center:Hide()
    A.veil=veil
    A.style(veil)
    veil:SetShown(A.db.panic)
end

function A.panic()
    A.db.panic=not A.db.panic
    veil:SetShown(A.db.panic)
end

-- Cache one mouse-transparent child per native plate. Inherit native motion,
-- visibility and distance scale, without changing its size, anchors or hitbox.
function A.mask(plate,unit,id)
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
    local w=A.db.size*(boss and 1.65 or (class=="elite" and 1.22 or 1))
    f:SetSize(w,w*.78)
    f:ClearAllPoints()
    f:SetPoint("TOP",plate,"BOTTOM",0,A.db.offset)
    f.icon:SetSize(w*.73,w*.73)
    A.style(f)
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
    local full=d.enabled and d.curtain and A.total>0
    local missing=false
    if d.enabled and d.fallback and not full then
        for _,unit in ipairs(A.watch) do
            local r=A.active[unit]
            if r and r.match then
                local plate=A.read(C_NamePlate and C_NamePlate.GetNamePlateForUnit,unit)
                local mask=plate and masks[plate]
                if not mask or not mask:IsVisible() then missing=true; break end
            end
        end
    end
    if missing then
        local w=d.size*1.6
        center:SetSize(w,w*.8)
        center.icon:SetSize(w*.7,w*.7)
        A.style(center)
    end
    if full then A.style(notice) end
    center:SetShown(missing)
    notice:SetShown(full)
    A.center,A.notice=center,notice
end
