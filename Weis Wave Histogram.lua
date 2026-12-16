instrument { name = "Weis Wave Histogram", short_name = "WW Hist", overlay = false }

atr_len   = input(14, "ATR Length", input.integer, 1, 200, 1)
step_mult = input(1.5, "Wave Step Multiplier", input.double, 0.1, 20, 0.1)

up_color   = input { default = "#2CAC40", type = input.color }
down_color = input { default = "#DB4931", type = input.color }

step_val = rma(tr, atr_len) * step_mult
vol_src  = iff(na(volume), tr, volume)

last_high = nz(last_high[1], high)
last_low  = nz(last_low[1], low)
dir       = nz(dir[1], 1)

go_down = dir > 0 and (last_high - low) >= step_val
go_up   = dir < 0 and (high - last_low) >= step_val

dir = iff(go_down, -1, iff(go_up, 1, dir))

last_high = iff(dir > 0, iff(go_up, high, max(last_high, high)), last_high)
last_low  = iff(dir < 0, iff(go_down, low, min(last_low, low)), last_low)

wave_changed = dir ~= dir[1]
wave_vol = iff(wave_changed, vol_src, nz(wave_vol[1], 0) + vol_src)

-- วาดแท่งฮิสโตแกรมจากระดับ 0 ไปยังค่า wave_vol (บวก = ขึ้น, ลบ = ลง)
hist_val = iff(dir > 0, wave_vol, -wave_vol)
hist_col = iff(dir > 0, up_color, down_color)

rect(0, hist_val, "", hist_col, 0.6)
hline(0, "Zero Line", "#888888", 1)
