-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_police_drone/sh_config.lua




















MRP_Drone = MRP_Drone or {}

MRP_Drone.Class  = "mrp_police_drone"
MRP_Drone.Weapon = "mrp_police_drone_remote"
MRP_Drone.Model  = "models/r6s/drone_r6s.mdl"

MRP_Drone.YawOffset = 0                         
MRP_Drone.CamLocal  = Vector(1.9, 0, 2.55)      
MRP_Drone.Center    = Vector(0, 0, 2.4)         

 
 
 
MRP_Drone.PitchMin = -55
MRP_Drone.PitchMax = 35

MRP_Drone.UnitToMeter = 0.01905

 
 
MRP_Drone.SignalLost = 0.08
MRP_Drone.SignalWeak = 0.35

 
MRP_Drone.STATE_IDLE    = 0    
MRP_Drone.STATE_PILOTED = 1
MRP_Drone.STATE_LOST    = 2    
MRP_Drone.STATE_EMPTY   = 3    

 
MRP_Drone.KIND_PERSON = 1
MRP_Drone.KIND_POINT  = 2

 
MRP_Drone.NW_PILOTING = "MRPDrone.Piloting"   
MRP_Drone.NW_DEPLOYED = "MRPDrone.Deployed"   
MRP_Drone.NW_BATTERY  = "MRPDrone.Battery"    
MRP_Drone.NW_COOLDOWN = "MRPDrone.Cooldown"   
MRP_Drone.NW_BODYYAW  = "MRPDrone.BodyYaw"    

 
 
function MRP_Drone.GetPiloted(ply)
	if not IsValid(ply) then return nil end
	local d = ply:GetNW2Entity(MRP_Drone.NW_PILOTING)
	if IsValid(d) and d:GetClass() == MRP_Drone.Class then return d end
	return nil
end

 
 
function MRP_Drone.GetDeployed(ply)
	if not IsValid(ply) then return nil end
	local d = ply:GetNW2Entity(MRP_Drone.NW_DEPLOYED)
	if IsValid(d) and d:GetClass() == MRP_Drone.Class then return d end
	return nil
end

 
function MRP_Drone.Heading(ent)
	return math.NormalizeAngle(ent:GetAngles().y - MRP_Drone.YawOffset)
end

 
function MRP_Drone.Forward(ent)
	return ent:GetForward()
end

 
function MRP_Drone.CamPos(ent)
	return ent:LocalToWorld(MRP_Drone.CamLocal)
end

 
function MRP_Drone.CamAngles(viewAngles)
	return Angle(math.Clamp(math.NormalizeAngle(viewAngles.p), MRP_Drone.PitchMin, MRP_Drone.PitchMax), viewAngles.y, 0)
end

