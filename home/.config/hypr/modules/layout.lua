-- See https://wiki.hypr.land/configuring/layouts/dwindle-layout/ for more
hl.config({
    general = {
        layout = "scrolling",
    },
    dwindle = {
        preserve_split = true, -- You probably want this
    },
})

-- See https://wiki.hypr.land/configuring/layouts/master-layout/ for more
hl.config({
    master = {
        new_status = "master",
    },
})

-- See https://wiki.hypr.land/configuring/layouts/scrolling-layout/ for more
hl.config({
    scrolling = {
        fullscreen_on_one_column = true,
        -- Widths cycled by "colresize +conf" (SUPER + ALT + C in modules/binds.lua)
        explicit_column_widths = "0.333, 0.5, 0.667, 1.0",
    },
})
