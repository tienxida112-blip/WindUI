local Toggle = {}

local Creator = require("../../modules/Creator")
local New = Creator.New
local Tween = Creator.Tween

local UserInputService = game:GetService("UserInputService")

function Toggle.New(Value, Icon, IconSize, Parent, Callback, NewElement, Config)
	-- NOTE: the knob uses a flat, fully-opaque fill. Liquid glass was removed
	-- from element internals (toggle/slider knobs) — glass stays on chrome
	-- like buttons, windows and borders only.
	local Toggle = {}

	local Radius = 24 / 2
	local IconToggleFrame
	local IconData = Creator.Icon(Icon)
	if Icon and Icon ~= "" and IconData then
		IconToggleFrame = New("ImageLabel", {
			Size = UDim2.new(0, 20 - 7, 0, 20 - 7),
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			Image = IconData[1],
			ImageRectOffset = IconData[2].ImageRectPosition,
			ImageRectSize = IconData[2].ImageRectSize,
			ImageTransparency = 1,
			ImageColor3 = Color3.new(0, 0, 0),
		})
	end

	local ToggleContainer = New("Frame", {
		Size = UDim2.new(0, 2, 0, 26),
		BackgroundTransparency = 1,
		Parent = Parent,
	})

	local ToggleFrame = Creator.NewRoundFrame(Radius, "Squircle", {
		ImageTransparency = 0.85,
		ThemeTag = {
			ImageColor3 = "Text",
		},
		Parent = ToggleContainer,
		Size = UDim2.new(0, NewElement and (24 + 24 + 4) or (24 * 1.7), 0, 24),
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		Name = "ToggleFrame",
	}, {
		Creator.NewRoundFrame(Radius, "Squircle", {
			Size = UDim2.new(1, 0, 1, 0),
			Name = "Layer",
			ThemeTag = {
				ImageColor3 = "Toggle",
			},
			ImageTransparency = 1, -- 0
		}),
		Creator.NewRoundFrame(Radius, "SquircleOutline", {
			Size = UDim2.new(1, 0, 1, 0),
			Name = "Stroke",
			ImageColor3 = Color3.new(1, 1, 1),
			ImageTransparency = 1, -- .95
		}, {
			New("UIGradient", {
				Rotation = 90,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(1, 1),
				}),
			}),
		}),

		--bar
		Creator.NewRoundFrame(Radius, "Squircle", {
			Size = UDim2.new(0, NewElement and 30 or 20, 0, 20),
			Position = UDim2.new(0, 2, 0.5, 0),
			AnchorPoint = Vector2.new(0, 0.5),
			ImageTransparency = 1,
			Name = "Frame",
		}, {
			Creator.NewRoundFrame(Radius, "Squircle", {
				Size = UDim2.new(1, 0, 1, 0),
				ImageTransparency = 0,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				Name = "Bar",
			}, {
				Creator.New("Frame", {
					Size = UDim2.new(1, 0, 1, 0),
					BackgroundColor3 = Color3.new(1, 1, 1),
					Name = "Highlight",
					BackgroundTransparency = 1,
				}, {
					Creator.NewRoundFrame(Radius, "Squircle", {
						Size = UDim2.new(1, 0, 1, 0),
						Name = "GlassBackground",
						ImageTransparency = 0,
						ThemeTag = {
							ImageColor3 = "ElementBackground",
						},
						ZIndex = -1,
					}),
					Creator.NewRoundFrame(Radius, "Squircle", {
						Size = UDim2.new(1, 0, 1, 0),
						Name = "BarOverlay",
						ThemeTag = {
							ImageColor3 = "ToggleBar",
						},
						ZIndex = 999,
					}),
				}),
				IconToggleFrame,
				New("UIScale", {
					Scale = 1, -- 1.66
				}),
			}),
		}),
		New("TextButton", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Position = UDim2.new(0.5, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Name = "Hitbox",
			Text = "",
		}),
	})

	local dragConnection
	local endConnection
	local startX
	local FrameWidth = NewElement and 30 or 20
	local ToggleWidth = ToggleFrame.Size.X.Offset

	function Toggle:Set(Toggled, isCallback, isAnim)
		if not isAnim then
			Tween(ToggleFrame.Frame, 0.35, {
				Position = UDim2.new(0, Toggled and (ToggleWidth - FrameWidth - 2) or 2, 0.5, 0),
			}, Enum.EasingStyle.Back, Enum.EasingDirection.Out):Play()
		else
			ToggleFrame.Frame.Position = UDim2.new(0, Toggled and (ToggleWidth - FrameWidth - 2) or 2, 0.5, 0)
		end

		if Toggled then
			Tween(ToggleFrame.Layer, 0.1, {
				ImageTransparency = 0,
			}):Play()

			if IconToggleFrame then
				Tween(IconToggleFrame, 0.1, {
					ImageTransparency = 0,
				}):Play()
			end
		else
			Tween(ToggleFrame.Layer, 0.1, {
				ImageTransparency = 1,
			}):Play()
			if IconToggleFrame then
				Tween(IconToggleFrame, 0.1, {
					ImageTransparency = 1,
				}):Play()
			end
		end

		isCallback = isCallback ~= false

		task.spawn(function()
			if Callback and isCallback then
				Creator.SafeCallback(Callback, Toggled)
			end
		end)
	end

	function Toggle:Animate(input, ToggleObj)
		if not Config.Window.IsToggleDragging then
			Config.Window.IsToggleDragging = true

			local startMouseX = input.Position.X
			local startMouseY = input.Position.Y
			local startFrameX = ToggleFrame.Frame.Position.X.Offset
			local isScrolling = false
			local hasDragged = false

			Tween(
				ToggleFrame.Frame.Bar.UIScale,
				0.28,
				{ Scale = 1.5 },
				Enum.EasingStyle.Quint,
				Enum.EasingDirection.Out
			):Play()
			Tween(
				ToggleFrame.Frame.Bar.Highlight.BarOverlay,
				0.28,
				{ ImageTransparency = 0.86 },
				Enum.EasingStyle.Quint,
				Enum.EasingDirection.Out
			):Play()

			if dragConnection then
				dragConnection:Disconnect()
			end

			dragConnection = UserInputService.InputChanged:Connect(function(inputChanged)
				if not Config.Window.IsToggleDragging then
					return
				end
				if
					inputChanged.UserInputType ~= Enum.UserInputType.MouseMovement
					and inputChanged.UserInputType ~= Enum.UserInputType.Touch
				then
					return
				end
				if isScrolling then
					return
				end

				local deltaX = math.abs(inputChanged.Position.X - startMouseX)
				local deltaY = math.abs(inputChanged.Position.Y - startMouseY)

				if not hasDragged and deltaX > 8 then
					hasDragged = true
				end

				local mouseDelta = inputChanged.Position.X - startMouseX
				local newX = math.max(2, math.min(startFrameX + mouseDelta, ToggleWidth - FrameWidth - 2))

				Tween(ToggleFrame.Frame, 0.12, {
					Position = UDim2.new(0, newX, 0.5, 0),
				}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			end)

			if endConnection then
				endConnection:Disconnect()
			end

			endConnection = UserInputService.InputEnded:Connect(function(inputEnded)
				if not Config.Window.IsToggleDragging then
					return
				end
				if
					inputEnded.UserInputType ~= Enum.UserInputType.MouseButton1
					and inputEnded.UserInputType ~= Enum.UserInputType.Touch
				then
					return
				end

				Config.Window.IsToggleDragging = false

				if dragConnection then
					dragConnection:Disconnect()
					dragConnection = nil
				end
				if endConnection then
					endConnection:Disconnect()
					endConnection = nil
				end

				Config.WindUI.CurrentInput = nil

				if isScrolling then
					return
				end

				if not hasDragged then
					ToggleObj:Set(not ToggleObj.Value, true, false)
				else
					local currentX = ToggleFrame.Frame.Position.X.Offset
					local barCenter = currentX + FrameWidth / 2
					local newValue = barCenter > ToggleWidth / 2
					ToggleObj:Set(newValue, true, false)
				end

				Tween(
					ToggleFrame.Frame.Bar.UIScale,
					0.23,
					{ Scale = 1 },
					Enum.EasingStyle.Quint,
					Enum.EasingDirection.Out
				):Play()
				Tween(
					ToggleFrame.Frame.Bar.Highlight.BarOverlay,
					0.23,
					{ ImageTransparency = 0 },
					Enum.EasingStyle.Quint,
					Enum.EasingDirection.Out
				):Play()
			end)
		end
	end

	return ToggleContainer, Toggle
end

return Toggle
