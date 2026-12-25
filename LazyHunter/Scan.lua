local _, ns = ...

local BAG_FIRST = 0
local BAG_LAST = 5

local ARMOR_CLASS = 4
local WEAPON_CLASS = 2
local LEATHER_SUBCLASS = 2
local MAIL_SUBCLASS = 3

local HUNTER_MELEE_SUBCLASS = {
    [0] = true, -- 1H axe
    [1] = true, -- 2H axe
    [4] = true, -- 1H mace? keep broad
    [5] = true,
    [6] = true, -- polearm
    [7] = true, -- 1H sword
    [8] = true, -- 2H sword
    [10] = true, -- staff
    [13] = true, -- fist
    [15] = true, -- dagger
}

local RANGED_SUBCLASS = {
    [2] = true, -- bow
    [3] = true, -- gun
    [18] = true, -- crossbow
}

local function ForEachBagItem(callback)
    if not (C_Container and C_Container.GetContainerNumSlots and C_Container.GetContainerItemInfo) then
        return
    end
    for bag = BAG_FIRST, BAG_LAST do
        local slots = C_Container.GetContainerNumSlots(bag) or 0
        for slot = 1, slots do
            local info = C_Container.GetContainerItemInfo(bag, slot)
            if info and info.itemID then
                callback(bag, slot, info)
            end
        end
    end
end

function ns.ForEachBagItem(callback)
    ForEachBagItem(callback)
end

function ns.GetItemCountByID(itemID)
    if not itemID then
        return 0
    end
    if C_Item and C_Item.GetItemCount then
        return C_Item.GetItemCount(itemID, false, false, false) or 0
    end
    if GetItemCount then
        return GetItemCount(itemID) or 0
    end
    return 0
end

function ns.GetEquippedSlot(invSlot)
    local itemID = GetInventoryItemID("player", invSlot)
    local link = GetInventoryItemLink("player", invSlot)
    if not itemID and not link then
        return nil
    end
    local texture = GetInventoryItemTexture and GetInventoryItemTexture("player", invSlot)
    local name = ns.ItemNameFromLink(link)
    if not name and itemID and C_Item and C_Item.GetItemInfo then
        name = C_Item.GetItemInfo(itemID)
    end
    return {
        id = itemID,
        link = link,
        name = name or (itemID and ("item:" .. itemID) or "Unknown"),
        texture = texture,
    }
end

local function NamesMatch(a, b)
    if not a or not b then
        return false
    end
    return string.lower(a) == string.lower(b)
end

function ns.PlayerHasItem(item)
    if not item then
        return false, false
    end
    local equipped = false
    local owned = false

    for i = 1, #ns.SLOTS do
        local eq = ns.GetEquippedSlot(ns.SLOTS[i].inv)
        if eq then
            if item.id and eq.id == item.id then
                return true, true
            end
            if NamesMatch(eq.name, item.name) then
                return true, true
            end
        end
    end

    if item.id and ns.GetItemCountByID(item.id) > 0 then
        owned = true
    end

    ForEachBagItem(function(_, _, info)
        if owned then
            return
        end
        if item.id and info.itemID == item.id then
            owned = true
            return
        end
        local bagName = info.itemName
        if not bagName and info.hyperlink then
            bagName = ns.ItemNameFromLink(info.hyperlink)
        end
        if NamesMatch(bagName, item.name) then
            owned = true
        end
    end)

    return owned, equipped
end

local function ItemInstant(item)
    if C_Item and C_Item.GetItemInfoInstant then
        return C_Item.GetItemInfoInstant(item)
    end
    return nil
end

local function GetItemDetails(item)
    if C_Item and C_Item.GetItemInfo then
        return C_Item.GetItemInfo(item)
    end
    return nil
end

local function ParseTooltipStats(bag, slot, link)
    local stats = { agi = 0, hit = 0, crit = 0, ap = 0, sta = 0, intel = 0 }
    local data
    if C_TooltipInfo and bag and slot and C_TooltipInfo.GetBagItem then
        data = C_TooltipInfo.GetBagItem(bag, slot)
    elseif C_TooltipInfo and link and C_TooltipInfo.GetHyperlink then
        data = C_TooltipInfo.GetHyperlink(link)
    end
    if not data or not data.lines then
        return stats
    end
    for i = 1, #data.lines do
        local text = data.lines[i] and data.lines[i].leftText
        if text then
            local agi = string.match(text, "%+(%d+) Agility")
            local sta = string.match(text, "%+(%d+) Stamina")
            local intel = string.match(text, "%+(%d+) Intellect")
            local ap = string.match(text, "%+(%d+) Attack Power") or string.match(text, "%+(%d+) Ranged Attack Power")
            local hit = string.match(text, "chance to hit by (%d+)") or string.match(text, "%+(%d+) Hit")
            local crit = string.match(text, "critical strike by (%d+)") or string.match(text, "%+(%d+) Critical")
            if agi then stats.agi = stats.agi + (tonumber(agi) or 0) end
            if sta then stats.sta = stats.sta + (tonumber(sta) or 0) end
            if intel then stats.intel = stats.intel + (tonumber(intel) or 0) end
            if ap then stats.ap = stats.ap + (tonumber(ap) or 0) end
            if hit then stats.hit = stats.hit + (tonumber(hit) or 0) end
            if crit then stats.crit = stats.crit + (tonumber(crit) or 0) end
        end
    end
    return stats
end

local function HunterScore(stats, itemLevel)
    stats = stats or {}
    return (itemLevel or 0) * 2
        + (stats.hit or 0) * 20
        + (stats.agi or 0) * 4
        + (stats.crit or 0) * 12
        + (stats.ap or 0) * 2
        + (stats.intel or 0)
        + (stats.sta or 0) * 0.5
end

local EQUIP_TO_SLOT = {
    INVTYPE_HEAD = "head",
    INVTYPE_NECK = "neck",
    INVTYPE_SHOULDER = "shoulder",
    INVTYPE_CLOAK = "back",
    INVTYPE_CHEST = "chest",
    INVTYPE_ROBE = "chest",
    INVTYPE_WRIST = "wrist",
    INVTYPE_HAND = "hands",
    INVTYPE_WAIST = "waist",
    INVTYPE_LEGS = "legs",
    INVTYPE_FEET = "feet",
    INVTYPE_FINGER = "finger1",
    INVTYPE_TRINKET = "trinket1",
    INVTYPE_2HWEAPON = "melee",
    INVTYPE_WEAPON = "melee",
    INVTYPE_WEAPONMAINHAND = "melee",
    INVTYPE_RANGED = "ranged",
    INVTYPE_RANGEDRIGHT = "ranged",
}

function ns.ScanBagUpgrades()
    local upgrades = {}
    local playerLevel = ns.GetPlayerLevel()
    local knowsMail = ns.KnowsMail()

    ForEachBagItem(function(bag, slot, info)
        local itemID = info.itemID
        local link = info.hyperlink
        ns.RequestItem(itemID)
        local _, _, _, _, _, classID, subclassID = ItemInstant(link or itemID)
        local name, _, _, itemLevel, minLevel, _, _, _, equipLoc = GetItemDetails(link or itemID)
        minLevel = minLevel or 0
        if minLevel > playerLevel then
            return
        end
        local slotKey = EQUIP_TO_SLOT[equipLoc or ""]
        if not slotKey then
            return
        end

        local wearable = false
        if classID == ARMOR_CLASS then
            if subclassID == LEATHER_SUBCLASS then
                wearable = true
            elseif subclassID == MAIL_SUBCLASS and playerLevel >= 40 and knowsMail then
                wearable = true
            elseif subclassID == 0 or subclassID == 1 then
                -- cloaks, necks, rings, trinkets
                wearable = slotKey == "neck" or slotKey == "back" or slotKey == "finger1" or slotKey == "trinket1"
            end
        elseif classID == WEAPON_CLASS then
            if slotKey == "ranged" and RANGED_SUBCLASS[subclassID or -1] then
                wearable = true
            elseif slotKey == "melee" and HUNTER_MELEE_SUBCLASS[subclassID or -1] then
                wearable = true
            end
        end
        if not wearable then
            return
        end

        local invSlot
        for i = 1, #ns.SLOTS do
            if ns.SLOTS[i].key == slotKey or (slotKey == "finger1" and (ns.SLOTS[i].key == "finger1" or ns.SLOTS[i].key == "finger2")) or (slotKey == "trinket1" and (ns.SLOTS[i].key == "trinket1" or ns.SLOTS[i].key == "trinket2")) then
                invSlot = ns.SLOTS[i].inv
                if slotKey ~= "finger1" and slotKey ~= "trinket1" then
                    break
                end
            end
        end

        local bagStats = ParseTooltipStats(bag, slot, link)
        local bagScore = HunterScore(bagStats, itemLevel)

        local compareSlots = { invSlot }
        if slotKey == "finger1" then
            compareSlots = { INVSLOT_FINGER1 or 11, INVSLOT_FINGER2 or 12 }
        elseif slotKey == "trinket1" then
            compareSlots = { INVSLOT_TRINKET1 or 13, INVSLOT_TRINKET2 or 14 }
        end

        local bestEquippedScore = -1
        local comparedName = "Empty"
        for i = 1, #compareSlots do
            local eq = ns.GetEquippedSlot(compareSlots[i])
            if not eq then
                bestEquippedScore = -1
                comparedName = "Empty"
                break
            end
            local _, _, _, eqLevel = GetItemDetails(eq.link or eq.id)
            local eqStats = ParseTooltipStats(nil, nil, eq.link)
            local eqScore = HunterScore(eqStats, eqLevel)
            if bestEquippedScore < 0 or eqScore < bestEquippedScore then
                bestEquippedScore = eqScore
                comparedName = eq.name
            end
        end

        if bagScore > bestEquippedScore + 4 then
            upgrades[#upgrades + 1] = {
                name = name or info.itemName or ("item:" .. tostring(itemID)),
                link = link,
                slot = slotKey,
                itemLevel = itemLevel or 0,
                compared = comparedName,
                score = bagScore,
            }
        end
    end)

    table.sort(upgrades, function(a, b)
        return (a.score or 0) > (b.score or 0)
    end)
    return upgrades
end

function ns.KnowsMail()
    if C_SpellBook and C_SpellBook.IsSpellKnown then
        local known = ns.SafeCall(C_SpellBook.IsSpellKnown, ns.MAIL_SPELL_ID)
        if known then
            return true
        end
    end
    if IsSpellKnown then
        local known = ns.SafeCall(IsSpellKnown, ns.MAIL_SPELL_ID)
        if known then
            return true
        end
    end
    if IsPlayerSpell then
        local known = ns.SafeCall(IsPlayerSpell, ns.MAIL_SPELL_ID)
        if known then
            return true
        end
    end
    return false
end

function ns.GetUnspentTalentPoints()
    if GetUnspentTalentPoints then
        local points = ns.SafeCall(GetUnspentTalentPoints)
        if type(points) == "number" then
            return points
        end
    end
    if UnitCharacterPoints then
        local points = ns.SafeCall(UnitCharacterPoints, "player")
        if type(points) == "number" then
            return points
        end
    end
    return 0
end

function ns.GetEquippedRanged()
    return ns.GetEquippedSlot(INVSLOT_RANGED or 18)
end

function ns.UsesBullets()
    local ranged = ns.GetEquippedRanged()
    if not ranged then
        return false
    end
    local _, _, _, _, _, classID, subclassID = ItemInstant(ranged.link or ranged.id)
    if classID == WEAPON_CLASS and subclassID == 3 then
        return true
    end
    local name = ranged.name or ""
    if string.find(string.lower(name), "rifle") or string.find(string.lower(name), "gun") or string.find(string.lower(name), "cannon") or string.find(string.lower(name), "blunderbuss") then
        return true
    end
    return false
end

function ns.ScanAmmo()
    local useBullets = ns.UsesBullets()
    local level = ns.GetPlayerLevel()
    local recommended = ns.GetAmmoForLevel(level, useBullets)
    local quiver = ns.GetQuiverForLevel(level, useBullets)
    local total = 0
    local recommendedCount = 0
    local outdated = 0
    local list = useBullets and ns.AMMO.bullets or ns.AMMO.arrows

    for i = 1, #list do
        local ammo = list[i]
        local count = ns.GetItemCountByID(ammo.id)
        total = total + count
        if ammo.id == recommended.id then
            recommendedCount = recommendedCount + count
        elseif count > 0 and ammo.req < recommended.req then
            outdated = outdated + count
        end
    end

    -- Also count any bag projectile if IDs did not match Forever remaps.
    if total == 0 then
        ForEachBagItem(function(_, _, info)
            local _, _, _, _, _, classID = ItemInstant(info.itemID)
            if classID == 6 then
                total = total + (info.stackCount or 1)
            end
        end)
    end

    return {
        useBullets = useBullets,
        recommended = recommended,
        quiver = quiver,
        total = total,
        recommendedCount = recommendedCount,
        outdated = outdated,
        low = total < 200,
    }
end

function ns.GetPetStatus()
    local status = {
        hasPet = UnitExists and UnitExists("pet") or false,
        name = nil,
        family = nil,
        level = nil,
        happiness = nil,
        happinessLabel = "Unknown",
        damagePercentage = nil,
        loyalty = nil,
        warning = nil,
    }
    if not status.hasPet then
        status.warning = "No pet active. Tame a beast at level 10 and keep it summoned."
        return status
    end
    status.name = UnitName("pet")
    status.level = UnitLevel("pet")
    if UnitCreatureFamily then
        status.family = UnitCreatureFamily("pet")
    end
    if C_PetInfo and C_PetInfo.GetPetHappiness then
        local happiness, damagePercentage, loyaltyRate = ns.SafeCall(C_PetInfo.GetPetHappiness)
        status.happiness = happiness
        status.damagePercentage = damagePercentage
        status.loyalty = loyaltyRate
        if happiness == 1 then
            status.happinessLabel = "Unhappy"
            status.warning = "Pet is unhappy. Feed it now — unhappy pets deal less damage."
        elseif happiness == 2 then
            status.happinessLabel = "Content"
        elseif happiness == 3 then
            status.happinessLabel = "Happy"
        end
    end
    if C_PetInfo and C_PetInfo.GetPetLoyalty then
        status.loyaltyName = ns.SafeCall(C_PetInfo.GetPetLoyalty)
    end
    return status
end

function ns.BuildChecklist()
    local items = {}
    local level = ns.GetPlayerLevel()
    local ammo = ns.ScanAmmo()
    local pet = ns.GetPetStatus()
    local unspent = ns.GetUnspentTalentPoints()

    local function Add(kind, text)
        items[#items + 1] = { kind = kind, text = text }
    end

    if not ns.IsHunter() then
        Add("warn", "You are not a Hunter. Guides are still visible, but live gear advice is Hunter-focused.")
    end
    if ammo.low then
        Add("warn", "Low ammo: " .. tostring(ammo.total) .. " left. Buy or craft more " .. ammo.recommended.name .. ".")
    end
    if ammo.outdated > 0 and ammo.recommendedCount == 0 then
        Add("warn", "Ammo looks outdated. Switch to " .. ammo.recommended.name .. " for your level.")
    end
    if unspent and unspent > 0 then
        Add("warn", "Unspent talent points: " .. tostring(unspent) .. ". Open the talent pane and spend them.")
    end
    if level >= 40 and not ns.KnowsMail() then
        Add("warn", "Level 40 Mail unlocked — train Mail at your Hunter trainer!")
    end
    if level >= 10 and not pet.hasPet then
        Add("warn", "No pet active. Summon or tame a pet.")
    elseif pet.warning then
        Add("warn", pet.warning)
    end

    for i = 1, #ns.SLOTS do
        local slot = ns.SLOTS[i]
        if slot.key ~= "trinket1" and slot.key ~= "trinket2" then
            local eq = ns.GetEquippedSlot(slot.inv)
            if not eq then
                Add("warn", "Empty gear slot: " .. slot.name .. ".")
            end
        end
    end

    if level >= 20 then
        Add("info", "Remember to buy a weapon scope from Engineering/AH.")
    end
    if level < 40 then
        Add("info", "Leather until 40. Save gold for Mail training and the level 40 mount.")
    end
    if level >= 10 and level < 20 then
        Add("info", "Aimed Shot trains at 20. Until then, Auto Shot + Arcane Shot + pet.")
    end
    if #items == 0 then
        Add("ok", "Checklist looks good. Keep ammo stocked and the pet happy.")
    end
    return items
end

function ns.GetBestRangedForLevel(level, faction)
    local best = nil
    local upcoming = {}
    for i = 1, #ns.RANGED_PROGRESSION do
        local weap = ns.RANGED_PROGRESSION[i]
        local factionOk = (not weap.faction) or weap.faction == faction
        if factionOk then
            if weap.req <= level then
                best = weap
            elseif #upcoming < 2 then
                upcoming[#upcoming + 1] = weap
            end
        end
    end
    return best, upcoming
end
