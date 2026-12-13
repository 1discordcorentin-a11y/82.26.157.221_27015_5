-- oink.industries
-- lua source: addons/mrp_heist/lua/autorun/mrp_jewelry.lua
AddCSLuaFile()
























MRP_Jewelry = MRP_Jewelry or {}
MRP_Jewelry.Version = "0.2.0"

local SHARED_FILES = {
	"sh_config.lua",    
	"sh_settings.lua",  
	"sh_fence.lua",     
	"sh_guide.lua",     
}

local SERVER_FILES = {
	"sv_points.lua",    
	"sv_state.lua",     
	"sv_cases.lua",     
	"sv_shutters.lua",  
	"sv_detect.lua",    
	"sv_actions.lua",   
	"sv_admin.lua",     
}

local CLIENT_FILES = {
	"cl_jewelry.lua",   
}

if SERVER then
	for _, f in ipairs(SHARED_FILES) do AddCSLuaFile("mrp_jewelry/" .. f) end
	for _, f in ipairs(CLIENT_FILES) do AddCSLuaFile("mrp_jewelry/" .. f) end
end

 
 
 







local function boot()
	if not (MRP and MRP.Net and MRP.Settings) then
		print("[mrp_jewelry] mrp_core absent : la bijouterie reste fermee")
		return
	end

	local H = MRP_Heist

	 
	 
	 
	local ready = H and H.Camera

	if SERVER then
		ready = ready and H.RegisterHoldable and H.RegisterBagSource and H.RegisterGame and H.Camera.Sees
	else
		ready = ready and H.RegisterGameLook and H.DrawObjective and H.Camera.DrawLed
	end

	if not ready then
		print("[mrp_jewelry] mrp_heist 0.4.0 ou plus est requis : la bijouterie reste fermee")
		return
	end

	for _, f in ipairs(SHARED_FILES) do include("mrp_jewelry/" .. f) end

	if SERVER then
		for _, f in ipairs(SERVER_FILES) do include("mrp_jewelry/" .. f) end

		print(("[mrp_jewelry] braquage de bijouterie v%s charge"):format(MRP_Jewelry.Version))
	else
		for _, f in ipairs(CLIENT_FILES) do include("mrp_jewelry/" .. f) end
	end
end

boot()

