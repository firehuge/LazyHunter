local ADDON_NAME, ns = ...

LazyHunter = ns
ns.ADDON_NAME = ADDON_NAME

local eventFrame = CreateFrame("Frame")
ns.eventFrame = eventFrame

function ns.Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cffc9a227LazyHunter|r: " .. tostring(msg))
end

function ns.CopyDefaults(dst, src)
    for key, value in pairs(src) do
        if dst[key] == nil then
            if type(value) == "table" then
                dst[key] = {}
                ns.CopyDefaults(dst[key], value)
            else
                dst[key] = value
            end
        elseif type(value) == "table" and type(dst[key]) == "table" then
            ns.CopyDefaults(dst[key], value)
        end
    end
end

function ns.SafeCall(fn, ...)
    if type(fn) ~= "function" then
        return nil
    end
    local ok, a, b, c, d, e = pcall(fn, ...)
    if not ok then
        return nil
    end
    return a, b, c, d, e
end

function ns.GetPlayerLevel()
    return UnitLevel("player") or 1
end

function ns.GetPlayerFaction()
    local faction = UnitFactionGroup("player")
    if faction == "Alliance" or faction == "Horde" then
        return faction
    end
    return "Neutral"
end

function ns.GetPlayerClass()
    local localized, classFile = UnitClass("player")
    return localized or "Unknown", classFile or ""
end

function ns.IsHunter()
    local _, classFile = ns.GetPlayerClass()
    return classFile == "HUNTER"
end

function ns.GetPlayerName()
    return UnitName("player") or "Hunter"
end

function ns.GetSpecNote()
    local level = ns.GetPlayerLevel()
    if level < 10 then
        return "Hunter • talents at 10 • tame a pet at 10"
    elseif level < 20 then
        return "Beast Mastery leveling • Aimed Shot at 20"
    elseif level < 25 then
        return "Beast Mastery • Aimed Shot baseline • hawks at 25"
    elseif level < 40 then
        return "Beast Mastery • Summon Hawk • Bestial Wrath at 40"
    elseif level < 60 then
        return "Beast Mastery + Marksmanship • Mail unlocked"
    end
    return "Level 60 • Survival S / Marksmanship A / Beast Mastery A"
end

function ns.GetSelectedBracket()
    local db = LazyHunterDB
    if db and db.autoBracket ~= false then
        return ns.GetBracketForLevel(ns.GetPlayerLevel())
    end
    if db and db.selectedBracket then
        return db.selectedBracket
    end
    return ns.GetBracketForLevel(ns.GetPlayerLevel())
end

function ns.SetSelectedBracket(bracketId, manual)
    LazyHunterDB.selectedBracket = bracketId
    if manual then
        LazyHunterDB.autoBracket = false
    end
    ns.RefreshUI()
end

function ns.UseAutoBracket()
    LazyHunterDB.autoBracket = true
    LazyHunterDB.selectedBracket = ns.GetBracketForLevel(ns.GetPlayerLevel())
    ns.RefreshUI()
end

function ns.ItemNameFromLink(link)
    if not link then
        return nil
    end
    if C_Item and C_Item.GetItemInfo then
        local name = C_Item.GetItemInfo(link)
        if name then
            return name
        end
    end
    return string.match(link, "%[(.-)%]")
end

function ns.RequestItem(item)
    if not item then
        return
    end
    if C_Item and C_Item.RequestLoadItemDataByID and type(item) == "number" then
        ns.SafeCall(C_Item.RequestLoadItemDataByID, item)
    elseif C_Item and C_Item.RequestLoadItemData and type(item) == "string" then
        ns.SafeCall(C_Item.RequestLoadItemData, item)
    end
end

local function OnAddonLoaded(name)
    if name ~= ADDON_NAME then
        return
    end
    LazyHunterDB = LazyHunterDB or {}
    ns.CopyDefaults(LazyHunterDB, ns.DEFAULTS)
    ns.CreateUI()
    ns.RegisterSlash()
    if LazyHunterDB.shown then
        ns.ShowDashboard()
    else
        ns.HideDashboard()
    end
    ns.RefreshButton()
    if ns.UpdateMinimap then
        ns.UpdateMinimap()
    end
end

local function OnLogin()
    if not LazyHunterDB then
        return
    end
    if LazyHunterDB.autoBracket ~= false then
        LazyHunterDB.selectedBracket = ns.GetBracketForLevel(ns.GetPlayerLevel())
    end
    ns.RefreshButton()
    ns.RefreshUI()
    if ns.IsHunter() then
        ns.Print("Ready. Type /lh or click the minimap button.")
    else
        ns.Print("This companion is built for Hunters. You can still browse the guides.")
    end
end

eventFrame:SetScript("OnEvent", function(_, event, ...)
    if event == "ADDON_LOADED" then
        OnAddonLoaded(...)
    elseif event == "PLAYER_LOGIN" or event == "PLAYER_ENTERING_WORLD" then
        OnLogin()
    elseif event == "PLAYER_LEVEL_UP" then
        if LazyHunterDB and LazyHunterDB.autoBracket ~= false then
            LazyHunterDB.selectedBracket = ns.GetBracketForLevel(ns.GetPlayerLevel())
        end
        ns.RefreshUI()
    elseif event == "PLAYER_EQUIPMENT_CHANGED"
        or event == "BAG_UPDATE_DELAYED"
        or event == "UNIT_INVENTORY_CHANGED"
        or event == "UNIT_PET"
        or event == "PET_BAR_UPDATE"
        or event == "CHARACTER_POINTS_CHANGED"
        or event == "PLAYER_TALENT_UPDATE"
        or event == "GET_ITEM_INFO_RECEIVED"
        or event == "UNIT_HAPPINESS" then
        ns.RefreshUI()
    end
end)

eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:RegisterEvent("PLAYER_LEVEL_UP")
eventFrame:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
eventFrame:RegisterEvent("BAG_UPDATE_DELAYED")
eventFrame:RegisterEvent("UNIT_INVENTORY_CHANGED")
eventFrame:RegisterEvent("UNIT_PET")
eventFrame:RegisterEvent("GET_ITEM_INFO_RECEIVED")
pcall(eventFrame.RegisterEvent, eventFrame, "PET_BAR_UPDATE")
pcall(eventFrame.RegisterEvent, eventFrame, "CHARACTER_POINTS_CHANGED")
pcall(eventFrame.RegisterEvent, eventFrame, "PLAYER_TALENT_UPDATE")
pcall(eventFrame.RegisterEvent, eventFrame, "UNIT_HAPPINESS")
