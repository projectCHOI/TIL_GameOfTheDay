local levels=require("data.levels")
local file="rescue119-v06.txt"
local progress={}
function progress.read()
    local text=love.filesystem.read(file) or ""
    local byId,best={},{}
    for id,value in text:gmatch("([%w_.]+)=(%d+)") do
        local n=tonumber(value)
        if n>=600 and n<=1000 then byId[id]=n end
    end
    local unlocked=1
    for i,l in ipairs(levels) do
        best[i]=byId[l.id]
        if i==unlocked and best[i] then unlocked=math.min(i+1,#levels) end
    end
    return best,unlocked
end
function progress.write(best)
    local rows={}
    for i,l in ipairs(levels) do
        if best[i] then rows[#rows+1]=l.id.."="..best[i] end
    end
    return love.filesystem.write(file,table.concat(rows,"\n"))
end
return progress
