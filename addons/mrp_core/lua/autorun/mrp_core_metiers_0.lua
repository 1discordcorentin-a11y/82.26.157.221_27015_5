-- oink.industries
-- lua source: addons/mrp_core/lua/autorun/mrp_core_metiers.lua
 
 
 
 
AddCSLuaFile()

if not (MRP and MRP.Net and MRP.Settings) then
	MsgC(Color(255, 90, 90), "[mrp_core] socle des métiers : mrp_core absent, rien n'est chargé.\n")
	return
end

local SHARED = { "sh_fx.lua", "sh_clients.lua" }
local SERVER_ONLY = { "sv_fx.lua", "sv_clients.lua" }
local CLIENT_ONLY = { "cl_fx.lua", "cl_fx_voix.lua", "cl_clients.lua" }

if SERVER then
	for _, f in ipairs(SHARED) do AddCSLuaFile("mrp_core/" .. f) end
	for _, f in ipairs(CLIENT_ONLY) do AddCSLuaFile("mrp_core/" .. f) end
	for _, f in ipairs(SHARED) do include("mrp_core/" .. f) end
	for _, f in ipairs(SERVER_ONLY) do include("mrp_core/" .. f) end
else
	for _, f in ipairs(SHARED) do include("mrp_core/" .. f) end
	for _, f in ipairs(CLIENT_ONLY) do include("mrp_core/" .. f) end
end

hook.Run("MRP.SocleMetiers")

