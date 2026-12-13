-- oink.industries
-- lua source: addons/mrp_combat/lua/mrp_octogone/sh_config.lua









MRP_Octogone = MRP_Octogone or {}

local O = MRP_Octogone

 
 
O.Model = "models/modernlyrp/octogone/v2/octogone.mdl"
O.DoorModel = "models/modernlyrp/octogone/v2/porte.mdl"
O.DoorClass = "mrp_octogone_porte"
O.Privilege = "mrp_octogone_poser"







O.Doors = {
	{ pos = Vector(181.85, -18, 48), yaw = 0 },
	{ pos = Vector(-181.85, 18, 48), yaw = 180 },
}

 
 
 
 
O.OpenYaw = -180
O.SwingTime = 1.1        
O.BoltTime = 0.2         
O.BoltOpen = Vector(0, -2.2, 0)      

 
 
O.DoorBox = { Vector(-4.6, 0.4, 0.8), Vector(-1.1, 35.6, 75.6) }

O.UseDistance = 120      
O.PlaceDistance = 1500   

O.Sounds = {
	unlatch = "doors/latchunlocked1.wav",
	move    = "doors/door_chainlink_move1.wav",
	close   = "doors/door_chainlink_close1.wav",
	latch   = "doors/latchlocked2.wav",
	denied  = "doors/default_locked.wav",
}

 
function O.Normalize(model)
	return string.lower(string.Replace(model or "", "\\", "/"))
end

