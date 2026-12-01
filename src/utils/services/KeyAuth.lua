--[[

    KeyAuth API   |   https://keyauth.win

    A generic key system used by many Roblox projects. Configure with:

        KeySystem = {
            API = {
                {
                    Type = "keyauth",
                    Name = "MyService",       -- KeyAuth application name
                    OwnerId = "...",          -- KeyAuth seller/owner id
                    Secret = "...",           -- KeyAuth API secret (optional but recommended)
                    Version = "1.0",          -- optional, defaults to "1.0"
                    KeyLink = "https://...",  -- optional, where players get a key
                },
            },
        }

]]

local cloneref = (cloneref or clonereference or function(instance)
	return instance
end)

local HttpService = cloneref(game:GetService("HttpService"))
local KeyAuth = {}

function KeyAuth.New(Name, OwnerId, Secret, Version, KeyLink)
	local hwid = gethwid or function()
		return tostring(cloneref(game:GetService("Players")).LocalPlayer.UserId)
	end
	local frequest = request or http_request or syn_request
	local fsetclipboard = setclipboard or toclipboard

	local API = "https://keyauth.win/api/1.3/"
	Version = Version or "1.0"

	local function call(params)
		if not frequest then
			return nil, "HTTP requests are not supported in this environment"
		end

		local query = {}
		for key, value in pairs(params) do
			table.insert(query, HttpService:UrlEncode(tostring(key)) .. "=" .. HttpService:UrlEncode(tostring(value)))
		end

		local success, response = pcall(function()
			return frequest({
				Url = API .. "?" .. table.concat(query, "&"),
				Method = "GET",
			})
		end)

		if not success or not response then
			return nil, "Request to KeyAuth failed"
		end

		local decodeSuccess, decoded = pcall(function()
			return HttpService:JSONDecode(response.Body)
		end)

		if not decodeSuccess or type(decoded) ~= "table" then
			return nil, "Unexpected response from KeyAuth (status " .. tostring(response.StatusCode) .. ")"
		end

		return decoded
	end

	local function initSession()
		local init = call({
			type = "init",
			name = Name,
			ownerid = OwnerId,
			secret = Secret or "",
			ver = Version,
			hash_algorithm = "SHA256",
		})

		if type(init) == "table" and init.success == true and init.sessionid then
			return init.sessionid
		end

		local message = type(init) == "table" and init.message or tostring(init)
		return nil, "KeyAuth init failed: " .. tostring(message)
	end

	local sessionid = initSession()

	function ValidateKey(key)
		if not sessionid then
			-- retry session init once in case of a transient failure
			local retrySession, retryMessage = initSession()
			if not retrySession then
				return false, retryMessage or "KeyAuth init failed"
			end
			sessionid = retrySession
		end

		local res = call({
			type = "license",
			name = Name,
			ownerid = OwnerId,
			secret = Secret or "",
			key = tostring(key),
			hwid = tostring(hwid()),
			sessionid = sessionid,
			ver = Version,
		})

		if type(res) == "table" and res.success == true then
			return true, res.message or "Whitelisted!"
		elseif type(res) == "table" then
			return false, res.message or "Invalid key."
		end

		return false, tostring(res)
	end

	function CopyLink()
		if not (KeyLink and fsetclipboard) then
			return false
		end
		fsetclipboard(tostring(KeyLink))
		return true
	end

	return {
		Verify = ValidateKey,
		Copy = CopyLink,
	}
end

return KeyAuth
