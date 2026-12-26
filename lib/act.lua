return function(ctx)
    local RS = game:GetService("ReplicatedStorage")
    local cfg = ctx.config

    local placeR = cfg.PLACE_REMOTE ~= "" and RS:FindFirstChild(cfg.PLACE_REMOTE, true)
        or ctx.resolve(ctx.placePat)
    local sellR = cfg.SELL_REMOTE ~= "" and RS:FindFirstChild(cfg.SELL_REMOTE, true)
        or ctx.resolve(ctx.sellPat)
    local tower = ctx.findTower()

    ctx.log("place:", placeR and placeR:GetFullName() or "НЕ НАЙДЕН")
    ctx.log("sell: ", sellR and sellR:GetFullName() or "НЕ НАЙДЕН")
    ctx.log("tower:", tower and tower:GetFullName() or "НЕ НАЙДЕН")

    if not placeR or not sellR or not tower then ctx.report() return end
    if cfg.PRINT_ONLY then ctx.report() return end

    local function interact(pos)
        if cfg.INTERACTION == "touch" then
            local hit = tower:FindFirstChildWhichIsA("BasePart", true)
            ctx.touch(hit, true); task.wait(cfg.THROTTLE); ctx.touch(hit, false)
            return true
        elseif cfg.INTERACTION == "prompt" then
            local pr = ctx.nearestPrompt(pos, 25)
            if not pr then return false end
            return pcall(fireproximityprompt, pr, 1)
        end
        return ctx.firePlace(placeR, tower, pos)
    end

    local _, hrp = ctx.getChar()
    local ok = 0
    for i = 1, cfg.CYCLES do
        if not ctx.alive() then break end
        if not hrp or not hrp.Parent then _, hrp = ctx.getChar() end
        if not tower.Parent then tower = ctx.findTower() end
        if not tower then task.wait(0.2) continue end

        ctx.setOwnership(tower, true)
        interact(hrp.CFrame * CFrame.new(0, 0, -6))
        if cfg.SELL_DELAY > 0 then task.wait(cfg.SELL_DELAY) end
        if ctx.fireSell(sellR, tower) then ok += 1 end
        ctx.setOwnership(tower, false)
        task.wait(cfg.THROTTLE)
    end

    ctx.log(("готово: %d"):format(ok))
end
