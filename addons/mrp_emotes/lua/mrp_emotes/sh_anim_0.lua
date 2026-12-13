-- oink.industries
-- lua source: addons/mrp_emotes/lua/mrp_emotes/sh_anim.lua







































MRP_Emotes = MRP_Emotes or {}

 
 
 

 
 
 
 
 
 
 
 
 
 
 
function MRP_Emotes.Current(ply)
	if SERVER then
		local state = MRP_Emotes.Active and MRP_Emotes.Active[ply]

		return state and state.pose or nil
	end

	local entry = MRP_Emotes.Playing and MRP_Emotes.Playing[ply]
	if not entry or entry.stop then return nil end

	return entry.pose
end

 
 
 










local lookup = {}

local function sequence(ply, name)
	if not name then return -1 end

	local model = ply:GetModel() or ""
	local byName = lookup[model]

	if not byName then
		byName = {}
		lookup[model] = byName
	end

	local id = byName[name]

	if id == nil then
		id = ply:LookupSequence(name) or -1
		byName[name] = id
	end

	return id
end

 
 
 
 
 
 
local function idleName(ply, velocity)
	local C = MRP_Emotes.Config.Idle
	local speed = velocity and velocity:Length2D() or 0

	if ply:WaterLevel() >= 3 then
		return speed > C.walkSpeed and C.swimming or C.swim
	end

	





	if not ply:OnGround() then return C.air end

	if ply:Crouching() then
		return speed > C.walkSpeed and C.crouchWalk or C.crouch
	end

	if speed > C.runSpeed then return C.run end
	if speed > C.walkSpeed then return C.walk end

	return C.stand
end

 
 
function MRP_Emotes.IdleSequence(ply, velocity)
	return sequence(ply, idleName(ply, velocity))
end

 
 
 

hook.Add("CalcMainActivity", "MRP_Emotes.Idle", function(ply, velocity)
	if not MRP_Emotes.Current(ply) then return end

	local seq = MRP_Emotes.IdleSequence(ply, velocity)
	if seq < 0 then return end

	





	return ACT_HL2MP_IDLE, seq
end)

