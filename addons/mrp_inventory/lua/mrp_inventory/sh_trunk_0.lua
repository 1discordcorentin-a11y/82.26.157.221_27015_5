-- oink.industries
-- lua source: addons/mrp_inventory/lua/mrp_inventory/sh_trunk.lua




































MRP_Inventory = MRP_Inventory or {}

 
 
 

 
 
 
 
 
 
function MRP_Inventory.TrunkVehicle(ent)
	for _ = 1, 4 do
		if not IsValid(ent) then return nil end

		local parent = ent:GetParent()

		if not IsValid(parent) then break end

		ent = parent
	end

	if not IsValid(ent) or not ent:IsVehicle() then return nil end

	return ent
end

 
 
 

 
 
 
local axisCache = {}

 
local function snap(v)
	if math.abs(v.x) >= math.abs(v.y) then
		return Vector(v.x >= 0 and 1 or -1, 0, 0)
	end

	return Vector(0, v.y >= 0 and 1 or -1, 0)
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
function MRP_Inventory.TrunkAxes(ent)
	if not IsValid(ent) then return Vector(1, 0, 0), Vector(0, 1, 0) end

	if ent.IsGlideVehicle then return Vector(1, 0, 0), Vector(0, 1, 0) end

	local model = ent:GetModel() or ""
	local cached = axisCache[model]

	if cached then return cached[1], cached[2] end

	local fwd = Vector(1, 0, 0)

	local front, rear, nf, nr = Vector(), Vector(), 0, 0

	for _, att in ipairs(ent:GetAttachments() or {}) do
		local name = string.lower(att.name or "")
		local data = ent:GetAttachment(att.id)

		if data then
			local local_ = ent:WorldToLocal(data.Pos)

			if name == "wheel_fl" or name == "wheel_fr" then
				front = front + local_
				nf = nf + 1
			elseif name == "wheel_rl" or name == "wheel_rr" then
				rear = rear + local_
				nr = nr + 1
			end
		end
	end

	if nf > 0 and nr > 0 then
		local axis = (front / nf) - (rear / nr)

		axis.z = 0

		 
		 
		if axis:Length() > 8 then fwd = snap(axis) end
	end

	local right = Vector(-fwd.y, fwd.x, 0)

	axisCache[model] = { fwd, right }

	return fwd, right
end

 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
function MRP_Inventory.VehicleLabel(ent)
	if not IsValid(ent) then return "" end

	local model = string.lower(ent:GetModel() or "")

	for _, def in pairs(list.Get("Vehicles") or {}) do
		if def.Model and string.lower(def.Model) == model and def.Name then
			return def.Name
		end
	end

	if isstring(ent.PrintName) and ent.PrintName ~= "" then return ent.PrintName end

	return string.GetFileFromFilename(model) or model
end

 
 
 

 
 
 
local function span(mins, maxs, axis)
	local a, b = mins:Dot(axis), maxs:Dot(axis)

	if a > b then a, b = b, a end

	return a, b, b - a
end

 
 
 
 
 
 
function MRP_Inventory.TrunkReach(ent, ply)
	if not IsValid(ent) or not IsValid(ply) then return math.huge end

	local pos = ply:GetPos()

	if ent.NearestPoint then
		return pos:Distance(ent:NearestPoint(pos))
	end

	return pos:Distance(ent:GetPos())
end

 
 
 
 
 
function MRP_Inventory.TrunkRear(ent, pos)
	if not IsValid(ent) then return false end

	local mins, maxs = ent:OBBMins(), ent:OBBMaxs()

	if not mins or not maxs then return false end

	local fwd, right = MRP_Inventory.TrunkAxes(ent)

	local back, _, length = span(mins, maxs, fwd)

	if length < 48 then return false end

	local _, _, width = span(mins, maxs, right)

	local local_ = ent:WorldToLocal(pos)

	if local_:Dot(fwd) > back + length * MRP_Inventory.TrunkZone() then return false end

	return math.abs(local_:Dot(right)) <= width / 2 + 8
end

 
 
 
 
 
 
 
 
 
 
 
 
function MRP_Inventory.TrunkStand(ent, ply, loose)
	if not IsValid(ent) or not IsValid(ply) then return false end

	local mins, maxs = ent:OBBMins(), ent:OBBMaxs()

	if not mins or not maxs then return false end

	local fwd, right = MRP_Inventory.TrunkAxes(ent)

	local back, _, length = span(mins, maxs, fwd)
	local _, _, width = span(mins, maxs, right)

	local local_ = ent:WorldToLocal(ply:GetPos())

	local limitF = loose and (back + length * MRP_Inventory.TrunkZone()) or (back + 4)
	local limitS = width / 2 + (loose and 64 or 28)

	return local_:Dot(fwd) <= limitF and math.abs(local_:Dot(right)) <= limitS
end

 
 
 
 
 
 
 
 
 
 
 
 
 

 
function MRP_Inventory.Loadouts()
	local rules = MRP.Sync and MRP.Sync.Get(MRP_Inventory.LoadoutSyncKey)

	return istable(rules) and rules or {}
end

 
 
 
 
function MRP_Inventory.LoadoutFor(ent)
	if not IsValid(ent) then return nil end

	local rules = MRP_Inventory.Loadouts()

	return rules[string.lower(ent:GetModel() or "")]
		or rules[string.lower(ent:GetClass() or "")]
end

 
 
 
function MRP_Inventory.LoadoutAllows(rule, ply)
	if not istable(rule) or not istable(rule.jobs) or #rule.jobs == 0 then return true end
	if not IsValid(ply) or not ply.getJobTable then return false end

	local job = ply:getJobTable()
	local command = job and string.lower(job.command or "") or ""

	if command == "" then return false end

	for _, allowed in ipairs(rule.jobs) do
		if allowed == command then return true end
	end

	return false
end

 
 
 
 
 
 
function MRP_Inventory.LoadoutItemAllows(rule, item, ply)
	if not IsValid(ply) or not ply.getJobTable then return false, "Réservé au service." end

	local job = ply:getJobTable()
	local command = job and string.lower(job.command or "") or ""
	local jobs = istable(item) and istable(item.jobs) and #item.jobs > 0 and item.jobs or nil

	if jobs then
		local found = false

		for _, allowed in ipairs(jobs) do
			if allowed == command then found = true break end
		end

		if not found then return false, "Réservé au service : ce matériel ne sort pas du véhicule." end
	elseif not MRP_Inventory.LoadoutAllows(rule, ply) then
		return false, "Réservé au service : ce matériel ne sort pas du véhicule."
	end

	local grade = istable(item) and istable(item.grades) and tonumber(item.grades[command]) or nil
	local J = MRP_JobRanks

	if grade and grade > 0 and J and J.Atteint and not J.Atteint(ply, grade) then
		local name = J.NomRef and J.NomRef(ply, grade) or ("grade " .. grade)
		return false, ("Réservé à partir du grade %s."):format(name)
	end

	return true
end

 
 
 

 
function MRP_Inventory.TrunkOwner(ent)
	if not IsValid(ent) then return nil end

	 
	 
	if ent.CPPIGetOwner then
		local owner = ent:CPPIGetOwner()

		if IsValid(owner) then return owner end
	end

	 
	 
	if SERVER and ent.GetCreator then
		local owner = ent:GetCreator()

		if IsValid(owner) then return owner end
	end

	if ent.Getowning_ent then
		local owner = ent:Getowning_ent()

		if IsValid(owner) then return owner end
	end

	return nil
end

 
 
 
 
 
 
 
 
 
 
 
 
function MRP_Inventory.TrunkLocked(ent)
	if not IsValid(ent) then return false end

	if ent.GetIsLocked then return ent:GetIsLocked() == true end

	if SERVER and ent.isLocked then return ent:isLocked() == true end

	return ent:GetNWBool("mrpTrunkLocked", false)
end

 
 
 
 
 
 
 
 
 
 
 
function MRP_Inventory.TrunkMoving(ent)
	if not IsValid(ent) then return false end

	local velocity = ent:GetVelocity()

	if SERVER then
		local phys = ent:GetPhysicsObject()

		if IsValid(phys) then velocity = phys:GetVelocity() end
	end

	return velocity:Length() > MRP_Inventory.TrunkMaxSpeed() / 0.06858
end

 
 
 
 
 
 
 
 
 
 
 
 
 
function MRP_Inventory.TrunkAccessOK(ply, ent)
	 
	 
	if MRP_Inventory.TrunkMoving(ent) then
		return false, "Le véhicule roule"
	end

	local mode = MRP_Inventory.TrunkAccess()

	if mode == "all" then return true end

	if MRP_Inventory.TrunkLocked(ent) then
		return false, "Le véhicule est verrouillé"
	end

	if mode == "owner" then
		local owner = MRP_Inventory.TrunkOwner(ent)

		if IsValid(owner) and owner ~= ply then
			return false, "Ce véhicule n'est pas le vôtre"
		end
	end

	return true
end

 
 
 

 
 
 
 
 
 
 
 
 
function MRP_Inventory.TrunkAim(ply)
	if not IsValid(ply) then return nil end
	if not MRP_Inventory.TrunkEnabled() then return nil end
	if ply:InVehicle() then return nil end

	local reach = MRP_Inventory.TrunkDistance()

	local tr = util.TraceLine({
		start  = ply:GetShootPos(),
		endpos = ply:GetShootPos() + ply:GetAimVector() * (reach + 64),
		filter = ply,
	})

	local vehicle = MRP_Inventory.TrunkVehicle(tr.Entity)

	if not vehicle then return nil end

	 
	 
	if MRP_Inventory.TrunkSlots(vehicle) <= 0 then
		return vehicle, false, "Ce véhicule n'a pas de coffre"
	end

	local allowed, why = MRP_Inventory.TrunkAccessOK(ply, vehicle)

	 
	 
	 
	 
	 
	local locked = not allowed and MRP_Inventory.TrunkLocked(vehicle)

	if not allowed and not locked then return vehicle, false, why end

	if MRP_Inventory.TrunkReach(vehicle, ply) > reach then
		return vehicle, false, "Approchez-vous"
	end

	if not MRP_Inventory.TrunkRear(vehicle, tr.HitPos) then
		return vehicle, false, "Visez l'arrière du véhicule"
	end

	if not MRP_Inventory.TrunkStand(vehicle, ply, false) then
		return vehicle, false, "Placez-vous derrière le véhicule"
	end

	 
	 
	if locked then return vehicle, false, why, true end

	return vehicle, true
end

 
 
 
 
 
 
 

hook.Add("MRP.WeaponLocked", "MRP.Inventory.TrunkBound", function(_ply, wep)
	if IsValid(wep) and wep:GetNW2Bool("MRPTrunkBound", false) then return true end
end)

