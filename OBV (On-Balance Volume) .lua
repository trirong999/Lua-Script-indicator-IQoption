instrument { name = "OBV Custom", short_name = "OBV", overlay = false }

ema_len  = input(20, "OBV EMA Length", input.integer, 1, 200, 1)
show_ema = input { default = true, type = input.boolean }

src_vol = nz(volume, 0)
delta   = close - close[1]

step_vol = iff(delta > 0, src_vol, iff(delta < 0, -src_vol, 0))
prev_obv = nz(obv_val[1], 0)
obv_val  = prev_obv + step_vol

plot(obv_val, "OBV", "cyan", 2)

ema_line = ema(obv_val, ema_len)
plot(iff(show_ema, ema_line, na), "OBV EMA", "yellow", 1)
