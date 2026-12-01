--[[

    Key System Services

    Registry of every key-verification provider the KeySystem can use.
    Each entry:

        {
            Name = "Display Name",      -- shown in the "Get key" dropdown
            Icon = "key",               -- lucide icon or rbxassetid://...
            Args = { "ServiceId", ... },-- ordered argument names, read from the
                                        -- API entry in Config.KeySystem.API
            New = require("./Service").New, -- returns { Verify = fn(key) -> bool, string?, Copy = fn()? }
        }

    You can also register your own provider from your script before creating
    the window:

        WindUI.Services.myservice = {
            Name = "My Service",
            Icon = "key",
            Args = { "ApiToken" },
            New = function(apiToken)
                return {
                    Verify = function(key)
                        -- return true/false, optional message
                        return key == "abc", "Invalid key"
                    end,
                    Copy = function()
                        setclipboard("https://example.com/getkey")
                    end,
                }
            end,
        }

    ...then use { Type = "myservice", ApiToken = "..." } in Config.KeySystem.API.

]]

return {
	platoboost = {
		Name = "Platoboost",
		Icon = "rbxassetid://75920162824531",
		Args = { "ServiceId", "Secret" },

		New = require("./Platoboost").New,
	},
	pandadevelopment = {
		Name = "Panda Development",
		Icon = "panda",
		Args = { "ServiceId" },

		New = require("./PandaDevelopment").New,
	},
	luarmor = {
		Name = "Luarmor",
		Icon = "rbxassetid://130918283130165",
		Args = { "ScriptId", "Discord" },

		New = require("./Luarmor").New,
	},
	junkiedevelopment = {
		Name = "Junkie Development",
		Icon = "rbxassetid://106310347705078",
		Args = { "ServiceId", "ApiKey", "Provider" },

		New = require("./JunkieDevelopment").New,
	},
	keyauth = {
		Name = "KeyAuth",
		Icon = "key",
		Args = { "Name", "OwnerId", "Secret", "Version", "KeyLink" },

		New = require("./KeyAuth").New,
	},
	generic = {
		Name = "Custom Service",
		Icon = "settings",
		Args = { "Name", "Verify", "Copy" },

		New = require("./Generic").New,
	},
}
