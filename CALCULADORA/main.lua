display.setStatusBar(display.HiddenStatusBar)


local scaleFactor = display.actualContentHeight / 1280

-- ====== COLORES ======
local BG        = { 32/255, 33/255, 36/255 }
local CARD      = { 45/255, 47/255, 51/255 }
local ACCENT    = { 0/255, 170/255, 255/255 }
local WHITE     = { 1, 1, 1 }
local LIGHTGRAY = { 0.7, 0.7, 0.7 }

-- ====== SAFE AREA ======
local safeTop    = display.safeScreenOriginY
local safeLeft   = display.safeScreenOriginX
local safeRight  = display.safeActualContentWidth + safeLeft
local safeBottom = display.safeActualContentHeight + safeTop

local safeW = safeRight - safeLeft
local safeH = safeBottom - safeTop

-- ====== FONDO ======
local bg = display.newRect(
    display.contentCenterX,
    display.contentCenterY,
    display.actualContentWidth,
    display.actualContentHeight
)
bg:setFillColor(unpack(BG))

-- ====== HELPERS ======

local function makeLabelLeft(text, x, y)
    local t = display.newText(text, x, y, native.systemFont, 28 * scaleFactor)
    t.anchorX = 0
    t:setFillColor(0.7, 0.7, 0.7)
    return t
end

local function makeInput(x, y, w, h)
    local border = display.newRoundedRect(x, y, w, h, 25)
    border:setFillColor(unpack(CARD))
    border.strokeWidth = 3
    border:setStrokeColor(unpack(LIGHTGRAY))

    local tf = native.newTextField(x, y, w - 40, h - 30)
    tf.inputType = "decimal"
    tf.hasBackground = false
    tf.align = "center"
    tf.size = 34 * scaleFactor
    tf:setTextColor(0, 0, 0)

    return tf
end

local function makeButton(symbol, x, y, size, onTap)
    local r = display.newRoundedRect(x, y, size, size, 25)
    r:setFillColor(unpack(ACCENT))

    local txt = display.newText(symbol, x, y, native.systemFontBold, 75 * scaleFactor)
    txt:setFillColor(unpack(WHITE))

    r:addEventListener("tap", function()
        transition.to(r,{time=80,xScale=0.9,yScale=0.9,
            onComplete=function()
                transition.to(r,{time=80,xScale=1,yScale=1})
            end
        })
        onTap()
        return true
    end)
end

-- ====== CONVERTIR TEXTO A NÚMERO ======

local function toNumberOrNil(s)
    if not s then return nil end
    s = s:gsub("%s+", "")
    if s == "" then return nil end

    if s:match("%d+%.%d+,%d+") then
        s = s:gsub("%.", "")
        s = s:gsub(",", ".")
    elseif s:match("%d+,%d+%.%d+") then
        s = s:gsub(",", "")
    else
        s = s:gsub(",", ".")
    end

    return tonumber(s)
end

-- ====== FORMATEAR RESULTADO ======

local function formatNumber(n)
    if n == math.floor(n) then return tostring(n) end
    local s = string.format("%.6f", n)
    s = s:gsub("(%..-)0+$", "%1"):gsub("%.$", "")
    return s
end

-- ====== RESULTADO ======

local resultCard = display.newRoundedRect(
    display.contentCenterX,
    safeTop + safeH * 0.18,
    safeW * 0.9,
    safeH * 0.16,
    35
)
resultCard:setFillColor(unpack(CARD))

local resultLabel = display.newText("Resultado",
    resultCard.x,
    resultCard.y - 60,
    native.systemFont,
    30 * scaleFactor
)
resultLabel:setFillColor(unpack(ACCENT))

local resValue = display.newText("0",
    resultCard.x,
    resultCard.y + 10,
    native.systemFontBold,
    110 * scaleFactor
)
resValue:setFillColor(unpack(WHITE))

-- ====== INPUTS ======

local fieldW  = safeW * 0.9
local fieldH  = safeH * 0.09

local y1Label = safeTop + safeH * 0.32
local y1Field = safeTop + safeH * 0.39

local y2Label = safeTop + safeH * 0.47
local y2Field = safeTop + safeH * 0.54

makeLabelLeft("Numero 1", safeLeft + safeW*0.05, y1Label)
local tf1 = makeInput(display.contentCenterX, y1Field, fieldW, fieldH)

makeLabelLeft("Numero 2", safeLeft + safeW*0.05, y2Label)
local tf2 = makeInput(display.contentCenterX, y2Field, fieldW, fieldH)

-- ====== OPERACIONES ======

local function operate(op)
    native.setKeyboardFocus(nil)

    local a = toNumberOrNil(tf1.text)
    local b = toNumberOrNil(tf2.text)

    if not a or not b then
        native.showAlert("Faltan datos","Escribe Numero 1 y Numero 2.",{"OK"})
        return
    end

    local r
    if op == "+" then r = a + b
    elseif op == "-" then r = a - b
    elseif op == "x" then r = a * b
    elseif op == "/" then
        if b == 0 then
            native.showAlert("Error","No se puede dividir entre 0.",{"OK"})
            return
        end
        r = a / b
    end

    resValue.text = formatNumber(r)

    transition.from(resValue,{
        time=150,
        alpha=0,
        y=resValue.y+20
    })
end

-- ====== BOTONES ======

local btnSize = safeW * 0.23
local gap = safeW * 0.14

local baseY = safeTop + safeH * 0.68

makeButton("+", display.contentCenterX - gap, baseY, btnSize, function() operate("+") end)
makeButton("-", display.contentCenterX + gap, baseY, btnSize, function() operate("-") end)
makeButton("x", display.contentCenterX - gap, baseY + btnSize + 50, btnSize, function() operate("x") end)
makeButton("/", display.contentCenterX + gap, baseY + btnSize + 50, btnSize, function() operate("/") end)

-- ====== LIMPIAR ======

local function resetCalculator()
    native.setKeyboardFocus(nil)
    tf1.text = ""
    tf2.text = ""
    resValue.text = "0"
end

local resetBtn = display.newRoundedRect(
    display.contentCenterX,
    baseY + btnSize*2 + 120,
    safeW * 0.65,
    110,
    30
)
resetBtn:setFillColor(1,0.3,0.3)

local resetText = display.newText("LIMPIAR",
    resetBtn.x,
    resetBtn.y,
    native.systemFontBold,
    45 * scaleFactor
)
resetText:setFillColor(1,1,1)

resetBtn:addEventListener("tap", function()
    transition.to(resetBtn,{time=80,xScale=0.95,yScale=0.95,
        onComplete=function()
            transition.to(resetBtn,{time=80,xScale=1,yScale=1})
        end
    })
    resetCalculator()
    return true
end)

-- ====== UX ======

bg:addEventListener("tap", function()
    native.setKeyboardFocus(nil)
    return true
end)