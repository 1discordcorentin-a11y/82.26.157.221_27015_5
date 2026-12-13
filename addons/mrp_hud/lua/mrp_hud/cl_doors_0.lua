-- oink.industries
-- lua source: addons/mrp_hud/lua/mrp_hud/cl_doors.lua

















local plate = {}

local function playerOwned(ent)
	if ent:isKeysOwned() then return true end

	return table.GetFirstValue(ent:getKeysCoOwners() or {}) ~= nil
end

 
local function mine(ent)
	return ent:isKeysOwnedBy(LocalPlayer())
end

hook.Add("HUDDrawDoorData", "MRP_HUD.DoorOwners", function(ent)
	if not MRP_HUD.Config.HideDoorOwners then return end
	if not IsValid(ent) or not playerOwned(ent) then return end

	 
	local P = MRP_Property
	if P and P.OfDoor and P.OfDoor(ent) then return end

	if MRP.Overlay and MRP.Overlay.Active() then return true end

	local title = ent:getKeysTitle()
	local isVehicle = ent:IsVehicle()

	if mine(ent) then
		plate.title = title or (isVehicle and "Votre véhicule" or "Votre porte")
		plate.subtitle = "Vous en avez les clés"
		plate.icon = "key"
		plate.tone = "success"
	else
		plate.title = title or (isVehicle and "Véhicule privé" or "Propriété privée")
		plate.subtitle = title and "Propriété privée" or nil
		plate.icon = "lock"
		plate.tone = nil
	end

	plate.maxWidth = 340

	 
	 
	MRP.World.DrawPlateUnderReticle("mrp_hud.doors", plate, 255)

	return true
end)

