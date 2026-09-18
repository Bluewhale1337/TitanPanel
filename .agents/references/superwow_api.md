# SuperWoW API Reference
**Version/Date:** 15/07/2026

## 1. Global Variables & Addon Info
- `SUPERWOW_STRING` and `SUPERWOW_VERSION` give mod info for addons.

## 2. Advanced Unit Arguments (Crucial for GUID integration)
All functions that accept a unit as an argument (e.g., "player", "target") now support:
- **GUID Support**: Can directly accept the **GUID of the unit** (which can be obtained from `UnitExists` or `GetName(1)`). Suffixes can be appended to the GUID string.
- **Owner Suffix**: Can accept the suffix "owner" (e.g., `targetowner` returns the owner of a targeted pet/totem).
- **Marker Suffix**: Can accept "mark1" to "mark8" to target units with corresponding raid markers.

## 3. API Additions (New Functions)
- **`SpellInfo(spellid)`**: Returns info about a spell id (name, rank, texture file, minrange, max range to target).
- **`CombatLogAdd("text"[, addToRawLog])`**: Prints a message directly to the combatlog file. If flag is set, prints to raw combatlog instead.
- **`UnitPosition(unitid)`**: Returns coordinates of a friendly unit.
- **`TrackUnit(unitid)`**: Adds a friendly unit to the minimap. `UntrackUnit("all")` removes tracking.
- **`SetMouseoverUnit(unitid)`**: Sets as current hovered unit. Allows "mouseover" of other functions to work on that hovered frame's unit.
- **`GetPlayerBuffID(buffindex)`**: Returns id of the aura.
- **`GetWeaponEnchantID(unit)`**: Returns mainhand and offhand temporary enchant ID.
- **`Clickthrough(0/1)`**: Toggles Clickthrough mode. `Clickthrough()` returns whether it's on.
- **`SetAutoloot(0/1)`**: Toggles autoloot. `SetAutoloot()` returns whether it's on.
- **`ImportFile("filename")`**: Reads a txt file in `gamedirectory\imports` and returns a string of its contents.
- **`ExportFile("filename", "text")`**: Creates a txt file in `gamedirectory\imports` and writes text in it.
- **`UnitNameplate("unit")`**: Returns Nameplate frame.
- **`CanLootUnit("unit")`**: Returns whether a unit has loot inside.
- **`CursorPosition()`**: Returns world XYZ coordinates of mouseover.
- **`GetWorldLocMapPosition(continent, x, y)`**: Returns map XY coordinates from world XYZ.
- **`GetMapPositionWorldLoc(continentIndex, zoneIndex, mapX, mapY)`**: Returns world XYZ from map XY.
- **`GetMapBoundaries(continentIndex, zoneIndex)`**: Returns left, right, top, bottom boundaries of a map.
- **`IsSwimming()`, `IsMounted()`, `isIndoors()`**: Returns player status.
- **`GetSpeed()`**: Returns runSpeed, swimSpeed in yards/sec (7 yards = 100%).
- **`GetSendMailItemLink()` / `GetInboxItemLink(itemIndex)`**: Returns hyperlinks for mail items.
- **`GetQuestIDForLogIndex(questIndex)` / `GetQuestLinkForLogIndex(questIndex)` / `GetQuestLinkForID(questID)`**: Quest log utilities.

## 4. API Modifications (Modified Functions)
- **`UnitExists(unit)`**: Now also returns the **GUID** of the unit as a second return value!
- **`UnitDebuff(unit, id)` / `UnitBuff(unit, id)`**: Additionally return the ID of the aura.
- **`UnitMana("player")` (Druid)**: Always returns current form power and caster form mana simultaneously.
- **`frame:GetName(1)`**: Can be used on nameplate frames to return the GUID of the attached unit.
- **`CastSpellByName("spell"[, onSelf/unit])`**: Can take a unit as 2nd arg. Can also take "CLICK" to instantly cast reticle spells.
- **`SetRaidTarget(unit, index, local)`**: Accepts 3rd argument "local" flag to assign a mark to own client (for solo).
- **`LootSlot(slotid [, forceloot])`**: `LootSlot(slotid, 1)` actually loots the slot.
- **`GetContainerItemInfo(bag, slot)`**: Returns item's charges (as a negative number) instead of stacks if item has charges.
- **`GetWeaponEnchantInfo(unit)`**: Can accept friendly player as argument to get their temporary enchants.

## 5. Macros & Actions
- **Tooltips**: Macros can be treated as items/spells by starting the macro with `/tooltip spell:spellid` or `/tooltip item:itemid`.
- **Action Functions**: `GetActionCount`, `GetActionCooldown`, and `ActionIsConsumable` now work for macros returning the result of the linked spell/item.
- **`GetActionText(actionButton)`**: Additionally returns action type ("MACRO", "ITEM", "SPELL") and its ID (or index for macros).

## 6. Client & Engine Improvements
- **Events**:
  - `UNIT_CASTEVENT`: Tracks cast starts, finishes, interrupts, channels, swings. (arg1: casterGUID, arg2: targetGUID, arg3: event type, arg4: spell id, arg5: cast duration).
  - `RAW_COMBATLOG`: Signals raw combat log events with GUIDs.
  - `CREATE_CHATBUBBLE`: Fires when chat bubbles are created.
- **Combat Log**: Shows fully absorbed damage. Appends owner name to pet/totem actions.
- **Misc**: 
  - Personal buff bar shows all buffs. 
  - Targeting circle spells don't show movement errors. 
  - Ranged abilities trigger `SPELLCAST_START`.
  - Removed range limit on seeing friendly players equipped items.
- **CVars**: New CVars for `ChatBubbleRange`, `ChatBubblesRaid`, `ChatBubblesBattleground`, `BackgroundSound`, `UncapSounds`, `FoV`, `SelectionCircleStyle`, `LootSparkle`, `NameplateRange`, `NameplateMotion`.