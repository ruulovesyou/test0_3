# Lunyx — The Bench

Native Roblox client UI port of `reference/framework-v18.html` (V18). The supplied HTML is the visual reference; Rayfield Gen2 is an organizational reference only. This project is independently implemented and does not load Rayfield or other remote code.

## Quick start

- `dist/LunyxBench.luau`: single-file, self-contained demo that mounts the window and returns its API. In Roblox Studio, copy it into a LocalScript under StarterPlayerScripts and run a Play session.
- `dist/LunyxLibrary.luau`: single-file reusable library. Copy into a ModuleScript, require it from a LocalScript, and call `mount`.
- `src/`: editable source modules. Imports use the offline bundler's module identifiers, not Roblox Instance-based require. Build the single-file version after modifying source.

The bundled demo requires a normal Roblox client with `Players.LocalPlayer` and a writable `PlayerGui`. It does not use CoreGui injection, exploit APIs, remote loading, game manipulation, or anti-cheat bypasses. Third-party executor compatibility is unverified.

```lua
local Library = require(pathToModuleScript)
local ui = Library.mount({
    title = "Lunyx — The Bench",
    username = "Username",
    plan = "Status / Plan",
    userId = "User ID",
})

local disconnect = ui.on("feature_b", function(value, previous, meta)
    print(meta.flag, previous, value)
end)
ui.set("feature_b", true)
ui.add({
    flag = "example.toggle",
    group = "Configuration",
    type = "toggle",
    label = "Example toggle",
    default = false,
})
ui.navigate("General")
-- disconnect() and ui.destroy() when no longer required
```

## Source layout

```text
src/
  Library.luau              Public mount/API
  Core/
    App.luau                Window, input lifecycle, actions, notifications
    Gui.luau                Native instance creation and styling
    Store.luau              Registry, validation, change listeners, snapshots
  Components/
    Navigation.luau         Sidebar, categories, profile
    Panels.luau             Adaptive columns and folding panels
    Rows.luau               Native control renderers
    Search.luau             Search results, recent history, highlighting
    Overlays.luau           Dropdowns, editors, settings, config, dialogs
  Icons/
    Paths.luau              Geometry sampled from the reference SVG paths
    Icon.luau               Native frame-based vector renderer
  Theme/
    Palette.luau            Six original palettes, fourteen tokens each
    Theme.luau              Token binding and custom palettes
  Demo/
    Schema.luau             55 original definitions and navigation schema
scripts/build.py            Offline reproducible bundler
tests/check.py             Lua syntax and store regression checks
reference/                  Original supplied HTML
dist/                       Generated single-file builds
```

## API

| Method | Description |
|---|---|
| `get(flag)` / `set(flag, value, options?)` | Read/write validated control values. `options.silent` suppresses callbacks; `options.source` labels the update. |
| `add(spec)` / `remove(flag)` | Dynamically register/remove controls. |
| `on(flag, callback)` | Listen for changes; returns unsubscribe function. Use `"*"` to listen globally. |
| `refresh(flag, options)` | Replace select/multi/segment/radio options. |
| `visible(flag, boolean)` / `disabled(flag, boolean)` | Control visibility and interactivity. |
| `reset(flag)` | Restore default value. |
| `snapshot()` / `restore(snapshot)` | Export and import known flags and favorites. |
| `save()` / `load()` | Save or load the selected session profile. |
| `notify(message)` | Show transient toast. |
| `flags()` / `navigate(page)` | Inspect registered flags or change pages. |
| `theme(name)` / `show(boolean)` / `destroy()` | Theme, visibility, cleanup. |

## Fidelity and behavior

- Default dimensions: 920 × 590, origin (24,24), 9-pixel padding, 156-pixel sidebar (44 collapsed), 9-pixel panel gap. Narrow content switches to one column. Original fourteen-color tokens are retained for all six preset themes.
- All 55 schema definitions and 17 reference icons are included. Internal definitions are not shown in the main panels. The initial General screen contains Configuration, Additional features, Preferences, and Information in the reference order.
- Controls are UI demonstration state. The reference's “Autofarm” label is retained as an inert toggle; it performs no game action. Updates are simulated, not downloaded.
- Native client rendering is not a browser: Arial replaces Segoe UI; icon paths use sampled line geometry, not SVG anti-aliasing; the angled brand is approximated with native frames. Browser clipping, shadows, accessibility semantics, animation transitions, and exact pixel metrics are not fully reproduced. Color editors use HEX/RGB instead of an OS color picker. Some settings use cycling buttons instead of HTML select elements.
- Profiles are session-only. JSON import/export uses an editable text field, not native file dialogs. Auto save updates the session profile; remember-window, remember-tab and load-on-startup cannot persist across mounts without an external storage adapter. Animations preference is displayed but not wired to transitions. The title is changed to Lunyx — The Bench by default; pass `title = "UI Title"` for the reference branding.
- Mouse/touch drag, resize, search, foldable panels, favorites, shortcuts, profile management, and controls are implemented but require real Roblox client testing to confirm runtime behavior. This environment has no Roblox engine or third-party executor. No claim of pixel-perfect equivalence or full runtime compatibility is made.

## Build and verify

```sh
python scripts/build.py
python tests/check.py
```

The check uses a local Lua 5.4 shared library for syntax parsing and pure state assertions. This is intentionally not presented as Luau compiler validation or an engine integration test. In Studio, verify initial layout, every category, all control types, slider edges, search and focus, theme switching, narrow viewport, shortcuts and destruction before distributing.
