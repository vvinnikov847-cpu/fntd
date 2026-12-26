-- единственный loadstring-таргет; всё остальное тянется чанками
local BASE = "https://raw.githubusercontent.com/ТВОЙ_НИК/fntd/main/"
local VER  = "?v=1"                       -- поднимай при каждом апдейте модулей
local compile = loadstring or load

getgenv().__FNTD = getgenv().__FNTD or { runId = 0, cache = {} }
getgenv().__FNTD.runId += 1

local ctx = {
    runId  = getgenv().__FNTD.runId,
    config = {
        THROTTLE      = 0.05,
        CYCLES        = 40,
        SELL_DELAY    = 0.0,
        INTERACTION   = "auto",
        PRINT_ONLY    = true,
        ANTI_AFK      = true,
        NET_OWNERSHIP = true,
        PLACE_REMOTE  = "",
        SELL_REMOTE   = "",
        TOWER_NAME    = "",
    },
    cap   = {},
    state = {},
    conns = {},
}

function ctx.log(...) print("[FNTD]", ...) end
function ctx.alive() return ctx.runId == getgenv().__FNTD.runId end

local function fetch(path)
    local src
    local ok = pcall(function() src = game:HttpGet(BASE .. path .. VER) end)
    if ok and type(src) == "string" and #src > 32 then
        getgenv().__FNTD.cache[path] = src
    else
        src = getgenv().__FNTD.cache[path]
        if not src then return nil, "нет сети и нет кэша" end
        ctx.log("из кэша:", path)
    end
    local chunk, err = compile(src, "@" .. path)
    if not chunk then return nil, err end
    local ok2, mod = pcall(chunk)
    if not ok2 then return nil, tostring(mod) end
    if type(mod) ~= "function" then return nil, "модуль вернул не функцию" end
    return mod
end

for _, path in ipairs({ "lib/env.lua", "lib/net.lua", "lib/scan.lua", "lib/act.lua" }) do
    local mod, err = fetch(path)
    if not mod then ctx.log("СТОП:", path, err) return end
    local ok, e = pcall(mod, ctx)
    if not ok then ctx.log("падение в", path, e) return end
end
