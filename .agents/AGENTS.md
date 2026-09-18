# TitanPanel (Vanilla WoW) Agent Guidelines

Adhere to Vanilla WoW (1.12 API) UI rules. Differs from modern/Retail WoW API.

## Vanilla WoW API Quirks & Gotchas
1. **The Global `this` Variable**:
   - Event handlers (like `OnClick`, `OnLoad`) rely on global `this` variable (frame that triggered event).
   - If XML calls function without passing `this` (e.g. `<OnClick>MyFunc()</OnClick>`), or called programmatically without args (like `UIDropDownMenu`'s `info.func`), Lua function **MUST NOT** declare `this` or `self` as parameter. Shadows global `this` with `nil`, causes `attempt to index local 'this' (a nil value)`.
   - **Fix**: Use `function MyFunc()`, rely on global `this` in function body.

2. **UIDropDownMenu Initialization**:
   - `UIDropDownMenu_Initialize(frame, initFunction)` passes dropdown **level** (number like `1`) as first argument to `initFunction`. **DOES NOT** pass frame object.
   - If write `function initFunction(self)` then `self:GetParent()`, crash with `attempt to index local 'self' (a number value)`.
   - **Fix**: Use `function initFunction()`, use global `this` to refer to dropdown menu frame.

3. **String Parsing in Regex**:
   - PowerShell batch regex across Lua files: caution with `.` matching any character (like `,`). Corrupts `(this,text)` to `(this.text)`. Use Python Lua parser `luaparser` to verify syntax after whole-file replacements.

4. **Working Directory**:
   - `TitanPanel` is active development directory for the Vanilla port.

5. **XML Coordinate System (Y-Offsets)**:
   - Anchoring `TOPLEFT` to `BOTTOMLEFT`: **positive** `y` moves element **UP**, overlaps parent frame.
   - Cascade elements down: use **negative** `y` offset (e.g. `y="-5"`).

6. **Editing Large XML Files**:
   - Fuzzy replace tool fail on large XML due to repeating closing tags (`</Anchors>`, `</Button>`). For complex layouts, use PowerShell string replacements or Python scripts.

7. **String Splitting (`strsplit`)**:
    - The `strsplit` function is NOT present in the Vanilla WoW (1.12) API. It was introduced in TBC (2.0).
    - If you need to parse delimited strings, you MUST use `string.gfind` loops (e.g. `for word in string.gfind(str, "[^/]+") do`).

## Codebase Context & References
- **Codebase Context:** Framework architecture, plugin boundaries, global variables: [.agents/codebase_context.md](file:///c:/Users/User/OneDrive/Antigrav_projects/TitanPanel/.agents/codebase_context.md).
- **Vanilla WoW API Documentation:** Scraped Vanilla WoW 1.12 API docs. Lookup functions, events, widget methods in [.agents/references/](file:///c:/Users/User/OneDrive/Antigrav_projects/TitanPanel/.agents/references).

## Agent Planning Rule
- **IMPORTANT:** You must ALWAYS present an implementation plan to the user for review and approval BEFORE starting to change any code. Do not skip this step, regardless of how simple the task seems.

## Documentation Maintenance Rule
- **IMPORTANT:** Keep [.agents/AGENTS.md](file:///c:/Users/User/OneDrive/Antigrav_projects/TitanPanel/.agents/AGENTS.md) and [.agents/codebase_context.md](file:///c:/Users/User/OneDrive/Antigrav_projects/TitanPanel/.agents/codebase_context.md) updated when architecture/behavior changes.
- **IMPORTANT:** Whenever implementing a bug fix, new feature, or UI update, you must append it to the changelog in `README.md` under the current version.

## Code Verification Rule
- **IMPORTANT:** ALWAYS run `python check_lua.py` in the workspace root to lint your code after modifying any `.lua` files. Do not skip this step.
- **IMPORTANT:** ALWAYS run `python check_xml.py` in the workspace root to check for syntax errors after modifying any `.xml` files. Do not skip this step.

## Legal / Server Rule
- **IMPORTANT:** Do NOT mention private server names (e.g., Turtle WoW, etc.) anywhere in the repository (code, comments, documentation). We are in no way affiliated with any private servers. Use generic terms like "custom servers" or "modified clients" if necessary.
