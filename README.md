<!--<h1 align="center">WindUI</h1> -->

<!--
<picture>
    <source srcset="docs/banner-dark.webp" media="(prefers-color-scheme: dark)">
    <source srcset="docs/banner-light.webp" media="(prefers-color-scheme: light)">
    <img src="docs/banner-light.webp" alt="WindUI Banner">
</picture>-->

<img src="docs/WindUI – Themes.png" alt="WindUI Banner">

I might rewrite this project from scratch later.

> [!WARNING]
> This WindUI was not inspired by, and the name has nothing to do with UI Frameworks

> [!WARNING]
> WindUI is currently in Beta.
> This project is still under active development. Bugs, issues, and unstable features may occur. We’re constantly working on improvements, so please be patient and report any problems you encounter.

---

## WindUI Next — this fork

This is the actively maintained fork of [Footagesus/WindUI](https://github.com/Footagesus/WindUI) focused on **performance, visual polish and device friendliness** — the fork we’d always wanted to use. It is a drop-in replacement: the public API is unchanged, so existing scripts keep working.

### What’s better here

**Performance**

- Dragging no longer spawns a tween per input frame — positions are applied 1:1 and **clamped to the viewport**, so the window can never be dragged off-screen
- Hover tracking uses a single `MouseMoved` connection per element (previously one connection leaked per hover)
- Theme / font / localization registries now auto-clean destroyed instances — theme switches stay O(live objects)
- `Creator.DisconnectAll` now actually disconnects everything (it used to skip entries while iterating)

**Device friendly**

- `AutoScale` re-applies automatically when the viewport changes (device rotation) and uses responsive margins on small screens
- Enlarged invisible touch targets on touch-only devices: resize handle, bottom drag bar and Mac-style topbar buttons
- Elements nested inside Sections / Groups / HStacks / VStacks no longer corrupt `Tab.Elements` — search and `ScrollToTheElement` now work for them too

**Look**

- Three new hand-tuned themes: `Catppuccin Mocha`, `Nord`, `Rosé Pine`
- New **Notice** element: inline `Info` / `Success` / `Warning` / `Danger` alerts with optional dismiss button
- Redesigned **KeySystem** dialog: badge header, note card, inline paste button, inline status line, re-entrant verification
- New key services: **KeyAuth** (init + license check, HWID) and **generic** (wrap any provider with plain functions) — plus runtime service registration via `WindUI.Services`
- Liquid glass now stays on chrome/borders (buttons, tags, field borders, tab borders); element internals (toggle/slider knobs, checkbox, dropdown highlight, colorpicker swatch) are flat
- `NewElements` is enabled by default and no longer changes element backgrounds
- Full documentation: [`docs/docs.md`](docs/docs.md)

### Quick start

```lua
local WindUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/tienxida112-blip/WindUI/main/dist/main.lua"))()
```

### Building from source

```bash
# optionally: aftman install  (installs pinned rojo / darklua / lune)
npm install
npm run build   # src/ -> dist/main.lua (darklua)
npm run dev     # unminified dev build for debugging
```

### Notice element

```lua
Tab:Notice({
	Title = "Update installed",
	Desc = "WindUI 1.7.0 is ready to use.",
	Variant = "Success", -- "Info" | "Success" | "Warning" | "Danger"

	Callback = function()  end, -- optional, fires on click
	OnDismiss = function() end, -- optional, fires when the X is pressed
	Dismissible = true,         -- default: true
})
```

### New themes

```lua
local Window = WindUI:CreateWindow({
	Title = "My Script",
	Theme = "CatppuccinMocha", -- or "Nord", "RosePine" + 18 built-in themes (use the internal key)
})
```

---

## Credits

#### Icons (https://github.com/Footagesus/Icons)

- [Lucide-Icons](https://github.com/lucide-icons/lucide)
- [Craft Icons](https://www.figma.com/community/file/1415718327120418204)
- [Geist Icons](https://vercel.com/geist/icons)
- [Solar Icons](https://icones.js.org/collection/solar)
- [SF Symbols](https://sf-symbols-one.vercel.app/)

### Links

- [Discord Server](https://discord.gg/ftgs-development-hub-1300692552005189632)
- [Documentation](https://footagesus.github.io/treehub-web/docs/windui)
- [Installation](https://footagesus.github.io/WindUI-Docs/docs/installation)
- [Example](/examples/demo.client.lua)
    ```luau
    loadstring(game:HttpGet('https://raw.githubusercontent.com/tienxida112-blip/WindUI/main/examples/demo.client.lua'))()
    ```
