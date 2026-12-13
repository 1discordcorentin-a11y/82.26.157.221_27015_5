-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/cl_sound.lua

































MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning

 
 
 

local baseCache = {}    










local function baseData(ent)
	local class = ent:GetClass()
	if baseCache[class] ~= nil then return baseCache[class] or nil end

	local data

	if istable(ent.EngineStreamData) then
		data = table.Copy(ent.EngineStreamData)
	elseif isfunction(ent.OnCreateEngineStream) then
		local captured

		local fake = setmetatable({
			LoadPreset = function(_, name)
				captured = file.Read("data_static/glide/stream_presets/" .. tostring(name) .. ".json", "GAME")
			end,
			LoadJSON = function(_, json) captured = json end,
		}, { __index = function() return function() end end })

		pcall(ent.OnCreateEngineStream, ent, fake)

		if isstring(captured) and Glide and Glide.FromJSON then
			data = Glide.FromJSON(captured)
		end
	end

	if not (istable(data) and istable(data.layers)) then data = nil end

	baseCache[class] = data or false

	return data
end

 
 
 







local STEPS = {
	pitch   = { 1, 0.99, 0.975, 0.96, 0.94 },
	punch   = { 1, 1.1, 1.2, 1.35, 1.5 },
	volume  = { 1, 1.06, 1.12, 1.18, 1.25 },
	fade    = { 1, 1.1, 1.2, 1.35, 1.5 },
	redline = { 0, 0.03, 0.06, 0.09, 0.12 },
	pops    = { false, false, false, { chance = 0.35, burst = 2 }, { chance = 0.8, burst = 3 } },
}

local OPEN_MAX = 0.5
local OPEN_PATH = "modernlyrp/tuning/echappement_ouvert_01.wav"

local POP_SOUNDS = {
	"glide/streams/gauntlet_classic/exhaust_pop_1.wav",
	"glide/streams/gauntlet_classic/exhaust_pop_2.wav",
	"glide/streams/gauntlet_classic/exhaust_pop_3.wav",
	"glide/engines/back_fire_pop_4.wav",
	"glide/engines/back_fire_pop_6.wav",
}

local profiles = {}

 
 
function T.ExhaustProfile(key)
	if key == "race" then key = "e55" end

	local p = profiles[key]
	if p ~= nil then return p or nil end

	local l, m = string.match(key or "", "^e([1-5])([1-5])$")
	l, m = tonumber(l), tonumber(m)

	if not l or (l == 1 and m == 1) then
		profiles[key] = false
		return nil
	end

	local pops = STEPS.pops[m]

	p = {
		kv = {
			pitch = { mul = STEPS.pitch[l] },
			wa_PunchStrength = { mul = STEPS.punch[l] },
			volume = { mul = STEPS.volume[m] },
			fadeDist = { mul = STEPS.fade[m] },
			redlineStrength = { add = STEPS.redline[m] },
		},
		open = OPEN_MAX * ((l - 1) + (m - 1)) / 8,
		pops = pops and { level = 85, sounds = POP_SOUNDS, minRpm = 0.5, chance = pops.chance, burst = pops.burst } or nil,
	}

	profiles[key] = p

	return p
end

 
 
 
 
 
 
function T.SoundVariant(base, profileKey)
	local profile = T.ExhaustProfile(profileKey)
	if not (profile and istable(base)) then return nil end

	local out = table.Copy(base)
	out.kv = out.kv or {}

	local defaults = Glide and Glide.DEFAULT_STREAM_PARAMS or {}
	local limits = Glide and Glide.STREAM_KV_LIMITS or {}

	for key, rule in pairs(profile.kv or {}) do
		local v = tonumber(out.kv[key]) or tonumber(defaults[key]) or 1

		if rule.set then v = rule.set end
		if rule.mul then v = v * rule.mul end
		if rule.add then v = v + rule.add end

		local lim = limits[key]
		if lim then v = math.Clamp(v, lim.min, lim.max) end

		out.kv[key] = v
	end

	 
	 
	if profile.open > 0 and istable(out.layers) then
		out.layers.mrp_open = {
			path = OPEN_PATH,
			controllers = {
				{ "rpmFraction", 0, 1, "pitch", 0.75, 1.5 },
				{ "throttle", 0, 1, "volume", profile.open * 0.35, profile.open },
			},
			redline = false,
		}
	end

	return out
end

 
 
 

local tracked = {}    

 
 
local function restartStream(ent)
	if ent.stream and ent.stream.Destroy then ent.stream:Destroy() end
	ent.stream = nil
end

local function popSet(key)
	return "MRP_Tuning.Pop." .. key
end

 
 
local function registerPops()
	if not (Glide and Glide.AddSoundSet) then return end

	Glide.AddSoundSet(popSet("exhaust"), 85, 95, 105, POP_SOUNDS)
end

registerPops()
hook.Add("InitPostEntity", "mrp_tuning.Sound", registerPops)

local function release(ent)
	local t = tracked[ent]
	if not t then return end

	tracked[ent] = nil
	if not IsValid(ent) then return end

	 
	 
	if ent.streamJSONOverride == t.json then
		ent.streamJSONOverride = nil
		restartStream(ent)
	end

	 
	 
	 
	if ent.ExhaustPopSound == popSet("exhaust") then ent.ExhaustPopSound = nil end
end

local function capture(ent, key)
	release(ent)

	local variant = T.SoundVariant(baseData(ent), key)
	if not variant then return end

	local json = util.TableToJSON(variant)
	if not json then return end

	local profile = T.ExhaustProfile(key)

	tracked[ent] = {
		key = key,
		json = json,
		pops = profile.pops,
		lastThrottle = 0,
	}

	ent.streamJSONOverride = json
	restartStream(ent)

	if profile.pops then ent.ExhaustPopSound = popSet("exhaust") end
end





local function scan()
	for ent in pairs(tracked) do
		if not IsValid(ent) then tracked[ent] = nil end
	end

	for _, ent in MRP.EachWith("IsGlideVehicle") do
		if ent.GetEngineThrottle then
			local key = ent:GetNW2String(T.NW_SOUND, "")
			local t = tracked[ent]

			if key == "" or not T.ExhaustProfile(key) then
				if t then release(ent) end
			elseif not t or t.key ~= key then
				capture(ent, key)
			end
		end
	end
end

 
 
 

local horns = {}    

local function hornOption(id)
	local slot = T.SlotByID and T.SlotByID.horn
	local opt = slot and slot.optionByID and slot.optionByID[id]

	return opt and opt.horn and opt or nil
end

 
local function stopHorn(ent)
	local snd = ent.sounds and ent.sounds.horn

	if snd then
		snd:Stop()
		ent.sounds.horn = nil
	end
end

local function releaseHorn(ent)
	local h = horns[ent]
	horns[ent] = nil

	if not (h and IsValid(ent)) then return end

	 
	if ent.HornSound == h.set then
		ent.HornSound = nil
		stopHorn(ent)
	end
end

local function scanHorns()
	for ent in pairs(horns) do
		if not IsValid(ent) then horns[ent] = nil end
	end

	if not T.NW_HORN then return end

	for _, ent in MRP.EachWith("IsGlideVehicle") do
		local id = ent:GetNW2String(T.NW_HORN, "")
		local h = horns[ent]

		if id == "" or not hornOption(id) then
			if h then releaseHorn(ent) end
		elseif not h or h.id ~= id then
			if h then releaseHorn(ent) end

			local opt = hornOption(id)

			 
			 
			local set = opt.once and "" or opt.horn

			horns[ent] = { id = id, path = opt.horn, once = opt.once, set = set, honking = false }
			ent.HornSound = set
			stopHorn(ent)
		end
	end
end

timer.Create("MRP_Tuning.Sound", 0.5, 0, function()
	scan()
	scanHorns()
end)

 
 
function T.PlayerVehicleVolume(kind)
	local C = Glide and Glide.Config
	return C and C.MRP_PlayerVolume and C.MRP_PlayerVolume(kind) or 1
end

 
hook.Add("Think", "mrp_tuning.HornOnce", function()
	for ent, h in pairs(horns) do
		if h.once and IsValid(ent) and ent.GetIsHonking then
			local on = ent:GetIsHonking() == true

			if on and not h.honking and not ent:IsDormant() then ent:EmitSound(h.path, 85, 100, T.PlayerVehicleVolume("hornVolume"), CHAN_STATIC) end

			h.honking = on
		end
	end
end)

 
 
function T.HornPreview(id)
	if T.HornPreviewSound then
		T.HornPreviewSound:Stop()
		T.HornPreviewSound = nil
	end

	local opt = id and hornOption(id)
	if not opt then return end

	local snd = CreateSound(LocalPlayer(), opt.horn)
	if not snd then return end

	snd:SetSoundLevel(0)
	snd:PlayEx(0.6, 100)
	T.HornPreviewSound = snd

	if not opt.once then
		timer.Create("MRP_Tuning.HornPreview", 1.5, 1, function()
			if T.HornPreviewSound == snd then
				snd:FadeOut(0.2)
				T.HornPreviewSound = nil
			end
		end)
	end
end

hook.Add("EntityRemoved", "mrp_tuning.Sound", function(ent)
	tracked[ent] = nil
	horns[ent] = nil
end)

 
 
 







local function burst(ent, count)
	for i = 1, count do
		timer.Simple((i - 1) * math.Rand(0.07, 0.16), function()
			if IsValid(ent) and ent.DoExhaustPop and ent:GetEngineState() == 2 then
				ent:DoExhaustPop()
			end
		end)
	end
end

hook.Add("Think", "mrp_tuning.SoundPops", function()
	for ent, t in pairs(tracked) do
		local p = t.pops

		if p and IsValid(ent) and not ent:IsDormant() then
			local throttle = ent:GetEngineThrottle()

			if t.lastThrottle > 0.7 and throttle < 0.2
				and ent:GetEngineState() == 2
				and (ent.rpmFraction or 0) >= (p.minRpm or 0.5)
				and math.random() < (p.chance or 1) then
				burst(ent, math.random(1, p.burst or 1))
			end

			t.lastThrottle = throttle
		end
	end
end)

 
function T.RebuildSounds()
	for ent in pairs(tracked) do release(ent) end
	for ent in pairs(horns) do releaseHorn(ent) end
	baseCache = {}
	profiles = {}
	scan()
	scanHorns()
end

