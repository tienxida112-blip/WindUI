--[[

    Generic / Custom Key Service

    Wrap any verification provider with plain functions — works for ANY key
    system (including private ones) without editing the library:

        KeySystem = {
            API = {
                {
                    Type = "generic",
                    Name = "My Key System",         -- shown in the Get key dropdown
                    Icon = "key",                   -- optional lucide icon name

                    -- REQUIRED: function(key: string): boolean, string?
                    -- Return true (+optional message) when the key is valid.
                    Verify = function(key)
                        return key == "MY-SECRET-KEY", "That key is not valid"
                    end,

                    -- OPTIONAL: copies your get-key link to the clipboard
                    Copy = function()
                        setclipboard("https://example.com/get-key")
                    end,
                },
            },
        }

    `Verify` runs inside pcall — a thrown error is reported as an invalid key
    with the error message instead of crashing the dialog.

]]

local Generic = {}

function Generic.New(Name, Verify, Copy)
	function ValidateKey(key)
		if type(Verify) ~= "function" then
			return false,
				"Generic service '" .. tostring(Name) .. "': 'Verify' must be a function(key) -> boolean, string?"
		end

		local success, result, message = pcall(Verify, tostring(key))

		if not success then
			return false, "Verify error: " .. tostring(result)
		end

		if type(result) == "boolean" then
			return result, message or (result and "Whitelisted!" or "Invalid key.")
		end

		return result and true or false, tostring(message or result or "Invalid key.")
	end

	return {
		Verify = ValidateKey,
		Copy = Copy,
	}
end

return Generic
