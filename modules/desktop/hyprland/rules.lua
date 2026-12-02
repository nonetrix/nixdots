-- DMS draws its own translucent surfaces, so do not fade them in.
hl.layer_rule({match = {namespace = "^dms:.*$"}, ignore_alpha = 0})
hl.layer_rule({match = {namespace = "selection"}, no_anim = true})

hl.window_rule({match = {title = "(Picture-in-Picture)"}, size = {640, 360}})
hl.window_rule({match = {title = "^(Picture-in-Picture)$"}, pin = true})
hl.window_rule({match = {title = "^(Picture-in-Picture)$"}, move = {1906, 14}})
hl.window_rule({match = {title = "^(Picture-in-Picture)$"}, float = true})
hl.window_rule({match = {title = "^(Authentication Required)$"}, float = true})
hl.window_rule({match = {class = "^(dev\\.duxlabs\\.shell)$"}, float = true})
