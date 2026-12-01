# 1.7.0

## Changelog

- added `Notice` element — inline alerts with `Info` / `Success` / `Warning` / `Danger` variants, `Dismissible` and `OnDismiss` support, optional click `Callback`
- added `Catppuccin Mocha`, `Nord` and `Rosé Pine` themes
- redesigned the `KeySystem` dialog — icon badge header with subtitle, note rendered as a card, inline paste button, inline status line (`Checking key…` / provider message), re-entrant verification with `pcall` protection, viewport-clamped width; thumbnail layout preserved
- added `keyauth` service for the KeySystem (KeyAuth: init + license check with HWID; optional `Version` and `KeyLink`)
- added `generic` service for the KeySystem — wrap any key system with plain `Verify(key)` / `Copy()` functions, no HTTP code required; custom services can also be registered at runtime via `WindUI.Services.<type> = { ... }`
- fixed multi-argument key services being instantiated with scrambled arguments (iteration order was `next`, now positional `ipairs`)
- hardened the saved-key path: validator/service errors are `pcall`-wrapped and treated as invalid keys instead of dead-locking the window
- added [`docs.md`](docs.md) — complete documentation: every element with sample, arguments and description, KeySystem (all providers + custom), flags/config system, window methods, themes and utilities
- changed `NewElements` to default **on** — and it no longer swaps element backgrounds: elements keep the classic translucent style in both modes (`NewElements = false` opts out entirely)
- changed `Viewport` backdrop to the classic translucent element style (was solid `ElementBackground`)
- changed liquid glass to chrome/borders only: toggle knob (removed spritesheet animation), slider thumb highlight, checkbox stroke, dropdown item highlight and colorpicker swatch outline are now flat; glass remains on buttons, tags, input/label field borders, sidebar tab borders
- improved window drag: direct 1:1 positioning instead of a tween per input frame, and the window can no longer be dragged off-screen (it clamps to the viewport)
- improved `AutoScale`: margins are now responsive to screen size and the scale re-applies automatically when the viewport changes (e.g. device rotation)
- improved touch support: bigger resize handle, bottom drag bar and Mac-style topbar buttons on touch-only devices
- improved element hover: `MouseMoved` is now connected once per element instead of leaking one connection per hover
- improved memory: theme, font and localization registries now clean up automatically when instances are destroyed, keeping theme switches O(live objects)
- fixed `Creator.DisconnectAll` skipping connections while disconnecting
- fixed element registry: global element indices are now monotonic and destroyed elements are removed by identity (no more stale indices / double-removed entries)
- fixed `Tab.Elements` being silently overwritten by elements nested inside Sections, Groups, HStacks and VStacks (affects search + `ScrollToTheElement`)
- fixed theme application erroring out on destroyed instances mid-pass
- fixed localization list compaction leaving holes during language switches

# 1.6.66

## Changelog

- added `CodeSize: number`, `CodeTheme: table`, `CanCopied: boolean` and `Height: UDim` to [Code](https://footagesus.github.io/treehub-web/docs/windui/code) element (#91)
- changed PandaDev API url in [Key System](https://footagesus.github.io/treehub-web/docs/windui/keysystem) (#92)
- fixed [Section](https://footagesus.github.io/treehub-web/docs/windui/sections) bg (in custom themes)
- fixed [Colorpicker](https://footagesus.github.io/treehub-web/docs/windui/colorpicker) issue
- fixed `Viewport` bug when u can pinch it outside
- fixed [Window](https://footagesus.github.io/treehub-web/docs/windui/window) Drag with multiple fingers (#79)
- added `ProgressBar` element (#95 by [BitRevenant](https://github.com/BitRevenant)) [Github PR](https://github.com/Footagesus/WindUI/pull/95)
- fixed `Dropdown.Locked` (#94 by [BitRevenant](https://github.com/BitRevenant)) [Github PR](https://github.com/Footagesus/WindUI/pull/94)
