-- oink.industries
-- lua source: addons/mrp_heist/lua/mrp_heist/sh_camera.lua






















MRP_Heist = MRP_Heist or {}

local H = MRP_Heist

H.Camera = H.Camera or {}

local C = H.Camera

C.Led = Color(255, 30, 30)
C.Glint = "sprites/light_glow02_add"

C.Model = "models/modernlyrp/gtav/electrical/cctv_cam_06a.mdl"

 
 
 
C.Eye = Vector(6.11, 0, -3.31)
C.Look = Angle(29.5, 0, 0)
C.LedPos = Vector(5.7, 0, -1)
C.PlateTop = 11

 
C.TargetUp = 12

 
function C.EyeOf(cam)
	return cam:LocalToWorld(C.Eye), cam:LocalToWorldAngles(C.Look):Forward()
end

 
 
local CEILING = 0.7     
local WALL_GAP = 8      
local REACH_UP = 400    

 
 
 
 
 
function C.Mount(tr, ply)
	if not tr.Hit or tr.HitSky then return nil, "Visez un plafond ou un mur." end

	local n = tr.HitNormal
	local ceiling, yaw

	if n.z < -CEILING then
		ceiling = tr.HitPos
		yaw = ply:EyeAngles().y + 180
	elseif math.abs(n.z) < 0.3 then
		local from = tr.HitPos + n * WALL_GAP
		local up = util.TraceLine({ start = from, endpos = from + Vector(0, 0, REACH_UP), mask = MASK_SOLID_BRUSHONLY })

		if not up.Hit or up.HitSky or up.HitNormal.z > -CEILING then
			return nil, "Pas de plafond au-dessus de ce mur : visez le plafond."
		end

		ceiling = up.HitPos
		yaw = n:Angle().y
	else
		return nil, "Visez un plafond ou un mur."
	end

	return ceiling - Vector(0, 0, C.PlateTop + 0.1), Angle(0, yaw, 0)
end

local glow

 
 
 
 
function C.DrawLed(ent)
	if ent:GetBroken() then return end

	local armed = ent:GetArmed()
	local on

	if ent.GetJammed and ent:GetJammed() then
		on = math.sin(CurTime() * 37 + ent:EntIndex()) * math.sin(CurTime() * 11) > 0.35
		armed = false
	else
		on = not armed or (CurTime() * 2.5) % 1 < 0.55
	end

	if not on then return end

	local p = ent:LocalToWorld(C.LedPos)
	local size = armed and 5 or 2.5

	glow = glow or Material(C.Glint)

	render.SetMaterial(glow)
	render.DrawSprite(p, size, size, Color(C.Led.r, C.Led.g, C.Led.b, armed and 255 or 90))
end

