hl.monitor({
    output   = "HDMI-A-1",
    mode     = "1920x1080",
    position = "auto-center-left",
    scale    = "1",
    transform = 1,
})
hl.monitor({
    output   = "DP-2",
    mode     = "preferred",
    position = "0x0",
    scale    = "1",
})

hl.monitor({
    output   = "DP-1",
    mode     = "1920x1080",
    position = "1920x0",
    scale    = "1",
    vrr = false
})

hl.workspace_rule({workspace = "2", monitor = "DP-2", default = true})
