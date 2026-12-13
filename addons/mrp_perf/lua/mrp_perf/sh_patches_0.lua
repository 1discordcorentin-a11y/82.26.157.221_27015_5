-- oink.industries
-- lua source: addons/mrp_perf/lua/mrp_perf/sh_patches.lua













local P = MRP_Perf

P.Patches = P.Patches or {}

local function findHook(event, name)
	local t = hook.GetTable()[event]
	return t and t[name]
end

 
 
 








local SIT_TAG = "SitAnyG_"

local function sitCalcMainActivity(ply, vel)
	if not ply:GetNWBool(SIT_TAG) then return end

	local seq = ply:LookupSequence("pose_ducking_02")

	if seq and vel:Length2DSqr() < 1 then
		return ACT_MP_SWIM, seq
	end
end

P.Patches.SitAnywhere = function()
	local orig = findHook("CalcMainActivity", SIT_TAG .. "CalcMainActivity")

	if not orig or orig == sitCalcMainActivity then return false end

	local info = debug.getinfo(orig, "S")
	if not info or not string.find(info.short_src or "", "sitanywhere/ground_sit.lua", 1, true) then return false end

	hook.Add("CalcMainActivity", SIT_TAG .. "CalcMainActivity", sitCalcMainActivity)

	return true
end

 
 
 
 

P.PatchesFromShared = true

 
 
if SERVER then AddCSLuaFile("mrp_perf/sh_tfa.lua") end
if SERVER or file.Exists("mrp_perf/sh_tfa.lua", "LUA") then include("mrp_perf/sh_tfa.lua") end

 
if SERVER then include("mrp_perf/sv_patches.lua") end

P.PatchesFromShared = nil

 
 
 

function P.ApplyPatches()
	local applied = {}

	for name, fn in SortedPairs(P.Patches) do
		local ok, done = pcall(fn)

		if ok and done then applied[#applied + 1] = name end
		if not ok then ErrorNoHalt("[mrp_perf] correctif " .. name .. " : " .. tostring(done) .. "\n") end
	end

	if SERVER and #applied > 0 then
		print("[mrp_perf] correctifs tiers poses : " .. table.concat(applied, ", "))
	end
end

 
 
hook.Add("Initialize", "MRP_Perf.Patches", function() P.ApplyPatches() end)

if GAMEMODE then P.ApplyPatches() end

