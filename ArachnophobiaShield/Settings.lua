local name, A = ...
A.media = "Interface\\AddOns\\" .. name .. "\\Media\\"
A.stats = {checks=0, restricted=0, errors=0, masks=0, peak=0, events=0, ms=0, worst=0, muted=0, cues=0}
A.styles = {"Dew","Hare","Ward"}
A.tones = {"Drop","Bloom","Rest"}
A.defaults = {
    enabled=true, style=1, padding=20, size=165, offset=0, portraits=true, permanent=false,
    visual=true, corpse=false, audio=true, opacity=100, volume=3, language=1, theme=2, scale=100, font=15, width=840, range=0, news=true,
    curtain=false, cautious=false, panic=false, minimap=true, angle=205,
    spider=true, kin=true, scorpion=false, names=true, mounts=true, steps=true, ambient=false,
    sound=2, appear=1, hit=2, death=3, cooldown=2, profile=false,
}
A.bounds = {language={1,7},theme={1,5},padding={0,50},scale={70,140},font={13,18},width={810,1050},
    opacity={30,100},volume={0,3},range={0,200},style={1,3}, size={80,420}, offset={-160,160}, angle={0,359}, sound={1,4},
    appear={0,4}, hit={0,4}, death={0,4}, cooldown={1,10}}
function A.count(t)
    local n=0
    for _ in pairs(t) do n=n+1 end
    return n
end

function A.load()
    local db = type(ArachnophobiaShieldDB)=="table" and ArachnophobiaShieldDB or {}
    if not db.schema then
        if next(db) then
            db.setupDone=true
            db.lastVersion="1.0.0"
            if db.sound==1 then db.audio=false end
        end
        db.schema=2
    end
    for key,default in pairs(A.defaults) do
        local v,range = db[key],A.bounds[key]
        if type(v)~=type(default) or (range and (v~=v or v<range[1] or v>range[2])) then
            db[key]=default
        elseif range then db[key]=math.floor(v) end
    end
    for _,key in ipairs({"rules","spells","muted"}) do
        local clean = {}
        if type(db[key])=="table" then
            for id,v in pairs(db[key]) do
                if type(id)=="number" and id>0 and id<100000000 and id==math.floor(id) and
                    (v==true or (key=="rules" and v==false)) and (key~="spells" or A.count(clean)<32) then
                    clean[id]=v
                end
            end
        end
        db[key]=clean
    end
    ArachnophobiaShieldDB=db
    A.db=db
    A.translate(db.language)
end

function A.secret(v)
    return issecretvalue and issecretvalue(v)
end

-- Keep restricted return values out of comparisons, caches and diagnostic strings.
function A.read(fn,...)
    if not fn then return end
    local ok,v,w=pcall(fn,...)
    if not ok then
        A.stats.errors=A.stats.errors+1
        return nil,nil,true
    end
    if A.secret(v) or A.secret(w) then return nil,nil,true end
    return v,w
end

function A.cvar(key)
    local value=A.read(C_CVar and C_CVar.GetCVar,key)
    if value=="1" or value=="0" then return value end
end

function A.toggleCVar(key)
    local old=A.cvar(key)
    if not old or InCombatLockdown() or not C_CVar.SetCVar then return false end
    local value=old=="1" and "0" or "1"
    return A.read(C_CVar.SetCVar,key,value) and A.cvar(key)==value
end

function A.print(s)
    print("|cff8fe4d2Arachnophobia Shield|r  "..s)
end
