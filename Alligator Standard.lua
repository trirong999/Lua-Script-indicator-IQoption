instrument { name = "Alligator Standard", short_name = "Alligator", overlay = true }

jaw_len   = input(13, "Jaw Period", input.integer, 1, 200, 1)
teeth_len = input(8,  "Teeth Period", input.integer, 1, 200, 1)
lips_len  = input(5,  "Lips Period", input.integer, 1, 200, 1)

jaw_shift   = input(8, "Jaw Shift", input.integer, 0, 50, 1)
teeth_shift = input(5, "Teeth Shift", input.integer, 0, 50, 1)
lips_shift  = input(3, "Lips Shift", input.integer, 0, 50, 1)

jaw_color   = input { default = "#2962FF", type = input.color }
teeth_color = input { default = "#E91E63", type = input.color }
lips_color  = input { default = "#00C853", type = input.color }

src = hl2

-- SMMA  QCS  rma()
jaw_raw   = rma(src, jaw_len)
teeth_raw = rma(src, teeth_len)
lips_raw  = rma(src, lips_len)

--  shift
jaw_line   = jaw_raw[jaw_shift]
teeth_line = teeth_raw[teeth_shift]
lips_line  = lips_raw[lips_shift]

plot(jaw_line,   "Jaw (13)",   jaw_color,   2)
plot(teeth_line, "Teeth (8)",  teeth_color, 2)
plot(lips_line,  "Lips (5)",   lips_color,  2)
