local terminal    = "uwsm app -- kitty"
local fileManager = "uwsm app -- nautilus --new-window"
local tasks	      = "uwsm app -- kitty -e btop"
local mainMod     = "SUPER"
local ipc         = "noctalia msg "

hl.bind(mainMod .. " + SPACE",     hl.dsp.exec_cmd(ipc .. "panel-toggle launcher"))
hl.bind(mainMod .. " + RETURN",    hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + E",         hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + P",         hl.dsp.exec_cmd(tasks))

hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen(0))
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind("ALT + Tab",       hl.dsp.exec_cmd(ipc .. "window-switcher hold"))

hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

local function ws_scroll(dir)
    return function()
        local cur = hl.get_active_workspace()
        if cur == nil then return end

        local ids = {}
        for _, ws in ipairs(hl.get_workspaces()) do
            if ws.id > 0 then table.insert(ids, ws.id) end
        end
        table.sort(ids)
        if #ids == 0 then return end

        if dir > 0 and cur.id >= ids[#ids] then return end
        if dir < 0 and cur.id <= ids[1] then return end

        hl.dispatch(hl.dsp.focus({ workspace = dir > 0 and "e+1" or "e-1" }))
    end
end

hl.bind(mainMod .. " + mouse_down", ws_scroll(1))
hl.bind(mainMod .. " + mouse_up",   ws_scroll(-1))

hl.bind("PRINT",               	     hl.dsp.exec_cmd(ipc .. "screenshot-fullscreen"))
hl.bind(mainMod .. " + PRINT",       hl.dsp.exec_cmd(ipc .. "screenshot-region"))

for i = 1, 10 do
    local key = i % 10
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
