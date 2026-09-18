# Turtle WoW Engine Events Reference (1.12 API)

A full operational log of system engine callbacks fired via `OnEvent` handlers inside Vanilla WoW layout architectures.

## Actionbar Updates
### `ACTIONBAR_PAGE_CHANGED`
Fired when the actionbar page shifts (e.g., via pageup/pagedown triggers).
* `arg1`: Mouse interaction type ("LeftButton", "RightButton").

### `ACTIONBAR_SHOWGRID`
Fired when action button grid overlays are displayed (e.g., when a spell is being actively dragged across slots).
* `arg1`: Click modifier string tracking the drag source.

### `ACTIONBAR_SLOT_CHANGED`
Fired when any individual actionbar slot assignment changes properties.
* `arg1`: Numeric signature identifying the slot index.

### `ACTIONBAR_UPDATE_COOLDOWN`
Fired whenever an individual slot cooldown triggers start or stop sequences. Also executes upon zoning events.
* `arg1`: Returns a click button context ("LeftButton") if starting; returns `nil` if concluding or transitioning zones.

### `ACTIONBAR_UPDATE_STATE`
Fired when structural state elements on action bars process updates (cooldown statuses, color flags, out-of-mana states).
* `arg1`: Mouse button data state or `nil`.

### `ACTIONBAR_UPDATE_USABLE`
Fired when a specific layout quick-action element becomes flagged usable after state shifts (potions passing consumption blocks).

---

## System Environment & Load Triggers
### `ADDON_LOADED`
Fired when a given namespace module finishes initializing. Always triggers *after* disk reads restore corresponding `SavedVariables`.
* `arg1`: Namespace name string identifier.

### `VARIABLES_LOADED`
Fired once during initial interface loading processes to state that peripheral UI variable configurations are loaded completely into operational engine memory.

---

## Character Tracking & Movement
### `AUTOFOLLOW_BEGIN`
Fired when beginning automated positioning paths locked to a companion entity.
* `arg1`: Unit ID configuration tracking the exact subject of focus.

### `AUTOFOLLOW_END`
Fired when manual positioning inputs or geometry disconnect active follower tracking.

### `ZONE_CHANGED`
Fired when boundaries update small sub-coordinates within local regions. Triggers label mutations directly above maps.

### `ZONE_CHANGED_INDOORS`
Fired when entering city sub-regions with distinct architectural tracking rules.

### `ZONE_CHANGED_NEW_AREA`
Fired when crossing massive spatial boundaries changing regional channel structures (e.g., Duskwood to Stranglethorn).

---

## Container & Item States
### `BAG_CLOSED` / `BAG_OPEN`
Fired when explicit data containers shift states. Note: `BAG_OPEN` does not trigger on native bag types; it targets temporary storage entities.
* `arg1`: Numeric Container ID.

### `BAG_UPDATE` / `BAG_UPDATE_COOLDOWN`
Fired when slot values change inside containers or when component internal item cooldown counters pass updates.
* `arg1`: Numeric Container ID.

### `ITEM_LOCK_CHANGED`
Fired when a system slot changes interaction block flags (inventory processing changes).

### `ITEM_PUSH`
Fired when inventory items get pushed onto localized stacks (crafting additions, ground looting).
* `arg1`: Context layout stack limit.
* `arg2`: Resource file path mapping to item art asset.

---

## Chat & Message Routing
### `CHAT_MSG_AFK` / `CHAT_MSG_DND`
Fired upon automated parsing of target auto-away or do-not-disturb messages.
* `arg1`: Outgoing text snippet response.
* `arg2`: Character target author name.

### `CHAT_MSG_CHANNEL`
Fired when localized custom channels distribute message payloads.
* `arg1`: Text block payload.
* `arg2`: Author name.
* `arg4`: Exact raw channel tracking string ("5. General - Stormwind City").
* `arg8`: Localized slot channel ID block.
* `arg9`: Clean structural channel identity string without standard numbering.

### `CHAT_MSG_SPELL_AURA_GONE_SELF`
Fired whenever an aura status disappears completely from the player block.
* `arg1`: Raw unfiltered system string ("Prowl fades from you.").

### `CHAT_MSG_SPELL_PERIODIC_SELF_DAMAGE`
Fired when negative periodic auras settle or tick on the player profile (poisons, diseases, active tracking modifiers).
* `arg1`: Full combat data logging string.

---

## Unit States & Core Resource Triggers
### `PLAYER_ALIVE`
Fired when releasing to a graveyard spirit point, cancelling death states via hunter features, or receiving resurrections prior to soul releases.

### `PLAYER_DEAD`
Fired instantly when the underlying character entity structural health marker zero out.

### `PLAYER_AURAS_CHANGED`
Fired when engine states update temporary modifiers on the core player profile. Also triggers repeatedly during druid stance morph loops.

### `PLAYER_CONTROL_GAINED` / `PLAYER_CONTROL_LOST`
Fired when external scripts remove player agency or control options over their avatars (fear loops, taxi movement paths).

### `PLAYER_REGEN_DISABLED`
Fired when entering combat threat ranges (aggro flag verified; passive out-of-combat regeneration attributes halt).

### `PLAYER_REGEN_ENABLED`
Fired after passing clear out of combat threat range parameters (passive regeneration loops recover normalized operational states).

### `UNIT_AURA`
Fired when a specific entity experiences buff or debuff updates. Note: This also calls natively whenever the active target indicator shifts identity.
* `arg1`: Core target identifier string tracking the exact affected block ("player", "target").

### `UNIT_HEALTH` / `UNIT_MANA`
Fired when structural points update resource snapshots.
* `arg1`: Specific target validation index string ("player", "party1").