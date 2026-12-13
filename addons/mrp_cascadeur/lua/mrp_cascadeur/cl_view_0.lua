-- oink.industries
-- lua source: addons/mrp_cascadeur/lua/mrp_cascadeur/cl_view.lua








local B = MRP_Cascadeur

local DIST, PITCH, TURN = 150, 18, 22
local HULL = Vector(6, 6, 6)

local yaw
local shakeAmp, shakeEnd, shakeLen = 0, 0, 1

 
function B.Shake(amp, dur)
	local now = RealTime()
	local left = math.max(0, shakeEnd - now) / shakeLen * shakeAmp
	shakeAmp, shakeLen, shakeEnd = math.max(amp, left), dur, now + dur
end

hook.Add("CalcView", "MRP_Cascadeur.View", function(ply, _, angles, fov)
	local rag = B.FlightRagdoll(ply)
	if not rag then
		yaw = nil
		return
	end

	local bone = rag:LookupBone("ValveBiped.Bip01_Pelvis")
	local center = bone and rag:GetBonePosition(bone) or rag:GetPos()

	yaw = (yaw or angles.y) + FrameTime() * TURN

	local dir = Angle(PITCH, yaw, 0):Forward()
	local want = center - dir * DIST + Vector(0, 0, 24)
	local tr = util.TraceHull({ start = center, endpos = want, mins = -HULL, maxs = HULL, mask = MASK_SOLID_BRUSHONLY })

	local origin, ang = tr.HitPos, (center - tr.HitPos):Angle()

	local k = math.max(0, shakeEnd - RealTime()) / shakeLen
	if k > 0 then
		local a = shakeAmp * k
		origin = origin + VectorRand() * a
		ang.r = ang.r + math.Rand(-a, a) * 0.6
	end

	return {
		origin = origin,
		angles = ang,
		fov = fov,
		drawviewer = false,
	}
end)

local HIDE = { CHudCrosshair = true, CHudWeaponSelection = true }

hook.Add("HUDShouldDraw", "MRP_Cascadeur.View", function(name)
	if HIDE[name] and B.FlightRagdoll(LocalPlayer()) then return false end
end)

