-- oink.industries
-- lua source: addons/mrp_radio/lua/mrp_radio/cl_player.lua






























local CFG = MRP_Radio.Config

local cvVolume = CreateClientConVar("mrp_radio_volume", "0.6", true, false,
	"Volume des radios (appartements, véhicules), de 0 à 1", 0, 1)

MRP_Radio.Sources = MRP_Radio.Sources or {}
local Sources = MRP_Radio.Sources

 
function MRP_Radio.AddSource(id, fn) Sources[id] = fn end
function MRP_Radio.RemoveSource(id) Sources[id] = nil end

function MRP_Radio.Volume() return math.Clamp(cvVolume:GetFloat(), 0, 1) end

 
local playing = MRP_Radio.Playing or {}
MRP_Radio.Playing = playing
local failed = {}  
local wanted = {}  

local function stopKey(key)
	local p = playing[key]
	if p and IsValid(p.ch) then p.ch:Stop() end
	playing[key] = nil
end

local function start(key, url)
	local p = { url = url, loading = true }
	playing[key] = p
	sound.PlayURL(url, "3d noblock", function(ch, _, errName)
		if playing[key] ~= p then
			if IsValid(ch) then ch:Stop() end
			return
		end
		p.loading = false
		if not IsValid(ch) then
			playing[key] = nil
			failed[url] = RealTime() + CFG.RetryDelay
			hook.Run("MRP_Radio.StreamFailed", key, url, errName)
			return
		end
		p.ch = ch
		ch:SetVolume(0)
		ch:Play()
	end)
end

 
local function survey()
	local list = {}
	for id, fn in pairs(Sources) do
		local ok, err = pcall(fn, list)
		if not ok then ErrorNoHalt("[mrp_radio] source " .. tostring(id) .. " : " .. tostring(err) .. "\n") end
	end

	local eye = LocalPlayer():EyePos()
	local inside, outside = {}, {}
	for _, e in ipairs(list) do
		local st = MRP_Radio.ByID(e.station)
		if st and e.key then
			e.url = st.url
			if e.inside then
				inside[#inside + 1] = e
			elseif e.pos and (e.gain or 0) > 0 then
				e.dist = e.pos:Distance(eye)
				if e.dist < (e.range or 700) then outside[#outside + 1] = e end
			end
		end
	end
	table.sort(outside, function(a, b) return a.dist < b.dist end)

	local keep = {}
	for _, e in ipairs(inside) do keep[e.key] = e end
	for i = 1, math.min(#outside, CFG.MaxOutside) do keep[outside[i].key] = outside[i] end
	return keep
end

local nextSurvey = 0
hook.Add("Think", "MRP_Radio.Player", function()
	local now = RealTime()
	if now >= nextSurvey then
		nextSurvey = now + CFG.ScanInterval
		wanted = survey()

		for key, p in pairs(playing) do
			local e = wanted[key]
			if not e or e.url ~= p.url then stopKey(key) end
		end
		for key, e in pairs(wanted) do
			if not playing[key] and (failed[e.url] or 0) <= now then start(key, e.url) end
		end
	end

	 
	local vol = MRP_Radio.Volume()
	local eye = EyePos()
	for key, p in pairs(playing) do
		local e = wanted[key]
		if e and IsValid(p.ch) then
			if e.inside then
				p.ch:SetPos(eye)
				p.ch:SetVolume(vol * (e.gain or 1))
			else
				local pos = e.getPos and e.getPos() or e.pos
				local range = e.range or 700
				if pos then p.ch:SetPos(pos) end
				p.ch:Set3DFadeDistance(CFG.FadeMin, range)
				 
				 
				 
				local edge = pos and math.Clamp((range - pos:Distance(eye)) / (range * 0.25), 0, 1) or 0
				p.ch:SetVolume(vol * (e.gain or 1) * edge)
			end
		end
	end
end)

hook.Add("ShutDown", "MRP_Radio.Player", function()
	for key in pairs(playing) do stopKey(key) end
end)

 
local told = {}
hook.Add("MRP_Radio.StreamFailed", "MRP_Radio.Notify", function(key, url, errName)
	local e = wanted[key]
	if not (e and e.inside) or told[url] then return end
	told[url] = true
	MRP.Notify("La radio ne répond pas pour le moment." .. (errName and (" (" .. errName .. ")") or ""), "warning")
end)

