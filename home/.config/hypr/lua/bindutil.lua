-- Utilitários para atalhos.
--   K("SUPER SHIFT", "Q")  -> "SUPER + SHIFT + Q"
--   bind(mods, key, descricao, dispatcher, opts)

local M = {}

function M.K(mods, key)
    local parts = {}
    for m in (mods or ""):gmatch("%S+") do
        parts[#parts + 1] = m
    end
    parts[#parts + 1] = key
    return table.concat(parts, " + ")
end

function M.bind(mods, key, desc, dsp, opts)
    opts = opts or {}
    if desc then opts.description = desc end
    -- pcall: uma tecla inválida não derruba o resto da config
    local ok, res = pcall(hl.bind, M.K(mods, key), dsp, opts)
    if not ok then
        hl.notification.create({ text = "Atalho inválido: " .. M.K(mods, key) .. " — " .. tostring(res), timeout = 8000 })
        return nil
    end
    return res
end

-- Atalho para hl.dsp.exec_cmd
function M.exec(cmd)
    return hl.dsp.exec_cmd(cmd)
end

-- Zoom do cursor (multiplica/divide o zoom atual, mínimo 1)
function M.zoom(mult)
    return function()
        local f = tonumber(hl.get_config("cursor.zoom_factor")) or 1
        if f < 1 then f = 1 end
        f = f * mult
        if f < 1 then f = 1 end
        hl.config({ cursor = { zoom_factor = f } })
    end
end

return M
