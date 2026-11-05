# TitanPanel — Codebase Context

> Target: **Vanilla 1.12 API** (Interface 11200)  
> Active dev directory: `TitanPanel/`  
> SavedVariables: `TitanSettings`

---

## Architecture Overview

Titan Panel is a modular UI framework that adds control panels/info bars to the top and bottom of the screen.
The architecture is divided into the core framework (`Titan/`) and modular plugins (e.g., `TitanAmmo/`, `TitanBag/`, `TitanHonorPlus/`).

Plugins register with the core framework and define their own updating logic, tooltips, and right-click menus.
The core framework handles the bar rendering, scaling, transparency, auto-hiding, and plugin positioning.

---

## File Map

### Core Framework (`Titan/`)

| File | Role |
|------|------|
| `Titan.toc` | Main table of contents, loads core files and sets SavedVariables. |
| `TitanPanel.xml/lua` | Main panel frame, rendering, positioning, and core event loop. |
| `TitanUtils.xml/lua` | Utility functions for plugin registration, table manipulation, and formatting. |
| `TitanVariables.xml/lua` | Core variable initialization and `TitanSettings` management. |
| `TitanMenu.xml/lua` | Right-click dropdown menu generation for plugins and the main bar. |
| `TitanPanelTemplate.xml/lua` | Templates for plugin buttons, text, and icons. |
| `TitanMovable.xml/lua` | Logic for moving default UI frames (like the Minimap or PlayerFrame) to avoid overlapping with Titan bars. |
| `TitanTooltip.xml/lua` | Custom tooltip handling for Titan plugins. |
| `TitanAutoHide.xml/lua` | Auto-hide behavior for the main bars. |
| `TitanUIScale.xml/lua` | UI scale configuration and adjustment. |

### Plugins (Sub-directories)

Plugins are separate addons but rely on the `Titan` core.
Examples: `TitanAmmo`, `TitanBag`, `TitanClock`, `TitanCoords`, `TitanHonorPlus`, `TitanMoney`, `TitanXP`, etc.

---

## Key Global State

| Global | Declared In | Purpose |
|--------|------------|---------|
| `TitanSettings` | `TitanVariables.lua` | Main SavedVariables table (persisted). Stores user configuration, plugin positions, and settings. |
| `TitanPlugins` | `TitanUtils.lua` | Registry of all loaded plugins. Plugins add themselves to this table. |
| `TitanPanelSettings` | `TitanVariables.lua` | Subset of `TitanSettings` for the main panel configuration. |

---

## Plugin Registration Pattern

Plugins use `TitanUtils_PluginToRegister` or direct table insertion into `TitanPlugins` to register.
A typical plugin defines:
1. An XML button inheriting from `TitanPanelComboTemplate` or `TitanPanelIconTemplate`.
2. An `OnLoad` script that registers the plugin (e.g., `registry.id = "MyPlugin"`).
3. An `OnUpdate` or event-driven script to update its text via `TitanUtils_PluginToUpdate("MyPlugin")`.

## Data Files & Localization

- `Localization.lua`, `Localization.DE.lua`, `Localization.FR.lua`: String constants and translations for the core framework.
- Each plugin typically has its own `Localization.lua` for plugin-specific strings.

---

## Skin System
- `TitanSkins` in `TitanPanel.lua`: Registry of skin options.
- Texture files are organized in `Titan/Artwork/Custom/<SkinName>/`.
- Setting `path = "None"` (e.g. "Transparent" skin) bypasses texture loading and unloads bar textures via `SetTexture()`, yielding a 100% transparent bar with visible text and icons.

---

## Important Patterns & Gotchas

### Vanilla WoW 1.12 API specifics
- Event handlers in XML: `function MyPlugin_OnEvent(this, event, arg1, ...)` — `this` is the global frame reference, NOT a parameter.
- `UIDropDownMenu_Initialize` passes **level** (number) as first arg to init function — do NOT use `self` parameter.
- `strsplit` does not exist in 1.12; use `string.gfind`.
