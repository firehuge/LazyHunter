local _, ns = ...

-- Self-contained minimap rim button. No LibDBIcon dependency.
local TEXTURE = "Interface\\AddOns\\LazyHunter\\Media\\minimap"
local DEFAULT_ANGLE = 200
local button, dragging, lastDrag

local function DB()
    return LazyHunterDB
end

local function SafeCall(fn, ...)
    if type(fn) ~= "function" then
        return nil
    end
    local ok, a, b, c, d, e = pcall(fn, ...)
    if not ok then
        return nil
    end
    return a, b, c, d, e
end

local function ValidNumber(value)
    local n = tonumber(value)
    if n and n == n and math.abs(n) < 1000000 then
        return n
    end
end

local function Clock()
    if GetTime then
        return GetTime()
    end
    return 0
end

local function Shown()
    local db = DB()
    if not db then
        return false
    end
    if db.minimap == nil then
        db.minimap = db.buttonShown ~= false
    end
    return db.minimap ~= false
end

local function Angle()
    local db = DB()
    return (ValidNumber(db and db.minimapAngle) or DEFAULT_ANGLE) % 360
end

local function ShapeRadius(c, s)
    local width = ValidNumber(SafeCall(Minimap.GetWidth, Minimap)) or 140
    local height = ValidNumber(SafeCall(Minimap.GetHeight, Minimap)) or width
    local shape = SafeCall(GetMinimapShape)
    local factor = 1
    if shape == "SQUARE" then
        factor = 1 / math.max(math.abs(c), math.abs(s), 0.01)
    end
    return math.max(15, width / 2 - 2) * c * factor, math.max(15, height / 2 - 2) * s * factor
end

local function Position()
    if not button or not Minimap or not DB() then
        return
    end
    local radians = math.rad(Angle())
    local x, y = ShapeRadius(math.cos(radians), math.sin(radians))
    button:ClearAllPoints()
    button:SetPoint("CENTER", Minimap, "CENTER", x, y)
end

local function Atan2(y, x)
    if math.atan2 then
        return math.atan2(y, x)
    end
    if x > 0 then
        return math.atan(y / x)
    end
    if x < 0 then
        return math.atan(y / x) + (y >= 0 and math.pi or -math.pi)
    end
    if y > 0 then
        return math.pi / 2
    end
    if y < 0 then
        return -math.pi / 2
    end
    return 0
end

local function MoveToCursor()
    local db = DB()
    if not dragging or not Minimap or not db then
        return
    end
    local cx, cy = SafeCall(Minimap.GetCenter, Minimap)
    local mx, my = SafeCall(GetCursorPosition)
    local scale = ValidNumber(SafeCall(Minimap.GetEffectiveScale, Minimap))
    cx, cy, mx, my = ValidNumber(cx), ValidNumber(cy), ValidNumber(mx), ValidNumber(my)
    if not cx or not cy or not mx or not my or not scale or scale <= 0 then
        return
    end
    local x, y = mx / scale - cx, my / scale - cy
    if x * x + y * y < 4 then
        return
    end
    db.minimapAngle = math.deg(Atan2(y, x)) % 360
    Position()
end

local function StopDrag()
    if not button then
        return
    end
    if dragging then
        lastDrag = Clock()
    end
    dragging = false
    button:SetScript("OnUpdate", nil)
end

local function RecentlyDragged()
    return dragging or (lastDrag and Clock() - lastDrag < 0.2)
end

local function OpenGearAndScan()
    local db = DB()
    if not db then
        return
    end
    db.activeTab = "gear"
    ns.ShowDashboard()
    if ns.ScanBagUpgrades then
        ns.ScanBagUpgrades()
    end
    ns.RefreshUI()
    ns.Print("Gear & BiS refreshed.")
end

local function Create()
    if button or not Minimap then
        return
    end
    button = CreateFrame("Button", "LazyHunterMinimapButton", Minimap)
    button:SetSize(34, 34)
    button:SetFrameStrata("MEDIUM")
    button:SetFrameLevel((ValidNumber(SafeCall(Minimap.GetFrameLevel, Minimap)) or 1) + 10)
    button:SetNormalTexture(TEXTURE)
    local highlight = button:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetAllPoints(button)
    highlight:SetTexture(TEXTURE)
    highlight:SetBlendMode("ADD")
    highlight:SetAlpha(0.23)
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button:RegisterForDrag("LeftButton")
    button:SetScript("OnClick", function(_, mouseButton)
        if RecentlyDragged() then
            return
        end
        if mouseButton == "RightButton" then
            OpenGearAndScan()
        else
            ns.ToggleDashboard()
        end
    end)
    button:SetScript("OnDragStart", function()
        if GameTooltip then
            GameTooltip:Hide()
        end
        dragging = true
        button:SetScript("OnUpdate", MoveToCursor)
        MoveToCursor()
    end)
    button:SetScript("OnDragStop", function()
        MoveToCursor()
        StopDrag()
    end)
    button:SetScript("OnHide", StopDrag)
    button:SetScript("OnEnter", function(self)
        if dragging or not GameTooltip then
            return
        end
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:AddLine("LazyHunter", 0.88, 0.79, 0.55)
        GameTooltip:AddLine("Left-click: open or close the Hunter dashboard.", 0.88, 0.92, 0.87)
        GameTooltip:AddLine("Right-click: open Gear & BiS and refresh the scan.", 0.88, 0.92, 0.87)
        GameTooltip:AddLine("Drag to reposition around the minimap.", 0.65, 0.74, 0.69)
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", function()
        if GameTooltip then
            GameTooltip:Hide()
        end
    end)
    if Minimap.HookScript then
        SafeCall(Minimap.HookScript, Minimap, "OnSizeChanged", Position)
    end
end

function ns.UpdateMinimap()
    local db = DB()
    if not db then
        return
    end
    if not Shown() then
        if button then
            button:Hide()
        end
        return
    end
    if not Minimap then
        return
    end
    Create()
    if button then
        Position()
        button:Show()
    end
end

function ns.ResetMinimap()
    local db = DB()
    if not db then
        return
    end
    db.minimapAngle = DEFAULT_ANGLE
    db.minimap = true
    db.buttonShown = true
    ns.UpdateMinimap()
end

function ns.SetMinimapShown(shown)
    local db = DB()
    if not db then
        return
    end
    db.minimap = shown and true or false
    db.buttonShown = db.minimap
    ns.UpdateMinimap()
end

function ns.HandleMinimapCommand(rest)
    rest = string.lower(rest or "")
    if rest == "reset" then
        ns.ResetMinimap()
        ns.Print("Minimap button reset to the default rim position.")
    elseif rest == "show" or rest == "on" then
        ns.SetMinimapShown(true)
        ns.Print("Minimap button shown.")
    elseif rest == "hide" or rest == "off" then
        ns.SetMinimapShown(false)
        ns.Print("Minimap button hidden.")
    else
        ns.SetMinimapShown(not Shown())
        ns.Print("Minimap button " .. (Shown() and "shown." or "hidden."))
    end
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("UI_SCALE_CHANGED")
events:SetScript("OnEvent", function()
    ns.UpdateMinimap()
end)
