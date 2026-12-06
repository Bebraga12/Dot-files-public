-- Leitor mínimo de arquivos .conf (hyprlang) para manter funcionando
-- os scripts que ainda escrevem arquivos .conf:
--   * wallust       -> wallust/wallust-hyprland.conf   ($color0 = rgb(...))
--   * Animations.sh -> UserConfigs/UserAnimations.conf (bezier/animation)

local M = {}

local function trim(s)
    return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function lines(path)
    local f = io.open(path, "r")
    if not f then return function() return nil end end
    local it = f:lines()
    return function()
        local l = it()
        if l == nil then f:close() end
        return l
    end
end

local function strip_comment(l)
    return trim((l:gsub("#.*$", "")))
end

local function split_commas(s)
    local out = {}
    for part in (s .. ","):gmatch("([^,]*),") do
        out[#out + 1] = trim(part)
    end
    return out
end

-- Limites do Hyprland 0.57: pontos de curva em [-1, 2], velocidade <= 100
local function clamp(x, lo, hi)
    x = tonumber(x) or 0
    if x < lo then return lo end
    if x > hi then return hi end
    return x
end

local function try(fn, ...)
    local ok, err = pcall(fn, ...)
    if not ok then
        pcall(hl.notification.create, { text = "Animação ignorada: " .. tostring(err), timeout = 6000 })
    end
end

local function truthy(v)
    v = (v or ""):lower()
    return v == "1" or v == "yes" or v == "true" or v == "on"
end

-- Lê variáveis "$nome = valor" de um .conf. Retorna uma tabela nome -> valor.
function M.vars(path)
    local t = {}
    for raw in lines(path) do
        local l = strip_comment(raw)
        local k, v = l:match("^%$([%w_]+)%s*=%s*(.-)$")
        if k then t[k] = v end
    end
    return t
end

-- Aplica um bloco "animations { ... }" de um .conf via hl.curve/hl.animation.
function M.load_animations(path)
    local enabled
    for raw in lines(path) do
        local l = strip_comment(raw)
        local key, val = l:match("^([%w_]+)%s*=%s*(.-)$")
        if key == "enabled" then
            enabled = truthy(val)
        elseif key == "bezier" then
            local p = split_commas(val)
            if #p >= 5 then
                try(hl.curve, p[1], {
                    type   = "bezier",
                    points = {
                        { clamp(p[2], -1, 2), clamp(p[3], -1, 2) },
                        { clamp(p[4], -1, 2), clamp(p[5], -1, 2) },
                    },
                })
            end
        elseif key == "animation" then
            local p = split_commas(val)
            if #p >= 2 then
                local a = { leaf = p[1], enabled = truthy(p[2]) }
                if p[3] and p[3] ~= "" then a.speed = clamp(p[3], 0, 100) end
                if p[4] and p[4] ~= "" then a.bezier = p[4] end
                if p[5] and p[5] ~= "" then a.style = p[5] end
                try(hl.animation, a)
            end
        end
    end
    if enabled ~= nil then
        hl.config({ animations = { enabled = enabled } })
    end
end

return M
