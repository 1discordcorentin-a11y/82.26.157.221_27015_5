-- oink.industries
-- lua source: addons/mrp_utime/lua/autorun/mrp_utime.lua


























AddCSLuaFile()

MRP_UTime = MRP_UTime or {}
MRP_UTime.Version = "1.0.0"

local function retirer()
	if SERVER then
		 
		 
		 
		local welcome = GetConVar("utime_welcome")
		if welcome and welcome:GetBool() then welcome:SetBool(false) end

		return
	end

	 
	 
	 
	 
	hook.Remove("InitPostEntity", "UtimeInitialize")
	timer.Remove("UTimeThink")

	local world = vgui.GetWorldPanel()
	if IsValid(world) then
		for _, pnl in ipairs(world:GetChildren()) do
			if IsValid(pnl) and pnl.ClassName == "UTimeMain" then pnl:Remove() end
		end
	end

	 
	 
	hook.Remove("PopulateToolMenu", "UtimePopulateTools")
	hook.Remove("SpawnMenuOpen", "UtimeSpawnMenuOpen")

	 
	 
	 
	hook.Remove("OnEntityCreated", "UTimeLocalPlayerCheck")
end

hook.Add("Initialize", "MRP_UTime.Retirer", function() retirer() end)
hook.Add("InitPostEntity", "MRP_UTime.Retirer", function() retirer() end)

retirer()

