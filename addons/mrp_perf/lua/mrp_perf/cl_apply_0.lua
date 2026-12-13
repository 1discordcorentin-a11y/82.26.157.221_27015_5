-- oink.industries
-- lua source: addons/mrp_perf/lua/mrp_perf/cl_apply.lua
























local P = MRP_Perf

local ORIG = P.Load("orig", {})

P.Owned = P.Owned or {}          
P.Failed = P.Failed or {}        
P.LuaActive = P.LuaActive or {}  

 
 
 

P.Guard = P.Guard or P.Load("guard", { open = false, strikes = 0, blocked = false })

 
 
if not P.GuardChecked then
	P.GuardChecked = true

	local g = P.Guard

	if g.open then
		g.open = false
		g.strikes = (g.strikes or 0) + 1

		if g.strikes >= 2 and not g.blocked then
			g.blocked = true
			P.GuardTripped = true
		end

		P.Save("guard", g)
	end
end

function P.Blocked(opt)
	return opt.id == "multicore" and P.Guard.blocked == true
end

 
function P.Unblock()
	P.Guard.blocked = false
	P.Guard.strikes = 0
	P.Save("guard", P.Guard)
end

 
 
 

 
 
 
function P.CvarUsable(name)
	local cv = GetConVar(name)

	if not cv then return false, "absente de votre jeu" end

	if cv:IsFlagSet(FCVAR_REPLICATED) then return false, "tenue par le serveur" end

	if cv:IsFlagSet(FCVAR_CHEAT) then
		local cheats = GetConVar("sv_cheats")

		if not (cheats and cheats:GetBool()) then return false, "bloquée hors mode triche" end
	end

	return true
end

 
 
 
function P.Available(opt)
	if opt.available then
		local ok, why = opt.available()

		if not ok then return false, why or "l'addon concerné n'est pas présent" end
	end

	if #opt.cvarNames == 0 then return true end

	local reason

	for _, name in ipairs(opt.cvarNames) do
		local ok, why = P.CvarUsable(name)

		if ok then return true end

		reason = reason or why
	end

	 
	if opt.apply then return true end

	return false, reason
end

 
function P.ModuleOn()
	return P.Setting("player_module") ~= false
end

 
 
function P.ValueOf(opt)
	local c = P.Choice

	if not P.ModuleOn() then return P.OffValue(opt) end

	local v

	if c.preset == "custom" then
		v = c.values[opt.id]
	else
		v = opt.presets and opt.presets[P.EffectivePreset()]
	end

	if v == nil then return P.OffValue(opt) end

	 
	if opt.clamp then v = opt.clamp(v) end

	return v
end

 
function P.IsActive(opt)
	local v = P.ValueOf(opt)

	return not P.IsOff(v) and not P.Blocked(opt) and (P.Available(opt))
end

 
 
 

local function same(a, b)
	if a == b then return true end

	local na, nb = tonumber(a), tonumber(b)

	return na ~= nil and nb ~= nil and math.abs(na - nb) < 1e-4
end

local function verify()
	timer.Create("MRP_Perf.Verify", 6, 1, function()
		P.Failed = {}

		for name, value in pairs(P.Owned) do
			local cv = GetConVar(name)

			if cv and not same(cv:GetString(), value) then P.Failed[name] = true end
		end

		hook.Run("MRP_Perf.Verified")
	end)
end

local NO_RESTORE = { r_flashlightdepthtexture = true, r_shadowrendertotexture = true }

function P.Apply()
	local want = {}
	local multicore = false

	for _, opt in ipairs(P.Options) do
		local v = P.ValueOf(opt)
		local on = not P.IsOff(v) and not P.Blocked(opt) and P.Available(opt)

		if on and opt.cvars then
			for name, value in pairs(opt.cvars(v) or {}) do
				if P.CvarUsable(name) then want[name] = tostring(value) end
			end
		end

		if opt.apply then
			if on then
				if P.LuaActive[opt.id] ~= v then
					 
					 
					if P.LuaActive[opt.id] ~= nil and opt.restore then opt.restore() end

					opt.apply(v)
					P.LuaActive[opt.id] = v
				end
			elseif P.LuaActive[opt.id] ~= nil then
				if opt.restore then opt.restore() end

				P.LuaActive[opt.id] = nil
			end
		end

		if opt.id == "multicore" and on then multicore = true end
	end

	 
	 
	for name, value in pairs(ORIG) do
		if want[name] == nil then
			 
			 
			if not NO_RESTORE[name] then RunConsoleCommand(name, value) end
			ORIG[name] = nil
			P.Owned[name] = nil
		end
	end

	 
	 
	 
	local queue = {}

	for name, value in pairs(want) do
		local cv = GetConVar(name)

		if ORIG[name] == nil then ORIG[name] = cv:GetString() end

		if not same(cv:GetString(), value) then queue[#queue + 1] = { name, value } end

		P.Owned[name] = value
	end

	table.sort(queue, function(a, b) return a[1] < b[1] end)

	timer.Remove("MRP_Perf.Queue")

	if #queue > 0 then
		local i = 0

		timer.Create("MRP_Perf.Queue", 0.15, #queue + 1, function()
			i = i + 1
			local item = queue[i]

			if not item then return P.Trace and P.Trace(nil) end

			if P.Trace then P.Trace(item[1] .. " " .. item[2] .. " (" .. P.EffectivePreset() .. ")") end
			RunConsoleCommand(item[1], item[2])
		end)
	end

	P.Save("orig", ORIG)

	 
	if P.Guard.open ~= multicore then
		P.Guard.open = multicore
		P.Save("guard", P.Guard)
	end

	P.Applied = true

	verify()
	hook.Run("MRP_Perf.Applied")
end

 
 
function P.FailedOf(opt)
	local out = {}

	for _, name in ipairs(opt.cvarNames) do
		if P.Failed[name] then out[#out + 1] = name end
	end

	return out
end

 
 
 

 
function P.SetPreset(id)
	if not P.PresetById[id] then return end

	 
	 
	if id == "custom" and P.Choice.preset ~= "custom" then
		local values = {}

		for _, opt in ipairs(P.Options) do values[opt.id] = P.ValueOf(opt) end

		P.Choice.values = values
	end

	P.Choice.preset = id
	P.Save("choice", P.Choice)
	P.Apply()
end

 
function P.SetOption(id, value)
	local opt = P.OptionById[id]
	if not opt then return end

	if P.Choice.preset ~= "custom" then P.SetPreset("custom") end

	if id == "multicore" and value == true then P.Unblock() end

	P.Choice.values[id] = value
	P.Save("choice", P.Choice)
	P.Apply()
end

 
function P.Reset()
	P.Choice = { preset = "off", values = {} }
	P.Save("choice", P.Choice)
	P.Apply()
end

 
 
 

 
 
hook.Add("InitPostEntity", "MRP_Perf.Apply", function()
	timer.Simple(3, function()
		P.Apply()

		if P.GuardTripped then
			P.GuardTripped = nil

			MRP.Notify({
				title = "Performances",
				text = "Votre jeu s'est fermé brutalement deux fois de suite avec le rendu multicœur : il est coupé. Vous pouvez le rallumer dans Performances (menu {touche:gm_showspare2}, ou menu Échap puis Options).",
				kind = "warning",
				icon = "warning",
				life = 14,
			})
		end
	end)
end)








hook.Add("InitPostEntity", "MRP_Perf.Branche64", function()
	if not (jit and jit.arch == "x86") then return end

	timer.Simple(60, function()
		MRP.Notify({
			title = "Plus de FPS",
			text = "Votre jeu tourne en 32 bits. Passez en 64 bits pour gagner des FPS : dans Steam, clic droit sur Garry's Mod > Propriétés > Bêtas, puis choisissez « x86-64 - Chromium + 64-bit binaries ».",
			kind = "info",
			icon = "info",
			life = 20,
		})
	end)
end)

 
local CLIENT_KEYS = { player_module = true, default_preset = true, cull_min = true }

hook.Add("MRP.SettingChanged", "MRP_Perf.Apply", function(addon, key)
	if addon == P.ID and CLIENT_KEYS[key] and IsValid(LocalPlayer()) then P.Apply() end
end)

hook.Add("MRP.SettingsSynced", "MRP_Perf.Apply", function()
	if IsValid(LocalPlayer()) and P.Applied then P.Apply() end
end)

hook.Add("ShutDown", "MRP_Perf.Apply", function()
	for name in pairs(P.Owned) do
		if ORIG[name] ~= nil then RunConsoleCommand(name, ORIG[name]) end
	end

	 
	P.Guard.open = false
	P.Guard.strikes = 0
	P.Save("guard", P.Guard)
end)

 
if IsValid(LocalPlayer()) then P.Apply() end

