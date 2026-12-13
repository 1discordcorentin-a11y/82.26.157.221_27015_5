-- oink.industries
-- lua source: addons/mrp_rappel/lua/mrp_rappel/cl_hud.lua

















local R = MRP_Rappel
local NW = R.NW

local IsValid = IsValid

local HELP_TIMES = 3         
local HELP_LIFE = 14         

local hintAnim, lastHint = 0, nil
local padAnim = 0
local helpUntil = 0
local wasOn = false

 
local cacheFrame, cacheT, cacheWhy

local function kitTarget(me)
	local f = FrameNumber()
	if f ~= cacheFrame then
		cacheFrame = f
		cacheT, cacheWhy = R.KitTarget(me)
	end
	return cacheT, cacheWhy
end

local function screenTaken()
	if MRP.Overlay and MRP.Overlay.Active() then return true end
	return vgui.CursorVisible()
end

local function keyName(bind, fallback)
	return MRP.Upper(MRP.Keys.Bind(bind, fallback))
end

local function meters(u)
	return math.max(0, math.floor(u / R.M + 0.5))
end

 
 
 

 
local function drawHint(alpha, key, label, fill)
	local pad = MRP.SH(4.5)
	local kh = MRP.SH(18)
	local kw = math.max(kh, MRP.TextWidth(key, MRP.Font.HudStrong) + MRP.SH(9))
	local tw = MRP.TextWidth(label, MRP.Font.HudText)
	local w = pad + kw + MRP.SH(4.5) + tw + pad * 2
	local h = kh + pad * 2

	local x = math.floor(ScrW() / 2 - w / 2)
	local y = math.floor(ScrH() / 2 + MRP.SH(33) + (1 - alpha / 255) * MRP.SH(4.5))

	MRP.Draw.RoundedBox(x, y, w, h, h / 2, MRP.Alpha(MRP.Color.OverlayBg, alpha * 0.85))

	local kx, ky = x + pad, y + pad
	local r = MRP.SH(MRP.Radius.SM)

	MRP.Draw.RoundedBox(kx, ky, kw, kh, r, MRP.Fade(MRP.Color.OverlayTrack, alpha / 255))

	if fill and fill > 0 then
		MRP.Draw.Clip(kx, ky, kw * math.min(fill, 1), kh, 0, function()
			MRP.Draw.GradientRounded(kx, ky, kw, kh, r, MRP.Grad.Ruban, 0)
		end)
	end

	MRP.Draw.Outline(kx, ky, kw, kh, r, MRP.SH(MRP.Stroke.Hair), MRP.Fade(MRP.Color.OverlayBorder, alpha / 255))
	MRP.Draw.Text(key, MRP.Font.HudStrong, kx + kw / 2, ky + kh / 2,
		MRP.Alpha(fill and fill > 0.5 and MRP.Color.TextOnBrand or MRP.Color.OverlayText, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	MRP.Draw.Text(label, MRP.Font.HudText, kx + kw + MRP.SH(4.5), y + h / 2,
		MRP.Alpha(MRP.Color.OverlaySoft, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

 
local function currentHint(me)
	if R.On(me) then
		if me:GetNW2Int(NW.TrKind, 0) ~= R.TR_NONE then return nil end

		local rope = R.RopeOf(me)
		local depth = rope:GetPos().z - R.Harness(me).z
		if depth <= R.TopDepth + 4 then
			return keyName(R.ClimbKey(me) == IN_BACK and "+back" or "+forward", "Z"), "Se hisser"
		end
		return nil
	end

	if not R.JobOK(me) or not R.Enabled() then return nil end

	local wep = me:GetActiveWeapon()

	if IsValid(wep) and wep:GetClass() == R.KitClass then
		 
		if R.RetrievableRope(me) then return "Clic droit", "Récupérer la corde" end

		local t, why = kitTarget(me)

		if t and t.mode == 1 then
			local fill = wep.HoldProgress and wep:HoldProgress() or 0
			return "Clic", ("Maintenir : poser la corde - %d m"):format(meters(t.length)), fill
		elseif t then
			return "Clic", ("Tirer le grappin - %d m"):format(meters(me:EyePos():Distance(t.anchor)))
		elseif why then
			return "-", why
		end
	end

	local rope = R.AimedRope(me)
	if rope and rope:Ready() then return keyName("+use", "E"), "S'accrocher" end

	return nil
end

 
 
 

local function drawPad(alpha, me)
	local rope = R.RopeOf(me)
	if not rope then return end

	local h = me:GetPos().z - math.max(R.BottomZ(rope), me:GetPos().z - 4000)
	local tr = util.TraceLine({ start = me:GetPos() + Vector(0, 0, 4), endpos = me:GetPos() - Vector(0, 0, 4000),
		mask = MASK_PLAYERSOLID_BRUSHONLY, filter = me })
	if tr.Hit then h = me:GetPos().z - tr.HitPos.z end

	local vz = me:GetVelocity().z
	local pose = R.Poses[me:GetNW2Int(NW.Pose, R.POSE_DROIT)]

	local big = ("%d m"):format(meters(h))
	local speed = math.abs(vz) < 8 and "à l'arrêt"
		or ("%s %.1f m/s"):format(vz > 0 and "monte" or "descend", math.abs(vz) / R.M):gsub("%.", ",")
	local small = (pose and pose.name or "") .. "  -  " .. speed

	local pad = MRP.SH(9)
	local bw = MRP.TextWidth(big, MRP.Font.HudValue)
	local sw = MRP.TextWidth(small, MRP.Font.HudText)
	local w = pad * 3 + bw + sw
	local hgt = MRP.SH(34)

	local x = math.floor(ScrW() / 2 - w / 2)
	local y = math.floor(ScrH() - MRP.SH(96) - hgt + (1 - alpha / 255) * MRP.SH(6))

	MRP.Draw.RoundedBox(x, y, w, hgt, MRP.SH(MRP.Radius.MD), MRP.Alpha(MRP.Color.OverlayBg, alpha * 0.85))
	MRP.Draw.Text(big, MRP.Font.HudValue, x + pad, y + hgt / 2, MRP.Alpha(MRP.Color.OverlayText, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	MRP.Draw.Text(small, MRP.Font.HudText, x + pad * 2 + bw, y + hgt / 2, MRP.Alpha(MRP.Color.OverlaySoft, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	 
	if CurTime() < helpUntil then
		local a = alpha * math.Clamp((helpUntil - CurTime()) / 1.5, 0, 1)
		 
		local up, down = keyName("+forward", "Z"), keyName("+back", "S")
		if R.PoseOf(me) == R.POSE_TETE then up, down = down, up end

		local line = ("%s monter  -  %s descendre  -  %s %s de côté  -  %s rapide  -  %s freiner  -  %s bondir  -  %s lâcher"):format(
			up, down, keyName("+moveleft", "Q"), keyName("+moveright", "D"), keyName("+speed", "MAJ"),
			keyName("+duck", "CTRL"), keyName("+jump", "ESPACE"), keyName("+use", "E"))

		MRP.Draw.Text(line, MRP.Font.HudText, ScrW() / 2, y - MRP.SH(12), MRP.Alpha(MRP.Color.OverlaySoft, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

hook.Add("HUDPaint", "MRP_Rappel.Hud", function()
	if not MRP.Draw then return end

	local me = LocalPlayer()
	if not IsValid(me) then return end

	local on = R.On(me)

	if on and not wasOn then
		local seen = cookie.GetNumber("mrp_rappel_aide", 0)
		if seen < HELP_TIMES then
			cookie.Set("mrp_rappel_aide", tostring(seen + 1))
			helpUntil = CurTime() + HELP_LIFE
		end
	end
	wasOn = on

	local hidden = screenTaken()

	padAnim = MRP.Approach(padAnim, (on and not hidden) and 1 or 0, on and 6 or 10)
	if padAnim > 0.01 and on then drawPad(255 * MRP.Ease.InOutQuad(padAnim), me) end

	local key, label, fill

	if not hidden then key, label, fill = currentHint(me) end

	if key then lastHint = { key, label, fill } end
	hintAnim = MRP.Approach(hintAnim, key and 1 or 0, key and 6 or 10)

	if hintAnim > 0.01 and lastHint then
		drawHint(255 * MRP.Ease.InOutQuad(hintAnim), lastHint[1], lastHint[2], key and fill or nil)
	end
end)

 
 
 

hook.Add("PostDrawTranslucentRenderables", "MRP_Rappel.Preview", function(depth, sky)
	if depth or sky then return end

	local me = LocalPlayer()
	if not IsValid(me) or R.On(me) or not R.JobOK(me) then return end

	local wep = me:GetActiveWeapon()
	if not IsValid(wep) or wep:GetClass() ~= R.KitClass then return end

	local t = kitTarget(me)
	if not t then return end

	local col = MRP.Alpha(MRP.Color.Primary, 150)
	local a = t.anchor
	local bottom = a.z - t.length
	local hang = a + t.normal * 3

	 
	render.SetColorMaterial()

	if t.mode == 2 then
		 
		render.DrawBeam(me:EyePos() - Vector(0, 0, 10), a, 0.8, 0, 1, col)
	end

	render.DrawBeam(a - t.normal * 6, hang, 1.2, 0, 1, col)
	render.DrawBeam(hang, Vector(hang.x, hang.y, bottom), 1.2, 0, t.length / 14, col)

	 
	render.SetColorMaterial()
	render.DrawSphere(Vector(hang.x, hang.y, bottom + 1), t.reaches and 4 or 2.5, 10, 10, col)
end)

