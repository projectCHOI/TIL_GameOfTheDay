local levels=require("data.levels")
return function(s)
    local l=levels[s.level]
    local rescue=math.max(0,150-15*math.max(0,s.rescueUsed-l.rescueGoal))
    local fire=math.max(0,150-30*s.spread)
    local actions=math.max(0,100-20*math.ceil(math.max(0,s.used-l.goal)/5))
    local total=600+rescue+fire+actions
    return {total=total,rescue=rescue,fire=fire,actions=actions,
        stars=total>=900 and 3 or total>=750 and 2 or 1}
end
