# WindUI — Complete Documentation

> Fork: `tienxida112-blip/WindUI` · Version **1.7.0** · A modern UI library for Roblox scripts (executor / exploit environment oriented).
>
> Everything below reflects the source in this repository (`src/`), not the upstream original. Where behavior changed in 1.7.0 it is marked **[1.7.0]**.

---

## Table of contents

1. [Installation](#installation)
2. [Quick start](#quick-start)
3. [Creating a window](#creating-a-window)
4. [Tabs & sidebar sections](#tabs--sidebar-sections)
5. [Elements](#elements)
   - [Button](#button)
   - [Toggle](#toggle)
   - [Slider](#slider)
   - [ProgressBar](#progressbar)
   - [Keybind](#keybind)
   - [Input](#input)
   - [Dropdown](#dropdown)
   - [Colorpicker](#colorpicker)
   - [Code](#code)
   - [Image](#image)
   - [Viewport](#viewport)
   - [Notice **[1.7.0]**](#notice)
   - [Paragraph](#paragraph)
   - [Section](#section)
   - [Group / HStack / VStack](#group--hstack--vstack)
   - [Divider](#divider)
   - [Space](#space)
   - [Video (unavailable)](#video-unavailable)
6. [Common element arguments](#common-element-arguments)
7. [Flags & the config system](#flags--the-config-system)
8. [KeySystem](#keysystem)
9. [Notifications](#notifications)
10. [Themes](#themes)
11. [Window methods](#window-methods)
12. [Utility functions](#utility-functions)
13. [Design notes: liquid glass & NewElements **[1.7.0]**](#design-notes)
14. [FAQ / caveats](#faq--caveats)

---

## Installation

```lua
local WindUI = loadstring(game:HttpGet(
	"https://raw.githubusercontent.com/tienxida112-blip/WindUI/main/dist/main.lua"
))()
```

Requirements:

- A Roblox **executor** environment. Optional features use standard executor globals when available: `writefile`/`readfile`/`isfile`/`isfolder`/`makefolder`/`listfiles` (flags, KeySystem persistence), `request`/`http_request` (KeySystem API services), `setclipboard`/`toclipboard` (Get key / paste), `gethwid`.
- All of those are **optional** unless you use the feature. Missing APIs degrade gracefully (e.g. the KeySystem reports "HTTP requests are not supported" instead of crashing) — except in the saved-key file path, where writing keys requires the file functions.

---

## Quick start

```lua
local WindUI = loadstring(game:HttpGet(
	"https://raw.githubusercontent.com/tienxida112-blip/WindUI/main/dist/main.lua"
))()

local Window = WindUI:CreateWindow({
	Title = "My Script",
	Author = "me",
	Icon = "rbxassetid://1234567890",
	Folder = "MyScript",          -- config/key folder; created under WindUI/
	Theme = "Dark",
})

local Tab = Window:Tab({ Title = "Main", Icon = "home" })

Tab:Button({
	Title = "Click me",
	Desc = "Does the thing",
	Icon = "mouse-pointer-click",
	Callback = function()
		print("clicked")
	end,
})

Tab:Toggle({
	Title = "Enable feature",
	Value = true,
	Callback = function(value)
		print("feature:", value)
	end,
})
```

Elements are created with `Tab:ElementName(config)` (or on a container such as `Section`, `Group`, `HStack`, `VStack` — they expose the same methods). Every element also accepts the [common arguments](#common-element-arguments) (`Locked`, `Tags`, `Flag`, …).

---

## Creating a window

`Window = WindUI:CreateWindow(config)` — **only one window may exist** per script run; calling it twice warns and returns `nil`.

### Arguments

| Argument | Type | Default | Description |
|---|---|---|---|
| `Title` | `string` | `""` | Window title. Also used as the config/key folder name when `Folder` is not set. |
| `Author` | `string` | `nil` | Shown under the title in the sidebar. |
| `Icon` | `string` | `nil` | Window icon (`rbxassetid://…`). |
| `IconThemed` | `boolean` | `false` | If true, icon is themed with the theme's icon color. |
| `IconSize` | `number` | — | Icon size override. |
| `IconRadius` | `number` | — | Corner radius of the icon container. |
| `Theme` | `string` | `"Dark"` | Theme **key** (see [Themes](#themes)). |
| `Folder` | `string` | `Title` | Folder for config files & saved keys. Created automatically (`WindUI/<Folder>/`). |
| `Size` | `UDim2` | `UDim2.new(0, 580, 0, 460)`-ish | Initial window size. |
| `MinSize` / `MaxSize` | `Vector2` | — | Clamps user resize. |
| `Resizable` | `boolean` | `true` | Allow user resize via the handle. |
| `Radius` | `number` | `16` | Window corner radius. |
| `ElementsRadius` | `number` | `nil` | Override element corner radius. |
| `NewElements` | `boolean` | **`true`** **[1.7.0]** | Enables the NewElements layout (larger paddings, pill toggles, adaptive element shapes, 23 px corners). **It no longer swaps element row backgrounds** — elements keep the classic translucent style in both modes. Set `NewElements = false` for the legacy layout. |
| `Transparent` | `boolean` | `false` | Transparent window background. |
| `Acrylic` | `boolean` | `false` | Acrylic blur/paint backdrop (executor-dependent). Toggle at runtime with `WindUI:ToggleAcrylic`. |
| `HideSearchBar` | `boolean` | `true` | Hide the sidebar search bar. Set `false` to show it. |
| `ScrollBarEnabled` | `boolean` | `false` | Show scrollbars on element lists. |
| `SideBarWidth` | `number` | `200` | Sidebar width in px. |
| `HidePanelBackground` | `boolean` | `false` | Hide the sidebar panel background (more borderless look). |
| `AutoScale` | `boolean` | `true` | Scale the whole window to fit the viewport (useful on mobile/small screens). |
| `IgnoreAlerts` | `boolean` | `false` | Ignore window-destroy alert flows. |
| `ToggleKey` | `Enum.KeyCode` | `nil` | Key that toggles the window open/closed. Change later with `Window:SetToggleKey`. |
| `Topbar` | `table` | `nil` | Topbar options. `ButtonsType = "Default"` uses theme-text icons; any other value uses `Color` per button. Also affects the user avatar button. |
| `TopBarButtonIconSize` | `number` | `nil` | Topbar button icon size override. |
| `ShadowTransparency` | `number` | `nil` | Window shadow transparency override. |
| `OpenButton` | `table` | `nil` | Floating "reopen" button shown when the window is closed. See below. |
| `User` | `table` | `nil` | Sidebar user card. `{ Anonymous = boolean }` (avatar + name). Manage with `Window.User:Enable()` / `:Disable()` / `:SetAnonymous(v)`. |
| `KeySystem` | `table` | `nil` | See [KeySystem](#keysystem). |

### `OpenButton` config

Pass a table to customize the floating reopen pill:

```lua
OpenButton = {
	Title = "Open UI",            -- label on the pill (defaults to window Title)
	Icon = "rbxassetid://…",      -- icon id
	Enabled = true,               -- false disables the reopen button entirely
	Position = UDim2.new(...),    -- default: top center
	OnlyIcon = false,             -- hide the label, show only the icon
	Draggable = true,             -- user can drag the pill around
	OnlyMobile = true,            -- only show on touch devices (default true)
	CornerRadius = UDim.new(1, 0),-- default fully rounded
	StrokeThickness = 2,          -- outline thickness (default 2)
	Scale = 1,                    -- UIScale (e.g. 0.5 for small screens)
	Color = ColorSequence.new(Color3.fromHex("40c9ff"), Color3.fromHex("e81cff")),  -- background gradient
}
```

The button appears when the window is closed and is hidden while it's open. You can reconfigure it at runtime with `Window:EditOpenButton(config)`.

### What `CreateWindow` returns

A `Window` object. See [Window methods](#window-methods).

---

## Tabs & sidebar sections

```lua
local Tab = Window:Tab({
	Title = "Main",
	Icon = "home",
	IconThemed = false,   -- theme the icon with the theme's icon color
})
```

| Argument | Type | Default | Description |
|---|---|---|---|
| `Title` | `string` | `"Tab"` | Tab name. |
| `Icon` | `string` | `nil` | Lucide icon name or `rbxassetid://…`. |
| `IconThemed` | `boolean` | `false` | Theme the icon. |

Returns a tab object with all element methods (`Tab:Button`, `Tab:Toggle`, …). Switch the active tab with `Window:SelectTab(tab)`. Sidebar entries can be grouped into header sections with `Window:Section({...})` (returns a section with the same element methods) and separated with `Window:Divider()`.

---

## Elements

Every element accepts the [common arguments](#common-element-arguments). Callbacks are always wrapped in `pcall` — throwing inside a callback will not crash the window.

### Button

A clickable button.

```lua
Tab:Button({
	Title = "Run",
	Desc = "Executes the script",
	Icon = "play",
	Thumbnail = nil,               -- optional rbxassetid://… image shown on the right
	Callback = function()
		print("ran")
	end,
})
```

| Argument | Type | Default | Description |
|---|---|---|---|
| `Title` | `string` | `"Button"` | Button label. |
| `Desc` | `string` | `nil` | Secondary text under the title. |
| `Icon` | `string` | `nil` | Lucide icon or `rbxassetid://…`. |
| `IconColor` | `Color3` | `nil` | Icon tint override. |
| `IconThemed` | `boolean` | `false` | Theme the icon. |
| `IconAlign` | `string` | `"Left"` | Icon alignment (`Left`/`Right`). |
| `Image` | `string` | `nil` | Optional image (id) shown instead of an icon. |
| `ImageSize` | `UDim2` | `nil` | Size override for `Image`. |
| `Thumbnail` | `string` | `nil` | Large thumbnail image on the right side. |
| `ThumbnailSize` | `number` | `nil` | Thumbnail width in px. |
| `Color` | `string`/`Color3` | `nil` | Element tint (theme tag name like `"Accent"`, hex string, or `Color3`). |
| `Justify` | `string` | `nil` | Content justification (`Between`/`Center`) — NewElements layout. |
| `Size` | `UDim2` | `nil` | Size override. |
| `Locked` | `boolean` | `false` | Locks the element (shows lock overlay, ignores clicks). |
| `LockedTitle` | `string` | `nil` | Title shown on the locked overlay. |
| `Callback` | `function` | `function() end` | Called on click. |

---

### Toggle

A switch (or checkbox, with `Type = "Checkbox"`).

```lua
Tab:Toggle({
	Title = "ESP",
	Desc = "Highlights players through walls",
	Value = false,
	Type = "Toggle",  -- or "Checkbox"
	Callback = function(value)
		print("ESP:", value)
	end,
})
```

| Argument | Type | Default | Description |
|---|---|---|---|
| `Title` | `string` | `"Toggle"` | Label. |
| `Desc` | `string` | `nil` | Secondary text. |
| `Value` | `boolean` | `false` | Initial state. |
| `Type` | `string` | `"Toggle"` | `"Toggle"` (switch) or `"Checkbox"`. |
| `Icon` / `IconSize` | `string`/`number` | `nil` | Optional icon inside the knob. |
| `Thumbnail` / `ThumbnailSize` | — | — | Optional thumbnail on the right. |
| `Image` / `ImageSize` | — | — | Optional image. |
| `Callback` | `function(value: boolean)` | `function() end` | Called with the new state. |

Methods: `:Set(value, isCallback?, isAnim?)`, `:Lock()`, `:Unlock()`.

> **[1.7.0]** The knob no longer uses liquid-glass spritesheets; it is a flat, theme-adaptive pill. `NewElements` mode is on by default and sizes the switch larger; this no longer affects element backgrounds.

---

### Slider

Numeric slider.

```lua
Tab:Slider({
	Title = "FOV",
	Value = { Min = 70, Max = 120, Default = 90 },
	Step = 1,
	Callback = function(value)
		print("FOV:", value)   -- NOTE: value is the *formatted* (string) value
	end,
})
```

| Argument | Type | Default | Description |
|---|---|---|---|
| `Title` | `string` | `nil` | Label. Hidden when `nil` (then the slider fills the row). |
| `Desc` | `string` | `nil` | Secondary text. |
| `Value` | `table` | `{}` | `{ Min = number, Max = number, Default = number }`. |
| `Step` | `number` | `1` | Step size. Float steps (e.g. `0.1`) are supported. |
| `Width` | `number` | `130` | Slider width in px (when the title is visible). |
| `IsTextbox` | `boolean` | `true` when titled | Show a numeric textbox next to the slider. |
| `IsTooltip` | `boolean` | `false` | Show a tooltip while dragging. |
| `Icons` | `table` | `nil` | `{ From = icon, To = icon }` icons at the slider ends (e.g. sun icons). |

Methods: `:Lock()`, `:Unlock()`, `:Set(value)`, `:SetMin(n)`, `:SetMax(n)`.

> **[1.7.0]** The thumb no longer uses a liquid-glass highlight; it renders as a flat pill. `NewElements` (default on) renders a wider pill thumb.

---

### ProgressBar

Determinate or indeterminate progress bar.

```lua
local bar = Tab:ProgressBar({
	Title = "Downloading",
	Value = 0,          -- current value
	Min = 0,
	Max = 100,
	Animate = true,
	ShowValue = true,
	Callback = nil,
})
bar:Set(50)
```

| Argument | Type | Default | Description |
|---|---|---|---|
| `Title` | `string` | `nil` | Label. |
| `Desc` | `string` | `nil` | Secondary text. |
| `Value` | `number` | `1` | Current value. |
| `Min` / `Max` | `number` | `0` / `100` | Range. |
| `Width` | `number` | `nil` | Width in px. |
| `ShowValue` | `boolean` | `true` (false when indeterminate) | Show the value text. |
| `DisplayMode` | `string` | — | Value display format (`Value`, `Percent`, …). |
| `Format` | `string` | — | Custom format string for the value text. |
| `ValueWidth` | `number` | — | Width of the value text. |
| `Animate` | `boolean` | `true` | Tween the fill. |
| `Speed` | `number` | `nil` | Animation speed. |
| `AnimationDuration` | `number` | `nil` | Animation duration override. |
| `ControlGap` | `number` | `nil` | Gap between controls. |
| `Indeterminate` | `boolean` | `false` | Looping "working…" animation. |
| `IndeterminateText` | `string` | `""` | Text shown while indeterminate. |

Methods: `:Set(v)`, `:Get()`, `:GetPercentage()`, `:SetRange(min, max)`, `:SetMin(n)`, `:SetMax(n)`.

---

### Keybind

A rebindable keybind.

```lua
Tab:Keybind({
	Title = "Menu key",
	Value = "RightShift",   -- Enum.KeyCode name or EnumItem
	CanChange = true,
	Blacklist = { "Escape" },  -- Escape is always blocked
	Callback = function(key)
		print("rebound to", key)
	end,
})
```

| Argument | Type | Default | Description |
|---|---|---|---|
| `Title` | `string` | `"Keybind"` | Label. |
| `Desc` | `string` | `nil` | Secondary text. |
| `Value` | `string`/`Enum.KeyCode` | `"F"` | Initial key (KeyCode **name**). |
| `CanChange` | `boolean` | `true` | Allow the user to rebind. |
| `Blacklist` | `table` | `{}` | Keys that may not be bound. `Escape` is always blocked. |
| `Callback` | `function(keyName: string)` | `function() end` | Called on change. |

Methods: `:Lock()`, `:Unlock()`, `:Set(keyName)`.

---

### Input

Single-line input or multi-line textarea.

```lua
Tab:Input({
	Title = "Webhook",
	Placeholder = "https://…",
	Type = "Input",       -- or "Textarea"
	Value = "",
	ClearTextOnFocus = false,
	Callback = function(text)
		print("webhook:", text)
	end,
})
```

| Argument | Type | Default | Description |
|---|---|---|---|
| `Title` | `string` | `"Input"` | Label. |
| `Desc` | `string` | `nil` | Secondary text. |
| `Placeholder` | `string` | `""` | Placeholder text. |
| `Value` | `string` | `""` | Initial text. |
| `Type` | `string` | `"Input"` | `"Input"` (single line) or `"Textarea"` (multi-line). |
| `InputIcon` | `string` | `nil` | Icon inside the field. |
| `ClearTextOnFocus` | `boolean` | `false` | Clear when focused. |
| `OnChange` | `boolean` | `nil` | If truthy, `Callback` fires on **every keystroke**; otherwise on focus lost. |
| `Callback` | `function(text: string)` | `nil` | Called with the text. |

Methods: `:Lock()`, `:Unlock()`, `:Set(v)`, `:SetPlaceholder(v)`.

---

### Dropdown

Select one (or many) options from a menu.

```lua
Tab:Dropdown({
	Title = "Team",
	Values = { "Red", "Blue", "Green" },
	Value = "Blue",
	Multi = false,
	SearchBarEnabled = true,   -- filter options as you type
	Callback = function(value)
		print("team:", value)
	end,
})
```

| Argument | Type | Default | Description |
|---|---|---|---|
| `Title` | `string` | `"Dropdown"` | Label. |
| `Desc` | `string` | `nil` | Secondary text. |
| `Values` | `table` | `{}` | Array of option **strings**. |
| `Value` | `string`/`number`/`table` | `nil` | Initial selection. A number indexes into `Values`. If `Multi`, a table of selections. |
| `Multi` | `boolean` | `false` | Allow multiple selection. |
| `AllowNone` | `boolean` | `false` | Allow clearing the selection. |
| `MenuWidth` | `number` | `180` | Menu width in px. |
| `SearchBarEnabled` | `boolean` | `false` | Search field inside the menu. |
| `Callback` | `function(value)` | `nil` | Called with the selection (or array when `Multi`). |

Methods: `:Lock()`, `:Unlock()`, `:Refresh()`, `:Select(v)`, `:Open()`, `:Close()`. The menu sizes itself around the longest option; it toggles by clicking the trigger again and closes when clicking outside.

---

### Colorpicker

HSV color picker with optional transparency.

```lua
Tab:Colorpicker({
	Title = "Accent",
	Default = Color3.fromHex("#0091FF"),
	Transparency = 0,        -- 0..1
	Callback = function(color, transparency)
		print(color:ToHex(), transparency)
	end,
})
```

| Argument | Type | Default | Description |
|---|---|---|---|
| `Title` | `string` | `"Colorpicker"` | Label. |
| `Desc` | `string` | `nil` | Secondary text. |
| `Default` | `Color3` | `Color3.new(1,1,1)` | Initial color. |
| `Transparency` | `number` | `nil` | Initial transparency 0–1. |
| `Callback` | `function(color: Color3, transparency: number)` | `nil` | Called on change. |

Methods: `:Set(color, transparency?)`, `:Update(color, transparency?)`, `:Lock()`, `:Unlock()`.

> **[1.7.0]** The swatch outline is now a flat border instead of liquid glass.

---

### Code

Read-only, syntax-highlighted Lua code block.

```lua
Tab:Code({
	Title = "Example",
	Code = [[local Players = game:GetService("Players")]],
	Height = 150,
	CodeSize = 16,
	CanCopied = true,        -- show a copy button
	OnCopy = function()
		print("copied")
	end,
})
```

| Argument | Type | Default | Description |
|---|---|---|---|
| `Title` | `string` | `"Code"` | Label (also used for the header bar). |
| `Code` | `string` | `""` | Source text. |
| `Height` | `number` | `nil` | Fixed height in px. |
| `CodeSize` | `number` | `nil` | Font size. |
| `CodeTheme` | `table` | `nil` | Color overrides for the highlighter, e.g. `{ lua = Color3..., str = ..., call = ..., rbx = ..., operator = ..., boolean = ..., self_call = ..., local_property = ... }`. |
| `CanCopied` | `boolean` | `true` | Show the copy button. |
| `OnCopy` | `function` | `nil` | Called after copying. |

Methods: `:SetCode(code)`, `:Set(code)`, `:Destroy()`.

---

### Image

Displays an image with an aspect-ratio constraint.

```lua
Tab:Image({
	Image = "rbxassetid://1234567890",
	AspectRatio = "16:9",
	Radius = 10,
})
```

| Argument | Type | Default | Description |
|---|---|---|---|
| `Image` | `string` | `nil` | Image id (`rbxassetid://…`). |
| `AspectRatio` | `string` | `"16:9"` | `"X:Y"` aspect constraint. |
| `Radius` | `number` | window corner radius | Corner radius. |
| `UICorner` | `number` | — | Corner radius override. |

---

### Viewport

**The Viewport element.** Renders a 3D object/model inside the window via a `ViewportFrame` with optional orbit camera.

```lua
local model = workspace.MyModel:Clone()
model.Parent = nil

Tab:Viewport({
	Object = model,          -- Instance, required (e.g. a Model)
	Camera = nil,            -- optional custom Camera (defaults to a new one)
	Interactive = true,      -- drag to orbit, pinch/scroll to zoom
	Height = 200,            -- px
	Focused = true,          -- auto-fit camera onto the object
})
```

| Argument | Type | Default | Description |
|---|---|---|---|
| `Object` | `Instance` | **required** | The object to render. |
| `Camera` | `Camera` | `Instance.new("Camera")` | Custom camera. |
| `Interactive` | `boolean` | `false` | Allow drag-orbit / pinch-zoom with mouse and touch. |
| `Height` | `number` | `200` | Viewport height in px. |
| `Focused` | `boolean` | `true` | Frame the object on open. |

> **[1.7.0]** The Viewport background now uses the classic translucent element style (like every other element) instead of the solid `ElementBackground`. It remains fully interactive and is registered like any other element.

---

### Notice

**[1.7.0] New element.** A colored inline banner (info/success/warning/danger).

```lua
Tab:Notice({
	Variant = "Warning",        -- Info | Success | Warning | Danger (case-insensitive)
	Title = "Heads up",
	Desc = "Something needs your attention.",
	Dismissible = true,          -- show an ✕ button (default true)
	OnDismiss = function(notice)
		print("dismissed")
	end,
	Callback = function(notice)  -- alias of OnDismiss
	end,
})
```

| Argument | Type | Default | Description |
|---|---|---|---|
| `Variant` | `string` | `"Info"` | `Info` (blue), `Success` (green), `Warning` (orange), `Danger` (red). Unknown values fall back to `Info`. |
| `Title` | `string` | `""` | Notice title. |
| `Desc` | `string` | `nil` | Body text. |
| `Icon` / `IconSize` | `string`/`number` | per variant | Override the variant icon. |
| `Dismissible` | `boolean` | `true` | Show the dismiss (✕) button. |
| `OnDismiss` / `Callback` | `function(notice)` | `nil` | Called when dismissed. |
| `Color` | `Color3` | per variant | Tint override. |

The variant colors match the library's built-in accent hues, so a Notice looks native in every theme.

---

### Paragraph

Read-only rich text block, optionally with action buttons.

```lua
Tab:Paragraph({
	Title = "About",
	Desc = "Line one\nLine two",
	Buttons = {
		{ Title = "Learn more", Callback = function() end },
	},
})
```

| Argument | Type | Default | Description |
|---|---|---|---|
| `Title` | `string` | `nil` | Label. |
| `Desc` | `string` | `""` | Body text (supports `\n`). |
| `Buttons` | `table` | `nil` | Array of `{ Title = string, Icon = string?, Callback = function() end, Variant = string? }` (variant defaults to `"White"`; full width rows). Renders a button column. |
| `Hover` | `boolean` | `true` | Hover highlight. |
| `Color` | `string`/`Color3` | `nil` | Element tint override. |
| `TextOffset` | `number` | `nil` | Text offset override. |

---

### Section

A collapsible labeled container for other elements. Supports the same element methods.

```lua
local Section = Tab:Section({ Title = "Player", Icon = "user", Desc = "Player options", Opened = true })

Section:Toggle({ Title = "Walk speed" })
Section:Slider({ Title = "Speed", Value = { Min = 16, Max = 200, Default = 50 } })
```

| Argument | Type | Default | Description |
|---|---|---|---|
| `Title` | `string` | `"Section"` | Header title. |
| `Desc` | `string` | `nil` | Subtitle under the header. |
| `Icon` / `IconThemed` | `string`/`boolean` | `nil` | Header icon. |
| `Box` | `boolean` | `false` | Wrap contents in a box. |
| `BoxBorder` | `boolean` | `false` | Border on the box. |
| `Opened` | `boolean` | `false` | Start expanded. Sections with content can be expanded/collapsed by clicking the header. |
| `Color` | `string`/`Color3` | `nil` | Tint override. |
| `TextSize` / `DescTextSize` / `TextTransparency` / `DescTextTransparency` / `FontWeight` / `DescFontWeight` | — | defaults | Typography overrides. |

Methods: element methods (`:Button`, `:Toggle`, …) plus `:SetTitle`, `:SetDesc`, `:SetIcon`, `:Lock`, `:Highlight`, `:Destroy` as applicable.

---

### Group / HStack / VStack

Layout containers for placing elements side by side or stacked. They expose the same element methods.

```lua
local Row = Tab:HStack()
Row:Button({ Title = "A", Callback = function() end })
Row:Button({ Title = "B", Callback = function() end })

local Col = Tab:VStack()
Col:Paragraph({ Desc = "Status: ready" })
```

| Argument | Type | Default | Description |
|---|---|---|---|
| `AutoSpace` | `boolean` | `nil` | `HStack` only: auto-distribute space between children. |

> Elements inside groups use the NewElements shared-shape logic (inner corners are squared where elements touch). Group contents share the `Group` gap (1 px with NewElements, 6 px otherwise).

---

### Divider

A horizontal separator line. No arguments.

```lua
Tab:Divider()
```

---

### Space

Empty spacing. Useful inside `HStack`/`Group`.

```lua
Tab:Space({ Columns = 2 })   -- 2 * 7 px of space
```

| Argument | Type | Default | Description |
|---|---|---|---|
| `Columns` | `number` | `1` | Space units (1 unit = 7 px). |

---

### Video (unavailable)

`src/elements/Video.lua` exists but the element is **not registered** — the `Video` entry is commented out in `src/elements/Init.lua`. Calling `Tab:Video(...)` will error with "attempt to call a nil value". Use an `Image` with an asset id or a `Viewport` instead.

---

## Common element arguments

These work on (almost) every element:

| Argument | Type | Default | Description |
|---|---|---|---|
| `Locked` | `boolean` | `false` | Locks the element: it ignores interaction and shows a lock affordance. |
| `LockedTitle` | `string` | `nil` | Text shown on the locked overlay. |
| `Tags` | `table` | `nil` | Small tag chips rendered on the element. Each entry is `{ Title = string, Color = string?, ... }` — `Color` may be a theme tag name or `Color3`. Entries are clipped and horizontally scrollable when long. |
| `Flag` | `string` | `nil` | Registers the element with the config system (see [Flags & the config system](#flags--the-config-system)). Supported parsers: `Toggle`, `Dropdown`, `Input`, `Keybind`, `Slider`, `Colorpicker`. |

Every element also responds (where applicable) to: `:Lock()`, `:Unlock()`, `:SetTitle(t)`, `:SetDesc(d)`, `:SetImage(id, size)`, `:SetThumbnail(id, size)`, `:Highlight()`, `:Destroy()`. Destroying an element cleanly detaches it from tab/window registries — no stale index issues.

---

## Flags & the config system

Any element that supports configs accepts `Flag = "name"`. The flag name is unique per window.

```lua
local Window = WindUI:CreateWindow({ Title = "My Script", Folder = "MyScript" })

-- create (or fetch) a config; autoload=true loads it at creation and applies it to flagged elements
local Config = Window.ConfigManager:Config("settings", true)

local Tab = Window:Tab({ Title = "Main" })
Tab:Toggle({ Title = "God mode", Flag = "GodMode", Value = false })
Tab:Slider({ Title = "Speed", Flag = "Speed", Value = { Min = 16, Max = 250, Default = 50 } })

-- later, from anywhere:
Config:Save()     -- writes WindUI/<Folder>/config/settings.json
Config:Load()     -- reads the file and applies it
Config:Delete()   -- deletes the file
Config:GetData()  -- returns the decoded JSON table
```

Details:

- Flags of types without a parser (e.g. `Button`) are registered but not persisted.
- `Window.ConfigManager:AllConfigs()` lists config names; `:GetAutoLoadConfigs()` lists autoload configs; `:DeleteConfig(name)` deletes one.
- The config system is disabled in Studio and when executor file functions are missing (it warns and degrades to no-ops).
- Configs are stored at `WindUI/<Folder>/config/<name>.json`.

---

## KeySystem

Gates the window behind a license key. When `KeySystem` is present, `CreateWindow` blocks until the key validates (it shows the Key System dialog instead of the window).

```lua
local Window = WindUI:CreateWindow({
	Title = "My Script",
	Folder = "MyScript",
	KeySystem = {
		Title = "My Script",                 -- dialog title (defaults to window Title)
		Subtitle = "Key System",              -- small caps line under the title (defaults to "Key System") [1.7.0]
		Icon = "key",                         -- dialog badge icon (defaults to window Icon or "key") [1.7.0]
		Note = "Get your key from the <b>Get key</b> button.",  -- RichText body [1.7.0 card]
		URL = "https://linkvertise.com/…",   -- adds a "Get key" button that copies the link
		SaveKey = true,                       -- persist a valid key to disk
		Key = { "KEY-1", "KEY-2" },           -- static key list (string or table)
		-- or:
		KeyValidator = function(key)          -- custom validator (takes precedence over Key)
			return key == "hunter2"
		end,
	},
})
```

### Options

| Argument | Type | Description |
|---|---|---|
| `Title` | `string` | Dialog title. Defaults to the window `Title`. |
| `Subtitle` | `string` | Small line under the title. Defaults to `"Key System"`. **[1.7.0]** |
| `Icon` | `string` | Badge icon. Defaults to the window `Icon`, then `"key"`. **[1.7.0]** |
| `Note` | `string` | Body text. RichText (`<b>`, `<font>`) is supported; wrapped automatically. Rendered as a subtle card. |
| `URL` | `string` | If set, shows a **Get key** button that copies this URL to the clipboard. |
| `SaveKey` | `boolean` | When true, a valid key is written to `Folder/<hwid>.key` and auto-checked on next launch. |
| `Key` | `string`/`table` | Static valid key(s). Ignored when `API` or `KeyValidator` is set. |
| `KeyValidator` | `function(key): boolean` | Custom check (runs in `pcall`). Takes precedence over `Key`. |
| `API` | `table` | List of key-service entries — see below. |
| `Thumbnail` | `table` | `{ Image = string, Title = string?, Width = number? }` — split panel with a banner image (default width 200 px). |

Validation order: `KeyValidator` → (`API` services, in order) → static `Key` list. For `API` mode, every configured service is queried; the first one that validates wins.

### The dialog [1.7.0]

The dialog was redesigned:

- Header with an icon badge, title and subtitle.
- Note text rendered as a subtle rounded card.
- Key input with an inline **paste** button (uses the executor clipboard; shows "Pasted key from clipboard." on success).
- Inline **status line** (`Checking key…` / the provider's message / error) — no more silent failures.
- **Get key** opens a dropdown of the configured services; clicking a service copies its key link. Services that don't provide a link show a friendly notice instead of crashing.
- Verify runs off the input thread with re-entrancy protection.
- Dialog width clamps to the viewport (never exceeds small screens).
- `SaveKey` writes are `pcall`-wrapped — failing to save no longer blocks the window.

### Verification services (`API`)

```lua
KeySystem = {
	SaveKey = true,
	API = {
		{ Type = "platoboost", ServiceId = "…", Secret = "…" },
		{ Type = "keyauth",    Name = "MyApp", OwnerId = "…", Secret = "…", KeyLink = "https://…" },
	},
}
```

Built-in service types (`Type`):

| Type | Arguments | Notes |
|---|---|---|
| `platoboost` | `ServiceId`, `Secret` | Platoboost (platoboost.com) SDK. |
| `pandadevelopment` | `ServiceId` | Panda Development (pandauth) validation. |
| `luarmor` | `ScriptId`, `Discord` | Luarmor; `Copy` copies your Discord invite. |
| `junkiedevelopment` | `ServiceId`, `ApiKey`, `Provider` | Junkie Development SDK. |
| `keyauth` **[1.7.0]** | `Name`, `OwnerId`, `Secret?`, `Version?`, `KeyLink?` | KeyAuth (keyauth.win): init + license check with HWID. `Version` defaults to `"1.0"`. If `KeyLink` is set, "Get key" copies it. |
| `generic` **[1.7.0]** | `Name`, `Verify`, `Copy?` | Any provider, no HTTP code required — `Verify(key) -> boolean, string?`, `Copy()` copies your get-key link. Runs inside `pcall`. |

Multi-argument services are instantiated positionally (in `Args` declaration order — fixed in 1.7.0; the old code iterated with `next`, which could scramble arguments).

#### Registering your own service

You can also add providers at runtime; they appear in the "Get key" dropdown like built-ins:

```lua
WindUI.Services.myservice = {
	Name = "My Service",
	Icon = "key",                       -- lucide icon or rbxassetid://…
	Args = { "ApiToken" },               -- names read positionally from the API entry

	New = function(apiToken)
		return {
			Verify = function(key)
				local ok, res = pcall(function()
					return myHttpCheck(apiToken, key)   -- your code
				end)
				return ok and res == true, "Invalid key"
			end,
			Copy = function()
				setclipboard("https://example.com/getkey")
			end,
		}
	end,
}
```

Then: `{ Type = "myservice", ApiToken = "…" }` in `KeySystem.API`.

### Saved keys

With `SaveKey = true`, a valid key is stored in `<Folder>/<hwid>.key`. On launch, the saved key is re-validated (same path as a manual entry: `KeyValidator` → `API` → `Key`) and the window opens immediately when valid. If validation fails, the dialog opens again. File/network errors are `pcall`-wrapped and treated as "not valid".

---

## Notifications

```lua
WindUI:Notify({
	Title = "Done",
	Content = "The script has finished.",
	Icon = "check",          -- lucide icon name or rbxassetid://…
	IconThemed = true,        -- theme the icon
	Duration = 5,             -- seconds (default 5); the progress bar matches this
	Buttons = {               -- optional action buttons
		{ Title = "Undo", Icon = "undo-2", Callback = function() end, Variant = "Secondary" },
	},
	CanClose = true,          -- show the ✕ button (default true)
})
```

| Argument | Type | Default | Description |
|---|---|---|---|
| `Title` | `string` | `"Notification"` | Title. |
| `Content` | `string` | `nil` | Body text. |
| `Icon` / `IconThemed` | `string`/`boolean` | `nil` | Icon (26 px). |
| `Duration` | `number` | `5` | Lifetime in seconds; drives the progress bar. `0`/`nil` hides the bar. |
| `Buttons` | `table` | `{}` | `{ Title, Icon, Callback, Variant }` entries. Variants: `Primary`, `Secondary`, `Tertiary`, `White`. |
| `CanClose` | `boolean` | `true` | Allow dismissing. |
| `Background` / `BackgroundImageTransparency` | — | `nil` | Background overrides. |

Stacking is automatic; notifications slide in from the bottom center. `WindUI:SetNotificationLower(pixels)` offsets the stack from the bottom edge.

---

## Themes

`Theme = "<key>"` in `CreateWindow` (or `WindUI:SetTheme("<key>")`) selects a theme by **internal key** (not the display name):

| Key | Display name |
|---|---|
| `Dark` | Dark (default) |
| `Light` | Light |
| `Rose` | Rose |
| `Plant` | Plant |
| `Red` | Red |
| `Indigo` | Indigo |
| `Sky` | Sky |
| `Violet` | Violet |
| `Amber` | Amber |
| `Emerald` | Emerald |
| `Midnight` | Midnight |
| `Crimson` | Crimson |
| `MonokaiPro` | Monokai Pro |
| `CottonCandy` | Cotton Candy |
| `Mellowsi` | Mellowsi |
| `Rainbow` | Rainbow |
| `CatppuccinMocha` | Catppuccin Mocha **[1.7.0]** |
| `Nord` | Nord **[1.7.0]** |
| `RosePine` | Rosé Pine **[1.7.0]** |

### Custom themes

```lua
WindUI:AddTheme({
	Name = "My Theme",          -- unique; becomes the lookup key too
	Accent = Color3.fromHex("#0091FF"),   -- see src/themes/Init.lua for every tag
	Background = Color3.fromHex("#101010"),
	Text = Color3.new(1, 1, 1),
	-- …any tag from a built-in theme; missing tags fall back sensibly
})
WindUI:SetTheme("My Theme")
```

Gradient accents are supported via `WindUI:Gradient(stops, props)` (used by `Amber` and others):

```lua
Accent = WindUI:Gradient({
	["0"] = { Color = Color3.fromHex("#f59e0b"), Transparency = 0 },
	["100"] = { Color = Color3.fromHex("#b45309"), Transparency = 0 },
})
```

### Reacting to theme changes

```lua
WindUI:OnThemeChange(function(newTheme, previousTheme)
	print("theme switched to", newTheme.Name)
end)
```

`WindUI:GetThemes()` returns the theme tables, `WindUI:GetCurrentTheme()` the active one, `WindUI:GetTransparency()` the current transparency value.

> **Theme notes for [1.7.0]:** element rows keep the translucent `Text`-based background in every theme (NewElements never swaps backgrounds anymore). `Viewport` backdrop uses the same style. The legacy `ElementBackground` tags still exist in the theme files but are no longer used for element rows.

---

## Window methods

```lua
Window:Open()               -- animate open
Window:Close()              -- animate closed (toggle key)
Window:Destroy()            -- destroy the window entirely

Window:SelectTab(tab)       -- switch sidebar tab
Window:Section(config)      -- sidebar section (same element methods)
Window:Divider()            -- sidebar divider

Window:SetTitle(text)
Window:SetAuthor(text)
Window:SetSize(size)        -- UDim2
Window:SetToggleKey(keycode)
Window:SetBackgroundImage(id)
Window:SetBackgroundImageTransparency(v)
Window:SetBackgroundTransparency(v)
Window:IsResizable(bool)
Window:SetPanelBackground(bool)
Window:ToggleFullscreen()
Window:ToggleTransparency(v)
Window:EditOpenButton(config)   -- reconfigure the floating reopen button

Window:SetCurrentConfig(configModule)   -- advanced (config system)
Window.ConfigManager                     -- config entry point (see Flags)

-- Topbar buttons (e.g. custom action buttons next to minimize/close):
Window:CreateTopbarButton(name, icon, callback, layoutOrder?, iconThemed?, color?, iconSize?)
Window.Topbar:Button({ Name = "Refresh", Icon = "refresh-cw", Callback = function() end })
```

Events: `Window.OnOpenCallback`, `Window.OnCloseCallback` — assign functions to be called on open/close.

---

## Popups

Standalone modal dialogs (not tied to the window):

```lua
WindUI:Popup({
	Title = "Delete everything?",
	Content = "This cannot be undone.",
	Icon = "triangle-alert",
	Thumbnail = { Image = "rbxassetid://…" },  -- optional split banner
	Buttons = {
		{ Title = "Cancel",  Icon = "x",          Callback = function() end, Variant = "Tertiary" },
		{ Title = "Delete",  Icon = "trash-2",    Callback = function() end, Variant = "Primary" },
	},
})
```

Buttons use the same button variants as everywhere else (`Primary`, `Secondary`, `Tertiary`, `White`).

---

## Utility functions

```lua
WindUI:ToggleAcrylic(bool)    -- enable/disable the acrylic backdrop at runtime
WindUI:GetWindowSize()        -- current window size
WindUI:Gradient(stops, props) -- ColorSequence/gradient helper for theme authors
WindUI:Localization(config)   -- enable/override translations (see src/modules/Localization.lua)
WindUI:SetLanguage("en")      -- switch localization language
WindUI:SetFont(rbxFontId)     -- change the UI font
WindUI:SetNotificationLower(n)-- offset notifications from the bottom
WindUI:GenerateGUID()         -- HttpService GUID
WindUI.Services               -- the KeySystem service registry (extend at runtime)
WindUI.Creator                -- low-level: Creator.New / NewRoundFrame / SetThemeTag / Colors …
```

`WindUI.Creator` is public and stable-ish: `Creator.New(name, props, children)`, `Creator.NewRoundFrame(radius, shape, props, children)`, `Creator.Tween`, `Creator.SafeCallback`, `Creator.Icon(name)`, `Creator.Image(...)`. If you build custom elements on top of it, reuse `Creator` for automatic theming and cleanup (it tracks theme objects, connections and instances for you).

---

## Design notes

### Liquid glass policy **[1.7.0]**

Liquid glass is now limited to **chrome and borders**; element internals render flat:

- **Keeps glass:** the button outline (`Button`), tag borders (`Tag`), input/label field borders (opt out with `RemoveGlass`), the invisible search-bar border, sidebar tab borders.
- **Flat now:** the toggle knob (both the old white spritesheet animation and the highlight ring), the slider thumb highlight, the checkbox stroke, the dropdown item highlight, the colorpicker swatch outline.

### NewElements **[1.7.0]**

`NewElements` (default **on**) controls the *layout* layer only: 23 px corner radius, 10 px padding, larger interactive targets, wider pill toggle/slider thumbs, the shared-shape logic that rounds only outer corners of touching elements, and 1 px group gaps. It deliberately does **not** change element backgrounds — rows always use the classic translucent style. Set `NewElements = false` in `CreateWindow` to opt out of all of it.

### Performance

- Theme bindings, font objects and localization registries use weak-keyed tables; destroyed objects no longer leak.
- `Element:Destroy()` detaches cleanly from tab/window registries (identity-based removal, no stale indices).
- Hover gradients are set up once per element, not per hover.
- `Notification:Close()` no longer blocks the caller.
- Viewport sizing re-clamps on window resize; drag positions clamp to the viewport with a margin.

---

## FAQ / caveats

**Can I call `CreateWindow` twice?** No — the second call warns and returns `nil`. Destroy the window first (`Window:Destroy()`).

**Why is my `Theme = "Catppuccin Mocha"` not applied?** `Theme` takes the internal **key**, not the display name: use `"CatppuccinMocha"`, `"MonokaiPro"`, `"CottonCandy"`, etc.

**`Tab:Video(...)` errors with a nil call.** The Video element is disabled in this build (registration is commented out). See [Video (unavailable)](#video-unavailable).

**Config flags don't save.** The config system needs executor file functions and `Window.Folder` (auto-created from `Title` when omitted). In Studio it is disabled with a warning. Only `Toggle`, `Dropdown`, `Input`, `Keybind`, `Slider` and `Colorpicker` have save/load parsers.

**KeySystem opens but verification always fails.** Check that (a) your `API` entries match a registered service `Type`, (b) the arguments match that service's `Args` (e.g. `platoboost` needs `ServiceId` and `Secret`), and (c) HTTP is available in your executor. The 1.7.0 dialog shows the provider's error message inline — read the status line.

**`writefile` fails for the saved key.** The key path is `<Folder>/<hwid>.key` and requires `writefile`; 1.7.0 wraps it in `pcall`, so a failure no longer blocks the window — it just won't persist the key.

**Where are notifications shown?** Bottom-center, stacked. They do not depend on a window.

**Studio support?** The library renders but executor-dependent features (file configs, saved keys, HTTP verification, acrylic blur) degrade gracefully or no-op in Studio.
