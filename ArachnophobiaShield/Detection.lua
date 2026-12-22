local _, A = ...
local index={}
for category,ids in pairs(A.npcs) do
    for _,id in ipairs(ids) do index[id]=category end
end
local families={[3]="spider",[20]="scorpion"}
local words={
    spider={"spider","tarantul","arachnid","spinn","vogelspinne","weberknecht","maexxna","araña","arañ","tarántula","蜘蛛","蛛魔","मकड़ी","عنكبوت"},
    kin={"nerub","crypt fiend","gruftbestie","gruftscheusal","gruftschrecken","anub'rekhan"},
    scorpion={"scorpid","scorpion","skorpid","skorpion","escórp","escorpión","蝎","عقرب","बिच्छू"},
}
local function keyword(value)
    if type(value)~="string" then return end
    local lower=value:lower()
    for category,list in pairs(words) do
        for _,word in ipairs(list) do
            if lower:find(word,1,true) then return category end
        end
    end
end

function A.detect(unit)
    local d,s=A.db,A.stats
    s.checks=s.checks+1
    if not A.read(UnitExists,unit) then return false,"empty" end
    local player,_,privatePlayer=A.read(UnitIsPlayer,unit)
    if privatePlayer then return false,"unknown" end
    if player then
        if d.mounts and next(d.spells) and C_UnitAuras then
            for id in pairs(d.spells) do
                if A.read(C_UnitAuras.GetUnitAuraBySpellID,unit,id) then return true,"mount" end
            end
        end
        return false,"player"
    end
    if A.read(C_Secrets and C_Secrets.ShouldUnitIdentityBeSecret,unit) then
        s.restricted=s.restricted+1
        return d.cautious,"restricted"
    end
    local id,_,blocked=A.read(UnitCreatureID,unit)
    if not id and not blocked then
        local guid=A.read(UnitGUID,unit)
        if guid then
            local kind,num=guid:match("^(%a+)%-%d+%-%d+%-%d+%-%d+%-(%d+)%-")
            if kind=="Creature" or kind=="Vehicle" then id=tonumber(num) end
        end
    end
    if id and d.rules[id]~=nil then return d.rules[id],"rule",id end
    local cat=index[id]
    if cat then return d[cat],cat,id end
    local family,fid,hidden=A.read(UnitCreatureFamily,unit)
    cat=families[fid] or keyword(family)
    if cat then return d[cat],cat,id end
    if d.names then
        local label,_,private=A.read(UnitName,unit)
        cat=keyword(label)
        if cat then return d[cat],cat,id end
        hidden=hidden or private
    end
    if blocked or hidden then
        s.restricted=s.restricted+1
        return d.cautious,"restricted",id
    end
    return false,"unknown",id
end
