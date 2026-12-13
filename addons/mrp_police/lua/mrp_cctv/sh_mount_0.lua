-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_cctv/sh_mount.lua























local C = MRP_CCTV

 
function C.EyeAt(pos, ang)
	local eye = LocalToWorld(C.Eye, angle_zero, pos, ang)
	local _, look = LocalToWorld(vector_origin, C.Look, pos, ang)

	return eye, look:Forward()
end

function C.EyeOf(cam)
	return C.EyeAt(cam:GetPos(), cam:GetAngles())
end

 
function C.CleanTurn(turn)
	turn = tonumber(turn) or 0
	if turn ~= turn or turn == math.huge or turn == -math.huge then return 0 end

	return math.NormalizeAngle(turn)
end

 
 
 
 
function C.Mount(tr, ply, turn)
	if not tr.Hit or tr.HitSky then return nil, "Visez un plafond ou un mur." end
	if not tr.HitWorld then return nil, "Une caméra se fixe au bâtiment, pas sur un objet." end

	local n = tr.HitNormal
	local ceiling, yaw

	if n.z < -C.Ceiling then
		ceiling = tr.HitPos
		 
		yaw = ply:EyeAngles().y + 180
	elseif math.abs(n.z) < 0.3 then
		local from = tr.HitPos + n * C.WallGap
		local up = util.TraceLine({ start = from, endpos = from + Vector(0, 0, C.ReachUp), mask = MASK_SOLID_BRUSHONLY })

		if not up.Hit or up.HitSky or not up.HitWorld or up.HitNormal.z > -C.Ceiling then
			return nil, "Pas de plafond au-dessus de ce mur : visez le plafond."
		end

		ceiling = up.HitPos
		yaw = n:Angle().y
	else
		return nil, "Visez un plafond ou un mur."
	end

	return ceiling - Vector(0, 0, C.PlateTop + 0.1), Angle(0, math.NormalizeAngle(yaw + C.CleanTurn(turn)), 0)
end


 
 
 
function C.CheckLens(pos, ang, ignore)
	local eye, dir = C.EyeAt(pos, ang)
	local top = pos + Vector(0, 0, C.PlateTop - 1)

	if bit.band(util.PointContents(eye), CONTENTS_SOLID) ~= 0 then
		return false, "L'objectif serait dans le mur."
	end

	 
	local body = util.TraceLine({ start = top, endpos = eye, mask = MASK_SOLID_BRUSHONLY })
	if body.Hit then return false, "Pas assez de place pour la caméra." end

	local front = util.TraceLine({ start = eye, endpos = eye + dir * C.LensClear, mask = MASK_SOLID_BRUSHONLY })
	if front.Hit then return false, "L'objectif est collé à un mur." end

	for _, other in ipairs(ents.FindInSphere(pos, C.Spacing)) do
		if other ~= ignore and (other:GetClass() == C.CameraClass or other:GetClass() == C.PublicClass) then
			return false, "Trop près d'une autre caméra."
		end
	end

	return true
end

 
 
 
function C.Placement(tr, ply, ignore, turn)
	local pos, ang = C.Mount(tr, ply, turn)
	if not pos then return nil, ang end

	local ok, why = C.CheckLens(pos, ang, ignore)
	if not ok then return nil, why end

	return pos, ang
end

