local _, ns = ...

ns.ADDON_NAME = "LazyHunter"
ns.ADDON_VERSION = "0.2.0"
ns.MAIL_SPELL_ID = 8737
ns.HIT_CAP = 9

ns.BRACKETS = {
    { id = "1-19", label = "1-19", minLevel = 1, maxLevel = 19 },
    { id = "20-29", label = "20-29", minLevel = 20, maxLevel = 29 },
    { id = "30-39", label = "30-39", minLevel = 30, maxLevel = 39 },
    { id = "40-49", label = "40-49", minLevel = 40, maxLevel = 49 },
    { id = "50-59", label = "50-59", minLevel = 50, maxLevel = 59 },
    { id = "60pre", label = "60 Pre-Raid BiS", minLevel = 60, maxLevel = 60 },
    { id = "60raid", label = "60 Raid BiS", minLevel = 60, maxLevel = 60 },
}

ns.SLOTS = {
    { key = "head", name = "Head", inv = INVSLOT_HEAD or 1 },
    { key = "neck", name = "Neck", inv = INVSLOT_NECK or 2 },
    { key = "shoulder", name = "Shoulders", inv = INVSLOT_SHOULDER or 3 },
    { key = "back", name = "Back", inv = INVSLOT_BACK or 15 },
    { key = "chest", name = "Chest", inv = INVSLOT_CHEST or 5 },
    { key = "wrist", name = "Wrist", inv = INVSLOT_WRIST or 9 },
    { key = "hands", name = "Hands", inv = INVSLOT_HAND or 10 },
    { key = "waist", name = "Waist", inv = INVSLOT_WAIST or 6 },
    { key = "legs", name = "Legs", inv = INVSLOT_LEGS or 7 },
    { key = "feet", name = "Feet", inv = INVSLOT_FEET or 8 },
    { key = "finger1", name = "Ring 1", inv = INVSLOT_FINGER1 or 11 },
    { key = "finger2", name = "Ring 2", inv = INVSLOT_FINGER2 or 12 },
    { key = "trinket1", name = "Trinket 1", inv = INVSLOT_TRINKET1 or 13 },
    { key = "trinket2", name = "Trinket 2", inv = INVSLOT_TRINKET2 or 14 },
    { key = "melee", name = "Melee", inv = INVSLOT_MAINHAND or 16 },
    { key = "ranged", name = "Ranged", inv = INVSLOT_RANGED or 18 },
}

local function Item(name, req, source, extra)
    extra = extra or {}
    return {
        name = name,
        id = extra.id,
        req = req or 0,
        source = source or "Quest",
        faction = extra.faction,
        note = extra.note,
        alt = extra.alt,
    }
end

-- Leveling and endgame recommendations. Faction-specific picks use alliance/horde tables.
ns.GEAR = {
    ["1-19"] = {
        head = Item("Brawler's Leather Hood", 10, "Craft", { note = "Leatherworking. Any Agility leather helm is fine until then." }),
        neck = Item("Erudite's Amulet", 10, "Quest", { note = "Friend of the Library. Wear any Stamina/Agility neck until you have it." }),
        shoulder = Item("Serpent's Shoulders", 18, "Dungeon", { note = "Lady Anacondra, Wailing Caverns." }),
        back = Item("Glowing Lizardscale Cloak", 18, "Dungeon", { note = "Skum, Wailing Caverns." }),
        chest = {
            alliance = Item("Tunic of Westfall", 18, "Quest", { faction = "Alliance", note = "The Defias Brotherhood, Deadmines." }),
            horde = Item("Panther Armor", 16, "Quest", { faction = "Horde", note = "The Den, The Barrens." }),
            fallback = Item("Trapper's Leather Armor", 15, "Craft", { note = "Leatherworking. Good Agility chest for either faction." }),
        },
        wrist = {
            alliance = Item("Bravo's Armbands", 18, "Quest", { faction = "Alliance", note = "Underground Assault, Deadmines." }),
            horde = Item("Savannah Bracers", 16, "Quest", { faction = "Horde", note = "Returning the Lost Satchel, Ragefire Chasm." }),
            fallback = Item("Wolfskin Bracers", 5, "Quest"),
        },
        hands = Item("Gloves of the Fang", 14, "Dungeon", { note = "Wailing Caverns trash." }),
        waist = Item("Deviate Scale Belt", 18, "Craft", { note = "Leatherworking. Blackened Defias Belt is a strong Deadmines alternative." }),
        legs = Item("Leggings of the Fang", 17, "Dungeon", { note = "Lord Cobrahn, Wailing Caverns. Dark Leather Pants are the crafted fallback." }),
        feet = Item("Footpads of the Fang", 17, "Dungeon", { note = "Lord Serpentis, Wailing Caverns. Feet of the Lynx are a BoE Agility option." }),
        finger1 = Item("Lavishly Jeweled Ring", 15, "Dungeon", { note = "Any Agility or Attack Power ring is an upgrade over an empty slot." }),
        finger2 = Item("First Mate Band", 16, "Dungeon", { note = "Deadmines. Horde: Depleted Ritual Band from Durotar quests." }),
        trinket1 = Item("Lookie's Spyglass", 14, "Quest", { note = "Optional. Empty trinket slots are normal this early." }),
        trinket2 = Item("Minor Recombobulator", 24, "Craft", { note = "Engineering. Skip if you are not an engineer." }),
        melee = {
            alliance = Item("Impaling Harpoon", 18, "Dungeon", { faction = "Alliance", note = "Captain Greenskin, Deadmines. Agility stat-stick." }),
            horde = Item("Crescent Staff", 18, "Quest", { faction = "Horde", note = "Leaders of the Fang." }),
            fallback = Item("Balanced Fighting Stick", 10, "Quest"),
        },
        ranged = Item("Laminated Recurve Bow", 11, "Vendor", { id = 2507, note = "Upgrade from Hornwood Recurve Bow (vendor). Venomstrike at 19 is the real prize." }),
    },
    ["20-29"] = {
        head = Item("Brawler's Leather Helm", 25, "Dungeon", { note = "Blackfathom Deeps, Razorfen Kraul, or The Stockade. Also Leatherworking." }),
        neck = Item("Thermaplugg's Medal of Honor", 29, "Dungeon", { note = "Crowd Pummeler 9-60, Gnomeregan. Keep Erudite's Amulet until then." }),
        shoulder = Item("Dark Leather Shoulders", 23, "Craft", { note = "Leatherworking. Executioner Mantle from The Stockade is a dungeon option." }),
        back = Item("Fenrus' Hide", 22, "Dungeon", { note = "Fenrus the Devourer, Shadowfang Keep." }),
        chest = Item("Dusky Leather Armor", 30, "Craft", { note = "Leatherworking. Keep Tunic of Westfall / Panther Armor until you can wear this." }),
        wrist = Item("Cultist's Armguards", 27, "Quest", { note = "Blackfathom Villainy, Blackfathom Deeps." }),
        hands = Item("Pilferer's Gloves", 23, "Craft", { note = "Leatherworking." }),
        waist = {
            alliance = Item("Belt of Vindication", 27, "Quest", { faction = "Alliance", note = "The Fury Runs Deep, The Stockade." }),
            horde = Item("Skullduggery Belt", 29, "Dungeon", { faction = "Horde", note = "Grubbis, Gnomeregan." }),
            fallback = Item("Deviate Scale Belt", 18, "Craft"),
        },
        legs = Item("Worgpelt Leggings", 21, "Dungeon", { note = "Wolf Master Nandos, Shadowfang Keep. Dusky Leather Leggings are the crafted fallback." }),
        feet = Item("Shapeshifting Sentinel's Strides", 24, "Dungeon", { note = "Agility and Attack Power boots." }),
        finger1 = Item("Band of the Fist", 26, "Quest"),
        finger2 = Item("Lavishly Jeweled Ring", 15, "Dungeon"),
        trinket1 = Item("Minor Recombobulator", 24, "Craft", { note = "Engineering. Otherwise keep any useful on-use trinket." }),
        trinket2 = Item("Gnomish Death Ray", 30, "Craft", { note = "Engineering. Empty is fine while leveling." }),
        melee = Item("Bronze Dory", 20, "Craft", { note = "Blacksmithing Agility polearm. Keep Impaling Harpoon if you already have it." }),
        ranged = Item("Naga Heartpiercer", 21, "Dungeon", { id = 3078, note = "Lady Sarevess, Blackfathom Deeps. Horde: Bow of Plunder from Dangerous! in Hillsbrad." }),
    },
    ["30-39"] = {
        head = Item("Nightscape Headband", 36, "Craft", { note = "Leatherworking. Keep Brawler's Leather Helm until then." }),
        neck = Item("Ghostshard Talisman", 30, "Dungeon", { note = "Scarlet Monastery Graveyard." }),
        shoulder = Item("Nightscape Shoulders", 37, "Craft", { note = "Leatherworking." }),
        back = {
            alliance = Item("Yeti Fur Cloak", 32, "Quest", { faction = "Alliance", note = "Bartolo's Yeti Fur Cloak, Hillsbrad." }),
            horde = Item("Swiftrunner Cape", 32, "Quest", { faction = "Horde", note = "Alliance Relations, Orgrimmar." }),
            fallback = Item("Explorer's League Dustcover", 31, "Quest"),
        },
        chest = Item("Quillward Harness", 34, "Dungeon", { note = "Razorfen Downs. Nightscape Tunic is the Leatherworking pick at 36." }),
        wrist = Item("Branded Leather Bracers", 37, "Dungeon", { note = "High Inquisitor Fairbanks, Scarlet Monastery Cathedral." }),
        hands = Item("Stalker's Leather Gloves", 35, "Craft", { note = "Leatherworking." }),
        waist = Item("Kolkar Hunter's Belt", 35, "Quest", { note = "Khan Hratha, Desolace." }),
        legs = Item("Triprunner Dungarees", 35, "Quest", { note = "Rig Wars / The Grand Betrayal, Gnomeregan." }),
        feet = {
            alliance = Item("Excelsior Boots", 35, "Quest", { faction = "Alliance", note = "Excelsior, Stranglethorn Vale." }),
            horde = Item("Worn Running Boots", 37, "Dungeon", { faction = "Horde", note = "Eric \"The Swift\", Uldaman." }),
            fallback = Item("Worn Running Boots", 37, "Dungeon"),
        },
        finger1 = Item("Ironspine's Eye", 30, "Dungeon", { note = "Scarlet Monastery Graveyard." }),
        finger2 = Item("Mark of Kern", 31, "Dungeon", { note = "Scarlet Monastery Graveyard." }),
        trinket1 = Item("Gnomish Death Ray", 30, "Craft", { note = "Engineering burst. Skip if you are not an engineer." }),
        trinket2 = Item("Minor Recombobulator", 24, "Craft"),
        melee = Item("Steel Spear", 32, "Craft", { note = "Blacksmithing Agility polearm. Felbough Arm is a later world upgrade." }),
        ranged = Item("Master Hunter's Bow", 28, "Quest", { id = 17686, note = "Big Game Hunter, Stranglethorn Vale. Quillshooter is a rare world-drop alternative." }),
    },
    ["40-49"] = {
        head = Item("Bloomsprout Headpiece", 46, "Dungeon", { note = "Meshlok the Harvester, Maraudon. Mail unlocks at 40 — train Mail first." }),
        neck = Item("Ghostshard Talisman", 30, "Dungeon", { note = "Keep this until a later Attack Power neck drops." }),
        shoulder = Item("Phytoskin Spaulders", 46, "Dungeon", { note = "Maraudon. Agility leather still beats weak mail." }),
        back = Item("Blackveil Cape", 48, "Dungeon", { note = "Blackrock Depths." }),
        chest = Item("Fungus Shroud Armor", 46, "Dungeon", { note = "Maraudon. High Agility leather; mail is for armor and pet scaling." }),
        wrist = Item("Bracers of the Stone Princess", 49, "Dungeon", { note = "Maraudon. Mail wrists with Attack Power." }),
        hands = Item("Dragonscale Gauntlets", 40, "Craft", { note = "Leatherworking mail gloves. Train Mail at 40." }),
        waist = Item("Kolkar Hunter's Belt", 35, "Quest", { note = "Keep Agility leather until Marksman's Girdle later." }),
        legs = Item("Infernal Trickster Leggings", 45, "Dungeon", { note = "Lord Vyletongue, Maraudon." }),
        feet = Item("Albino Crocscale Boots", 48, "Dungeon", { note = "Maraudon." }),
        finger1 = Item("Blackstone Ring", 49, "Dungeon", { note = "Princess Theradras, Maraudon." }),
        finger2 = Item("Mindseye Circle", 41, "Dungeon", { note = "Sunken Temple." }),
        trinket1 = Item("Hand of Justice", 48, "Dungeon", { note = "Emperor Dagran Thaurissan, Blackrock Depths. Rare, but excellent." }),
        trinket2 = Item("Blackhand's Breadth", 55, "Quest", { note = "Upper Blackrock Spire. Grab it as soon as you can run UBRS." }),
        melee = Item("Grimlok's Charge", 42, "Dungeon", { note = "Grimlok, Uldaman. Agility polearm stat-stick." }),
        ranged = Item("Verdant Keeper's Aim", 46, "Quest", { id = 17753, note = "Corruption of Earth and Seed, Maraudon. Horde: Highland Bow from The Hinterlands." }),
    },
    ["50-59"] = {
        head = Item("Black Dragonscale Helm", 56, "Craft", { note = "Leatherworking. Beaststalker's Cap from Scholomance is the dungeon alternative." }),
        neck = Item("Imperial Jewel", 55, "Dungeon", { note = "Blackrock Depths." }),
        shoulder = Item("Shadowcraft Spaulders", 55, "Dungeon", { note = "Cannon Master Willey, Stratholme." }),
        back = Item("Cape of the Black Baron", 58, "Dungeon", { note = "Baron Rivendare, Stratholme." }),
        chest = Item("Dawn Armor", 56, "Craft", { note = "Leatherworking. Hit and Crit on a huge Agility chest." }),
        wrist = Item("Bracers of the Eclipse", 57, "Dungeon", { note = "Dire Maul West." }),
        hands = Item("Devilsaur Gauntlets", 53, "Craft", { note = "Tribal Leatherworking. Buy them if you do not craft." }),
        waist = Item("Marksman's Girdle", 56, "Dungeon", { note = "Urok Doomhowl, Lower Blackrock Spire." }),
        legs = Item("Devilsaur Leggings", 55, "Craft", { note = "Tribal Leatherworking." }),
        feet = Item("Windreaver Greaves", 56, "Dungeon", { note = "Kirtonos the Herald, Scholomance." }),
        finger1 = Item("Tarnished Elven Ring", 56, "Dungeon", { note = "Dire Maul North tribute." }),
        finger2 = Item("Magma Forged Band", 52, "Dungeon", { note = "Blackrock Depths." }),
        trinket1 = Item("Blackhand's Breadth", 55, "Quest", { note = "General Drakkisath's Demise / For The Horde!, Upper Blackrock Spire." }),
        trinket2 = Item("Heart of Wyrmthalak", 55, "Dungeon", { note = "Overlord Wyrmthalak, Lower Blackrock Spire." }),
        melee = Item("Beastslayer's Trident", 55, "Quest", { note = "Mapping the Way Forward / The Dark Crystal, The Shaper's Terrace." }),
        ranged = Item("Blackcrow", 55, "Dungeon", { id = 12651, note = "Shadow Hunter Vosh'gajin, Lower Blackrock Spire. Bloodseeker from Alterac Valley is the PvP alternative." }),
    },
    ["60pre"] = {
        head = Item("Black Dragonscale Helm", 56, "Craft", { note = "Leatherworking 300." }),
        neck = Item("Mark of Fordring", 60, "Quest", { note = "In Dreams, Tirion Fordring." }),
        shoulder = Item("Shadowcraft Spaulders", 55, "Dungeon", { note = "Cannon Master Willey, Stratholme." }),
        back = Item("Cape of the Black Baron", 58, "Dungeon", { note = "Baron Rivendare, Stratholme." }),
        chest = Item("Dawn Armor", 56, "Craft", { note = "Leatherworking 300." }),
        wrist = Item("Beastmaster's Bindings", 60, "Quest", { note = "Tier 0.5, Deliana (Ironforge) or Mokvar (Orgrimmar)." }),
        hands = Item("Devilsaur Gauntlets", 53, "Craft", { note = "Tribal Leatherworking. 2-piece Devilsaur gives Hit." }),
        waist = Item("Marksman's Girdle", 56, "Dungeon", { note = "Urok Doomhowl, Lower Blackrock Spire." }),
        legs = Item("Devilsaur Leggings", 55, "Craft", { note = "Tribal Leatherworking." }),
        feet = Item("Beastmaster's Treads", 60, "Quest", { note = "Tier 0.5. Windreaver Greaves are the dungeon fallback." }),
        finger1 = Item("Don Julio's Band", 60, "Quest", { note = "Exalted with Stormpike Guard or Frostwolf Clan." }),
        finger2 = Item("Cutthroat's Signet", 60, "Vendor", { note = "Pix Xizzix, Booty Bay. Tarnished Undermine Real." }),
        trinket1 = Item("Blackhand's Breadth", 55, "Quest", { note = "Upper Blackrock Spire." }),
        trinket2 = Item("Heart of Wyrmthalak", 55, "Dungeon", { note = "Overlord Wyrmthalak, Lower Blackrock Spire." }),
        melee = Item("Beastslayer's Trident", 55, "Quest", { note = "The Shaper's Terrace. Legionite Glaive is the crafted alternative." }),
        ranged = Item("Carapace Spine Crossbow", 57, "Dungeon", { id = 18738, note = "Pre-Raid BiS options: Carapace Spine Crossbow, Blackcrow, Ancient Bone Bow, Dwarven Hand Cannon." }),
    },
    ["60raid"] = {
        head = Item("Giantstalker's Helmet", 60, "Dungeon", { id = 16846, note = "Molten Core tier helm." }),
        neck = Item("Onyxia Tooth Pendant", 60, "Quest", { id = 18404, note = "Head of Onyxia." }),
        shoulder = Item("Giantstalker's Epaulets", 60, "Dungeon", { id = 16848, note = "Molten Core." }),
        back = Item("Cloak of the Shrouded Mists", 60, "Dungeon", { id = 17102, note = "Molten Core." }),
        chest = Item("Giantstalker's Breastplate", 60, "Dungeon", { id = 16845, note = "Molten Core." }),
        wrist = Item("Giantstalker's Bracers", 60, "Dungeon", { id = 16850, note = "Molten Core." }),
        hands = Item("Giantstalker's Gloves", 60, "Dungeon", { id = 16852, note = "Molten Core." }),
        waist = Item("Giantstalker's Belt", 60, "Dungeon", { id = 16851, note = "Molten Core." }),
        legs = Item("Giantstalker's Leggings", 60, "Dungeon", { id = 16847, note = "Molten Core." }),
        feet = Item("Giantstalker's Boots", 60, "Dungeon", { id = 16849, note = "Molten Core." }),
        finger1 = Item("Quick Strike Ring", 60, "Dungeon", { id = 18821, note = "Molten Core." }),
        finger2 = Item("Master Dragonslayer's Ring", 60, "Quest", { id = 19384, note = "Onyxia quest reward alternative: Painweaver Band." }),
        trinket1 = Item("Drake Fang Talisman", 60, "Dungeon", { id = 19406, note = "Onyxia." }),
        trinket2 = Item("Blackhand's Breadth", 55, "Quest", { note = "Still excellent in early raids." }),
        melee = Item("Lok'delar, Stave of the Ancient Keepers", 60, "Quest", { id = 18715, note = "Hunter epic quest. Pairs with Rhok'delar." }),
        ranged = Item("Rhok'delar, Longbow of the Ancient Keepers", 60, "Quest", { id = 18713, note = "Hunter epic bow. Ancient Petrified Leaf from Molten Core, then Onyxia sinew." }),
    },
}

ns.PRE_RAID_BIS = ns.GEAR["60pre"]
ns.RAID_BIS = ns.GEAR["60raid"]

ns.RANGED_PROGRESSION = {
    { name = "Hornwood Recurve Bow", id = 2506, req = 3, source = "Vendor", note = "Starter vendor bow." },
    { name = "Laminated Recurve Bow", id = 2507, req = 11, source = "Vendor", note = "Cheap vendor upgrade." },
    { name = "Venomstrike", id = 6469, req = 19, source = "Dungeon", note = "Lord Serpentis, Wailing Caverns." },
    { name = "Bow of Plunder", id = 3742, req = 18, source = "Quest", faction = "Horde", note = "Dangerous!, Hillsbrad Foothills." },
    { name = "Naga Heartpiercer", id = 3078, req = 21, source = "Dungeon", note = "Lady Sarevess, Blackfathom Deeps." },
    { name = "Raptor's End", id = 3493, req = 22, source = "Quest", faction = "Alliance", note = "Ormer's Revenge, Wetlands." },
    { name = "Sturdy Recurve", id = 11306, req = 27, source = "Vendor", note = "City bow vendors." },
    { name = "Quillshooter", id = 10567, req = 33, source = "AH", note = "Rare world drop. Check the Auction House." },
    { name = "Master Hunter's Bow", id = 17686, req = 28, source = "Quest", note = "Big Game Hunter, Stranglethorn Vale." },
    { name = "Mithril Heavy-bore Rifle", id = 10510, req = 39, source = "Craft", note = "Engineering. Needs bullets, not arrows." },
    { name = "Massive Longbow", id = 11307, req = 40, source = "Vendor", note = "City vendor bow for the 40s." },
    { name = "Highland Bow", id = 19114, req = 46, source = "Quest", faction = "Horde", note = "Return to Primal Torntusk, The Hinterlands." },
    { name = "Verdant Keeper's Aim", id = 17753, req = 46, source = "Quest", note = "Maraudon quest reward." },
    { name = "Bloodseeker", id = 19107, req = 51, source = "Quest", note = "Alterac Valley quest reward." },
    { name = "Carapace Spine Crossbow", id = 18738, req = 57, source = "Dungeon", note = "Pre-Raid BiS option." },
    { name = "Blackcrow", id = 12651, req = 55, source = "Dungeon", note = "Shadow Hunter Vosh'gajin, Lower Blackrock Spire." },
    { name = "Ancient Bone Bow", id = 18680, req = 56, source = "Dungeon", note = "Pre-Raid BiS option." },
    { name = "Dwarven Hand Cannon", id = 2099, req = 53, source = "AH", note = "World drop / Auction House. Uses bullets." },
    { name = "Rhok'delar, Longbow of the Ancient Keepers", id = 18713, req = 60, source = "Quest", note = "Raid BiS hunter epic bow." },
}

ns.MELEE_PROGRESSION = {
    { bracket = "1-19", name = "Impaling Harpoon", req = 18, source = "Dungeon", faction = "Alliance", note = "Captain Greenskin, Deadmines. Horde: Crescent Staff." },
    { bracket = "1-19", name = "Crescent Staff", req = 18, source = "Quest", faction = "Horde", note = "Leaders of the Fang." },
    { bracket = "20-29", name = "Bronze Dory", req = 20, source = "Craft", note = "Blacksmithing Agility polearm." },
    { bracket = "30-39", name = "Barbarous Blade", id = 18520, req = 35, source = "Dungeon", note = "Agility / Attack Power two-hander." },
    { bracket = "30-39", name = "Steel Spear", req = 32, source = "Craft", note = "Blacksmithing Agility polearm." },
    { bracket = "40-49", name = "Peacemaker", id = 18725, req = 49, source = "Dungeon", note = "Agility stat-stick." },
    { bracket = "40-49", name = "Warmonger", id = 13052, req = 47, source = "Dungeon", note = "Agility / Attack Power two-hander." },
    { bracket = "50-59", name = "Bone Slicing Hatchet", id = 18737, req = 57, source = "Dungeon", note = "Agility melee option. Dual-wield only if you trained it." },
    { bracket = "50-59", name = "Beastslayer's Trident", req = 55, source = "Quest", note = "The Shaper's Terrace. Strong Agility and Hit." },
    { bracket = "60pre", name = "Beastslayer's Trident", req = 55, source = "Quest", note = "Pre-Raid melee pick for Beast Mastery / Marksmanship." },
    { bracket = "60raid", name = "Lok'delar, Stave of the Ancient Keepers", id = 18715, req = 60, source = "Quest", note = "Raid BiS hunter epic staff." },
}

ns.AMMO = {
    arrows = {
        { name = "Rough Arrow", id = 2512, minLevel = 1, maxLevel = 9, req = 1 },
        { name = "Sharp Arrow", id = 2515, minLevel = 10, maxLevel = 24, req = 10 },
        { name = "Razor Arrow", id = 3030, minLevel = 25, maxLevel = 39, req = 25 },
        { name = "Jagged Arrow", id = 11285, minLevel = 40, maxLevel = 51, req = 40 },
        { name = "Thorium Headed Arrow", id = 18042, minLevel = 52, maxLevel = 60, req = 52 },
    },
    bullets = {
        { name = "Light Shot", id = 2516, minLevel = 1, maxLevel = 9, req = 1 },
        { name = "Heavy Shot", id = 2519, minLevel = 10, maxLevel = 24, req = 10 },
        { name = "Solid Shot", id = 3033, minLevel = 25, maxLevel = 39, req = 25 },
        { name = "Accurate Slugs", id = 11284, minLevel = 40, maxLevel = 51, req = 40 },
        { name = "Thorium Shells", id = 15997, minLevel = 52, maxLevel = 60, req = 52 },
    },
    quivers = {
        { name = "Light Quiver", id = 2101, minLevel = 1, kind = "quiver", note = "Starter quiver." },
        { name = "Small Quiver", id = 5439, minLevel = 1, kind = "quiver", note = "Vendor quiver." },
        { name = "Medium Quiver", id = 11362, minLevel = 10, kind = "quiver", note = "Vendor, requires 10." },
        { name = "Hunting Quiver", id = 3573, minLevel = 10, kind = "quiver", note = "Quest quiver." },
        { name = "Heavy Quiver", id = 7371, minLevel = 30, kind = "quiver", note = "Leatherworking or vendor. Requires 30." },
        { name = "Quickdraw Quiver", id = 8217, minLevel = 40, kind = "quiver", note = "Leatherworking. Requires 40." },
        { name = "Ancient Sinew Wrapped Lamina", id = 18714, minLevel = 60, kind = "quiver", note = "Hunter epic quiver from Azuregos sinew." },
        { name = "Small Ammo Pouch", id = 2102, minLevel = 1, kind = "pouch", note = "Starter bullet pouch." },
        { name = "Medium Shot Pouch", id = 11363, minLevel = 10, kind = "pouch", note = "Vendor pouch for guns." },
        { name = "Heavy Leather Ammo Pouch", id = 7372, minLevel = 30, kind = "pouch", note = "Leatherworking pouch for guns." },
    },
}

-- Beast Mastery leveling path requested for Forever 1.60.1.
-- 10-14 Deadly Aspects, 15-16 Focused Fire, 17-18 Improved Revive Pet, 19-20 Pathfinding,
-- then Unleashed Fury / Bestial Swiftness / Summon Hawk at 25, through Bestial Wrath at 40,
-- then Marksmanship.
ns.TALENT_ROADMAP = {
    { level = 10, tree = "Beast Mastery", talent = "Deadly Aspects", rank = "1/5", why = "Auto Shot can surge your ranged attack speed while Aspect of the Hawk is up." },
    { level = 11, tree = "Beast Mastery", talent = "Deadly Aspects", rank = "2/5", why = "Keep stacking the Hawk proc chance." },
    { level = 12, tree = "Beast Mastery", talent = "Deadly Aspects", rank = "3/5", why = "More free haste while you Auto Shot." },
    { level = 13, tree = "Beast Mastery", talent = "Deadly Aspects", rank = "4/5", why = "Almost maxed. Stay in Aspect of the Hawk while fighting." },
    { level = 14, tree = "Beast Mastery", talent = "Deadly Aspects", rank = "5/5", why = "Maxed. This is the best early Beast Mastery talent." },
    { level = 15, tree = "Beast Mastery", talent = "Focused Fire", rank = "1/2", why = "You and your pet both deal more damage while the pet is active." },
    { level = 16, tree = "Beast Mastery", talent = "Focused Fire", rank = "2/2", why = "Finish Focused Fire before utility talents." },
    { level = 17, tree = "Beast Mastery", talent = "Improved Revive Pet", rank = "1/2", why = "Pets die while you learn. Faster revives save corpse runs." },
    { level = 18, tree = "Beast Mastery", talent = "Improved Revive Pet", rank = "2/2", why = "Revive Pet is now much less painful." },
    { level = 19, tree = "Beast Mastery", talent = "Pathfinding", rank = "1/2", why = "Aspect of the Cheetah and Pack get faster. Great before your mount." },
    { level = 20, tree = "Beast Mastery", talent = "Pathfinding", rank = "2/2", why = "Max Pathfinding. Aimed Shot is also trained at 20." },
    { level = 21, tree = "Beast Mastery", talent = "Unleashed Fury", rank = "1/5", why = "Pets and hawks deal more damage." },
    { level = 22, tree = "Beast Mastery", talent = "Unleashed Fury", rank = "2/5", why = "Keep feeding pet and hawk damage." },
    { level = 23, tree = "Beast Mastery", talent = "Unleashed Fury", rank = "3/5", why = "Your pet is your tank and a large share of your damage." },
    { level = 24, tree = "Beast Mastery", talent = "Unleashed Fury", rank = "4/5", why = "One point from max, then Summon Hawk." },
    { level = 25, tree = "Beast Mastery", talent = "Summon Hawk", rank = "1/1", why = "New Forever talent. Up to 2 hawks can be out. Shares a cooldown with Arcane Shot." },
    { level = 26, tree = "Beast Mastery", talent = "Bestial Swiftness", rank = "1/1", why = "Pets move 30% faster and reach the target sooner." },
    { level = 27, tree = "Beast Mastery", talent = "Unleashed Fury", rank = "5/5", why = "Finish Unleashed Fury after the hawk is unlocked." },
    { level = 28, tree = "Beast Mastery", talent = "Ferocity", rank = "1/5", why = "Pets and hawks gain critical strike chance. Your Crit also feeds the pet." },
    { level = 29, tree = "Beast Mastery", talent = "Ferocity", rank = "2/5", why = "More pet crits means more Frenzy later." },
    { level = 30, tree = "Beast Mastery", talent = "Ferocity", rank = "3/5", why = "Feign Death also trains at 30." },
    { level = 31, tree = "Beast Mastery", talent = "Ferocity", rank = "4/5", why = "Keep stacking pet and hawk crit." },
    { level = 32, tree = "Beast Mastery", talent = "Ferocity", rank = "5/5", why = "Max Ferocity." },
    { level = 33, tree = "Beast Mastery", talent = "Intimidation", rank = "1/1", why = "Pet stun. Great interrupt and panic button." },
    { level = 34, tree = "Beast Mastery", talent = "Bestial Discipline", rank = "1/2", why = "Pet Focus regenerates faster, and you keep some mana regen while casting." },
    { level = 35, tree = "Beast Mastery", talent = "Bestial Discipline", rank = "2/2", why = "Finish Bestial Discipline." },
    { level = 36, tree = "Beast Mastery", talent = "Frenzy", rank = "1/5", why = "Pet crits grant a burst of pet attack speed." },
    { level = 37, tree = "Beast Mastery", talent = "Frenzy", rank = "2/5", why = "Frenzy loves Ferocity and your inherited Crit." },
    { level = 38, tree = "Beast Mastery", talent = "Frenzy", rank = "3/5", why = "Keep building toward Bestial Wrath." },
    { level = 39, tree = "Beast Mastery", talent = "Frenzy", rank = "4/5", why = "One more Frenzy point, then the capstone." },
    { level = 40, tree = "Beast Mastery", talent = "Bestial Wrath", rank = "1/1", why = "Bestial Wrath at 40. Pet damage jumps and the pet ignores crowd control. Mail also unlocks." },
    { level = 41, tree = "Marksmanship", talent = "Lethal Attacks", rank = "1/5", why = "Crit helps you and your pet, because pets inherit your higher crit." },
    { level = 42, tree = "Marksmanship", talent = "Lethal Attacks", rank = "2/5", why = "More crit for shots and the pet." },
    { level = 43, tree = "Marksmanship", talent = "Lethal Attacks", rank = "3/5", why = "Stay on Lethal Attacks." },
    { level = 44, tree = "Marksmanship", talent = "Lethal Attacks", rank = "4/5", why = "Almost maxed." },
    { level = 45, tree = "Marksmanship", talent = "Lethal Attacks", rank = "5/5", why = "Max Lethal Attacks." },
    { level = 46, tree = "Marksmanship", talent = "Careful Aim", rank = "1/5", why = "Careful Aim turns Intellect into Attack Power. At 5/5, AP equals 100% of Intellect." },
    { level = 47, tree = "Marksmanship", talent = "Careful Aim", rank = "2/5", why = "Intellect is now a damage stat, not just mana." },
    { level = 48, tree = "Marksmanship", talent = "Careful Aim", rank = "3/5", why = "Keep converting Intellect." },
    { level = 49, tree = "Marksmanship", talent = "Careful Aim", rank = "4/5", why = "One rank left." },
    { level = 50, tree = "Marksmanship", talent = "Careful Aim", rank = "5/5", why = "Max Careful Aim. Stack Intellect on gear when Hit and Agility are covered." },
    { level = 51, tree = "Marksmanship", talent = "Rapid Killing", rank = "1/2", why = "Kills empower your next shot and help Rapid Fire." },
    { level = 52, tree = "Marksmanship", talent = "Rapid Killing", rank = "2/2", why = "Finish Rapid Killing." },
    { level = 53, tree = "Marksmanship", talent = "Efficiency", rank = "1/5", why = "Shots, stings, and melee abilities cost less mana." },
    { level = 54, tree = "Marksmanship", talent = "Efficiency", rank = "2/5", why = "Mana lasts longer between drinks." },
    { level = 55, tree = "Marksmanship", talent = "Efficiency", rank = "3/5", why = "Keep cutting costs." },
    { level = 56, tree = "Marksmanship", talent = "Efficiency", rank = "4/5", why = "Almost maxed." },
    { level = 57, tree = "Marksmanship", talent = "Efficiency", rank = "5/5", why = "Max Efficiency." },
    { level = 58, tree = "Marksmanship", talent = "Mortal Shots", rank = "1/5", why = "Ranged critical strikes hit harder." },
    { level = 59, tree = "Marksmanship", talent = "Mortal Shots", rank = "2/5", why = "More crit damage before the aura." },
    { level = 60, tree = "Marksmanship", talent = "Trueshot Aura", rank = "1/1", why = "Party and raid Ranged Attack Power. Take this at 60." },
}

ns.ROTATIONS = {
    {
        id = "1-19",
        title = "Levels 1-19",
        lines = {
            "Tame a pet at 10. Send the pet first, then shoot.",
            "Hunter's Mark, Serpent Sting, Auto Shot. Arcane Shot when you have spare mana.",
            "Concussive Shot runners. Wing Clip if something reaches you.",
            "Stay outside the 8-yard deadzone. If the mob is on top of you, Feign is not trained yet — kite with Cheetah later, or let the pet tank.",
            "Stand still for about 0.5 seconds so Auto Shot can fire, then move.",
        },
    },
    {
        id = "20-24",
        title = "Levels 20-24 (Aimed Shot)",
        lines = {
            "Aimed Shot is baseline at 20. Open with Aimed Shot, then Auto Shot.",
            "Aimed Shot and Multi-Shot share a cooldown. Arcane Shot does not.",
            "Use Multi-Shot on two or more targets. Use Aimed Shot on a single tough target.",
            "Traps can be placed in combat. Freezing Trap is your extra crowd control.",
            "Keep Aspect of the Hawk up while fighting. Swap to Cheetah only while traveling.",
        },
    },
    {
        id = "25-39",
        title = "Levels 25-39 (Summon Hawk)",
        lines = {
            "Keep two hawks rolling on your kill target. Summon Hawk shares a cooldown with Arcane Shot.",
            "Aimed Shot on cooldown for single targets. Multi-Shot for packs.",
            "Rapid Fire at 26 for elites. Feign Death at 30 if you pull threat.",
            "Place Freezing Trap in combat when a second mob joins.",
            "Feed the pet. Happy pets deal more damage, and happiness still drops at max loyalty.",
        },
    },
    {
        id = "40-59",
        title = "Levels 40-59 (Bestial Wrath)",
        lines = {
            "Bestial Wrath on elites and bosses. Pair it with Rapid Fire when both are ready.",
            "Keep hawks, pet, Hunter's Mark, and Serpent Sting rolling.",
            "Aimed Shot for single target, Multi-Shot for cleave. Do not clip Auto Shot by moving early.",
            "Train Mail at 40. Mail armor also feeds 30% of your Armor to the pet.",
            "Save gold for the level 40 mount and Mail training.",
        },
    },
    {
        id = "60",
        title = "Level 60 Raid",
        lines = {
            "Survival is S tier for melee / Lacerating Strikes weaving.",
            "Marksmanship is A tier around Sniper Shot.",
            "Beast Mastery is A tier with Bestial Wrath and hawks.",
            "Hit to 9% first. Pets inherit your Ranged Hit, so Hit counts twice.",
            "Use Trueshot Aura, keep Aimed Shot / Multi-Shot from colliding, and stand still for Auto Shot.",
        },
    },
}

ns.FOREVER_NOTES = {
    "Aimed Shot is baseline at level 20. You do not need a Marksmanship talent for it.",
    "Multi-Shot shares a cooldown with Aimed Shot. Arcane Shot does not.",
    "Traps can be placed in combat. Freezing Trap is no longer an out-of-combat-only tool.",
    "Auto Shot needs about 0.5 seconds standing still. Stop, shoot, then move.",
    "Pets scale with YOUR gear: 10% of your Attack Power, 30% of your Armor, your Ranged Hit and Expertise, and whichever of your melee or ranged crit is higher.",
    "Pets no longer receive other players' stat buffs. Your gear upgrades the pet too.",
    "Summon Hawk at 25 can keep up to 2 hawks out at once.",
    "Mail armor unlocks at level 40. Wear Leather from 1-39.",
    "You cannot tame beasts above your level. Happiness still drops at max loyalty, so keep feeding.",
}

ns.PET_FAMILIES = {
    { name = "Boar", ability = "Charge", diet = "Meat, Fish, Cheese, Bread, Fungus, Fruit", role = "Best first leveling pet. Charge roots and helps the pet grab the mob." },
    { name = "Cat", ability = "Prowl", diet = "Meat, Fish", role = "High damage. Prowl opener. Great once you are comfortable pulling." },
    { name = "Bird of Prey", ability = "Screech / Mine!", diet = "Meat", role = "Flying pet. Dive movement. Useful utility and solid damage." },
    { name = "Wolf", ability = "Furious Howl", diet = "Meat", role = "Group-friendly Attack Power howl. Easy food while leveling." },
    { name = "Gorilla", ability = "Thunderstomp", diet = "Fungus, Fruit", role = "AoE Thunderstomp. Strong dungeon pet when you can feed fruit/fungus." },
    { name = "Fox", ability = "Trickster's Dance", diet = "Meat", role = "New Forever family. Trickster's Dance adds dodge and attack speed." },
    { name = "Turtle", ability = "Shell Shield", diet = "Fish, Fungus, Fruit", role = "Tanky defensive pet if yours keeps dying." },
    { name = "Wind Serpent", ability = "Lightning Breath", diet = "Fish, Cheese, Bread", role = "Ranged pet damage. Useful when the pet cannot stay in melee." },
}

ns.ALL_PET_FAMILIES = {
    "Bat", "Bear", "Bird of Prey", "Boar", "Carrion Bird", "Cat", "Crab", "Crocolisk",
    "Fox", "Gorilla", "Hyena", "Raptor", "Scorpid", "Spider", "Tallstrider", "Turtle",
    "Wind Serpent", "Wolf",
}

ns.PET_TRAINING = {
    "Growl — pet taunt so the mob hits the pet, not you.",
    "Dash or Dive — pet reaches the target faster.",
    "Bite or Claw — basic pet damage button.",
    "Great Stamina — more pet health.",
    "Natural Armor — more pet armor, and your own Armor also feeds the pet.",
}

ns.STAT_PRIORITY = {
    { stat = "Hit (to 9%)", why = "Misses waste shots and Aimed Shot. Pets inherit your Ranged Hit, so every point of Hit helps you and the pet. Cap is 9%." },
    { stat = "Agility", why = "Agility is Ranged Attack Power and Crit. It is the best all-around Hunter stat after Hit." },
    { stat = "Crit", why = "Crit raises your damage and your pet's damage, because pets inherit whichever of your melee or ranged crit is higher." },
    { stat = "Ranged Attack Power", why = "Direct shot damage. Pets also gain 10% of your Attack Power." },
    { stat = "Intellect", why = "Mana for shots. With Careful Aim, Intellect also becomes Attack Power (100% of Intellect at max rank)." },
    { stat = "Stamina", why = "You live longer. Useful, but damage stats come first while leveling and raiding." },
}

ns.TIPS = {
    "Deadzone: Hunter shots do not work inside about 8 yards. Back up, or Wing Clip and reset range.",
    "Pet Passive: pet stays put. Defensive: pet attacks what attacks you. Assist / Aggressive: pet attacks your target. Use Defensive while learning.",
    "Feign Death plus a combat trap: Feign to drop threat, then Freezing Trap the loose mob.",
    "Aspect of the Hawk while fighting. Aspect of the Cheetah while traveling. Cheetah dazes you if you are hit.",
    "Save gold for the level 40 mount and Mail training. Both are huge upgrades.",
    "Buy a weapon scope from Engineering or the Auction House once you have a serious bow or gun.",
    "Keep at least 200 arrows or bullets. Running dry mid-fight is the classic new-Hunter mistake.",
    "Visit a Hunter trainer every even level for new ranks, and at 10, 20, 30, and 40 for the big unlocks.",
}

ns.RAID_SPECS = {
    "Survival — S tier. Melee weaving with Lacerating Strikes.",
    "Marksmanship — A tier. Sniper Shot from long range.",
    "Beast Mastery — A tier. Bestial Wrath plus up to 2 hawks.",
}

ns.DEFAULTS = {
    shown = false,
    buttonShown = true,
    minimap = true,
    minimapAngle = 200,
    selectedBracket = nil,
    autoBracket = true,
    framePoint = { "CENTER", nil, "CENTER", 0, 40 },
    frameSize = { 760, 540 },
    buttonPoint = { "CENTER", nil, "CENTER", 220, 40 },
    activeTab = "gear",
}

function ns.GetBracketForLevel(level)
    level = tonumber(level) or 1
    if level >= 60 then
        return "60pre"
    elseif level >= 50 then
        return "50-59"
    elseif level >= 40 then
        return "40-49"
    elseif level >= 30 then
        return "30-39"
    elseif level >= 20 then
        return "20-29"
    end
    return "1-19"
end

function ns.GetBracketInfo(bracketId)
    for i = 1, #ns.BRACKETS do
        if ns.BRACKETS[i].id == bracketId then
            return ns.BRACKETS[i]
        end
    end
    return ns.BRACKETS[1]
end

function ns.ResolveGearPick(bracketId, slotKey, faction)
    local bracket = ns.GEAR[bracketId]
    if not bracket then
        return nil
    end
    local entry = bracket[slotKey]
    if not entry then
        return nil
    end
    if entry.name then
        return entry
    end
    if faction == "Horde" and entry.horde then
        return entry.horde
    end
    if faction == "Alliance" and entry.alliance then
        return entry.alliance
    end
    return entry.fallback or entry.alliance or entry.horde
end

function ns.GetNextTalent(level)
    level = tonumber(level) or 1
    if level < 10 then
        return {
            level = 10,
            tree = "Beast Mastery",
            talent = "Deadly Aspects",
            rank = "1/5",
            why = "First talent point arrives at level 10.",
            upcoming = true,
        }
    end
    for i = 1, #ns.TALENT_ROADMAP do
        local row = ns.TALENT_ROADMAP[i]
        if row.level >= level then
            return row
        end
    end
    return ns.TALENT_ROADMAP[#ns.TALENT_ROADMAP]
end

function ns.GetRotationForLevel(level)
    level = tonumber(level) or 1
    if level >= 60 then
        return ns.ROTATIONS[5]
    elseif level >= 40 then
        return ns.ROTATIONS[4]
    elseif level >= 25 then
        return ns.ROTATIONS[3]
    elseif level >= 20 then
        return ns.ROTATIONS[2]
    end
    return ns.ROTATIONS[1]
end

function ns.GetAmmoForLevel(level, useBullets)
    local list = useBullets and ns.AMMO.bullets or ns.AMMO.arrows
    local chosen = list[1]
    for i = 1, #list do
        if level >= list[i].minLevel then
            chosen = list[i]
        end
    end
    return chosen
end

function ns.GetQuiverForLevel(level, useBullets)
    local kind = useBullets and "pouch" or "quiver"
    local chosen = nil
    for i = 1, #ns.AMMO.quivers do
        local bag = ns.AMMO.quivers[i]
        if bag.kind == kind and level >= bag.minLevel then
            chosen = bag
        end
    end
    return chosen
end
