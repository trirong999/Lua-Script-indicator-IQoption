--[[
=====================================================
    FB: facebook.com/Indicator.Arrow
   :  BOP + Bulls Bears Power V1.0
  website : https://indicatorarrow.vip
=====================================================
--]]

instrument {
    name = "BOP + Bulls Bears Power v1.0",
    short_name = "BOP_BBP_v1",
    icon = "indicators:Oscillator",
    overlay = false
}

input_group {
    "Power Settings",
    
    emaPeriod = input(13, "Bulls/Bears EMA Period", input.integer, 1, 100, 1),
    bopSmooth = input(3, "BOP Smoothing Period", input.integer, 1, 50, 1),
    bopScale = input(1.0, "BOP Scale Multiplier", input.double, 0.1, 10.0, 0.1)
}

input_group {
    "Visibility",
    
    showBOP = input(true, "Show BOP Line", input.boolean),
    showZero = input(true, "Show Zero Line", input.boolean)
}

input_group {
    "Histogram Colors (Bulls/Bears Power)",
    
    bullStrongColor = input("#1A7228", "Bulls Strong (Rising)", input.color),
    bullWeakColor = input("#1A722845", "Bulls Weak (Falling)", input.color),
    bearStrongColor = input("#AF2E1D", "Bears Strong (Falling)", input.color),
    bearWeakColor = input("#AF2E1D45", "Bears Weak (Rising)", input.color)
}

input_group {
    "Line Colors & Size",
    
    bopColor = input("#FFEA00CC", "BOP Line Color", input.color),
    zeroColor = input("#FFFFFF40", "Zero Line Color", input.color),
    bopWidth = input(1, "BOP Line Width", input.integer, 1, 4, 1)
}

-- 1. Bulls & Bears Power Calculation
local basisEMA = ema(close, emaPeriod)
local bullsPower = high - basisEMA
local bearsPower = low - basisEMA
local netPower = bullsPower + bearsPower

-- 2. Balance of Power (BOP) Calculation
local candleRange = high - low
local rawBOP = 0
if candleRange ~= 0 then
    rawBOP = (close - open) / candleRange
end
local smoothBOP = ema(rawBOP, bopSmooth)

-- Auto-scale BOP relative to Net Power range so both align visually
local powerRef = sma(abs(netPower), emaPeriod)
local scaledBOP = smoothBOP * powerRef * bopScale

-- 3. Histogram Momentum Color Logic
local histColor = bullStrongColor
local prevPower = netPower[1]

if prevPower ~= nil then
    if netPower >= 0 then
        if netPower >= prevPower then
            histColor = bullStrongColor
        else
            histColor = bullWeakColor
        end
    else
        if netPower <= prevPower then
            histColor = bearStrongColor
        else
            histColor = bearWeakColor
        end
    end
end

-- 4. Render Zero Line
if showZero then
    hline(0, "Zero", zeroColor, 1, style.dash_line)
end

-- 5. Render Bulls/Bears Net Power Histogram
rect {
    first = 0,
    second = netPower,
    color = histColor,
    width = 0.6
}

-- 6. Render BOP Line
if showBOP then
    plot(scaledBOP, "BOP Line", bopColor, bopWidth)
end
