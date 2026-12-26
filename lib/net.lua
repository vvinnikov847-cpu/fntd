return function(ctx)
    local PLACE_SHAPES = {
        function(t, pos) return { t.Name, pos } end,
        function(t, pos) return { t } end,
        function(t, pos) return { t, pos } end,
        function(t, pos) return { pos, t.Name } end,
        function(t, pos) return { t.Name } end,
    }
    local SELL_SHAPES = {
        function(t) return { t } end,
        function(t) return { t.Name } end,
        function(t) return {} end,
    }

    local function run(remote, shape, tower, pos)
        return pcall(function()
            if remote:IsA("RemoteFunction") then
                remote:InvokeServer(unpack(shape(tower, pos)))
            else
                remote:FireServer(unpack(shape(tower, pos)))
            end
        end)
    end

    function ctx.callRemote(remote, shapes, tower, pos)
        for _, shape in ipairs(shapes) do
            if not ctx.alive() then return false end
            if run(remote, shape, tower, pos) then return true end
            task.wait(ctx.config.THROTTLE)
        end
        return false
    end

    function ctx.firePlace(remote, tower, pos)
        return ctx.callRemote(remote, PLACE_SHAPES, tower, pos)
    end

    function ctx.fireSell(remote, tower)
        return ctx.callRemote(remote, SELL_SHAPES, tower)
    end

    function ctx.touch(part, on)
        if not ctx.cap.firetouchinterest or not part then return false end
        local _, hrp = ctx.getChar()
        if not hrp then return false end
        return pcall(firetouchinterest, part, hrp, on and 0 or 1)
    end

    function ctx.nearestPrompt(pos, radius)
        local best, dist = nil, radius
        for _, o in ipairs(workspace:GetDescendants()) do
            if o:IsA("ProximityPrompt") and o.Enabled and o.Parent then
                local p = o.Parent:IsA("BasePart") and o.Parent
                    or o.Parent:FindFirstChildWhichIsA("BasePart", true)
                if p then
                    local d = (p.Position - pos).Magnitude
                    if d < dist then best, dist = o, d end
                end
            end
        end
        return best
    end
end
