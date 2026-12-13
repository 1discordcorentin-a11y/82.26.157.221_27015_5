-- oink.industries
-- lua source: addons/mrp_perf/lua/mrp_perf/sh_tfa.lua




















local P = MRP_Perf

P.Patches = P.Patches or {}

local function upvalue(fn, wanted)
	for i = 1, 60 do
		local name, value = debug.getupvalue(fn, i)

		if not name then return nil end
		if name == wanted then return value end
	end
end











local function srlionEvents()
	if hook.Author ~= "Srlion" or not isfunction(hook.GetTable) then return nil end

	local ev = upvalue(hook.GetTable, "events")

	return istable(ev) and ev or nil
end

 
local function findHook(event, name)
	if hook.Author == "Srlion" then
		local ev = srlionEvents()
		local e = ev and ev[event]
		local info = e and e[name]

		if ev then return istable(info) and info.real_func or nil end
	end

	local t = hook.GetTable()[event]
	local v = t and t[name]

	return istable(v) and v.fn or v
end

P.Upvalue, P.SrlionEvents, P.FindHook = upvalue, srlionEvents, findHook

 
 
 














local TFAFix = P.TFAFix or { Installed = {} }
P.TFAFix = TFAFix
TFAFix.Make = TFAFix.Make or {}
TFAFix.Source = TFAFix.Source or {}
TFAFix.Installed = TFAFix.Installed or {}

 
 
TFAFix.Convar = CreateConVar("mrp_perf_tfa", "1", FCVAR_REPLICATED, "Correctifs de cout de la base TFA, serveur et joueurs (0 = fonctions d'origine)", 0, 1)

local GUN_BASE = "tfa_gun_base"

 
 
 
 
 
 
 
 
 
 
 
local statHook = TFAFix.StatHook or {}
TFAFix.StatHook = statHook
local STAT_HOOK = "TFA_IronsightsConVarToggle"

local function captureStatHook()
	statHook.mode = nil

	local name = STAT_HOOK
	local fn, ev, bh, p0, entry

	if hook.Author == "Srlion" then
		local events = srlionEvents()
		ev = events and events.TFA_GetStat
		if not istable(ev) or not istable(ev[0]) or not istable(ev[name]) then return false end

		fn = ev[name].real_func
	else
		bh = hook.GetTable().TFA_GetStat
		local ul = hook.GetULibTable and hook.GetULibTable().TFA_GetStat
		if not bh or not ul or not ul[0] then return false end

		fn, entry = bh[name], ul[0][name]
		 
		local efn = istable(entry) and entry.fn or entry
		if not fn or efn ~= fn then return false end

		p0 = ul[0]
	end

	if not isfunction(fn) then return false end

	local info = debug.getinfo(fn, "S")
	if not info or not string.find(info.short_src or "", "tfa/modules/tfa_commands.lua", 1, true) then return false end

	local isStats = upvalue(fn, "is_stats")
	if not istable(isStats) then return false end

	statHook.name, statHook.fn, statHook.ev, statHook.bh, statHook.p0, statHook.entry = name, fn, ev, bh, p0, entry
	statHook.isStats, statHook.run, statHook.call = isStats, hook.Run, hook.Call
	statHook.mode = ev and "srlion" or "ulib"

	return true
end

 
local function statHookSilent(stat)
	local mode = statHook.mode
	if not mode or statHook.isStats[stat] ~= nil then return false end

	if mode == "srlion" then
		local ev = statHook.ev
		local lists, info = ev[0], ev[STAT_HOOK]

		if not info or info.real_func ~= statHook.fn or lists[1][0] + lists[2][0] + lists[3][0] ~= 1 then return false end
	else
		local bh = statHook.bh
		local k = next(bh)

		if k ~= statHook.name or next(bh, k) ~= nil then return false end

		 
		local e = statHook.p0[k]

		if e ~= statHook.entry and not (istable(e) and e.fn == statHook.fn) then return false end
	end

	return hook.Run == statHook.run and hook.Call == statHook.call and GAMEMODE.TFA_GetStat == nil
end

TFAFix.StatHookSilent = statHookSilent
TFAFix.CaptureStatHook = captureStatHook

 











local bodygroupNames = {}

TFAFix.Source.IterateBodygroups = "weapons/tfa_gun_base/common/attachments.lua"
TFAFix.Make.IterateBodygroups = function(orig)
	local identity = select(3, TFA.GetStatPath("Primary.ClipSize", 0, 0))
	 
	local gsv = TFAFix.Installed.GetStatVersioned
	local gsvOrig = gsv and gsv.orig or rawget(weapons.GetStored(GUN_BASE), "GetStatVersioned")
	local gsvNew = gsv and gsv.new or gsvOrig

	return function(self, entity, tablename, version)
		local self2 = self:GetTable()
		local statPath, stat, translate = self2.GetStatPath(self, tablename, version or 0)
		local bgt = self2[tablename]
		local blacklist = self2.StatCache_Blacklist_Real or self2.StatCache_Blacklist
		local atc = self2.AttachmentTableCache
		local getStat = self2.GetStatVersioned

		if (getStat ~= gsvOrig and getStat ~= gsvNew)
			or translate ~= identity or statPath[2] ~= nil or statPath[1] ~= tablename
			or not istable(bgt) or bgt.functionTable or getmetatable(bgt) ~= nil
			or not (blacklist[stat] or blacklist[tablename]) or self2.StatCache2[stat] ~= nil
			or not istable(atc) or atc[tablename] ~= nil
			or not statHookSilent(stat) or not self2.OwnerIsValid(self) then
			return orig(self, entity, tablename, version)
		end

		local model = entity:GetModel()
		local names = model and bodygroupNames[model]

		if model and not names then
			names = {}
			bodygroupNames[model] = names
		end

		for k, v in pairs(bgt) do
			if isnumber(k) then
				local bgn = names and names[k]

				if bgn == nil then
					bgn = entity:GetBodygroupName(k)
					if names then names[k] = bgn end
				end

				if bgt[bgn] then
					v = bgt[bgn]
				end

				if entity:GetBodygroup(k) ~= v then
					entity:SetBodygroup(k, v)
				end
			end
		end
	end
end

 







TFAFix.Source.GetStatVersioned = "weapons/tfa_gun_base/common/stat.lua"
TFAFix.Make.GetStatVersioned = function(orig)
	local tableCopy, ccv = upvalue(orig, "tableCopy"), upvalue(orig, "ccv")
	if not isfunction(tableCopy) then return end

	return function(self, stat, path_version, default, dontMergeTables)
		local self2 = self:GetTable()
		local statPath, currentVersionStat, translate = self2.GetStatPath(self, stat, path_version)

		if self2.StatCache2[currentVersionStat] ~= nil then
			local finalReturn

			if self2.StatCache[currentVersionStat] ~= nil then
				finalReturn = self2.StatCache[currentVersionStat]
			else
				local isDefault, retval = self2.GetStatRecursive(self, self2, statPath)

				if retval ~= nil then
					if not isDefault then
						self2.StatCache[currentVersionStat] = retval
					end

					finalReturn = retval
				else
					finalReturn = istable(default) and tableCopy(default) or default
				end
			end

			if not statHookSilent(currentVersionStat) then
				local getstat = hook.Run("TFA_GetStat", self, currentVersionStat, finalReturn)
				if getstat ~= nil then return translate(getstat) end
			end

			return translate(finalReturn)
		end

		if not self2.OwnerIsValid(self) then
			local finalReturn = default

			if IsValid(self) then
				local _
				_, finalReturn = self2.GetStatRecursive(self, self2, statPath, istable(default) and tableCopy(default) or default)
			end

			if not statHookSilent(currentVersionStat) then
				local getstat = hook.Run("TFA_GetStat", self, currentVersionStat, finalReturn)
				if getstat ~= nil then return translate(getstat) end
			end

			return translate(finalReturn)
		end

		local isDefault, statSelf = self2.GetStatRecursive(self, self2, statPath, istable(default) and tableCopy(default) or default)
		local isDefaultAtt, statAttachment, noCache = self2.GetStatRecursive(self, self2.AttachmentTableCache, statPath, istable(statSelf) and tableCopy(statSelf) or statSelf)
		local shouldCache = not noCache and
			not (self2.StatCache_Blacklist_Real or self2.StatCache_Blacklist)[currentVersionStat] and
			not (self2.StatCache_Blacklist_Real or self2.StatCache_Blacklist)[statPath[1]] and
			not (ccv and ccv:GetBool())

		if istable(statAttachment) and istable(statSelf) and not dontMergeTables then
			statSelf = table.Merge(tableCopy(statSelf), statAttachment)
		else
			statSelf = statAttachment
		end

		if shouldCache and not self2.ignore_stat_cache then
			if not isDefault or not isDefaultAtt then
				self2.StatCache[currentVersionStat] = statSelf
			end

			self2.StatCache2[currentVersionStat] = true
		end

		if not statHookSilent(currentVersionStat) then
			local getstat = hook.Run("TFA_GetStat", self, currentVersionStat, statSelf)
			if getstat ~= nil then return translate(getstat) end
		end

		return translate(statSelf)
	end
end

 
 
local function swapEverywhere(key, from, to)
	local n = 0

	local function chain(tbl)
		for _ = 1, 16 do
			if not istable(tbl) then return end

			if rawget(tbl, key) == from then
				rawset(tbl, key, to)
				n = n + 1
			end

			tbl = rawget(tbl, "BaseClass")
		end
	end

	for _, w in ipairs(weapons.GetList()) do
		local cls = w.ClassName
		chain(weapons.GetStored(cls))
		chain(baseclass.Get(cls))
	end

	for _, ent in ents.Iterator() do
		if ent:IsWeapon() then chain(ent:GetTable()) end
	end

	return n
end

TFAFix.Swap = swapEverywhere

 
function TFAFix.RemoveMethods()
	for key, st in pairs(TFAFix.Installed) do
		swapEverywhere(key, st.new, st.orig)
		TFAFix.Installed[key] = nil
	end
end

 
 
 
function TFAFix.ApplyMethods(done)
	local stored = weapons.GetStored(GUN_BASE)
	if not stored or not TFA or not TFA.GetStatPath or not captureStatHook() then return done end

	for key, make in SortedPairs(TFAFix.Make) do
		local orig = rawget(stored, key)
		local info = isfunction(orig) and debug.getinfo(orig, "S")

		if info and string.find(info.short_src or "", TFAFix.Source[key], 1, true) then
			local new = make(orig)

			if new then
				swapEverywhere(key, orig, new)
				TFAFix.Installed[key] = { orig = orig, new = new }
				done[#done + 1] = key
			end
		end
	end

	return done
end

if SERVER then return end

 











local EM = FindMetaTable("Entity")
local skipOwner, liveInvalidate

local function invalidateExceptOwner(ent)
	if ent ~= skipOwner then return liveInvalidate(ent) end
end

TFAFix.Source.DrawWorldModel = "weapons/tfa_gun_base/client/mods.lua"
TFAFix.Make.DrawWorldModel = function(orig)
	return function(self, ...)
		local owner = self:GetOwner()

		if skipOwner ~= nil or not IsValid(owner) or not owner:IsPlayer() or owner == LocalPlayer() then
			return orig(self, ...)
		end

		skipOwner, liveInvalidate = owner, EM.InvalidateBoneCache
		EM.InvalidateBoneCache = invalidateExceptOwner
		 
		xpcall(orig, ErrorNoHaltWithStack, self, ...)
		EM.InvalidateBoneCache = liveInvalidate
		skipOwner = nil
	end
end

 
 
 

function TFAFix.Remove()
	TFAFix.RemoveMethods()
end

function TFAFix.Apply()
	TFAFix.RemoveMethods()
	TFAFix.On = TFAFix.Convar:GetBool()

	if not TFAFix.On then return {} end

	return TFAFix.ApplyMethods({})
end

P.Patches.TFAWeapons = function()
	return #TFAFix.Apply() > 0
end

 
hook.Add("InitPostEntity", "MRP_Perf.TFA", function()
	if next(TFAFix.Installed) == nil then TFAFix.Apply() end
end)

timer.Create("MRP_Perf.TFA", 5, 0, function()
	if TFAFix.On ~= nil and TFAFix.Convar:GetBool() ~= TFAFix.On then TFAFix.Apply() end
end)

 
if not P.PatchesFromShared and GAMEMODE then TFAFix.Apply() end

