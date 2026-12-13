-- oink.industries
-- lua source: addons/mrp_egouts/lua/autorun/mrp_egouts.lua
AddCSLuaFile()















MRP_Egouts = MRP_Egouts or {}
MRP_Egouts.Version = "0.4.0"

local SHARED = { "sh_settings.lua", "sh_geometry.lua", "sh_collisions.lua", "sh_style.lua", "sh_bouches.lua", "sh_contenu.lua" }
local SERVER_FILES = { "sv_egouts.lua", "sv_bouches.lua", "sv_receleur.lua", "sv_cachette.lua" }
local CLIENT_FILES = { "cl_bouches.lua", "cl_contenu.lua" }

 
 
 
 
local SERVER_ONLY = { ["sh_geometry.lua"] = true, ["sh_collisions.lua"] = true }

if SERVER then
	for _, f in ipairs(SHARED) do if not SERVER_ONLY[f] then AddCSLuaFile("mrp_egouts/" .. f) end end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_egouts/" .. f) end
end

 
 
local function boot()
	if not MRP or not AptInst or not AptInst.RegisterProcedural then
		MsgN("[mrp_egouts] vip_appartements absent (ou sans styles procéduraux) : pas d'égouts")
		return
	end
	local function inc(f)
		if CLIENT and (SERVER_ONLY[f] or not file.Exists("mrp_egouts/" .. f, "LUA")) then return end
		include("mrp_egouts/" .. f)
	end
	for _, f in ipairs(SHARED) do inc(f) end
	for _, f in ipairs(SERVER and SERVER_FILES or CLIENT_FILES) do inc(f) end
	print(("[mrp_egouts] égouts chargés (v%s, prototype)"):format(MRP_Egouts.Version))
end

if AptInst and AptInst.RegisterProcedural and MRP then
	boot()
else
	hook.Add("Initialize", "mrp_egouts.Boot", function() timer.Simple(0, boot) end)
end

