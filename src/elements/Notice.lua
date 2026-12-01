local Creator = require("../modules/Creator")
local New = Creator.New
local Tween = Creator.Tween

local Element = {}

-- Variant palette. Colors match the library's built-in accent hues so a
-- Notice always feels native to every theme.
local VARIANTS = {
	Info = {
		Color = Color3.fromHex("#0091FF"),
		Icon = "info",
	},
	Success = {
		Color = Color3.fromHex("#33C759"),
		Icon = "check",
	},
	Warning = {
		Color = Color3.fromHex("#FF9500"),
		Icon = "triangle-alert",
	},
	Danger = {
		Color = Color3.fromHex("#FF3B30"),
		Icon = "x",
	},
}

local function ResolveVariant(Variant)
	if typeof(Variant) == "string" then
		local normalized = Variant:sub(1, 1):upper() .. Variant:sub(2):lower()
		local data = VARIANTS[normalized]

		if data then
			return normalized, data
		end
	end

	return "Info", VARIANTS.Info
end

-- Tags (and their icons) live inside a ScrollingFrame; the rest of the image
-- labels inside a Notice are the variant icon itself.
local function IsInsideScrollingFrame(instance)
	local current = instance.Parent

	while current do
		if current:IsA("ScrollingFrame") then
			return true
		end
		current = current.Parent
	end

	return false
end

function Element:New(Config)
	local Variant, VariantData = ResolveVariant(Config.Variant)

	local Notice = {
		__type = "Notice",
		Title = Config.Title or "Notice",
		Desc = Config.Desc or nil,
		Variant = Variant,

		Icon = Config.Icon or VariantData.Icon,
		IconThemed = Config.IconThemed or false,

		-- Solid tinted surface, consistent with colored Buttons.
		Color = VariantData.Color,

		Justify = Config.Justify or "Between",

		Locked = Config.Locked or false,
		LockedTitle = Config.LockedTitle,

		Dismissible = Config.Dismissible ~= false,

		Callback = Config.Callback,
		OnDismiss = Config.OnDismiss,

		UIElements = {},
	}

	local CanCallback = true
	local Dismissed = false

	Notice.NoticeFrame = require("../components/window/Element")({
		Title = Notice.Title,
		Desc = Notice.Desc,

		Image = Notice.Icon,
		ImageSize = Config.IconSize or 26,
		IconThemed = Notice.IconThemed,

		Parent = Config.Parent,
		Color = Notice.Color,
		Justify = Notice.Justify,

		TextOffset = Notice.Dismissible and 44 or 20,
		Hover = Config.Hover ~= false,
		Scalable = true,

		Tab = Config.Tab,
		Index = Config.Index,
		ElementTable = Notice,
		ParentConfig = Config,

		Size = Config.Size,
		Tags = Config.Tags,
	})

	-- Tint the variant icon to a readable color for the tinted surface
	-- (tag icons are left alone).
	for _, descendant in next, Notice.NoticeFrame.UIElements.Container:GetDescendants() do
		if descendant:IsA("ImageLabel") and not IsInsideScrollingFrame(descendant) then
			Notice.NoticeFrame:Colorize(descendant, "ImageColor3")
		end
	end

	-- / Dismiss Button /

	if Notice.Dismissible then
		local DismissIconData = Creator.Icon("x")
		local DismissIconColor = Creator.GetTextColorForHSB(Notice.Color)

		local DismissButton = New("ImageButton", {
			Size = UDim2.new(0, 30, 0, 30),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			LayoutOrder = 99999,
			ZIndex = 5,
			Name = "DismissButton",
			Parent = Notice.NoticeFrame.UIElements.Main,
		}, {
			New("ImageLabel", {
				Image = DismissIconData and DismissIconData[1],
				ImageRectOffset = DismissIconData and DismissIconData[2] and DismissIconData[2].ImageRectPosition,
				ImageRectSize = DismissIconData and DismissIconData[2] and DismissIconData[2].ImageRectSize,

				Size = UDim2.new(0, 16, 0, 16),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				ImageColor3 = DismissIconColor,
				ImageTransparency = 0.25,
				Name = "Icon",
			}),
		})

		Notice.UIElements.DismissButton = DismissButton

		local function UpdateDismissTransparency(target)
			Tween(DismissButton.Icon, 0.15, { ImageTransparency = target }):Play()
		end

		Creator.AddSignal(DismissButton.MouseEnter, function()
			UpdateDismissTransparency(0)
		end)
		Creator.AddSignal(DismissButton.MouseLeave, function()
			UpdateDismissTransparency(0.25)
		end)
		Creator.AddSignal(DismissButton.InputEnded, function()
			UpdateDismissTransparency(0.25)
		end)

		Creator.AddSignal(DismissButton.MouseButton1Click, function()
			if Dismissed then
				return
			end
			Dismissed = true

			if Notice.OnDismiss then
				Creator.SafeCallback(Notice.OnDismiss, Notice)
			end

			-- The element loader attaches `Destroy` to this same table,
			-- removing it from the window/tab registries and re-shaping
			-- the remaining elements. It exists by the time any click can
			-- fire, so defering is safe.
			task.defer(function()
				if Notice.Destroy then
					Notice:Destroy()
				end
			end)
		end)
	end

	function Notice:Lock()
		Notice.Locked = true
		CanCallback = false
		return Notice.NoticeFrame:Lock(Notice.LockedTitle)
	end
	function Notice:Unlock()
		Notice.Locked = false
		CanCallback = true
		return Notice.NoticeFrame:Unlock()
	end

	if Notice.Locked then
		Notice:Lock()
	end

	if Notice.Callback then
		Creator.AddSignal(Notice.NoticeFrame.UIElements.Main.MouseButton1Click, function()
			if CanCallback then
				Creator.SafeCallback(Notice.Callback, Notice)
			end
		end)
	end

	return Notice.__type, Notice
end

return Element
