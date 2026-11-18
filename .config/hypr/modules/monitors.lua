-- ╭──────────────────────────────────────────────────────────────────────────╮
-- │                                                                          │
-- │   M O N I T O R S                                                        │
-- │   displays · resolution and layout                                       │
-- │                                                                          │
-- │   github.com/andreumassanet/impasto                                      │
-- │                                                                          │
-- ╰──────────────────────────────────────────────────────────────────────────╯

-- Explicit setup for current connected screens:
-- Pantalla de la laptop (al centro / izquierda del monitor externo)
hl.monitor({
    output    = "eDP-1",
    mode      = "preferred",
    position  = "0x0",
    scale     = 1.2,
    transform = 0,
})

-- Monitor externo (a la derecha de la laptop)
hl.monitor({
    output    = "HDMI-A-1",
    mode      = "1920x1080@100",
    position  = "1600x0",
    scale     = 1,
    transform = 0,
})

-- Monitor DP-1 (cuando se conecte)
hl.monitor({
    output    = "DP-1",
    mode      = "preferred",
    position  = "auto",
    scale     = 1,
    transform = 0,
})

-- Fallback for unconfigured screens
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = 1,
})


-- ── LID ─────────────────────────────────────────────────────────────────────

-- The lid switch binds are in keybinds.lua: a `switch:` bind declared in the
-- same file as `hl.monitor()` calls is silently never registered. They hand
-- the event to MonitorService, which updates the display profile, because
-- runtime monitor rules are dropped on every config reload.
