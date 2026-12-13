-- oink.industries
-- lua source: addons/mrp_eboueur/lua/mrp_eboueur/sh_throw.lua









local E = MRP_Eboueur

 
function E.Charge(held)
	local period = E.Num("lancer_charge")
	if period <= 0 then return 1 end
	local phase = (math.max(held, 0) / period) % 2
	local f = phase <= 1 and phase or (2 - phase)
	return math.Clamp(f, 0.08, 1)
end

 
function E.ThrowOrigin(ply)
	local ang = ply:EyeAngles()
	return ply:EyePos() + ang:Forward() * 18 + ang:Right() * 7 - ang:Up() * 8
end

 
function E.ThrowVelocity(ply, charge)
	local speed = Lerp(math.Clamp(charge, 0, 1), E.Num("lancer_min"), E.Num("lancer_max"))
	return ply:GetAimVector() * speed + Vector(0, 0, E.Num("lancer_monte"))
end

 
function E.Gravity()
	if physenv and physenv.GetGravity then return -physenv.GetGravity().z end
	local cv = GetConVar("sv_gravity")
	return cv and cv:GetFloat() or 600
end





function E.Trajectory(origin, vel, filter, steps, dt)
	steps, dt = steps or 40, dt or 0.04
	local g = E.Gravity()
	local pts = { origin }
	local prev = origin

	for i = 1, steps do
		local t = i * dt
		local p = origin + vel * t - Vector(0, 0, 0.5 * g * t * t)
		local tr = util.TraceLine({ start = prev, endpos = p, filter = filter, mask = MASK_SOLID })
		if tr.Hit then
			pts[#pts + 1] = tr.HitPos
			return pts, tr.HitPos, tr.Entity
		end
		pts[#pts + 1] = p
		prev = p
	end

	return pts, prev
end









function E.BenneBox(veh)
	local mins, maxs = veh:OBBMins(), veh:OBBMaxs()
	local len, h = maxs.x - mins.x, maxs.z - mins.z
	local m = E.Num("benne_marge")

	local bmins = Vector(mins.x - m, mins.y * 0.92 - m, mins.z + h * E.Num("benne_bas") / 100 - m)
	local bmaxs = Vector(mins.x + len * E.Num("benne_avant") / 100 + m, maxs.y * 0.92 + m, mins.z + h * E.Num("benne_haut") / 100 + m)
	return bmins, bmaxs
end

 
function E.InBenne(veh, pos)
	local lp = veh:WorldToLocal(pos)
	local bmins, bmaxs = E.BenneBox(veh)
	return lp:WithinAABox(bmins, bmaxs)
end

 
function E.IsTruck(ent)
	return IsValid(ent) and ent:GetNW2Bool(E.NW.camion, false)
end

 
function E.ComboBonus(n)
	if n <= 1 then return 0 end
	return math.min((n - 1) * E.Num("combo_pas"), E.Num("combo_max")) / 100
end

 
function E.CarryMax(level)
	return 1 + math.Clamp(level or 0, 0, 2)
end

