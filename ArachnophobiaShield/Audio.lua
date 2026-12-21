local _, A = ...
local last=-math.huge
local defaults={appear=1, hit=2, death=3}

-- WoW applies file mutes globally and may retain them across /reload.
-- Only release entries previously requested by this addon.
function A.syncAudio(force)
    local d,s=A.db,A.stats
    s.muted=0
    A.audioOK=type(MuteSoundFile)=="function" and type(UnmuteSoundFile)=="function"
    if not A.audioOK then return end
    for group,ids in pairs(A.files) do
        local want=d.enabled and d.sound~=1 and d[group]
        if group=="steps" then want=want and (d.spider or d.kin) end
        if group=="ambient" then want=want and (d.spider or d.kin) end
        for _,id in ipairs(ids) do
            if want and (force or not d.muted[id]) then
                local ok,v=pcall(MuteSoundFile,id)
                if ok and v~=false then d.muted[id]=true
                else d.muted[id]=nil; s.errors=s.errors+1 end
            elseif not want and d.muted[id] then
                local ok,v=pcall(UnmuteSoundFile,id)
                if ok and v~=false then d.muted[id]=nil else s.errors=s.errors+1 end
            end
            if d.muted[id] then s.muted=s.muted+1 end
        end
    end
end

function A.cue(event,preview)
    local d=A.db
    if not preview and (not d.enabled or d.sound<3 or GetTime()-last<d.cooldown) then return end
    local choice=d.sound==4 and d[event] or defaults[event]
    if choice==0 then return end
    local file=A.tones[choice] or ("Custom_"..event)
    if A.read(PlaySoundFile,A.media..file..".ogg","SFX") then
        last=GetTime()
        A.stats.cues=A.stats.cues+1
    elseif preview then A.print(A.L.failed) end
end
