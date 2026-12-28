local _,A=...
local function palette(bg,card,button,text,accent,selected)
    return {bg=bg,card=card,button=button,text=text,accent=accent,selected=selected}
end
A.themes={
    palette({.105,.075,.05},{.17,.12,.08},{.30,.19,.10},{1,.94,.81},{1,.80,.41},{.40,.23,.09}),
    palette({.04,.08,.135},{.074,.14,.19},{.11,.22,.29},{.94,.97,1},{.51,.94,.83},{.09,.29,.30}),
    palette({.95,.96,.98},{.99,1,1},{.80,.87,.91},{.05,.10,.18},{.01,.32,.32},{.67,.88,.84}),
    palette({0,0,0},{.04,.04,.04},{.13,.13,.13},{1,1,1},{1,1,0},{0,.16,.41}),
    palette({.055,.046,.039},{.125,.105,.086},{.35,.072,.054},{1,.955,.82},{1,.819,.31},{.19,.24,.31}),
}

-- Original bronze bevels for the Forever theme. Buttons are pooled, so
-- remove their trim when the next page reuses a button for plain text.
function A.trim(frame,theme,enabled)
    if not enabled or theme~=A.themes[5] then
        if frame.rim then for _,line in ipairs(frame.rim) do line:Hide() end end
        return
    end
    if not frame.rim then
        frame.rim={}
        for i,edge in ipairs({"TOP","LEFT","BOTTOM","RIGHT"}) do
            local line=frame:CreateTexture(nil,"BORDER")
            local horizontal=i%2==1
            if horizontal then
                line:SetPoint(edge.."LEFT")
                line:SetPoint(edge.."RIGHT")
                line:SetHeight(2)
            else
                line:SetPoint("TOP"..edge)
                line:SetPoint("BOTTOM"..edge)
                line:SetWidth(2)
            end
            if i<3 then line:SetColorTexture(.82,.64,.34) else line:SetColorTexture(.42,.28,.13) end
            frame.rim[i]=line
        end
    end
    for _,line in ipairs(frame.rim) do line:Show() end
end
-- The atlas stores entire shaped labels, including RTL runs and Indic ligatures.
-- Dynamic numbers, commands and URLs remain ordinary game font strings.
function A.paint(parent,fs,value,color,size,width)
    local box=A.labels[value]
    if fs.ink then fs.ink:Hide() end
    fs:SetTextColor(unpack(color))
    fs:SetFont(STANDARD_TEXT_FONT,size,"")
    fs:SetShadowOffset(0,0)
    fs:SetText(value)
    fs:SetAlpha(box and 0 or 1)
    if box then
        local image=fs.ink
        if not image then
            image=parent:CreateTexture(nil,"OVERLAY")
            image:SetPoint("CENTER",fs,"CENTER")
            fs.ink=image
        end
        local page,x,y,w,h=unpack(box)
        local ratio=math.min(size/24,width/w)
        image:SetTexture(A.media.."Text"..page..".tga")
        image:SetTexCoord(x/1024,(x+w)/1024,y/1024,(y+h)/1024)
        image:SetSize(w*ratio,h*ratio)
        image:SetVertexColor(unpack(color))
        image:Show()
    end
end
