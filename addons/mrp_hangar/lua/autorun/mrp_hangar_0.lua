-- oink.industries
-- lua source: addons/mrp_hangar/lua/autorun/mrp_hangar.lua
AddCSLuaFile()















MRP_Hangar = MRP_Hangar or {}
MRP_Hangar.Version = "0.4.0"

local SHARED = { "sh_settings.lua", "sh_tabac.lua", "sh_geometry.lua", "sh_style.lua" }
local SERVER_FILES = { "sv_data.lua", "sv_printer.lua", "sv_hangar.lua", "sv_tabac.lua", "sv_trophees.lua" }
local CLIENT_FILES = { "cl_menu.lua", "cl_hangar.lua", "cl_tabac.lua" }

if SERVER then
	for _, f in ipairs(SHARED) do AddCSLuaFile("mrp_hangar/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_hangar/" .. f) end
end

 
 
local function boot()
	if not MRP or not AptInst or not AptInst.RegisterProcedural then
		MsgN("[mrp_hangar] vip_appartements absent (ou sans styles procéduraux) : pas de hangar")
		return
	end
	 
	 
	local function inc(f)
		if CLIENT and not file.Exists("mrp_hangar/" .. f, "LUA") then return end
		include("mrp_hangar/" .. f)
	end
	for _, f in ipairs(SHARED) do inc(f) end
	for _, f in ipairs(SERVER and SERVER_FILES or CLIENT_FILES) do inc(f) end
	print(("[mrp_hangar] hangar chargé (v%s)"):format(MRP_Hangar.Version))
end

if AptInst and AptInst.RegisterProcedural and MRP then
	boot()
else
	hook.Add("Initialize", "mrp_hangar.Boot", function() timer.Simple(0, boot) end)
end

