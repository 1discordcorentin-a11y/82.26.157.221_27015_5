-- oink.industries
-- lua source: addons/mrp_medic/lua/mrp_medic/sh_state.lua








local M = MRP_Medic
local NW = M.NW

 
 
 

 
 
 
function M.IsMedic(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false end

	local verdict = hook.Run("MRP_Medic.IsMedic", ply)
	if verdict ~= nil then return verdict == true end

	local t = RPExtraTeams and RPExtraTeams[ply:Team()]

	return t ~= nil and t.command ~= nil and M.MedicJobs()[string.lower(t.command)] == true
end

 
 
 
 
 
 
 
function M.Secouriste(ply, kind)
	if not IsValid(ply) or not ply:IsPlayer() or M.IsMedic(ply) then return false end

	return hook.Run("MRP_Medic.Secouriste", ply, kind) == true
end

 
function M.PeutSoigner(ply, kind)
	return M.IsMedic(ply) or M.Secouriste(ply, kind)
end

 
function M.MedicsOnline(except)
	local n = 0

	for _, ply in player.Iterator() do
		if ply ~= except and ply:Alive() and not M.IsDown(ply) and M.IsMedic(ply) then n = n + 1 end
	end

	return n
end

function M.IsDown(ply)
	return IsValid(ply) and ply:IsPlayer() and ply:GetNW2Bool(NW.Down, false)
end

 
function M.IsGrave(ply)
	return M.IsDown(ply) and ply:GetNW2Bool(NW.Grave, false)
end

 
 
function M.BlocFor(ply)
	return M.BlocOn() and M.IsGrave(ply)
end

 
function M.BodyOf(ply)
	if not M.IsDown(ply) then return nil end

	local rag = ply:GetNW2Entity(NW.Rag)

	return IsValid(rag) and rag or nil
end

 
function M.PatientOf(ent)
	if not IsValid(ent) then return nil end
	if ent:IsPlayer() then return M.IsDown(ent) and ent or nil end

	local ply = ent:GetNW2Entity(NW.Patient)

	if IsValid(ply) and M.BodyOf(ply) == ent then return ply end

	 
	if ent.GetPatient then
		ply = ent:GetPatient()
		if M.IsDown(ply) then return ply end
	end

	return nil
end

 
function M.TimeLeft(ply)
	if not M.IsDown(ply) then return 0, "" end

	local pause = ply:GetNW2String(NW.Pause, "")

	if pause ~= "" then return math.max(0, ply:GetNW2Float(NW.Left, 0)), pause end

	return math.max(0, ply:GetNW2Float(NW.End, 0) - CurTime()), ""
end

 
function M.DraggedBy(medic)
	if not IsValid(medic) then return nil end

	local ply = medic:GetNW2Entity(NW.Drag)

	if IsValid(ply) and M.IsDown(ply) and ply:GetNW2Entity(NW.Carrier) == medic then return ply end

	return nil
end

 
function M.VehicleOf(ent)
	if not IsValid(ent) then return nil end
	if ent.IsGlideVehicle then return ent end

	local parent = ent:GetParent()

	if IsValid(parent) and parent.IsGlideVehicle then return parent end

	return nil
end

 
function M.IsAmbulance(veh)
	if not IsValid(veh) or not veh.IsGlideVehicle then return false end

	local set, any = M.AmbulanceClasses()

	if not any then return true end

	return set[string.lower(veh:GetClass())] == true
end

 
 
 
function M.Aim(ply, range)
	range = range or M.Range()

	local start = ply:GetShootPos()
	local tr = util.TraceLine({
		start = start,
		endpos = start + ply:GetAimVector() * range,
		filter = ply,
		mask = MASK_SHOT,
	})

	local ent = tr.Entity
	if not IsValid(ent) then return nil, tr end

	if ent:IsPlayer() then return ent, tr end

	return M.PatientOf(ent), tr
end

 
 
 

hook.Add("SetupMove", "MRP_Medic.Drag", function(ply, mv)
	if not IsValid(ply:GetNW2Entity(NW.Drag)) then return end

	local speed = ply:GetWalkSpeed() * 0.8

	if mv:GetMaxClientSpeed() > speed then mv:SetMaxClientSpeed(speed) end
	if mv:GetMaxSpeed() > speed then mv:SetMaxSpeed(speed) end
end)

 
 
 

 
function M.CarePoint(target)
	local body = M.BodyOf(target)

	if body then return body:WorldSpaceCenter() end

	return target:WorldSpaceCenter()
end

 
function M.InReach(medic, target, mult)
	if not IsValid(medic) or not IsValid(target) then return false end

	local range = M.Range() * (mult or 1) + 24

	return medic:GetShootPos():DistToSqr(M.CarePoint(target)) <= range * range
end

 
 
 
 
function M.DefibCursor(start, period, t)
	local x = ((t - start) / math.max(period, 0.1)) % 1

	return x < 0.5 and x * 2 or 2 - x * 2
end

 
function M.Bandages(ply)
	return IsValid(ply) and ply:GetNW2Int(NW.Bandages, 0) or 0
end

 
function M.Kits(ply)
	return IsValid(ply) and ply:GetNW2Int(NW.Kit, 0) or 0
end

 
function M.GestureOf(ply)
	local kind = ply:GetNW2String(NW.GKind, "")
	if kind == "" then return nil end

	return ply:GetNW2Entity(NW.GTarget), ply:GetNW2Float(NW.GStart, 0), ply:GetNW2Float(NW.GEnd, 0), kind
end

 
function M.DefibOf(ply)
	local target = ply:GetNW2Entity(NW.DTarget)
	if IsValid(target) and ply:GetNW2Float(NW.DPeriod, 0) > 0 then return target end
	return nil
end

 
function M.PickModel(...)
	local list = { ... }

	for i = 1, #list - 1 do
		if file.Exists(list[i], "GAME") then return list[i] end
	end

	return list[#list]
end

 
function M.StretcherUnder(ply)
	if not M.IsDown(ply) then return nil end

	for _, st in MRP.EachOfClass(M.Config.Class.Stretcher) do
		if st:GetPatient() == ply then return st end
	end

	return nil
end

 
 
 
 
 
M.StretcherAhead = 62

function M.StretcherPose(st, medic, filter)
	local yaw = medic:EyeAngles().y
	local fwd = Angle(0, yaw, 0):Forward()
	local from = medic:GetPos() + Vector(0, 0, 30)

	local tr = util.TraceHull({
		start = from,
		endpos = from + fwd * M.StretcherAhead,
		mins = Vector(-8, -8, -8), maxs = Vector(8, 8, 8),
		filter = filter,
		mask = MASK_SOLID_BRUSHONLY,
	})

	local target = medic:GetPos() + fwd * (M.StretcherAhead * tr.Fraction)
	local g = util.TraceLine({
		start = target + Vector(0, 0, 40),
		endpos = target - Vector(0, 0, 120),
		filter = filter,
		mask = MASK_SOLID_BRUSHONLY,
	})
	local z = (g.Hit and g.HitPos.z or target.z) - st:OBBMins().z

	return Vector(target.x, target.y, z), Angle(0, yaw + 90, 0)
end


