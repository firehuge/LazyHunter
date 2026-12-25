local _, ns = ...

local NAVY = { 0.043, 0.102, 0.169, 0.96 }
local NAVY_SOFT = { 0.06, 0.13, 0.20, 0.96 }
local GOLD = { 0.78, 0.62, 0.28, 1 }
local GOLD_SOFT = { 0.93, 0.82, 0.55, 1 }
local TEAL = { 0.10, 0.22, 0.28, 0.96 }
local TEXT = { 0.86, 0.89, 0.92 }
local MUTED = { 0.62, 0.68, 0.74 }
local GREEN = { 0.40, 0.86, 0.42 }
local RED = { 0.92, 0.32, 0.28 }
local WARN = { 0.95, 0.74, 0.32 }

local ui = {}
ns.ui = ui

local function ApplyBackdrop(frame, bg, border, edgeSize)
    if not frame.SetBackdrop then
        return
    end
    frame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = edgeSize or 1,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    frame:SetBackdropColor(bg[1], bg[2], bg[3], bg[4] or 1)
    frame:SetBackdropBorderColor(border[1], border[2], border[3], border[4] or 1)
end

local function MakeLabel(parent, fontObject, justify)
    local fs = parent:CreateFontString(nil, "OVERLAY", fontObject or "GameFontHighlightSmall")
    fs:SetJustifyH(justify or "LEFT")
    fs:SetJustifyV("TOP")
    return fs
end

local function ColorText(text, color)
    color = color or TEXT
    return string.format("|cff%02x%02x%02x%s|r", math.floor(color[1] * 255), math.floor(color[2] * 255), math.floor(color[3] * 255), text)
end

local function SaveFramePosition()
    if not ui.frame then
        return
    end
    local point, _, relPoint, x, y = ui.frame:GetPoint(1)
    LazyHunterDB.framePoint = { point, nil, relPoint, x, y }
    LazyHunterDB.frameSize = { ui.frame:GetWidth(), ui.frame:GetHeight() }
end

local function RestoreFramePosition()
    local point = LazyHunterDB.framePoint
    ui.frame:ClearAllPoints()
    if point and point[1] then
        ui.frame:SetPoint(point[1], UIParent, point[3] or point[1], point[4] or 0, point[5] or 40)
    else
        ui.frame:SetPoint("CENTER", UIParent, "CENTER", 0, 40)
    end
    local size = LazyHunterDB.frameSize
    if size and size[1] and size[2] then
        ui.frame:SetSize(math.max(640, size[1]), math.max(460, size[2]))
    end
end

local function MakeButton(parent, text, width, height)
    local button = CreateFrame("Button", nil, parent, "BackdropTemplate")
    button:SetSize(width or 90, height or 22)
    ApplyBackdrop(button, TEAL, GOLD, 1)
    local label = MakeLabel(button, "GameFontHighlightSmall", "CENTER")
    label:SetPoint("CENTER")
    label:SetText(text)
    button.label = label
    button:SetScript("OnEnter", function(self)
        ApplyBackdrop(self, { 0.14, 0.28, 0.34, 1 }, GOLD_SOFT, 1)
    end)
    button:SetScript("OnLeave", function(self)
        ApplyBackdrop(self, TEAL, GOLD, 1)
    end)
    return button
end

local function AttachItemClick(frame, getLink)
    frame:EnableMouse(true)
    frame:SetScript("OnEnter", function(self)
        local link = getLink(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        if link then
            GameTooltip:SetHyperlink(link)
        elseif self.tooltipTitle then
            GameTooltip:SetText(self.tooltipTitle, GOLD_SOFT[1], GOLD_SOFT[2], GOLD_SOFT[3])
            if self.tooltipBody then
                GameTooltip:AddLine(self.tooltipBody, 0.85, 0.88, 0.90, true)
            end
        end
        GameTooltip:Show()
    end)
    frame:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    frame:SetScript("OnMouseUp", function(self, button)
        local link = getLink(self)
        if button == "LeftButton" and link and IsModifiedClick and IsModifiedClick("CHATLINK") and ChatEdit_InsertLink then
            ChatEdit_InsertLink(link)
        elseif button == "LeftButton" and link and SetItemRef then
            SetItemRef(link, link, "LeftButton")
        end
    end)
end

local function ClearContent()
    if not ui.content then
        return
    end
    local kids = { ui.content:GetChildren() }
    for i = 1, #kids do
        kids[i]:Hide()
        kids[i]:SetParent(nil)
    end
    local regions = { ui.content:GetRegions() }
    for i = 1, #regions do
        if regions[i].Hide then
            regions[i]:Hide()
        end
    end
    ui.widgets = {}
end

local function AddText(text, y, color, font, width)
    local fs = MakeLabel(ui.content, font or "GameFontHighlightSmall", "LEFT")
    fs:SetPoint("TOPLEFT", 8, y)
    fs:SetWidth(width or (ui.content:GetWidth() - 24))
    fs:SetText(text or "")
    if color then
        fs:SetTextColor(color[1], color[2], color[3])
    end
    local height = fs:GetStringHeight() or 14
    return y - math.max(16, height + 4), fs
end

local function AddHeader(text, y)
    return AddText(text, y, GOLD_SOFT, "GameFontNormal")
end

local function FinishContent(y)
    local height = math.max(ui.scroll:GetHeight() or 360, math.abs(y) + 20)
    ui.content:SetHeight(height)
end

local function ItemLinkOrName(item)
    if not item then
        return "None"
    end
    if item.id then
        ns.RequestItem(item.id)
        if C_Item and C_Item.GetItemInfo then
            local name, link = C_Item.GetItemInfo(item.id)
            if link then
                return link
            end
            if name then
                return name
            end
        end
    end
    return item.name
end

local function BadgeFor(item)
    local owned, equipped = ns.PlayerHasItem(item)
    if equipped then
        return ColorText("[Equipped]", GREEN)
    elseif owned then
        return ColorText("[Owned]", GREEN)
    end
    return ""
end

local function RenderGear()
    local y = -6
    local bracketId = ns.GetSelectedBracket()
    local faction = ns.GetPlayerFaction()
    local info = ns.GetBracketInfo(bracketId)
    y = AddHeader("Gear & BiS  •  " .. (info and info.label or bracketId), y)
    y = AddText("Live equipped gear on the left, bracket recommendation in the middle, and Pre-Raid / Raid BiS notes on the right.", y, MUTED)

    for i = 1, #ns.SLOTS do
        local slot = ns.SLOTS[i]
        local eq = ns.GetEquippedSlot(slot.inv)
        local rec = ns.ResolveGearPick(bracketId, slot.key, faction)
        local pre = ns.ResolveGearPick("60pre", slot.key, faction)
        local raid = ns.ResolveGearPick("60raid", slot.key, faction)

        local row = CreateFrame("Frame", nil, ui.content, "BackdropTemplate")
        row:SetPoint("TOPLEFT", 6, y)
        row:SetSize((ui.content:GetWidth() or 700) - 16, 58)
        ApplyBackdrop(row, NAVY_SOFT, { 0.22, 0.28, 0.34, 1 }, 1)

        local icon = row:CreateTexture(nil, "ARTWORK")
        icon:SetSize(28, 28)
        icon:SetPoint("LEFT", 6, 0)
        icon:SetTexture(eq and eq.texture or "Interface\\Icons\\INV_Misc_QuestionMark")
        icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

        local slotName = MakeLabel(row, "GameFontNormalSmall")
        slotName:SetPoint("TOPLEFT", 40, -6)
        slotName:SetText(slot.name)
        slotName:SetTextColor(GOLD_SOFT[1], GOLD_SOFT[2], GOLD_SOFT[3])

        local equippedText = MakeLabel(row, "GameFontHighlightSmall")
        equippedText:SetPoint("TOPLEFT", 40, -22)
        equippedText:SetWidth(170)
        if eq and eq.link then
            equippedText:SetText("Now: " .. eq.link)
        elseif eq then
            equippedText:SetText("Now: " .. (eq.name or "Equipped"))
        else
            equippedText:SetText("Now: Empty")
            equippedText:SetTextColor(RED[1], RED[2], RED[3])
        end

        local recText = MakeLabel(row, "GameFontHighlightSmall")
        recText:SetPoint("TOPLEFT", 220, -8)
        recText:SetWidth(230)
        if rec then
            local factionNote = rec.faction and (" [" .. rec.faction .. "]") or ""
            recText:SetText(ItemLinkOrName(rec) .. factionNote .. "  " .. BadgeFor(rec) .. "\nReq " .. tostring(rec.req or 0) .. " • " .. (rec.source or "Unknown") .. (rec.note and (" • " .. rec.note) or ""))
        else
            recText:SetText("No recommendation")
        end

        local bisText = MakeLabel(row, "GameFontDisableSmall")
        bisText:SetPoint("TOPLEFT", 456, -8)
        bisText:SetWidth(230)
        local preName = pre and pre.name or "—"
        local raidName = raid and raid.name or "—"
        bisText:SetText("Pre-Raid: " .. preName .. "\nRaid: " .. raidName)

        row.itemLink = eq and eq.link or nil
        AttachItemClick(row, function(self)
            return self.itemLink
        end)
        row.tooltipTitle = slot.name
        row.tooltipBody = rec and ((rec.note or rec.source or "") .. "  Click equipped item to link it.") or nil

        y = y - 62
    end

    y = y - 8
    y = AddHeader("Bag Upgrade Check", y)
    y = AddText("Quick heuristic only: flags Leather/Mail/Ranged/Melee bag items with higher item level or Hunter stats (Agi/Hit/Crit/AP) than what you have equipped.", y, MUTED)
    local upgrades = ns.ScanBagUpgrades()
    if #upgrades == 0 then
        y = AddText("No obvious bag upgrades found.", y, GREEN)
    else
        for i = 1, math.min(#upgrades, 12) do
            local up = upgrades[i]
            local line = (up.link or up.name) .. "  →  " .. (up.slot or "?") .. "  (ilvl " .. tostring(up.itemLevel) .. ", currently " .. (up.compared or "Empty") .. ")"
            y = AddText(line, y, GREEN)
        end
    end
    FinishContent(y)
end

local function RenderWeapons()
    local y = -6
    local level = ns.GetPlayerLevel()
    local faction = ns.GetPlayerFaction()
    local best, upcoming = ns.GetBestRangedForLevel(level, faction)
    y = AddHeader("Weapons & Ammo", y)
    if best then
        y = AddText("Best ranged for your level: " .. best.name .. "  (req " .. best.req .. ", " .. best.source .. ")", y, GREEN)
    end
    if upcoming[1] then
        y = AddText("Next upgrade: " .. upcoming[1].name .. " at level " .. upcoming[1].req .. " — " .. (upcoming[1].note or upcoming[1].source), y, GOLD_SOFT)
    end
    if upcoming[2] then
        y = AddText("Then: " .. upcoming[2].name .. " at level " .. upcoming[2].req .. " — " .. (upcoming[2].note or upcoming[2].source), y, GOLD_SOFT)
    end

    y = y - 4
    y = AddHeader("1-60 Ranged Weapon Progression", y)
    for i = 1, #ns.RANGED_PROGRESSION do
        local weap = ns.RANGED_PROGRESSION[i]
        if (not weap.faction) or weap.faction == faction then
            local owned, equipped = ns.PlayerHasItem(weap)
            local mark = ""
            if equipped then
                mark = "  " .. ColorText("[Equipped]", GREEN)
            elseif owned then
                mark = "  " .. ColorText("[Owned]", GREEN)
            end
            local highlight = best and best.name == weap.name
            local line = string.format("Lv %d  %s  •  %s  •  %s%s", weap.req, weap.name, weap.source, weap.note or "", mark)
            y = AddText(line, y, highlight and GREEN or TEXT)
        end
    end

    y = y - 6
    y = AddHeader("Melee Stat-Stick Progression", y)
    y = AddText("Hunters still want an Agility / Attack Power / Crit melee weapon. Survival can dual-wield later; Beast Mastery and Marksmanship usually carry a 2H stat-stick.", y, MUTED)
    for i = 1, #ns.MELEE_PROGRESSION do
        local weap = ns.MELEE_PROGRESSION[i]
        if (not weap.faction) or weap.faction == faction then
            local owned, equipped = ns.PlayerHasItem(weap)
            local mark = equipped and ColorText(" [Equipped]", GREEN) or (owned and ColorText(" [Owned]", GREEN) or "")
            y = AddText(weap.bracket .. "  •  " .. weap.name .. "  •  " .. weap.source .. "  •  " .. (weap.note or "") .. mark, y, TEXT)
        end
    end

    y = y - 6
    y = AddHeader("Ammo & Quiver Advisor", y)
    local ammo = ns.ScanAmmo()
    local kind = ammo.useBullets and "bullets" or "arrows"
    y = AddText("Your ranged weapon uses " .. kind .. ". Recommended ammo: " .. ammo.recommended.name .. ".", y, TEXT)
    if ammo.quiver then
        y = AddText("Recommended " .. (ammo.useBullets and "ammo pouch" or "quiver") .. ": " .. ammo.quiver.name .. " — " .. (ammo.quiver.note or ""), y, TEXT)
    end
    y = AddText("Ammo in bags: " .. tostring(ammo.total) .. "  •  matching recommended: " .. tostring(ammo.recommendedCount), y, ammo.low and RED or GREEN)
    if ammo.low then
        y = AddText("Warning: ammo is low (under 200). Restock before the next quest hub.", y, RED)
    end
    if ammo.outdated > 0 then
        y = AddText("You still carry " .. tostring(ammo.outdated) .. " outdated shots. Vendor or use them up, then switch.", y, WARN)
    end
    FinishContent(y)
end

local function RenderTalents()
    local y = -6
    local level = ns.GetPlayerLevel()
    local nextPoint = ns.GetNextTalent(level)
    y = AddHeader("Talents & Rotation", y)
    y = AddText("WoW Forever Beast Mastery leveling roadmap. Dual spec opens at 40 if you want Marksmanship for dungeons.", y, MUTED)

    if nextPoint then
        local callout = CreateFrame("Frame", nil, ui.content, "BackdropTemplate")
        callout:SetPoint("TOPLEFT", 6, y)
        callout:SetSize((ui.content:GetWidth() or 700) - 16, 52)
        ApplyBackdrop(callout, { 0.12, 0.18, 0.10, 0.96 }, GREEN, 1)
        local title = MakeLabel(callout, "GameFontNormal")
        title:SetPoint("TOPLEFT", 10, -8)
        title:SetText("Next Point")
        title:SetTextColor(GREEN[1], GREEN[2], GREEN[3])
        local body = MakeLabel(callout, "GameFontHighlightSmall")
        body:SetPoint("TOPLEFT", 10, -26)
        body:SetWidth(callout:GetWidth() - 20)
        if level < 10 then
            body:SetText("No talent points yet. At level 10 take Deadly Aspects 1/5.")
        else
            body:SetText(string.format("Level %d: %s %s (%s) — %s", nextPoint.level, nextPoint.talent, nextPoint.rank, nextPoint.tree, nextPoint.why))
        end
        y = y - 60
    end

    y = AddHeader("Point-by-point roadmap", y)
    for i = 1, #ns.TALENT_ROADMAP do
        local row = ns.TALENT_ROADMAP[i]
        local color = TEXT
        if row.level == level or (level < 10 and row.level == 10) then
            color = GREEN
        elseif row.level < level then
            color = MUTED
        end
        y = AddText(string.format("Lv %d  %s %s  •  %s", row.level, row.talent, row.rank, row.why), y, color)
    end

    y = y - 6
    local rotation = ns.GetRotationForLevel(level)
    y = AddHeader("Rotation  •  " .. rotation.title, y)
    for i = 1, #rotation.lines do
        y = AddText("• " .. rotation.lines[i], y, TEXT)
    end

    y = y - 6
    y = AddHeader("WoW Forever changes", y)
    for i = 1, #ns.FOREVER_NOTES do
        y = AddText("• " .. ns.FOREVER_NOTES[i], y, GOLD_SOFT)
    end

    y = y - 6
    y = AddHeader("Level 60 raid specs", y)
    for i = 1, #ns.RAID_SPECS do
        y = AddText("• " .. ns.RAID_SPECS[i], y, TEXT)
    end
    FinishContent(y)
end

local function RenderPets()
    local y = -6
    local pet = ns.GetPetStatus()
    y = AddHeader("Pet & Checklist", y)
    y = AddHeader("Live Pet Status", y)
    if pet.hasPet then
        y = AddText("Pet: " .. (pet.name or "Unknown") .. "  •  Family: " .. (pet.family or "Unknown") .. "  •  Level " .. tostring(pet.level or "?"), y, TEXT)
        local happyColor = GREEN
        if pet.happinessLabel == "Unhappy" then
            happyColor = RED
        elseif pet.happinessLabel == "Content" then
            happyColor = WARN
        end
        local extra = ""
        if pet.damagePercentage then
            extra = "  •  damage " .. tostring(pet.damagePercentage) .. "%"
        end
        if pet.loyaltyName then
            extra = extra .. "  •  loyalty " .. tostring(pet.loyaltyName)
        end
        y = AddText("Happiness: " .. pet.happinessLabel .. extra, y, happyColor)
    else
        y = AddText(pet.warning or "No pet summoned.", y, RED)
    end

    y = y - 4
    y = AddHeader("Pet Guide for New Hunters", y)
    y = AddText("WoW Forever has 18 pet families, including the new Fox. You cannot tame beasts above your level.", y, MUTED)
    for i = 1, #ns.PET_FAMILIES do
        local fam = ns.PET_FAMILIES[i]
        y = AddText(fam.name .. "  •  " .. fam.ability .. "  •  eats " .. fam.diet, y, GOLD_SOFT)
        y = AddText("    " .. fam.role, y, TEXT)
    end
    y = AddText("All families: " .. table.concat(ns.ALL_PET_FAMILIES, ", "), y, MUTED)

    y = y - 4
    y = AddHeader("Forever pet-scaling rules", y)
    y = AddText("Pets gain 10% of your Attack Power, 30% of your Armor, your Ranged Hit and Expertise, and whichever of your melee or ranged crit is higher. They no longer receive other players' stat buffs.", y, TEXT)
    y = AddText("Happiness still drops at max loyalty. Feed the pet with food it actually eats.", y, TEXT)

    y = y - 4
    y = AddHeader("Pet training priority", y)
    for i = 1, #ns.PET_TRAINING do
        y = AddText(i .. ". " .. ns.PET_TRAINING[i], y, TEXT)
    end

    y = y - 6
    y = AddHeader("Live Hand-Holding Checklist", y)
    local checks = ns.BuildChecklist()
    for i = 1, #checks do
        local row = checks[i]
        local color = TEXT
        if row.kind == "warn" then
            color = WARN
        elseif row.kind == "ok" then
            color = GREEN
        end
        y = AddText("• " .. row.text, y, color)
    end
    FinishContent(y)
end

local function RenderTips()
    local y = -6
    y = AddHeader("Stat Priority & Tips", y)
    y = AddText("WoW Forever Hunter stats, in order. Hit counts double because pets inherit your Ranged Hit.", y, MUTED)
    for i = 1, #ns.STAT_PRIORITY do
        local row = ns.STAT_PRIORITY[i]
        y = AddText(i .. ". " .. row.stat, y, GOLD_SOFT)
        y = AddText("    " .. row.why, y, TEXT)
    end

    y = y - 6
    y = AddHeader("Essential beginner tips", y)
    for i = 1, #ns.TIPS do
        y = AddText("• " .. ns.TIPS[i], y, TEXT)
    end

    y = y - 6
    y = AddHeader("Forever combat reminders", y)
    for i = 1, #ns.FOREVER_NOTES do
        y = AddText("• " .. ns.FOREVER_NOTES[i], y, GOLD_SOFT)
    end
    FinishContent(y)
end

local function RenderActiveTab()
    if not ui.content then
        return
    end
    ClearContent()
    ui.content:SetWidth((ui.scroll:GetWidth() or 700) - 24)
    local tab = LazyHunterDB.activeTab or "gear"
    if tab == "weapons" then
        RenderWeapons()
    elseif tab == "talents" then
        RenderTalents()
    elseif tab == "pets" then
        RenderPets()
    elseif tab == "tips" then
        RenderTips()
    else
        RenderGear()
    end
end

local function UpdateHeader()
    if not ui.headerText then
        return
    end
    local className = ns.GetPlayerClass()
    local faction = ns.GetPlayerFaction()
    local level = ns.GetPlayerLevel()
    ui.headerText:SetText(string.format("%s  •  Level %d %s  •  %s", ns.GetPlayerName(), level, className, faction))
    ui.specText:SetText(ns.GetSpecNote())
    local bracketId = ns.GetSelectedBracket()
    local info = ns.GetBracketInfo(bracketId)
    local auto = LazyHunterDB.autoBracket ~= false
    ui.bracketText:SetText((auto and "Auto bracket: " or "Viewing: ") .. (info and info.label or bracketId))
end

local function HighlightTabs()
    local active = LazyHunterDB.activeTab or "gear"
    for key, button in pairs(ui.tabs or {}) do
        if key == active then
            ApplyBackdrop(button, { 0.18, 0.16, 0.08, 1 }, GOLD_SOFT, 1)
            button.label:SetTextColor(GOLD_SOFT[1], GOLD_SOFT[2], GOLD_SOFT[3])
        else
            ApplyBackdrop(button, TEAL, GOLD, 1)
            button.label:SetTextColor(1, 1, 1)
        end
    end
end

function ns.RefreshUI()
    if not LazyHunterDB then
        return
    end
    if ui.frame and ui.frame:IsShown() then
        UpdateHeader()
        HighlightTabs()
        RenderActiveTab()
    end
    ns.RefreshButton()
end

function ns.ShowDashboard()
    ns.CreateUI()
    RestoreFramePosition()
    ui.frame:Show()
    LazyHunterDB.shown = true
    ns.RefreshUI()
end

function ns.HideDashboard()
    if ui.frame then
        ui.frame:Hide()
    end
    if LazyHunterDB then
        LazyHunterDB.shown = false
    end
end

function ns.ToggleDashboard()
    if ui.frame and ui.frame:IsShown() then
        ns.HideDashboard()
    else
        ns.ShowDashboard()
    end
end

function ns.RefreshButton()
    if ns.UpdateMinimap then
        ns.UpdateMinimap()
    end
end

function ns.ResetUI()
    LazyHunterDB.framePoint = { "CENTER", nil, "CENTER", 0, 40 }
    LazyHunterDB.frameSize = { 760, 540 }
    LazyHunterDB.autoBracket = true
    LazyHunterDB.selectedBracket = ns.GetBracketForLevel(ns.GetPlayerLevel())
    LazyHunterDB.activeTab = "gear"
    LazyHunterDB.shown = true
    LazyHunterDB.buttonShown = true
    LazyHunterDB.minimap = true
    if ui.frame then
        RestoreFramePosition()
        ui.frame:SetSize(760, 540)
    end
    if ns.ResetMinimap then
        ns.ResetMinimap()
    end
    ns.ShowDashboard()
    ns.Print("Dashboard position, size, and bracket view reset.")
end

local function CreateBracketButtons(parent)
    ui.bracketButtons = {}
    local x = 10
    for i = 1, #ns.BRACKETS do
        local info = ns.BRACKETS[i]
        local width = (info.id == "60pre" or info.id == "60raid") and 108 or 52
        local button = MakeButton(parent, info.label, width, 20)
        button:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -78)
        button:SetScript("OnClick", function()
            ns.SetSelectedBracket(info.id, true)
        end)
        ui.bracketButtons[info.id] = button
        x = x + width + 4
    end
    local auto = MakeButton(parent, "Auto", 48, 20)
    auto:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -78)
    auto:SetScript("OnClick", function()
        ns.UseAutoBracket()
    end)
    ui.autoButton = auto
end

function ns.CreateUI()
    if ui.frame then
        return
    end

    local frame = CreateFrame("Frame", "LazyHunterDashboard", UIParent, "BackdropTemplate")
    frame:SetSize(760, 540)
    frame:SetFrameStrata("MEDIUM")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:SetResizable(true)
    if frame.SetResizeBounds then
        frame:SetResizeBounds(640, 460, 1100, 800)
    elseif frame.SetMinResize then
        frame:SetMinResize(640, 460)
        frame:SetMaxResize(1100, 800)
    end
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        SaveFramePosition()
        ns.RefreshUI()
    end)
    ApplyBackdrop(frame, NAVY, GOLD, 2)
    frame:Hide()
    ui.frame = frame

    local title = MakeLabel(frame, "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 14, -10)
    title:SetText("LazyHunter")
    title:SetTextColor(GOLD_SOFT[1], GOLD_SOFT[2], GOLD_SOFT[3])

    local close = CreateFrame("Button", nil, frame)
    close:SetSize(16, 16)
    close:SetPoint("TOPRIGHT", -8, -8)
    local closeText = MakeLabel(close, "GameFontNormal", "CENTER")
    closeText:SetPoint("CENTER")
    closeText:SetText("×")
    closeText:SetTextColor(RED[1], RED[2], RED[3])
    close:SetScript("OnClick", function()
        ns.HideDashboard()
    end)

    ui.headerText = MakeLabel(frame, "GameFontHighlight")
    ui.headerText:SetPoint("TOPLEFT", 14, -34)
    ui.headerText:SetPoint("RIGHT", frame, "RIGHT", -14, 0)

    ui.specText = MakeLabel(frame, "GameFontHighlightSmall")
    ui.specText:SetPoint("TOPLEFT", 14, -52)
    ui.specText:SetTextColor(MUTED[1], MUTED[2], MUTED[3])

    ui.bracketText = MakeLabel(frame, "GameFontNormalSmall")
    ui.bracketText:SetPoint("TOPRIGHT", -28, -52)
    ui.bracketText:SetTextColor(GOLD_SOFT[1], GOLD_SOFT[2], GOLD_SOFT[3])

    CreateBracketButtons(frame)

    local tabBar = CreateFrame("Frame", nil, frame)
    tabBar:SetPoint("TOPLEFT", 10, -104)
    tabBar:SetPoint("TOPRIGHT", -10, -104)
    tabBar:SetHeight(24)
    ui.tabs = {}
    local tabs = {
        { key = "gear", label = "Gear & BiS" },
        { key = "weapons", label = "Weapons & Ammo" },
        { key = "talents", label = "Talents & Rotation" },
        { key = "pets", label = "Pet & Checklist" },
        { key = "tips", label = "Stat Priority & Tips" },
    }
    for i = 1, #tabs do
        local info = tabs[i]
        local button = MakeButton(tabBar, info.label, 140, 22)
        button:SetPoint("LEFT", tabBar, "LEFT", (i - 1) * 146, 0)
        button:SetScript("OnClick", function()
            LazyHunterDB.activeTab = info.key
            ns.RefreshUI()
        end)
        ui.tabs[info.key] = button
    end

    local scroll = CreateFrame("ScrollFrame", "LazyHunterScroll", frame, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 10, -134)
    scroll:SetPoint("BOTTOMRIGHT", -28, 28)
    ui.scroll = scroll

    local content = CreateFrame("Frame", "LazyHunterScrollChild", scroll)
    content:SetSize(700, 400)
    scroll:SetScrollChild(content)
    ui.content = content
    ui.widgets = {}

    local grip = CreateFrame("Button", nil, frame)
    grip:SetSize(16, 16)
    grip:SetPoint("BOTTOMRIGHT", -4, 4)
    grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    grip:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
    grip:SetScript("OnMouseDown", function()
        frame:StartSizing("BOTTOMRIGHT")
    end)
    grip:SetScript("OnMouseUp", function()
        frame:StopMovingOrSizing()
        SaveFramePosition()
        ns.RefreshUI()
    end)

    RestoreFramePosition()
end
