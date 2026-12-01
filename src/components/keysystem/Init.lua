local KeySystem = {}

local Creator = require("../../core/Creator")
local New = Creator.New
local Tween = Creator.Tween

local CreateButton = require("../ui/Button").New
local CreateInput = require("../ui/Input").New

local STATUS_INFO = Color3.fromRGB(255, 255, 255)
local STATUS_SUCCESS = Color3.fromRGB(134, 239, 172)
local STATUS_ERROR = Color3.fromRGB(252, 165, 165)

function KeySystem.new(Config, Filename, func, keyValidator)
	local KeyDialogInit = require("../window/Dialog")
	local KeyDialog =
		KeyDialogInit.Create(true, "Popup", Config.Window, Config.WindUI, Config.WindUI.ScreenGui.KeySystem)

	local Services = {}

	local EnteredKey
	local IsChecking = false

	local ThumbnailSize = (Config.KeySystem.Thumbnail and Config.KeySystem.Thumbnail.Width) or 200

	local UISize = 430
	if Config.KeySystem.Thumbnail and Config.KeySystem.Thumbnail.Image then
		UISize = 430 + (ThumbnailSize / 2)
	end
	-- never exceed the screen on smaller devices
	local okBounds, viewport = pcall(function()
		return game:GetService("Workspace").CurrentCamera.ViewportSize
	end)
	if okBounds and viewport then
		UISize = math.min(UISize, math.max(320, viewport.X - 48))
	end

	KeyDialog.UIElements.Main.AutomaticSize = "Y"
	KeyDialog.UIElements.Main.Size = UDim2.new(0, UISize, 0, 0)

	-- status line under the input, updated on every attempt
	local StatusLabel = New("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = "Y",
		Text = "",
		TextSize = 13,
		FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
		TextXAlignment = "Left",
		TextWrapped = true,
		TextColor3 = STATUS_INFO,
		TextTransparency = 0.15,
	})

	local function setStatus(message, color)
		StatusLabel.Text = message or ""
		StatusLabel.TextColor3 = color or STATUS_INFO
		StatusLabel.TextTransparency = message and message ~= "" and 0.1 or 1
	end

	--================ HEADER ================--

	local headerIcon = (Config.KeySystem.Icon or Config.Icon or "key")
	local HeaderIconFrame
	if headerIcon and headerIcon ~= "" then
		HeaderIconFrame =
			Creator.Image(headerIcon, "KeySystem:" .. tostring(headerIcon), 0, "Temp", "KeySystem", Config.IconThemed)
		HeaderIconFrame.Size = UDim2.new(0, 22, 0, 22)
		HeaderIconFrame.AnchorPoint = Vector2.new(0.5, 0.5)
		HeaderIconFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
	end

	local IconBadge = New("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(0, 46, 0, 46),
	}, {
		Creator.NewRoundFrame(13, "Squircle", {
			Size = UDim2.new(1, 0, 1, 0),
			ThemeTag = {
				ImageColor3 = "Text",
			},
			ImageTransparency = 0.92,
			Name = "Badge",
		}),
		HeaderIconFrame,
	})

	local Title = New("TextLabel", {
		AutomaticSize = "XY",
		BackgroundTransparency = 1,
		Text = Config.KeySystem.Title or Config.Title or "Script",
		FontFace = Font.new(Creator.Font, Enum.FontWeight.SemiBold),
		ThemeTag = {
			TextColor3 = "Text",
		},
		TextSize = 19,
		TextXAlignment = "Left",
	})

	local Subtitle = New("TextLabel", {
		AutomaticSize = "XY",
		BackgroundTransparency = 1,
		Text = Config.KeySystem.Subtitle or "Key System",
		FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
		ThemeTag = {
			TextColor3 = "Text",
		},
		TextTransparency = 0.42,
		TextSize = 13,
		TextXAlignment = "Left",
	})

	local TitleStack = New("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, -58, 0, 0),
		AutomaticSize = "Y",
	}, {
		New("UIListLayout", {
			FillDirection = "Vertical",
			Padding = UDim.new(0, 2),
		}),
		Title,
		Subtitle,
	})

	local TitleContainer = New("Frame", {
		AutomaticSize = "Y",
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
	}, {
		New("UIListLayout", {
			FillDirection = "Horizontal",
			Padding = UDim.new(0, 12),
			VerticalAlignment = "Center",
		}),
		IconBadge,
		TitleStack,
	})

	--================ NOTE CARD ================--

	local NoteCard
	if Config.KeySystem.Note and Config.KeySystem.Note ~= "" then
		NoteCard = Creator.NewRoundFrame(12, "Squircle", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = "Y",
			ThemeTag = {
				ImageColor3 = "Text",
			},
			ImageTransparency = 0.93,
		}, {
			New("UIPadding", {
				PaddingTop = UDim.new(0, 11),
				PaddingBottom = UDim.new(0, 11),
				PaddingLeft = UDim.new(0, 12),
				PaddingRight = UDim.new(0, 12),
			}),
			New("TextLabel", {
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = "Y",
				FontFace = Font.new(Creator.Font, Enum.FontWeight.Regular),
				TextXAlignment = "Left",
				Text = Config.KeySystem.Note,
				TextSize = 15,
				TextTransparency = 0.18,
				ThemeTag = {
					TextColor3 = "Text",
				},
				BackgroundTransparency = 1,
				RichText = true,
				TextWrapped = true,
			}),
		})
	end

	--================ INPUT + PASTE ================--

	local InputFrame = CreateInput("Enter your key…", "key", nil, "Input", function(k)
		EnteredKey = k
	end)
	InputFrame.Size = UDim2.new(1, -50, 0, 42)

	local KeyTextBox = InputFrame:FindFirstChildWhichIsA("TextBox", true)

	local PasteButton = New("TextButton", {
		Size = UDim2.new(0, 42, 1, 0),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Name = "PasteButton",
	}, {
		Creator.NewRoundFrame(10, "Squircle", {
			Size = UDim2.new(1, 0, 1, 0),
			ThemeTag = {
				ImageColor3 = "Text",
			},
			ImageTransparency = 0.9,
			Name = "Background",
		}),
		(function()
			local iconData = Creator.Icon("clipboard")
			if not iconData then
				return nil
			end
			return New("ImageLabel", {
				Image = iconData[1],
				ImageRectSize = iconData[2].ImageRectSize,
				ImageRectOffset = iconData[2].ImageRectPosition,
				Size = UDim2.new(0, 17, 0, 17),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				BackgroundTransparency = 1,
				ThemeTag = {
					ImageColor3 = "Icon",
				},
			})
		end)(),
	})

	Creator.AddSignal(PasteButton.MouseEnter, function()
		Tween(PasteButton.Background, 0.1, { ImageTransparency = 0.85 }):Play()
	end)
	Creator.AddSignal(PasteButton.MouseLeave, function()
		Tween(PasteButton.Background, 0.1, { ImageTransparency = 0.9 }):Play()
	end)
	Creator.AddSignal(PasteButton.MouseButton1Click, function()
		local ok, clipboard = pcall(function()
			return getclipboard and getclipboard()
		end)

		if ok and clipboard and tostring(clipboard) ~= "" then
			local value = tostring(clipboard):gsub("%s+", "")
			if KeyTextBox then
				KeyTextBox.Text = value
			end
			EnteredKey = value
			setStatus("Pasted key from clipboard.", STATUS_SUCCESS)
		else
			setStatus("Clipboard is empty or unavailable.", STATUS_ERROR)
		end
	end)

	local InputRow = New("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 42),
	}, {
		New("UIListLayout", {
			FillDirection = "Horizontal",
			Padding = UDim.new(0, 8),
			VerticalAlignment = "Center",
		}),
		InputFrame,
		PasteButton,
	})

	--================ BUTTONS ================--

	local ButtonsContainer = New("Frame", {
		Size = UDim2.new(1, 0, 0, 44),
		BackgroundTransparency = 1,
	}, {
		New("Frame", {
			BackgroundTransparency = 1,
			AutomaticSize = "X",
			Size = UDim2.new(0, 0, 1, 0),
		}, {
			New("UIListLayout", {
				Padding = UDim.new(0, 9),
				FillDirection = "Horizontal",
				VerticalAlignment = "Center",
			}),
		}),
	})

	local ThumbnailFrame
	if Config.KeySystem.Thumbnail and Config.KeySystem.Thumbnail.Image then
		local ThumbnailTitle
		if Config.KeySystem.Thumbnail.Title then
			ThumbnailTitle = New("TextLabel", {
				Text = Config.KeySystem.Thumbnail.Title,
				ThemeTag = {
					TextColor3 = "Text",
				},
				TextSize = 18,
				FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
				BackgroundTransparency = 1,
				AutomaticSize = "XY",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
			})
		end
		ThumbnailFrame = New("ImageLabel", {
			Image = Config.KeySystem.Thumbnail.Image,
			BackgroundTransparency = 1,
			Size = UDim2.new(0, ThumbnailSize, 1, -14),
			Position = UDim2.new(0, 7, 0, 7),
			Parent = KeyDialog.UIElements.Main,
			ScaleType = "Crop",
		}, {
			ThumbnailTitle,
			New("UICorner", {
				CornerRadius = UDim.new(0, 20),
			}),
		})
	end

	local MainFrame = New("Frame", {
		Size = UDim2.new(1, ThumbnailFrame and -ThumbnailSize or 0, 1, 0),
		Position = UDim2.new(0, ThumbnailFrame and ThumbnailSize or 0, 0, 0),
		BackgroundTransparency = 1,
		Parent = KeyDialog.UIElements.Main,
	}, {
		New("UIListLayout", {
			Padding = UDim.new(0, 16),
			FillDirection = "Vertical",
		}),
		TitleContainer,
		NoteCard,
		InputRow,
		StatusLabel,
		ButtonsContainer,
		New("UIPadding", {
			PaddingTop = UDim.new(0, 20),
			PaddingLeft = UDim.new(0, 20),
			PaddingRight = UDim.new(0, 20),
			PaddingBottom = UDim.new(0, 20),
		}),
	})

	local ExitButton = CreateButton("Exit", "log-out", function()
		KeyDialog:Close()()
	end, "Tertiary", ButtonsContainer.Frame)
	ExitButton.Size = UDim2.new(0, 0, 0, 44)

	if ThumbnailFrame then
		ExitButton.Parent = ThumbnailFrame
		ExitButton.Size = UDim2.new(0, 0, 0, 42)
		ExitButton.Position = UDim2.new(0, 12, 1, -12)
		ExitButton.AnchorPoint = Vector2.new(0, 1)
	end

	if Config.KeySystem.URL then
		local GetKeyButton = CreateButton("Get key", "key", function()
			local fsetclipboard = setclipboard or toclipboard
			local ok = fsetclipboard and pcall(fsetclipboard, Config.KeySystem.URL)

			if ok then
				Config.WindUI:Notify({
					Title = "Key System",
					Content = "Key link copied to clipboard.",
					Icon = "key",
				})
			else
				Config.WindUI:Notify({
					Title = "Key System",
					Content = "Unable to access the clipboard.",
					Icon = "triangle-alert",
				})
			end
		end, "Secondary", ButtonsContainer.Frame)
		GetKeyButton.Size = UDim2.new(0, 0, 0, 44)
	end

	if Config.KeySystem.API then
		local Width = 250
		local Opened = false
		local ButtonFrame = CreateButton("Get key", "key", nil, "Secondary", ButtonsContainer.Frame)
		ButtonFrame.Size = UDim2.new(0, 0, 0, 44)

		local Divider = Creator.NewRoundFrame(99, "Squircle", {
			Size = UDim2.new(0, 1, 0, 20),
			ThemeTag = {
				ImageColor3 = "Text",
			},
			ImageTransparency = 0.85,
		})

		local DividerContainer = New("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(0, 0, 0, 44),
			AutomaticSize = "X",
			Parent = ButtonFrame.Frame,
		}, {
			Divider,
			New("UIListLayout", {
				FillDirection = "Horizontal",
				HorizontalAlignment = "Center",
				VerticalAlignment = "Center",
			}),
			New("UIPadding", {
				PaddingLeft = UDim.new(0, 6),
				PaddingRight = UDim.new(0, 6),
			}),
		})

		local ChevronDown = Creator.Image("chevron-down", "chevron-down", 0, "Temp", "KeySystem", true)
		ChevronDown.Size = UDim2.new(1, 0, 1, 0)

		local IconContainer = New("Frame", {
			Size = UDim2.new(0, 21, 0, 21),
			Parent = ButtonFrame.Frame,
			BackgroundTransparency = 1,
		}, {
			ChevronDown,
		})

		local DropdownFrame = Creator.NewRoundFrame(14, "Squircle", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = "Y",
			ThemeTag = {
				ImageColor3 = "Background",
			},
		}, {
			New("UIPadding", {
				PaddingTop = UDim.new(0, 5),
				PaddingLeft = UDim.new(0, 5),
				PaddingRight = UDim.new(0, 5),
				PaddingBottom = UDim.new(0, 5),
			}),
			New("UIListLayout", {
				FillDirection = "Vertical",
				Padding = UDim.new(0, 5),
			}),
		})

		local DropdownContainer = New("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(0, Width, 0, 0),
			ClipsDescendants = true,
			AnchorPoint = Vector2.new(1, 0),
			Parent = ButtonFrame,
			Position = UDim2.new(1, 0, 1, 15),
		}, {
			DropdownFrame,
		})

		New("TextLabel", {
			Text = "Select service",
			BackgroundTransparency = 1,
			FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
			ThemeTag = { TextColor3 = "Text" },
			TextTransparency = 0.3,
			TextSize = 13,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = "Y",
			TextWrapped = true,
			TextXAlignment = "Left",
			Parent = DropdownFrame,
		}, {
			New("UIPadding", {
				PaddingTop = UDim.new(0, 10),
				PaddingLeft = UDim.new(0, 10),
				PaddingRight = UDim.new(0, 10),
				PaddingBottom = UDim.new(0, 6),
			}),
		})

		for _, i in next, Config.KeySystem.API do
			local serviceDef = Config.WindUI.Services[i.Type]

			if not serviceDef then
				Config.WindUI:Notify({
					Title = "Key System",
					Content = "Unknown key service type: " .. tostring(i.Type),
					Icon = "triangle-alert",
				})
			else
				local args = {}
				for index, argName in ipairs(serviceDef.Args) do
					args[index] = i[argName]
				end

				local okService, serviceInstance = pcall(serviceDef.New, table.unpack(args))
				if okService and serviceInstance then
					serviceInstance.Type = i.Type
					table.insert(Services, serviceInstance)
				else
					Config.WindUI:Notify({
						Title = "Key System",
						Content = "Failed to load service: " .. tostring(i.Title or serviceDef.Name or i.Type),
						Icon = "triangle-alert",
					})
					serviceInstance = nil
				end

				local iconName = i.Icon or serviceDef.Icon or "key"
				local IconFrame = Creator.Image(iconName, iconName, 0, "Temp", "KeySystem", true)
				IconFrame.Size = UDim2.new(0, 22, 0, 22)

				local APIFrame = Creator.NewRoundFrame(10, "Squircle", {
					Size = UDim2.new(1, 0, 0, 0),
					ThemeTag = { ImageColor3 = "Text" },
					ImageTransparency = 1,
					Parent = DropdownFrame,
					AutomaticSize = "Y",
				}, {
					New("UIListLayout", {
						FillDirection = "Horizontal",
						Padding = UDim.new(0, 10),
						VerticalAlignment = "Center",
					}),
					IconFrame,
					New("UIPadding", {
						PaddingTop = UDim.new(0, 9),
						PaddingLeft = UDim.new(0, 10),
						PaddingRight = UDim.new(0, 10),
						PaddingBottom = UDim.new(0, 9),
					}),
					New("Frame", {
						BackgroundTransparency = 1,
						Size = UDim2.new(1, -32, 0, 0),
						AutomaticSize = "Y",
					}, {
						New("UIListLayout", {
							FillDirection = "Vertical",
							Padding = UDim.new(0, 2),
							HorizontalAlignment = "Center",
						}),
						New("TextLabel", {
							Text = i.Title or serviceDef.Name,
							BackgroundTransparency = 1,
							FontFace = Font.new(Creator.Font, Enum.FontWeight.Medium),
							ThemeTag = { TextColor3 = "Text" },
							TextTransparency = 0.05,
							TextSize = 15,
							Size = UDim2.new(1, 0, 0, 0),
							AutomaticSize = "Y",
							TextWrapped = true,
							TextXAlignment = "Left",
						}),
						New("TextLabel", {
							Text = i.Desc or (serviceInstance and "Click to copy the key link" or "Failed to load"),
							BackgroundTransparency = 1,
							FontFace = Font.new(Creator.Font, Enum.FontWeight.Regular),
							ThemeTag = { TextColor3 = "Text" },
							TextTransparency = 0.3,
							TextSize = 13,
							Size = UDim2.new(1, 0, 0, 0),
							AutomaticSize = "Y",
							TextWrapped = true,
							TextXAlignment = "Left",
						}),
					}),
				}, true)

				Creator.AddSignal(APIFrame.MouseEnter, function()
					Tween(APIFrame, 0.08, { ImageTransparency = 0.92 }):Play()
				end)
				Creator.AddSignal(APIFrame.InputEnded, function()
					Tween(APIFrame, 0.08, { ImageTransparency = 1 }):Play()
				end)
				Creator.AddSignal(APIFrame.MouseButton1Click, function()
					if serviceInstance and serviceInstance.Copy then
						local okCopy = pcall(serviceInstance.Copy)
						if okCopy then
							Config.WindUI:Notify({
								Title = "Key System",
								Content = "Key link copied to clipboard.",
								Icon = "key",
							})
						else
							Config.WindUI:Notify({
								Title = "Key System",
								Content = "Unable to copy the key link.",
								Icon = "triangle-alert",
							})
						end
					else
						Config.WindUI:Notify({
							Title = "Key System",
							Content = "This service does not provide a key link.",
							Icon = "info",
						})
					end
				end)
			end
		end

		Creator.AddSignal(ButtonFrame.MouseButton1Click, function()
			if not Opened then
				Tween(
					DropdownContainer,
					0.3,
					{ Size = UDim2.new(0, Width, 0, DropdownFrame.AbsoluteSize.Y + 1) },
					Enum.EasingStyle.Quint,
					Enum.EasingDirection.Out
				):Play()
				Tween(ChevronDown, 0.3, { Rotation = 180 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			else
				Tween(
					DropdownContainer,
					0.25,
					{ Size = UDim2.new(0, Width, 0, 0) },
					Enum.EasingStyle.Quint,
					Enum.EasingDirection.Out
				):Play()
				Tween(ChevronDown, 0.25, { Rotation = 0 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out):Play()
			end
			Opened = not Opened
		end)
	end

	local function handleSuccess(key)
		setStatus("Key valid — loading…", STATUS_SUCCESS)
		KeyDialog:Close()()

		if Config.KeySystem.SaveKey then
			pcall(function()
				local folder = Config.Folder or "Temp"
				writefile(folder .. "/" .. tostring(Filename) .. ".key", tostring(key))
			end)
		end

		task.wait(0.35)
		func(true)
	end

	local function notifyError(message)
		Config.WindUI:Notify({
			Title = "Key System",
			Content = tostring(message or "Invalid key."),
			Icon = "triangle-alert",
		})
	end

	local function fail(message)
		setStatus(tostring(message or "Invalid key."), STATUS_ERROR)
		notifyError(message)
	end

	local VerifyButton = CreateButton("Verify", "arrow-right", function()
		if IsChecking then
			return
		end

		local key = tostring(EnteredKey or ""):gsub("^%s+", ""):gsub("%s+$", "")
		if key == "" then
			setStatus("Enter a key first.", STATUS_ERROR)
			return
		end

		IsChecking = true

		-- run verification off the input handler so the UI stays responsive
		task.spawn(function()
			setStatus("Checking key…", STATUS_INFO)

			local verified = false

			if Config.KeySystem.KeyValidator or keyValidator then
				local validator = Config.KeySystem.KeyValidator or keyValidator
				local okValidator, isValid = pcall(validator, key)
				verified = okValidator and isValid and true or false

				if not okValidator then
					fail("Key validator errored. Please try again later.")
					IsChecking = false
					return
				end

				if verified then
					handleSuccess(key)
				else
					fail("Invalid key.")
				end
			elseif not Config.KeySystem.API then
				local isKey = type(Config.KeySystem.Key) == "table" and table.find(Config.KeySystem.Key, key) ~= nil
					or tostring(Config.KeySystem.Key) == key

				if isKey then
					handleSuccess(key)
				else
					fail("Invalid key.")
				end
			else
				local result

				for _, service in next, Services do
					local okVerify, success, message = pcall(service.Verify, key)
					if okVerify and success then
						verified = true
						break
					end
					result = okVerify and message or tostring(success)
				end

				if verified then
					handleSuccess(key)
				else
					fail(result or "Invalid key.")
				end
			end

			IsChecking = false
		end)
	end, "Primary", ButtonsContainer)

	VerifyButton.AnchorPoint = Vector2.new(1, 0.5)
	VerifyButton.Position = UDim2.new(1, 0, 0.5, 0)
	VerifyButton.Size = UDim2.new(0, 0, 0, 44)

	setStatus("", STATUS_INFO)

	KeyDialog:Open()
end

return KeySystem
