instrument {
    name = "Fractal Alligator Break Arrow",
    short_name = "FR ALLIG",
    overlay = true
}

input_group {
    "1. Alligator",
    jaw_period = input (13, "Jaw period", input.integer, 2, 100),
    jaw_shift = input (8, "Jaw shift", input.integer, 0, 30),
    teeth_period = input (8, "Teeth period", input.integer, 2, 100),
    teeth_shift = input (5, "Teeth shift", input.integer, 0, 30),
    lips_period = input (5, "Lips period", input.integer, 2, 100),
    lips_shift = input (3, "Lips shift", input.integer, 0, 30)
}

input_group {
    "Display and advice",
    alligator_visible = input { default = true, type = input.plot_visibility },
    fractals_visible = input { default = true, type = input.plot_visibility },
    signals_visible = input { default = true, type = input.plot_visibility },
    advice_enabled = input { default = false, name = "Enable platform advice", type = input.boolean }
}

input_group {
    "Colors",
    jaw_color = input { default = "#56CEFF", type = input.color },
    teeth_color = input { default = "#FF6C58", type = input.color },
    lips_color = input { default = "#25E154", type = input.color },
    fractal_color = input { default = rgba(255, 255, 255, 0.6), type = input.color },
    line_width = input { default = 1, type = input.line_width },
    higher_color = input { default = "#FFD600", type = input.color },
    lower_color = input { default = "#FF4081", type = input.color },
    signal_text_color = input { default = "#111111", type = input.color }
}

jaw_line = ssma (hl2, jaw_period)
teeth_line = ssma (hl2, teeth_period)
lips_line = ssma (hl2, lips_period)

local pivot_high = get_value (high [1], nil)
local pivot_low = get_value (low [1], nil)

local is_up_fractal =
    pivot_high ~= nil and get_value (high [2], nil) ~= nil and
    get_value (high, 0) <= pivot_high and
    get_value (high [2], 0) <= pivot_high

local is_down_fractal =
    pivot_low ~= nil and get_value (low [2], nil) ~= nil and
    get_value (low, 0) >= pivot_low and
    get_value (low [2], 0) >= pivot_low

up_fractal_level = iff (is_up_fractal, high [1], up_fractal_level [1])
down_fractal_level = iff (is_down_fractal, low [1], down_fractal_level [1])

local lips_now = get_value (lips_line [lips_shift], nil)
local up_level = get_value (up_fractal_level, nil)
local down_level = get_value (down_fractal_level, nil)
local close_now = get_value (close, nil)
local close_previous = get_value (close [1], nil)
local high_now = get_value (high, nil)
local low_now = get_value (low, nil)

local data_is_ready =
    lips_now ~= nil and up_level ~= nil and down_level ~= nil and
    close_now ~= nil and close_previous ~= nil and
    high_now ~= nil and low_now ~= nil

higher_setup = conditional (
    data_is_ready and
    close_now > lips_now and
    (close_now > up_level or high_now > up_level) and
    close_previous <= up_level
)

lower_setup = conditional (
    data_is_ready and
    close_now < lips_now and
    (close_now < down_level or low_now < down_level) and
    close_previous >= down_level
)

confirmed_higher = conditional (get_value (higher_setup [1], false))
confirmed_lower = conditional (get_value (lower_setup [1], false))

if alligator_visible then
    plot (jaw_line, "Jaw", jaw_color, line_width, jaw_shift)
    plot (teeth_line, "Teeth", teeth_color, line_width, teeth_shift)
    plot (lips_line, "Lips", lips_color, line_width, lips_shift)
end

if fractals_visible then
    plot (up_fractal_level, "Last up fractal", fractal_color, line_width, 0, style.points)
    plot (down_fractal_level, "Last down fractal", fractal_color, line_width, 0, style.points)
end

if signals_visible then
    plot_shape (
        confirmed_higher,
        "Fractal UP",
        shape_style.triangleup,
        shape_size.small,
        higher_color,
        shape_location.belowbar,
        -1,
        "UP",
        signal_text_color
    )

    plot_shape (
        confirmed_lower,
        "Fractal DOWN",
        shape_style.triangledown,
        shape_size.small,
        lower_color,
        shape_location.abovebar,
        -1,
        "DOWN",
        signal_text_color
    )
end

if advice_enabled and
    get_value (confirmed_higher, false) and
    not get_value (confirmed_lower, false) then
    advise (advice.buy)
elseif advice_enabled and
    get_value (confirmed_lower, false) and
    not get_value (confirmed_higher, false) then
    advise (advice.sell)
else
    advise (advice.neutral)
end
