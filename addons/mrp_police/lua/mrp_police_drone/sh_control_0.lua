-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_police_drone/sh_control.lua



















MRP_Drone = MRP_Drone or {}

local band, bnot, bor = bit.band, bit.bnot, bit.bor

 
local EDGE_KEYS = bor(IN_USE, IN_JUMP, IN_ATTACK)

if SERVER then
	hook.Add("StartCommand", "mrp_police_drone.control", function(ply, cmd)
		local drone = ply.MRPDronePiloting

		if not drone then return end

		if not IsValid(drone) then
			ply.MRPDronePiloting = nil
			return
		end

		local buttons = cmd:GetButtons()
		local prev = ply.MRPDronePrevButtons or EDGE_KEYS
		local pressed = band(buttons, bnot(prev))

		ply.MRPDronePrevButtons = buttons

		local fwd = cmd:GetForwardMove()
		local throttle = (fwd > 0 and 1) or (fwd < 0 and -1) or 0

		drone:PushInput(throttle, buttons, cmd:GetViewAngles())

		if band(pressed, IN_USE) ~= 0 then
			MRP_Drone.ExitFeed(ply, "manual")
			return
		end

		if band(pressed, IN_JUMP) ~= 0 then
			drone:RequestJump()
		end

		if band(pressed, IN_ATTACK) ~= 0 and MRP_Drone.Mark then
			MRP_Drone.Mark(ply, drone, cmd:GetViewAngles())
		end
	end)
end

 
 
hook.Add("SetupMove", "mrp_police_drone.freeze", function(ply, mv)
	if not MRP_Drone.GetPiloted(ply) then return end

	mv:SetForwardSpeed(0)
	mv:SetSideSpeed(0)
	mv:SetUpSpeed(0)
	mv:SetButtons(0)
end)

 
 
 
hook.Add("PlayerSwitchWeapon", "mrp_police_drone.lock", function(ply)
	if MRP_Drone.GetPiloted(ply) then return true end
end)

