# LazyHunter

Friendly new-player Hunter companion for **World of Warcraft: Forever** (1.60.1, Interface 16001).

LazyHunter watches your level, faction, equipped gear, bags, ammo, talents, and pet, then shows the next useful upgrade instead of a wall of endgame lists.

## Commands

| Command | What it does |
| --- | --- |
| `/lh`, `/lazyhunter` | Show or hide the dashboard |
| `/lh show` | Open the dashboard |
| `/lh hide` | Close the dashboard |
| `/lh auto` | Follow your current level bracket again |
| `/lh button` | Show or hide the circular minimap button |
| `/lh minimap` | Show or hide the minimap button |
| `/lh minimap reset` | Restore the default minimap rim position |
| `/lh reset` | Reset position, size, and bracket view |
| `/lh help` | Show command help |

The circular minimap button sits on the minimap rim. Left-click opens or closes the dashboard. Right-click opens **Gear & BiS** and refreshes the scan. Drag the button around the rim to reposition it. The dashboard is also draggable and resizable. Position, size, and minimap angle are saved in `LazyHunterDB`.

## What the dashboard shows

The header shows your name, level, faction, and a short spec note. It auto-selects your current bracket (`1-19`, `20-29`, `30-39`, `40-49`, `50-59`, `60 Pre-Raid BiS`, `60 Raid BiS`). You can click any bracket to inspect it early.

### Gear & BiS

Every slot from Head through Ranged shows:

- what you have equipped now
- the recommendation for the selected bracket, with source and a green `[Owned]` / `[Equipped]` badge
- the Level 60 Pre-Raid and Molten Core / Onyxia Raid BiS note

**Bag Upgrade Check** scans your bags with `C_Container` and flags Leather, Mail, Ranged, or Melee items that look stronger than what you are wearing. It is a quick item-level and Hunter-stat heuristic, not a full sim.

### Weapons & Ammo

- 1–60 ranged progression, including Venomstrike, Master Hunter's Bow, Verdant Keeper's Aim, Bloodseeker, Pre-Raid BiS bows/guns, and Rhok'delar
- the best weapon for your level plus the next two upgrades
- melee stat-stick picks by bracket
- quiver / ammo pouch advice and Rough → Thorium ammo
- live ammo count, with warnings under 200 or when ammo looks outdated

### Talents & Rotation

Beast Mastery leveling path for Forever:

Deadly Aspects → Focused Fire → Improved Revive Pet → Pathfinding → Unleashed Fury / Bestial Swiftness → **Summon Hawk at 25** → Ferocity → Intimidation → Bestial Discipline → Frenzy → **Bestial Wrath at 40** → Marksmanship (Lethal Attacks, Careful Aim, Rapid Killing, Efficiency, Mortal Shots, Trueshot Aura)

The **Next Point** callout follows `UnitLevel("player")`. Rotation notes cover Aimed Shot at 20, the Aimed Shot / Multi-Shot shared cooldown, in-combat traps, and the 0.5 second Auto Shot stand-still.

Level 60 raid specs: Survival (S, Lacerating Strikes), Marksmanship (A, Sniper Shot), Beast Mastery (A, Bestial Wrath + hawks).

### Pet & Checklist

- live pet name, family, level, and happiness through `C_PetInfo.GetPetHappiness` when the client exposes it
- leveling families: Boar, Cat, Bird of Prey, Wolf, Gorilla, Fox, plus Turtle and Wind Serpent
- Forever pet scaling: 10% of your AP, 30% of your Armor, your Ranged Hit and Expertise, and your higher crit
- training priority: Growl → Dash/Dive → Bite/Claw → Great Stamina → Natural Armor
- live reminders for low ammo, unspent talents, Mail at 40, missing pet, empty slots, and weapon scopes

### Stat Priority & Tips

Hit to 9% → Agility → Crit → Ranged AP → Intellect → Stamina, with plain-English reasons for you and your pet. Also covers the deadzone, pet Passive/Defensive/Assist, Feign Death + combat traps, Hawk vs Cheetah, and saving gold for the level 40 mount and Mail.

## Forever APIs

LazyHunter uses modern Forever / Mainline APIs only: `C_Container`, `C_Item`, `C_Spell` / `C_SpellBook`, `C_PetInfo`, `BackdropTemplate`, `GetInventoryItemLink`, `GetInventoryItemID`, `UnitLevel("player")`, `UnitFactionGroup("player")`, and `UnitClass("player")`. It never uses protected combat actions.

## Install with WowUp (Auto-Updates)

1. Install [WowUp](https://wowup.io/) and select **World of Warcraft: Forever** in the game-version dropdown.
2. Open **Get Addons** and click **Install from URL**.
3. Paste the **GitHub repository URL**:

```text
https://github.com/firehuge/LazyHunter
```

4. Click **Import**, then **Install**.

Paste the repository URL exactly as shown, **not** a direct `.zip` download link. A repository URL makes WowUp use its **GitHub** provider, which checks this repo's GitHub Releases and offers updates automatically whenever a new `LazyHunter-<version>-forever.zip` release is published. A direct `.zip` link makes WowUp use its **Zip** provider, which never auto-updates.

Each release attaches one asset, `LazyHunter-<version>-forever.zip`, with the `LazyHunter/` folder at the root of the zip (same layout as AgarthaHall's releases).

## Manual install

1. Download `LazyHunter-<version>-forever.zip` from [GitHub Releases](https://github.com/firehuge/LazyHunter/releases).
2. Extract it so the folder is:

```text
World of Warcraft/_forever_/Interface/AddOns/LazyHunter/LazyHunter.toc
```

3. Enable **LazyHunter** on the character AddOns list (fully restart the game if the folder is new).

Do not use GitHub's automatic "Source code" archives; use the `LazyHunter-<version>-forever.zip` release asset.

## Maintainer: releases

- `scripts/package.sh v<version>` builds `dist/LazyHunter-<version>-forever.zip`.
- Releases are published manually for now: run `scripts/package.sh v<version>`, then `gh release create v<version> dist/LazyHunter-<version>-forever.zip`. A GitHub Actions workflow (`.github/workflows/release.yml`) that auto-releases on pushes to `main` and `v*` tags is ready but not yet committed, because it needs a token with the `workflow` scope.
