return function(ctx)
    local RS = game:GetService("ReplicatedStorage")
    local PLACE_PAT = { "placetower", "place", "deploy", "summon", "spawn", "purchase", "buy", "construct", "drop", "plant", "tower" }
    local SELL_PAT  = { "selltower", "sell", "refund", "recycle", "remove", "delete", "despawn", "destroy", "collect" }

    local function score(name, pats)
        local n = string.lower(name)
        for i, p in ipairs(pats) do
            if string.find(n, p, 1, true) then return #pats - i + 1 end
        end
        return 0
    end

    function ctx.resolve(pats)
        local best, bestScore = nil, 0
        for _, o in ipairs(RS:GetDescendants()) do
            if o:IsA("RemoteEvent") or o:IsA("RemoteFunction") then
                local s = score(o.Name, pats)
                if s > bestScore then best, bestScore = o, s end
            end
        end
        return best, bestScore
    end

    function ctx.report()
        ctx.log("--- кандидаты ---")
        for _, o in ipairs(RS:GetDescendants()) do
            if o:IsA("RemoteEvent") or o:IsA("RemoteFunction") then
                if score(o.Name, PLACE_PAT) > 0 or score(o.Name, SELL_PAT) > 0 then
                    ctx.log(o:GetFullName())
                end
            end
        end
    end

    function ctx.findTower()
        if ctx.config.TOWER_NAME ~= "" then
            for _, o in ipairs(workspace:GetDescendants()) do
                if o.Name == ctx.config.TOWER_NAME and o:IsA("Model") and o.PrimaryPart then return o end
            end
            return nil
        end
        local fallback
        for _, o in ipairs(workspace:GetDescendants()) do
            if o:IsA("Model") and o.PrimaryPart then
                local pn = o.Parent and o.Parent.Name or ""
                if string.find(string.lower(pn), "tower", 1, true) then return o end
                if not fallback and (o:GetAttribute("Cost") or o:GetAttribute("TowerId") or o:GetAttribute("Damage")) then
                    fallback = o
                end
            end
        end
        return fallback
    end

    ctx.placePat, ctx.sellPat = PLACE_PAT, SELL_PAT
end
