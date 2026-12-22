local name,A=...
local bus=CreateFrame("Frame")
local active,stats={},A.stats
A.watch={"target","focus","mouseover","pet","softenemy","softinteract","player"}
A.active,A.total=active,0
local watched,removed={},{}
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

local function getToken(p)
    if p:IsForbidden() then return end
    if p.GetUnit then return p:GetUnit() end
    return p.unitToken or p.namePlateUnitToken
end

-- Identity comes only from public tokens. Never keep a screen coordinate or
-- attach a target mask to a frame returned for an unrelated personal plate.
local function safePlate(u)
    if removed[u] then return end
    local p=A.read(C_NamePlate and C_NamePlate.GetNamePlateForUnit,u)
    if not p or A.read(getToken,p)~=u then return end
    local self,_,blocked=A.read(UnitIsUnit,u,"player")
    if self or blocked or self==nil then return end
    if A.read(C_NamePlate and C_NamePlate.GetNamePlateForUnit,"player")==p then return end
    local behind,_,hidden=A.read(C_NamePlateManager and C_NamePlateManager.IsNamePlateUnitBehindCamera,u)
    if behind or hidden then return end
    if A.db.range>0 then
        local dist,checked=A.read(UnitDistanceSquared,u)
        if checked and dist and dist>A.db.range^2 then return end
    end
    return p
end

-- A bounded identity cache bridges a plate removal followed by a corpse
-- mouseover. It stores no position, frame, name, or SavedVariables.
local corpses,ring,cursor={},{},0
local function remember(guid,source,id)
    if not guid or corpses[guid] or source=="restricted" then return end
    cursor=cursor%64+1
    if ring[cursor] then corpses[ring[cursor]]=nil end
    ring[cursor]=guid
    corpses[guid]={source=source,id=id}
end
local scan
local pending=false
-- Only corpses and a manual distance cap need timed revalidation.
local function schedule()
    if pending or not C_Timer then return end
    pending=true
    C_Timer.After(A.total>40 and .5 or .25,function()
        pending=false
        for token,row in pairs(active) do
            if row.match and (row.dead or (plateToken(token) and A.db.visual and A.db.range>0)) then
                -- Stable dead plates already inherit all movement. Only rebuild
                -- changed ownership, distances, or identity.
                if row.dead and row.guid and row.frame and row.frame.unit==token
                    and A.db.range==0 and A.read(UnitExists,token)
                    and A.read(UnitIsDead,token) and A.read(UnitGUID,token)==row.guid
                    and safePlate(token)==row.plate then
                    schedule()
                else
                    scan(token)
                end
            end
        end
        A.updateCover()
    end)
end

scan=function(u,announce,alias)
    if removed[u] then return end
    local previous=active[u]
    release(u)
    local d=A.db
    local match,source,id=false,"off"
    if d.enabled and (d.visual or (d.audio and d.sound>=3)) then
        match,source,id=A.detect(u)
    else source="empty" end
    local guid,dead
    if source~="empty" and source~="restricted" and source~="player" then
        guid=A.read(UnitGUID,u)
        local state=A.read(UnitIsDead,u)
        dead=state or (state==nil and A.read(UnitHasLootInteraction,u))
        local cached=dead and guid and corpses[guid]
        if cached and source=="unknown" and (not id or cached.id==id) then
            match,source,id=true,cached.source,cached.id
        end
        if dead and alias and guid and alias.guid==guid and source=="unknown" and (not id or alias.id==id) then
            match,source,id=true,alias.source,alias.id
        end
        if previous and guid and previous.guid==guid then
            if previous.dead and state==nil then dead=true end
            if dead and previous.match and source=="unknown" and (not id or id==previous.id) then
                match,source,id=true,previous.source,previous.id
            end
        end
    end
    if u=="target" or u=="focus" or u=="pet" then
        A.read(A.portrait,u,d.enabled and d.visual and d.portraits and (match or d.permanent))
    end
    if not d.enabled or source=="empty" then return end
    local row=previous or {}
    row.match,row.source,row.id,row.frame,row.dead=match,source,id,nil,dead
    row.guid,row.plate=guid,nil
    active[u]=row
    if not match then return end
    A.total=A.total+1
    stats.peak=math.max(stats.peak,A.total)
    if dead then remember(guid,source,id); schedule() end
    if u=="mouseover" and not checkingMouse and C_Timer then
        checkingMouse=true
        C_Timer.After(.2,expireMouse)
    end
    if plateToken(u) then
        if d.visual then
            local plate=safePlate(u)
            if plate then row.plate=plate; row.frame=A.read(A.mask,plate,u,id) end
            if d.range>0 then schedule() end
        end
        if announce and source~="restricted" and not dead then A.cue("appear") end
    elseif d.visual and guid and dead then
        -- An alias may still have a live native plate after the death event.
        local p=A.read(C_NamePlate and C_NamePlate.GetNamePlateForUnit,u)
        local token=p and A.read(getToken,p)
        if plateToken(token) and guid==A.read(UnitGUID,token) and safePlate(token)==p then
            scan(token,false,row)
        end
    end
end

local function clear()
    corpses,ring,cursor={},{},0
    for u in pairs(active) do release(u) end
    for _,u in ipairs({"target","focus","pet"}) do A.read(A.portrait,u,false) end
    A.updateCover()
end

local function rescan(preserve)
    if not preserve or not A.db.enabled then clear() end
    if not A.db.enabled then return end
    for _,u in ipairs(A.watch) do scan(u) end
    local list=A.read(C_NamePlate and C_NamePlate.GetNamePlates)
    local seen={}
    if list then
        for _,p in ipairs(list) do
            local u=A.read(getToken,p)
            if plateToken(u) then seen[u]=true; scan(u) end
        end
    end
    for u in pairs(active) do if plateToken(u) and not seen[u] then release(u) end end
    A.updateCover()
end

local function listen(event,want)
    if want then A.read(bus.RegisterEvent,bus,event) else bus:UnregisterEvent(event) end
end
function A.apply(force)
    A.syncAudio(force)
    A.skinCover()
    A.style(A.veil)
    listen("UNIT_AURA",A.db.enabled and A.db.mounts and next(A.db.spells)~=nil)
    listen("UNIT_COMBAT",A.db.enabled and A.db.audio and A.db.sound>=3)
    listen("UNIT_DIED",A.db.enabled)
    listen("UNIT_FLAGS",A.db.enabled)
    rescan()
    A.refreshPanel()
end

-- Coalesce preset changes. Fetch current plates again after layout settles.
local graphics={
    "nameplateMaxDistance","farclip","RAIDfarclip","graphicsViewDistance",
    "cameraFov","cameraDistanceMaxZoomFactor","test_cameraOverShoulder",
    "nameplateShowEnemies","nameplateShowAll","nameplateShowEnemyPets",
}
local watchedCVar={}
for _,key in ipairs(graphics) do watchedCVar[key:lower()]=true end
local dirty=false
local function relayout()
    if dirty then return end
    dirty=true
    local function flush()
        dirty=false
        if A.db.enabled and A.db.visual then rescan(true) end
        A.refreshPanel()
    end
    if C_Timer then C_Timer.After(.15,flush) else flush() end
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
        A.startup()
        if A.db.enabled and A.db.visual and A.cvar("nameplateShowEnemies")~="1" then A.print(A.L.warn) end
        return
    elseif key=="PLAYER_LEAVING_WORLD" then clear(); removed={}; return
    elseif key=="UI_SCALE_CHANGED" or key=="DISPLAY_SIZE_CHANGED" then relayout(); return
    elseif key=="CVAR_UPDATE" then
        if type(u)=="string" and watchedCVar[u:lower()] then relayout()
        elseif u=="arachnophobiaMode" then A.refreshPanel() end
        return
    elseif key=="UPDATE_BINDINGS" then A.refreshPanel(); return end
    if key=="PLAYER_REGEN_ENABLED" or key=="PLAYER_ENTERING_WORLD" then A.startup() end
    if key=="NAME_PLATE_UNIT_ADDED" and plateToken(u) then
        removed[u]=nil
        local p=A.read(C_NamePlate and C_NamePlate.GetNamePlateForUnit,u)
        if p and A.read(getToken,p)==u then A.retire(p) end
    elseif key=="NAME_PLATE_UNIT_REMOVED" and plateToken(u) then
        removed[u]=true
    end
    if not A.db.enabled then return end
    if key=="PLAYER_ENTERING_WORLD" or key=="ZONE_CHANGED_NEW_AREA" or
        key=="PLAYER_REGEN_ENABLED" or key=="PLAYER_REGEN_DISABLED" then
        rescan(key=="PLAYER_REGEN_ENABLED" or key=="PLAYER_REGEN_DISABLED")
        return
    end
    if changed[key] then
        scan(changed[key])
        if key=="PLAYER_TARGET_CHANGED" and A.refreshTarget then A.refreshTarget() end
    elseif key=="NAME_PLATE_UNIT_ADDED" and plateToken(u) then
        scan(u,true)
        local row=active[u]
        -- FrameXML can finish assigning the owner after the add event.
        -- One retry, never a timer tied to a recycled token.
        if C_Timer and A.db.visual and row and row.match and not row.frame then
            local guid=row.guid
            C_Timer.After(.05,function()
                if active[u]==row and not row.frame and not removed[u]
                    and (not guid or A.read(UnitGUID,u)==guid) then
                    scan(u)
                    A.updateCover()
                end
            end)
        end
    elseif key=="NAME_PLATE_UNIT_BEHIND_CAMERA_CHANGED" and plateToken(u) then
        scan(u)
    elseif key=="LOOT_OPENED" or key=="LOOT_CLOSED" then
        for token,row in pairs(active) do
            if row.match and (row.dead or A.read(UnitIsDead,token)) then scan(token) end
        end
    elseif key=="NAME_PLATE_UNIT_REMOVED" then
        release(u)
    elseif key=="UNIT_PET" and u=="player" then
        scan("pet")
    elseif key=="UNIT_DIED" then
        if u and A.total>0 then
            for token,r in pairs(active) do
                if r.match and r.guid==u and not r.dead and A.read(UnitGUID,token)==u then
                    r.dead=true
                    remember(u,r.source,r.id)
                    schedule()
                    A.cue("death")
                end
            end
        end
        A.updateCover()
        return
    elseif key=="UNIT_FLAGS" or key=="UNIT_COMBAT" then
        local row=active[u]
        if row and row.match and row.source~="restricted" then
            if key=="UNIT_FLAGS" then
                local dead=A.read(UnitIsDead,u)
                if dead and not row.dead then A.cue("death") end
                scan(u)
                A.updateCover()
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
    "UNIT_CLASSIFICATION_CHANGED","UI_SCALE_CHANGED","DISPLAY_SIZE_CHANGED","LOOT_OPENED",
    "LOOT_CLOSED","NAME_PLATE_UNIT_BEHIND_CAMERA_CHANGED","CVAR_UPDATE","UPDATE_BINDINGS"}) do listen(key,true) end
for key in pairs(changed) do listen(key,true) end
