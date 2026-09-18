# External Addon Integrations & Capabilities

This document summarizes the functionalities of three external Vanilla WoW API enhancement addons (`SuperAPI`, `UnitXP_SP3`, and `nampower`) and their potential integration points with HealBot.

## 1. SuperAPI
**Source:** `D:\Games\Octo\Interface\Addons\SuperAPI`

**Summary:** 
A Lua addon designed to run alongside SuperWoW to modernize the default Vanilla interface and add quality of life features. 

**Key Features:**
- Minimap icon settings for Autoloot, Clickthrough, FoV, Background Sound.
- Replaces/Hooks `SetItemRef`, `SpellButton_OnClick`, `UnitFrame_OnEnter`/`OnLeave`.
- Adds native "mouseover" support to default Blizzard unitframes (`SetMouseoverUnit`).
- Allows linking spells to chat from the spellbook (Shift-Click).
- Formats scrolling combat text to include healer names accurately.
- Shows item charges in bag.

**Potential HealBot Integration:**
- **Mouseover Support:** HealBot can natively rely on `mouseover` unit tokens if SuperAPI is present, rather than custom frame hovering logic.
- **Combat Text:** If HealBot implements custom combat text, it can mirror or extend SuperAPI's formatting.

---

## 2. UnitXP_SP3
**Source:** `https://codeberg.org/konaka/UnitXP_SP3`

**Summary:**
A C++ DLL client modification that exposes a unified Lua API via a global `UnitXP()` function. It provides deeply integrated engine features that are impossible in pure Lua Vanilla WoW.

**Key Lua API exposed (`UnitXP(command, ...)`):**
- **Distance & Positioning:**
  - `UnitXP("distanceBetween", unit1, unit2, meterName)`: Calculates exact 3D distance between units. Meters: `"meleeAutoAttack"`, `"AoE"`, `"chains"`, `"Gaussian"`.
  - `UnitXP("inSight", unit1, unit2)`: Returns `true` if there is clear Line of Sight (LoS) between the two units.
  - `UnitXP("behind", unit1, unit2)`: Checks if unit1 is behind unit2.
- **Targeting Enhancements:**
  - `UnitXP("target", "nearestEnemy" | "mostHP" | "worldBoss" | ...)`: Advanced targeting macros.
- **Visuals & Camera:**
  - `UnitXP("modernNameplateDistance", "enable" | "disable")`: Extends nameplate render distance.
  - `UnitXP("hideCritterNameplate", "enable" | "disable")`
  - `UnitXP("addCombatText", type, text, r, g, b)`
- **Timers:**
  - `UnitXP("timer", "arm", ...)` / `UnitXP("timer", "disarm", ...)`

**Potential HealBot Integration:**
- **Exact Range Checking:** Replace the hacky `CheckInteractDistance` and Map-coordinate fallback in `HealBot_Controller_Range.lua` with `UnitXP("distanceBetween", "player", unitID)`. This provides exact yardage indoors and outdoors.
- **Line of Sight (LoS):** Implement a pre-cast LoS check using `UnitXP("inSight", "player", unitID)`. HealBot can dim frames or show an indicator if a target is out of LoS, preventing failed casts.

---

## 3. nampower
**Source:** `https://github.com/Emyrk/nampower`

**Summary:**
A highly advanced C++ DLL patch designed originally for spell queuing, but now exposes an incredibly rich set of custom Events and Lua Scripts that bridge the gap between the Vanilla 1.12 client and modern WoW APIs.

**Key Features & Custom Events:**
- **Spell Queuing System:** Configurable queue window (`NP_SpellQueueWindowMs`) that buffers spell casts to mitigate server lag.
- **Combat & Aura Events:**
  - `AURA_CAST_ON_SELF` / `AURA_CAST_ON_OTHER`: Precise aura application tracking, completely bypassing the 16-buff cap limitations.
  - `SPELL_HEAL_BY_SELF` / `SPELL_HEAL_ON_SELF`: Real-time heal tracking directly from the server, providing exact amounts and critical flags.
  - `SPELL_DAMAGE_EVENT_SELF`, `AUTO_ATTACK_SELF`, `ENVIRONMENTAL_DMG_SELF`
  - `SPELL_DELAYED_SELF`: Pushback notifications.
  - `BUFF_ADDED_SELF`, `BUFF_UPDATE_DURATION_SELF`, `DEBUFF_ADDED_SELF`
- **Unit Token Extensions:**
  - Supports raw GUID tracking (e.g., `"0xF5300000000000A5"`) and derived tokens (e.g., `"party1pet"`, `"mark1target"`).
  - Can enable raw GUID events (`UNIT_HEALTH_GUID`, `UNIT_MANA_GUID`).
- **Custom Lua API (Partial list):**
  - `GetSpellRecField(spellId, fieldName)` / `GetItemStatsField(itemId, fieldName)`
  - `GetPlayerAuraDuration(auraSlot)`: Accurate remaining duration and expiration.
  - `GetSpellDuration(spellId)`: Returns channel or aura duration.
  - `GetEquippedItems(unitToken)`, `GetBagItems()`

**Potential HealBot Integration:**
- **Incoming Heals & Real-time Tracking:** Use `SPELL_HEAL_BY_SELF` / `SPELL_HEAL_BY_OTHER` to build a 100% accurate Incoming Heal system, completely replacing the clunky `HealBot_Controller_Comms.lua` addon message system.
- **Aura & Buff Tracking:** Move away from scraping tooltips (`HealBot_ScanTooltip`). Use `AURA_CAST_ON_SELF`, `BUFF_ADDED_OTHER`, and `GetPlayerAuraDuration()` for exact buff tracking, missing buff logic, and debuff icon rendering. 
- **GUID-based MVC Architecture:** If `NP_EnableUnitEventsGuid` is active, HealBot's Model can track units via pure GUID, eliminating edge cases with Roster swaps and identical names.
- **Spell Queue Awareness:** HealBot can listen to `SPELL_QUEUE_EVENT` to show a "queued" indicator on health bars.
