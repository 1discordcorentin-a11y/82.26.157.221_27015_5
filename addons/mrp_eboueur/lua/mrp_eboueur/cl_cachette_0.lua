-- oink.industries
-- lua source: addons/mrp_eboueur/lua/mrp_eboueur/cl_cachette.lua















local E = MRP_Eboueur
local C = E.Cachette
local NW = C.NW

local Clamp = math.Clamp
local UP = Vector(0, 0, 1)

local function S(n) return MRP.S(n) end

local function lidZ(ent)
	return ent:LocalToWorld(Vector(0, 0, ent:OBBMaxs().z)).z
end

 
local PIVOT = 36

 
 
 

local function inFootprint(ent, pos)
	local lp = ent:WorldToLocal(pos)
	local mn, mx = ent:OBBMins(), ent:OBBMaxs()
	return lp.x > mn.x - 2 and lp.x < mx.x + 2 and lp.y > mn.y - 2 and lp.y < mx.y + 2
end

local function drawBody(ply, flags)
	local ent = C.Container(ply)
	local mode = C.Mode(ply)

	if not IsValid(ent) or (mode ~= C.IN and mode ~= C.OUT) then
		ply:DrawModel(flags)
		return
	end

	local t = C.Progress(ply)
	local _, _, pitch = C.Pose(ply, t)
	local pivot = ply:GetPos() + UP * PIVOT
	local yaw = ply:GetNW2Float(NW.yaw, 0)
	local clip = inFootprint(ent, pivot)

	





	local sink = 0
	if clip then
		if C.Mode(ply) == C.IN then
			sink = 90 * C.Smooth((t - C.Elan - 0.3) / (0.98 - C.Elan - 0.3))
		else
			sink = 90 * (1 - C.Smooth(t / 0.4))
		end
	end

	









	local base = Angle(0, yaw, 0)
	local origin = ply:GetPos()

	ply:SetRenderOrigin(origin)
	ply:SetRenderAngles(base)
	ply:InvalidateBoneCache()
	ply:SetupBones()

	local bone = ply:LookupBone("ValveBiped.Bip01_Pelvis")
	local real = bone and ply:GetBonePosition(bone) or pivot

	 
	local w = origin - real
	w:Rotate(Angle(0, -yaw, 0))
	w:Rotate(Angle(pitch, yaw, 0))

	ply:SetRenderOrigin(pivot - UP * sink + w)
	ply:SetRenderAngles(Angle(pitch, yaw, 0))
	ply:InvalidateBoneCache()
	ply:SetupBones()

	 
	 
	local head = ply:LookupBone("ValveBiped.Bip01_Head1")
	if not clip and head and C.Mode(ply) == C.IN then clip = inFootprint(ent, ply:GetBonePosition(head)) end

	local prev
	if clip then
		prev = render.EnableClipping(true)
		render.PushCustomClipPlane(UP, lidZ(ent) + 0.5)
	end

	ply:DrawModel(flags)

	if clip then
		render.PopCustomClipPlane()
		render.EnableClipping(prev)
	end

	ply:SetRenderOrigin(nil)
	ply:SetRenderAngles(base)
	ply:InvalidateBoneCache()
end

 
local overridden = {}

local function wantsOverride(ply)
	local mode = C.Mode(ply)
	return mode == C.IN or mode == C.OUT
end

 
 
 

local seen = {}    

local function once(st, key, fn)
	if st.faits[key] then return end
	st.faits[key] = true
	fn()
end

local function bump(ent, force)
	ent.mrpCacheBump = CurTime()
	ent.mrpCacheForce = force or 1
end

local function dust(ent)
	if not (MRP.Fx and MRP.Fx.Burst) then return end
	local p = ent:WorldSpaceCenter()
	p.z = lidZ(ent) + 2
	MRP.Fx.Burst(p, "poussiere", { n = 6, force = 0.5 })
end

local function effects(ply)
	local mode = C.Mode(ply)
	local ent = C.Container(ply)

	if (mode ~= C.IN and mode ~= C.OUT) or not IsValid(ent) then
		seen[ply] = nil
		return
	end

	local t0 = ply:GetNW2Float(NW.t0, 0)
	local st = seen[ply]
	if not st or st.mode ~= mode or st.t0 ~= t0 then
		st = { mode = mode, t0 = t0, faits = {} }
		seen[ply] = st
	end

	local t = C.Progress(ply)

	if mode == C.IN then
		if t >= C.Moment.decolle then
			once(st, "decolle", function()
				ply:EmitSound("npc/fast_zombie/claw_miss" .. math.random(1, 2) .. ".wav", 62, math.random(115, 130), 0.5)
			end)
		end
		if t >= C.Moment.impact then
			once(st, "impact", function()
				ent:EmitSound("physics/metal/metal_box_impact_hard" .. math.random(1, 3) .. ".wav", 72, math.random(88, 100))
				ent:EmitSound("physics/plastic/plastic_barrel_impact_soft" .. math.random(1, 6) .. ".wav", 66, math.random(85, 100))
				bump(ent, 1)
				dust(ent)
			end)
		end
	elseif t >= C.Moment.sortie then
		once(st, "sortie", function()
			bump(ent, 0.7)
			dust(ent)
		end)
	end
end






function C.InsideView(ent)
	local lp = LocalPlayer()
	if not IsValid(lp) or C.Container(lp) ~= ent then return false end

	local mode = C.Mode(lp)
	if mode == C.HIDDEN then return true end
	if mode == C.NONE or not C.CamPos then return false end

	 
	 
	local lpos = ent:WorldToLocal(C.CamPos)
	local mn, mx = ent:OBBMins(), ent:OBBMaxs()
	local m = 8
	return lpos.x > mn.x - m and lpos.x < mx.x + m and lpos.y > mn.y - m and lpos.y < mx.y + m
		and lpos.z > mn.z - m and lpos.z < mx.z + m
end

local shadowless = nil

local function updateShadow()
	local lp = LocalPlayer()
	local ent = IsValid(lp) and C.Container(lp) or nil
	if ent and not C.InsideView(ent) then ent = nil end
	if ent == shadowless then return end

	if IsValid(shadowless) then shadowless:DrawShadow(true) end
	if IsValid(ent) then ent:DrawShadow(false) end
	shadowless = ent
end









local suivis = C.Suivis or {}
C.Suivis = suivis

hook.Add("EntityNetworkedVarChanged", "MRP_Eboueur.Cachette", function(ent, name, old, new)
	if name == NW.mode and new ~= nil and new ~= C.NONE then suivis[ent] = true end
end)

local nextRonde = 0

hook.Add("Think", "MRP_Eboueur.Cachette", function()
	updateShadow()

	local now = RealTime()
	if now >= nextRonde then
		nextRonde = now + 1
		for _, ply in player.Iterator() do
			if C.Mode(ply) ~= C.NONE then suivis[ply] = true end
		end
	end

	for ply in pairs(suivis) do
		if not IsValid(ply) or not ply:IsPlayer() then
			suivis[ply] = nil
		elseif not ply:IsDormant() then
			effects(ply)

			local want = wantsOverride(ply)
			if want and not overridden[ply] then
				overridden[ply] = { prev = ply.RenderOverride }
				ply.RenderOverride = drawBody
			elseif not want and overridden[ply] then
				if ply.RenderOverride == drawBody then ply.RenderOverride = overridden[ply].prev end
				overridden[ply] = nil
			end

			if not overridden[ply] and C.Mode(ply) == C.NONE then suivis[ply] = nil end
		end
	end

	for ply in pairs(overridden) do
		if not IsValid(ply) then overridden[ply] = nil end
	end
end)





 
function C.DrawContainer(ent)
	if C.InsideView(ent) then return false end

	local t0 = ent.mrpCacheBump
	local k = t0 and (CurTime() - t0) or 1

	if k >= 0.7 then
		ent:DrawModel()
		return
	end

	 
	 
	local f = (ent.mrpCacheForce or 1) * (1 - k / 0.7) ^ 2
	local hop = math.abs(math.sin(k * 38)) * 2.2 * f

	ent:SetRenderOrigin(ent:GetPos() + UP * hop)
	ent:SetupBones()
	ent:DrawModel()
	ent:SetRenderOrigin(nil)
	ent:SetupBones()
end

 
 
 

local shot = nil    

local function lerpAngle(t, a, b)
	return Angle(
		a.p + math.AngleDifference(b.p, a.p) * t,
		a.y + math.AngleDifference(b.y, a.y) * t,
		a.r + math.AngleDifference(b.r, a.r) * t)
end

local function ease(t) t = Clamp(t, 0, 1) return t < 0.5 and 4 * t * t * t or 1 - (-2 * t + 2) ^ 3 / 2 end

 
local function slitView(ply, ent, ang)
	local a = Angle(Clamp(math.NormalizeAngle(ang.p), -10, 14), ang.y, 0)
	local fwd = Angle(0, a.y, 0):Forward()
	local c = ent:WorldSpaceCenter()
	c.z = lidZ(ent) - 3

	local mn, mx = ent:OBBMins(), ent:OBBMaxs()
	local reach = math.max(math.min(mx.x - mn.x, mx.y - mn.y) * 0.5 - 6, 0)

	return c + fwd * reach, a
end

 
local function sideCam(ent, from, to)
	local d = to - from
	d.z = 0
	if d:LengthSqr() < 1 then d = ent:GetForward() end
	d:Normalize()

	local p = d:Cross(UP)
	local mid = (from + to) * 0.5
	mid.z = lidZ(ent)

	local top = ent:WorldSpaceCenter()
	top.z = lidZ(ent) + 24

	local best, bestF
	for _, cand in ipairs({
		mid + p * 120 + UP * 46 - d * 30,
		mid - p * 120 + UP * 46 - d * 30,
		from - d * 100 + UP * 70,
	}) do
		local tr = util.TraceLine({ start = top, endpos = cand, mask = MASK_SOLID_BRUSHONLY })
		local f = tr.Fraction
		if f >= 0.999 then return cand end
		if not bestF or f > bestF then best, bestF = tr.HitPos + tr.HitNormal * 6, f end
	end

	return best
end

hook.Add("CalcView", "MRP_Eboueur.Cachette", function(ply, origin, angles, fov)
	if ply ~= LocalPlayer() then return end

	local mode = C.Mode(ply)
	local ent = C.Container(ply)

	if mode == C.NONE or not IsValid(ent) then
		shot = nil
		C.CamPos = nil
		return
	end

	local t0 = ply:GetNW2Float(NW.t0, 0)
	if not shot or shot.t0 ~= t0 or shot.mode ~= mode then
		local a, b = ply:GetNW2Vector(NW.l), ply:GetNW2Vector(NW.b)
		if mode == C.OUT then a = ply:GetNW2Vector(NW.a) end
		local prev = shot
		shot = {
			t0 = t0, mode = mode,
			eyePos = prev and prev.lastPos or origin, eyeAng = prev and prev.lastAng or angles,
			side = sideCam(ent, a, b),
		}
	end

	local t = C.Progress(ply)
	local pivot = ply:GetPos() + UP * PIVOT
	local pos, ang

	if mode == C.HIDDEN then
		pos, ang = slitView(ply, ent, angles)
		 
		pos = pos + UP * math.sin(CurTime() * 1.7) * 0.35
	else
		local sidePos = shot.side
		local sideAng = (pivot - sidePos):Angle()

		if mode == C.IN then
			if t < 0.22 then
				local k = ease(t / 0.22)
				pos, ang = LerpVector(k, shot.eyePos, sidePos), lerpAngle(k, shot.eyeAng, sideAng)
			elseif t < 0.8 then
				pos, ang = sidePos, sideAng
			else
				local k = ease((t - 0.8) / 0.2)
				local sp, sa = slitView(ply, ent, angles)
				pos, ang = LerpVector(k, sidePos, sp), lerpAngle(k, sideAng, sa)
			end
		else
			if t < 0.2 then
				local k = ease(t / 0.2)
				pos, ang = LerpVector(k, shot.eyePos, sidePos), lerpAngle(k, shot.eyeAng, sideAng)
			elseif t < 0.82 then
				pos, ang = sidePos, sideAng
			else
				local k = ease((t - 0.82) / 0.18)
				local eye = ply:GetPos() + ply:GetViewOffset()
				pos, ang = LerpVector(k, sidePos, eye), lerpAngle(k, sideAng, angles)
			end
		end
	end

	shot.lastPos, shot.lastAng = pos, ang
	C.CamPos = pos
	return { origin = pos, angles = ang, fov = fov, drawviewer = mode ~= C.HIDDEN }
end)

hook.Add("ShouldDrawLocalPlayer", "MRP_Eboueur.Cachette", function(ply)
	local mode = C.Mode(ply)
	if mode == C.IN or mode == C.OUT then return true end
end)

hook.Add("PreDrawViewModel", "MRP_Eboueur.Cachette", function()
	if C.Mode(LocalPlayer()) ~= C.NONE then return true end
end)

 
 
 

local gradUp = Material("vgui/gradient-u")
local gradDown = Material("vgui/gradient-d")

local function keyName(bind, fallback)
	return MRP.Upper(MRP.Keys.Bind(bind, fallback))
end

 
 
 
local SK_TICK = "mrp_eboueur.cachette.tick"
local exitKey = { bind = nil, name = "ESPACE" }
local exitTime = { left = -1, text = nil }

local function stickerExit(lp, w, h, a)
	local mul = surface.GetAlphaMultiplier()
	surface.SetAlphaMultiplier(mul * a)
	local St = MRP.Sticker
	local SH = MRP.SH

	local k = input.LookupBinding("+jump")
	if k ~= exitKey.bind then
		exitKey.bind = k
		exitKey.name = MRP.Upper(MRP.Keys.Bind("+jump"))
	end

	local fin = lp:GetNW2Float(NW.fin, 0)
	local left = fin > 0 and math.max(0, math.ceil(fin - CurTime())) or nil
	if left ~= exitTime.left then
		if left and left <= 15 and exitTime.left ~= -1 then St.Mark(SK_TICK) end
		exitTime.left = left
		exitTime.text = left and ("%d:%02d"):format(math.floor(left / 60), left % 60) or nil
	end

	local font = MRP.Font.HudStrong
	local gap = SH(8)
	local kw = MRP.TextWidth(exitKey.name, font) + SH(6) * 2
	local lw = MRP.TextWidth("Sortir", font)
	local tw = exitTime.text and (SH(18) + MRP.TextWidth(exitTime.text, font)) or 0
	local x = (w - (kw + gap + lw + tw)) / 2
	local cy = h - SH(90)

	St.Key(exitKey.name, x, cy, false, nil)
	St.Text("Sortir", font, x + kw + gap, cy, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	if exitTime.text then
		local late = left <= 15
		local tx = x + kw + gap + lw + SH(18)
		local p = St.Push(tx + (tw - SH(18)) / 2, cy, 1 + 0.3 * St.Bounce(St.Since(SK_TICK), 0.3))
		St.Text(exitTime.text, font, tx, cy, late and MRP.Brand.Coral or MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		St.Pop(p)
	end
	surface.SetAlphaMultiplier(mul)
end

hook.Add("HUDPaint", "MRP_Eboueur.Cachette", function()
	local lp = LocalPlayer()
	if C.Mode(lp) ~= C.HIDDEN then return end

	local w, h = ScrW(), ScrH()
	local since = CurTime() - lp:GetNW2Float(NW.t0, 0)
	local open = C.Smooth(since / 0.35)
	local breath = math.sin(CurTime() * 1.7) * S(2)

	 
	local half = h * (0.5 - 0.16 * open)
	local top = half + breath
	local bottom = h - half + breath
	local feather = S(70)
	local ink = MRP.Color.OverlayInk

	surface.SetDrawColor(ink.r, ink.g, ink.b, 255)
	surface.DrawRect(0, 0, w, top)
	surface.DrawRect(0, bottom, w, h - bottom)

	surface.SetMaterial(gradUp)
	surface.DrawTexturedRect(0, top, w, feather)
	surface.SetMaterial(gradDown)
	surface.DrawTexturedRect(0, bottom - feather, w, feather)

	 
	if MRP.Sticker and MRP.Draw.Screen then
		local a = C.Smooth((since - 0.3) / 0.4)
		if a > 0.004 then MRP.Draw.Screen(stickerExit, lp, w, h, a) end
		return
	end

	 
	local txt = ("%s  Sortir"):format(keyName("+jump", "ESPACE"))

	 
	local fin = lp:GetNW2Float(NW.fin, 0)
	local left = fin > 0 and math.max(0, math.ceil(fin - CurTime())) or nil
	if left then txt = ("%s     %d:%02d"):format(txt, math.floor(left / 60), left % 60) end
	surface.SetFont(MRP.Font.HudStrong)
	local tw, th = surface.GetTextSize(txt)
	local px, py = S(14), S(8)
	local bw, bh = tw + px * 2, th + py * 2
	local bx, by = (w - bw) / 2, h - S(90) - bh

	local a = 255 * C.Smooth((since - 0.3) / 0.4)
	if a > 1 then
		local bg, fg = MRP.Color.OverlayBg, MRP.Color.OverlayText
		MRP.Draw.RoundedBox(bx, by, bw, bh, S(MRP.Radius.MD or 8), Color(bg.r, bg.g, bg.b, bg.a * a / 255))
		if left and left <= 15 and MRP.Brand and MRP.Brand.Coral then fg = MRP.Brand.Coral end
		draw.SimpleText(txt, MRP.Font.HudStrong, w / 2, by + bh / 2, Color(fg.r, fg.g, fg.b, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end)

 
hook.Add("HUDShouldDraw", "MRP_Eboueur.Cachette", function(name)
	if name == "CHudCrosshair" and C.Mode(LocalPlayer()) ~= C.NONE then return false end
end)

