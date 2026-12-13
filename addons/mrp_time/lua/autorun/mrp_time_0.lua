-- oink.industries
-- lua source: addons/mrp_time/lua/autorun/mrp_time.lua


























MRP_Time = MRP_Time or {}
MRP_Time.Version = "1.1.0"

local FILES = {
	"sh_time.lua",    
}

if SERVER then
	for _, f in ipairs(FILES) do AddCSLuaFile("mrp_time/" .. f) end
	AddCSLuaFile("mrp_time/cl_time.lua")

	for _, f in ipairs(FILES) do include("mrp_time/" .. f) end
	include("mrp_time/sv_time.lua")

	return
end

for _, f in ipairs(FILES) do include("mrp_time/" .. f) end
include("mrp_time/cl_time.lua")

