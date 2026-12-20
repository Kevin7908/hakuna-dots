----------------
---- LAYERS ----
----------------

hl.config({
    layers = {
        allow_new_top_layers_over_existing_fullscreen = true, -- Set to false to make newly mapped top layers render below existing covering fullscreen window
    },
})

-- Rofi entra deslizándose desde abajo
hl.layer_rule({
    name      = "rofi-slide-up",
    match     = { namespace = "^rofi$" },
    animation = "slide bottom",
    dim_around = true
})
