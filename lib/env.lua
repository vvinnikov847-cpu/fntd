return function(ctx)
    ctx.cap = {
        sethiddenproperty  = typeof(sethiddenproperty) == "function",
        firetouchinterest  = typeof(firetouchinterest) == "function",
        fireproximityprompt = typeof(fireproximityprompt) == "function",
        queue_on_teleport  = typeof(queue_on_teleport) == "function",
        getconnections     = typeof(getconnections) == "function",
    }

    local Players = game:GetService("Players")
    local VIM = game:GetService("VirtualUser")
    local lp = Players.LocalPlayer

    function ctx.getChar()
        local ch = lp.Character or lp.CharacterAdded:Wait()
        local hrp = ch:WaitForChild("HumanoidRootPart", 5)
        if hrp then
            hrp.AssemblyLinearVelocity  = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
        end
        return ch, hrp
    end

    function ctx.setOwnership(model, manual)
        if not ctx.config.NET_OWNERSHIP or not ctx.cap.sethiddenproperty then return end
        local rule = manual and Enum.NetworkOwnership.Manual or Enum.NetworkOwnership.Automatic
        if model:IsA("BasePart") then pcall(sethiddenproperty, model, "NetworkOwnershipRule", rule) end
        for _, p in ipairs(model:GetDescendants()) do
            if p:IsA("BasePart") then pcall(sethiddenproperty, p, "NetworkOwnershipRule", rule) end
        end
    end

    function ctx.stop()
        getgenv().__FNTD.runId += 1
        for _, c in ipairs(ctx.conns) do pcall(function() c:Disconnect() end) end
        table.clear(ctx.conns)
    end

    function ctx.persist(url)
        if not ctx.cap.queue_on_teleport then return end
        pcall(queue_on_teleport, ('loadstring(game:HttpGet("%s"))()'):format(url))
    end

    if ctx.config.ANTI_AFK then
        table.insert(ctx.conns, lp.Idled:Connect(function()
            VIM:CaptureController()
            VIM:ClickButton2(Vector2.new())
        end))
    end
end
