-- oink.industries
-- lua source: addons/mrp_intro/lua/mrp_intro/cl_sound.lua
























local CFG = MRP_Intro.Config

 
function MRP_Intro.SoundURL(path)
	local base, root = CFG.SoundURL, CFG.SoundRoot

	if not isstring(path) or not base or base == "" then return nil end
	if string.sub(path, 1, #root) ~= root then return nil end

	return base .. string.sub(path, #root + 1)
end

 
 
 
function MRP_Intro.OpenSound(path, flags, callback)
	local function fromContent()
		if not file.Exists(path, "GAME") then return callback(nil) end

		sound.PlayFile(path, flags, callback)
	end

	local url = MRP_Intro.SoundURL(path)

	if not url then return fromContent() end

	sound.PlayURL(url, flags, function(channel)
		if IsValid(channel) then return callback(channel) end

		fromContent()
	end)
end

 
 
 

MRP_Intro.SiteVoices = MRP_Intro.SiteVoices or {}

 
function MRP_Intro.FetchSiteVoices(onDone)
	local url = MRP_Intro.SoundURL(CFG.VoiceDir .. "voix.json")

	if not url then return onDone and onDone(MRP_Intro.SiteVoices) end

	http.Fetch(url, function(body, _, _, code)
		local list = code == 200 and util.JSONToTable(body or "")

		if istable(list) then
			local paths = {}

			for _, name in ipairs(list) do
				local path = isstring(name) and MRP_Intro.CleanVoice(CFG.VoiceDir .. name)

				if path and #paths < 256 then paths[#paths + 1] = path end
			end

			MRP_Intro.SiteVoices = paths
		end

		if onDone then onDone(MRP_Intro.SiteVoices) end
	end, function()
		if onDone then onDone(MRP_Intro.SiteVoices) end
	end)
end

