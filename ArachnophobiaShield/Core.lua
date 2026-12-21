local name,A=...
local bus=CreateFrame("Frame")
local active,stats={},A.stats
A.watch={"target","focus","mouseover","pet","softenemy","softinteract","player"}
A.active,A.total=active,0
local watched={}
for _,u in ipairs(A.watch) do watched[u]=true end
local function plateToken(u)
    return type(u)=="string" and u:match("^nameplate%d+$")
end
local function release(u)
    local old=active[u]
    if not old then return end
    active[u]=nil
    if old.match then A.total=A.total-1 end
    if old.frame and old.frame.unit==u then
        old.frame:Hide()
        old.frame.unit=nil
    end
end

-- UPDATE_MOUSEOVER_UNIT can be silent on mouse-out. Only poll an active match.
local checkingMouse
local function expireMouse()
    local row=active.mouseover
    if row and row.match and A.read(UnitExists,"mouseover") then
        C_Timer.After(.2,expireMouse)
    else
        checkingMouse=false
        if row and row.match then release("mouseover"); A.updateCover() end
    end
end

local function scan(u,announce)
    local previous=active[u]
    release(u)
    local d=A.db
    local match,source,id=false,"off"
    if d.enabled then match,source,id=A.detect(u) end
    if u=="target" or u=="focus" or u=="pet" then
        A.read(A.portrait,u,d.enabled and d.portraits and (match or d.permanent))
    end
    if not d.enabled or source=="empty" then return end
    local row=previous or {}
    row.match,row.source,row.id,row.frame,row.dead=match,source,id,nil,nil
    active[u]=row
    if not match then return end
    A.total=A.total+1
    stats.peak=math.max(stats.peak,A.total)
    row.guid=nil
    if d.sound>=3 and source~="restricted" then row.guid=A.read(UnitGUID,u) end
    if u=="mouseover" and not checkingMouse and C_Timer then
        checkingMouse=true
        C_Timer.After(.2,expireMouse)
    end
    if plateToken(u) then
        local plate=A.read(C_NamePlate and C_NamePlate.GetNamePlateForUnit,u)
        row.frame=A.read(A.mask,plate,u,id)
        if announce and source~="restricted" and not A.read(UnitIsDead,u) then A.cue("appear") end
    end
end

local function clear()
    for u in pairs(active) do release(u) end
    for _,u in ipairs({"target","focus","pet"}) do A.read(A.portrait,u,false) end
    A.updateCover()
end

local function getToken(p)
    if p:IsForbidden() then return end
    return p.GetUnit and p:GetUnit() or p.unitToken or p.namePlateUnitToken
end

local function rescan()
    clear()
    if not A.db.enabled then return end
    for _,u in ipairs(A.watch) do scan(u) end
    local list=A.read(C_NamePlate and C_NamePlate.GetNamePlates)
    if list then
        for _,p in ipairs(list) do
            local u=A.read(getToken,p)
            if plateToken(u) then scan(u) end
        end
    end
    A.updateCover()
end

local function listen(event,want)
    if want then A.read(bus.RegisterEvent,bus,event) else bus:UnregisterEvent(event) end
end
function A.apply(force)
    A.syncAudio(force)
    A.style(A.veil)
    listen("UNIT_AURA",A.db.enabled and A.db.mounts and next(A.db.spells)~=nil)
    listen("UNIT_COMBAT",A.db.enabled and A.db.sound>=3)
    listen("UNIT_DIED",A.db.enabled and A.db.sound>=3)
    listen("UNIT_FLAGS",A.db.enabled and A.db.sound>=3)
    rescan()
    A.refreshPanel()
end

local changed={
    PLAYER_TARGET_CHANGED="target", PLAYER_FOCUS_CHANGED="focus", UPDATE_MOUSEOVER_UNIT="mouseover",
    PLAYER_SOFT_ENEMY_CHANGED="softenemy",PLAYER_SOFT_INTERACT_CHANGED="softinteract",
    PLAYER_MOUNT_DISPLAY_CHANGED="player",
}
local function event(key,u,arg)
    if A.secret(u) then return end
    if key=="ADDON_LOADED" then
        if u~=name then return end
        bus:UnregisterEvent(key)
        A.load()
        A.initVisual()
        A.syncAudio(true)
        A.ready=true
        return
    end
    if not A.ready then return end
    if key=="PLAYER_LOGIN" then
        A.setupPanel()
        A.apply()
        if A.db.enabled and A.cvar("nameplateShowEnemies")~="1" then A.print(A.L.warn) end
        return
    elseif key=="PLAYER_LEAVING_WORLD" then clear(); return
    elseif key=="CVAR_UPDATE" then
        if u=="nameplateShowEnemies" or u=="arachnophobiaMode" or u=="nameplateShowAll" or u=="nameplateShowEnemyPets" then A.refreshPanel() end
        return
    elseif key=="UPDATE_BINDINGS" then A.refreshPanel(); return end
    if not A.db.enabled then return end
    if key=="PLAYER_ENTERING_WORLD" or key=="ZONE_CHANGED_NEW_AREA" or
        key=="PLAYER_REGEN_ENABLED" or key=="PLAYER_REGEN_DISABLED" then
        rescan()
        return
    end
    if changed[key] then
        scan(changed[key])
        if key=="PLAYER_TARGET_CHANGED" and A.refreshTarget then A.refreshTarget() end
    elseif key=="NAME_PLATE_UNIT_ADDED" and plateToken(u) then
        scan(u,true)
    elseif key=="NAME_PLATE_UNIT_REMOVED" then
        release(u)
    elseif key=="UNIT_PET" and u=="player" then
        scan("pet")
    elseif key=="UNIT_DIED" then
        if u and A.total>0 then
            for _,r in pairs(active) do
                if r.match and r.guid==u and not r.dead then
                    r.dead=true
                    A.cue("death")
                end
            end
        end
        return
    elseif key=="UNIT_FLAGS" or key=="UNIT_COMBAT" then
        local row=active[u]
        if row and row.match and row.source~="restricted" then
            if key=="UNIT_FLAGS" then
                local dead=A.read(UnitIsDead,u)
                if dead and not row.dead then A.cue("death") end
                row.dead=dead
            elseif not A.secret(arg) and arg=="WOUND" then A.cue("hit") end
        end
        return
    elseif (key=="UNIT_NAME_UPDATE" or key=="UNIT_MODEL_CHANGED" or key=="UNIT_CLASSIFICATION_CHANGED"
        or key=="UNIT_PORTRAIT_UPDATE" or key=="UNIT_AURA") and (watched[u] or plateToken(u)) then
        if key=="UNIT_AURA" and not A.read(UnitIsPlayer,u) then return end
        scan(u)
    else return end
    A.updateCover()
end

local function dispatch(_,key,...)
    local start=A.ready and A.db.profile and debugprofilestop and debugprofilestop()
    local ok=pcall(event,key,...)
    if not ok then
        stats.errors=stats.errors+1
        stats.last=key
    end
    if start then
        local dt=math.max(0,debugprofilestop()-start)
        stats.events=stats.events+1
        stats.ms=stats.ms+dt
        stats.worst=math.max(stats.worst,dt)
    end
end
bus:SetScript("OnEvent",dispatch)
for _,key in ipairs({"ADDON_LOADED","PLAYER_LOGIN","PLAYER_ENTERING_WORLD","PLAYER_LEAVING_WORLD",
    "ZONE_CHANGED_NEW_AREA","PLAYER_REGEN_ENABLED","PLAYER_REGEN_DISABLED","NAME_PLATE_UNIT_ADDED",
    "NAME_PLATE_UNIT_REMOVED","UNIT_PET","UNIT_NAME_UPDATE","UNIT_MODEL_CHANGED","UNIT_PORTRAIT_UPDATE",
    "UNIT_CLASSIFICATION_CHANGED","CVAR_UPDATE","UPDATE_BINDINGS"}) do listen(key,true) end
for key in pairs(changed) do listen(key,true) end
