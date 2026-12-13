-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/cl_compressor.lua






























MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning
local Draw = MRP.Draw

local NEAR_DRAW = 1500 * 1500       
local NEAR_SOUND = 1800 * 1800      
local NEAR_HOSE = 1600 * 1600       

 
 
 

 
 
 
local FLY_SPEED = 900
 
local PULLEY_RATIO = 3.2

local function bones(ent)
	local b = ent.mrpCmpBones

	if not b or b.model ~= ent:GetModel() then
		b = {
			model = ent:GetModel(),
			fly = ent:LookupBone("flywheel"),
			pulley = ent:LookupBone("motorpulley"),
			needle = ent:LookupBone("needle"),
		}
		ent.mrpCmpBones = b
	end

	return b
end

function T.CompressorInitClient(ent)
	ent.mrpFly = 0
	ent.mrpPulley = 0
end

function T.CompressorRemovedClient(ent, fullUpdate)
	if fullUpdate then return end

	if ent.mrpLoops then
		for _, snd in pairs(ent.mrpLoops) do snd:Stop() end
		ent.mrpLoops = nil
	end
end

local angFly, angPulley, angNeedle = Angle(), Angle(), Angle()

function T.CompressorDraw(ent, flags)
	if EyePos():DistToSqr(ent:GetPos()) > NEAR_DRAW then
		ent:DrawModel(flags)

		return
	end

	local now = CurTime()
	local rt = RealTime()
	local dt = math.Clamp(rt - (ent.mrpLastDraw or rt), 0, 0.1)
	ent.mrpLastDraw = rt

	local k = T.CompressorSpin(ent, now)
	local b = bones(ent)

	 
	 
	if k > 0 or ent.mrpFlyMoved then
		ent.mrpFly = ((ent.mrpFly or 0) + dt * FLY_SPEED * k) % 360
		ent.mrpPulley = ((ent.mrpPulley or 0) + dt * FLY_SPEED * PULLEY_RATIO * k) % 360
		ent.mrpFlyMoved = k > 0

		if b.fly then
			angFly.p = ent.mrpFly
			ent:ManipulateBoneAngles(b.fly, angFly)
		end

		if b.pulley then
			angPulley.p = ent.mrpPulley
			ent:ManipulateBoneAngles(b.pulley, angPulley)
		end
	end

	





	if b.needle then
		local p = T.CompressorPressure(ent, now)
		local pitch = 135 - 22.5 * p + math.sin(now * 31) * 0.8 * k

		if math.abs(pitch - (ent.mrpNeedle or 999)) > 0.05 then
			ent.mrpNeedle = pitch
			angNeedle.p = pitch
			ent:ManipulateBoneAngles(b.needle, angNeedle)
		end
	end

	if k <= 0.01 then
		ent:DrawModel(flags)

		return
	end

	 
	 
	local pos, ang = ent:GetPos(), ent:GetAngles()
	local off = ent:GetUp() * (math.sin(now * 150.8) * 0.07 * k)
		+ ent:GetRight() * (math.sin(now * 119.4 + 1.3) * 0.045 * k)
	local shaken = Angle(ang.p, ang.y, ang.r + math.sin(now * 131.9) * 0.22 * k)

	ent:SetRenderOrigin(pos + off)
	ent:SetRenderAngles(shaken)
	ent:SetupBones()
	ent:DrawModel(flags)
	ent:SetRenderOrigin(nil)
	ent:SetRenderAngles(nil)
end

 
 
 

local GLOW = Material("sprites/light_glow02_add")
 
local LAMP = Color(MRP.Brand.Coral.r, MRP.Brand.Coral.g, MRP.Brand.Coral.b, 255)

function T.CompressorDrawLamp(ent)
	if not ent:GetOn() then return end
	if EyePos():DistToSqr(ent:GetPos()) > NEAR_DRAW then return end

	local A = T.CompressorAnchors
	local p = ent:LocalToWorld(A.lamp + A.lampNormal * 0.15)

	 
	local k = T.CompressorSpin(ent)
	LAMP.a = k < 1 and (140 + 115 * math.abs(math.sin(CurTime() * 8))) or 230

	render.SetMaterial(GLOW)
	render.DrawSprite(p, 4, 4, LAMP)
end

 
 
 








local LOOPS = {
	{ path = "ambient/machines/engine1.wav", level = 70, vol = 0.55, pitch0 = 120, pitch1 = 150 },
	{ path = "ambient/machines/electric_machine.wav", level = 65, vol = 0.30, pitch0 = 80, pitch1 = 95 },
}
local FADE_IN_AT, FADE_IN = 0.6, 0.5
local FADE_OUT = 0.35

 
local function loopLevel(ent, now)
	if ent:GetOn() then
		return math.Clamp((now - ent:GetOnSince() - FADE_IN_AT) / FADE_IN, 0, 1)
	end

	local off = ent:GetOffSince()
	if off <= 0 or off < ent:GetOnSince() then return 0 end

	return 1 - math.Clamp((now - off) / FADE_OUT, 0, 1)
end

local function stopLoops(ent)
	if not ent.mrpLoops then return end

	for _, snd in pairs(ent.mrpLoops) do snd:Stop() end
	ent.mrpLoops = nil
end

local sounding = {}    

hook.Add("Think", "mrp_tuning.CompressorSound", function()
	local now = CurTime()
	local eye = EyePos()

	for ent in pairs(sounding) do
		if not IsValid(ent) then sounding[ent] = nil end
	end

	for _, ent in ipairs(T.Compressors()) do
		if IsValid(ent) and ent.GetOn then
			local level = 0

			if not ent:IsDormant() and eye:DistToSqr(ent:GetPos()) < NEAR_SOUND then level = loopLevel(ent, now) end

			if level <= 0 then
				if ent.mrpLoops then stopLoops(ent) sounding[ent] = nil end
			else
				local k = T.CompressorSpin(ent, now)

				if not ent.mrpLoops then
					ent.mrpLoops = {}

					for i, def in ipairs(LOOPS) do
						local snd = CreateSound(ent, def.path)

						if snd then
							snd:SetSoundLevel(def.level)
							snd:PlayEx(def.vol * level, Lerp(k, def.pitch0, def.pitch1))
							ent.mrpLoops[i] = snd
						end
					end

					sounding[ent] = true
				else
					for i, def in ipairs(LOOPS) do
						local snd = ent.mrpLoops[i]

						if snd then
							snd:ChangeVolume(def.vol * level, 0)
							snd:ChangePitch(Lerp(k, def.pitch0, def.pitch1), 0)
						end
					end
				end
			end
		end
	end
end)

 
 
 








local GUN_END = Vector(-4.00, 0, -4.73)
local GUN_DIR = Vector(-0.993, 0, 0.122)

local HOSE_R = 0.42                
local HOSE_R0 = 0.27               
local SIDES = 8
local UP = Vector(0, 0, 1)

local HOSE_TEX = "modernlyrp/tuning/compresseur_01/hose"
local hoseMat
 
local hoseWhite = false

local function hoseMaterial()
	if hoseMat then return hoseMat end

	 
	 
	local tex = file.Exists("materials/" .. HOSE_TEX .. ".vtf", "GAME") and HOSE_TEX or "vgui/white"

	hoseMat = CreateMaterial("mrp_tuning_compressor_hose", "UnlitGeneric", {
		["$basetexture"] = tex,
		["$vertexcolor"] = "1",
		["$nocull"] = "1",
	})
	hoseWhite = tex ~= HOSE_TEX

	return hoseMat
end

 
local RUBBER = Vector(1, 1, 1)
local RUBBER_FLAT = Vector(0.13, 0.13, 0.15)    
local FLOOR = 0.07

local function lightFor(n, top, bottom, side, tint)
	local l = n.z >= 0 and LerpVector(n.z, side, top) or LerpVector(-n.z, side, bottom)

	return math.Clamp(l.x * tint.x + FLOOR * tint.x, 0, 1) * 255,
		math.Clamp(l.y * tint.y + FLOOR * tint.y, 0, 1) * 255,
		math.Clamp(l.z * tint.z + FLOOR * tint.z, 0, 1) * 255
end

 
local function catmull(p0, p1, p2, p3, t)
	local t2, t3 = t * t, t * t * t

	return (p1 * 2 + (p2 - p0) * t + (p0 * 2 - p1 * 5 + p2 * 4 - p3) * t2 + (p1 * 3 - p0 - p2 * 3 + p3) * t3) * 0.5
end











local function hosePath(a, da, floorA, b, db, floorB)
	local floorZ = math.min(floorA, floorB) + HOSE_R
	local flatA = Vector(da.x, da.y, 0)
	if flatA:LengthSqr() < 0.01 then flatA = Vector(1, 0, 0) end
	flatA:Normalize()

	local horiz = Vector(b.x - a.x, b.y - a.y, 0)
	local dist = horiz:Length()
	local dir = dist > 1 and horiz / dist or flatA
	local side = Vector(-dir.y, dir.x, 0)

	local pts = { a, a + da * 5 }
	local g1 = a + flatA * 12
	g1.z = floorA + HOSE_R
	local g2 = Vector(b.x, b.y, floorB + HOSE_R) - dir * 10

	if (g2 - g1):Length2D() > 30 then
		pts[#pts + 1] = g1
		 
		 
		local wave = math.min(28, dist * 0.08)

		for _, f in ipairs({ 0.33, 0.66 }) do
			local m = LerpVector(f, g1, g2) + side * (math.sin(f * math.pi * 2) * wave)
			m.z = Lerp(f, floorA, floorB) + HOSE_R
			pts[#pts + 1] = m
		end

		pts[#pts + 1] = g2
	else
		local m = LerpVector(0.5, g1, g2)
		m.z = math.min(m.z, (a.z + b.z) * 0.5 - 12)
		pts[#pts + 1] = m
	end

	pts[#pts + 1] = b + db * 6 - UP * 6
	pts[#pts + 1] = b + db * 2
	pts[#pts + 1] = b

	 
	local out = {}
	local n = #pts
	local total = 0

	for i = 1, n - 1 do total = total + pts[i]:Distance(pts[i + 1]) end

	local step = math.max(10, total / 48)

	for i = 1, n - 1 do
		local p0, p1, p2, p3 = pts[math.max(1, i - 1)], pts[i], pts[i + 1], pts[math.min(n, i + 2)]
		local segs = math.max(1, math.ceil(p1:Distance(p2) / step))

		for s = 0, segs - 1 do
			local p = catmull(p0, p1, p2, p3, s / segs)
			if p.z < floorZ and i > 1 and i < n - 1 then p.z = floorZ end
			out[#out + 1] = p
		end
	end

	out[#out + 1] = b

	return out
end

local ringPts, ringCols = {}, {}

 
local function drawHose(path)
	local n = #path
	if n < 2 then return end

	local mat = hoseMaterial()
	local tint = hoseWhite and RUBBER_FLAT or RUBBER

	render.SetMaterial(mat)
	mesh.Begin(MATERIAL_QUADS, (n - 1) * SIDES)

	local ok = pcall(function()
		local prevPts, prevCols
		local along, prevAlong = 0, 0

		for i = 1, n do
			local p = path[i]
			local dir = (path[math.min(i + 1, n)] - path[math.max(i - 1, 1)])
			if dir:LengthSqr() < 1e-6 then dir = Vector(1, 0, 0) end
			dir:Normalize()

			local u = dir:Cross(UP)
			if u:LengthSqr() < 0.01 then u = Vector(1, 0, 0) end
			u:Normalize()
			local v = u:Cross(dir)

			 
			 
			local r = HOSE_R
			if i == n then r = HOSE_R0 elseif i == n - 1 then r = (HOSE_R + HOSE_R0) * 0.5 end

			local top = render.ComputeLighting(p, UP)
			local bottom = render.ComputeLighting(p, -UP)
			local sideL = render.ComputeLighting(p, u)

			local pts, cols = ringPts[i] or {}, ringCols[i] or {}
			ringPts[i], ringCols[i] = pts, cols

			for k = 0, SIDES do
				local a = k / SIDES * math.pi * 2
				local normal = u * math.cos(a) + v * math.sin(a)

				pts[k] = p + normal * r
				local cr, cg, cb = lightFor(normal, top, bottom, sideL, tint)
				local c = cols[k] or {}
				c[1], c[2], c[3] = cr, cg, cb
				cols[k] = c
			end

			if i > 1 then along = along + p:Distance(path[i - 1]) end

			if prevPts then
				local v0, v1 = prevAlong / 24, along / 24

				for k = 0, SIDES - 1 do
					local u0, u1 = k / SIDES, (k + 1) / SIDES

					mesh.Position(prevPts[k]) mesh.Color(prevCols[k][1], prevCols[k][2], prevCols[k][3], 255)
					mesh.TexCoord(0, u0, v0) mesh.AdvanceVertex()
					mesh.Position(prevPts[k + 1]) mesh.Color(prevCols[k + 1][1], prevCols[k + 1][2], prevCols[k + 1][3], 255)
					mesh.TexCoord(0, u1, v0) mesh.AdvanceVertex()
					mesh.Position(pts[k + 1]) mesh.Color(cols[k + 1][1], cols[k + 1][2], cols[k + 1][3], 255)
					mesh.TexCoord(0, u1, v1) mesh.AdvanceVertex()
					mesh.Position(pts[k]) mesh.Color(cols[k][1], cols[k][2], cols[k][3], 255)
					mesh.TexCoord(0, u0, v1) mesh.AdvanceVertex()
				end
			end

			 
			 
			prevPts, prevCols, prevAlong = pts, cols, along
		end
	end)

	mesh.End()

	return ok
end










local function gunEnd(ply, wep)
	local fp = ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer()
	local pos, ang

	if T.ToolPose then
		if fp then
			local vm = ply:GetViewModel()
			if IsValid(vm) then pos, ang = T.ToolPose(wep, vm) end
		else
			pos, ang = T.ToolPose(wep, ply)
		end
	end

	if not pos then
		local bone = ply:LookupBone("ValveBiped.Bip01_R_Hand")
		local m = bone and ply:GetBoneMatrix(bone)
		local at = m and m:GetTranslation() or (ply:GetShootPos() - UP * 20)

		return at, -ply:GetAimVector()
	end

	local p = LocalToWorld(GUN_END, angle_zero, pos, ang)
	local d = ang:Forward() * GUN_DIR.x - ang:Right() * GUN_DIR.y + ang:Up() * GUN_DIR.z

	if fp then
		local vs = render.GetViewSetup()
		local fov, fovvm = vs and vs.fov, vs and vs.fovviewmodel

		if fov and fovvm and fovvm > 1 and fovvm < 179 then
			local lp = WorldToLocal(p, angle_zero, vs.origin, vs.angles)
			local k = math.tan(math.rad(fov) / 2) / math.tan(math.rad(fovvm) / 2)

			lp.y = lp.y * k
			lp.z = lp.z * k
			p = LocalToWorld(lp, angle_zero, vs.origin, vs.angles)
		end
	end

	return p, d
end

hook.Add("PostDrawOpaqueRenderables", "mrp_tuning.CompressorHose", function(depth, sky)
	if depth or sky then return end
	if not T.SprayClass then return end

	 
	local any = false

	for _, ent in ipairs(T.Compressors()) do
		if IsValid(ent) and ent.GetOn and ent:GetOn() and not ent:IsDormant() then any = true break end
	end

	if not any then return end

	local eye = EyePos()

	for _, ply in ipairs(player.GetAll()) do
		local wep = ply:Alive() and not ply:IsDormant() and ply:GetActiveWeapon()

		if IsValid(wep) and wep:GetClass() == T.SprayClass and eye:DistToSqr(ply:GetPos()) < NEAR_HOSE
			and not ply:InVehicle() then
			local cmp = T.CompressorFor(ply)

			if cmp then
				local a = T.CompressorHosePos(cmp)
				local da = T.CompressorHoseDir(cmp)
				local b, db = gunEnd(ply, wep)

				drawHose(hosePath(a, da, cmp:GetPos().z, b, db, ply:GetPos().z))
			end
		end
	end
end)

 
 
 

local function useKey()
	return MRP.World and MRP.World.UseKey and MRP.World.UseKey() or "E"
end






local stHint = { key = "tuning.compressor.hint", seen = 0 }
local stSplit, stSplitN = {}, 0

 
local function stSplitKey(text)
	local c = stSplit[text]

	if c == nil then
		local i = string.find(text, " : ", 1, true)
		c = (i and i <= 14) and { string.sub(text, 1, i - 1), string.sub(text, i + 4) } or false
		if stSplitN >= 64 then stSplit, stSplitN = {}, 0 end
		stSplit[text], stSplitN = c, stSplitN + 1
	end

	return c
end

local function stPaintHint(St, text, strong, sub, y)
	local now = RealTime()
	if text ~= stHint.text or now - stHint.seen > 0.3 then St.Mark(stHint.key) end
	stHint.text, stHint.seen = text, now

	local font = MRP.Font.HudStrong
	local split = strong and stSplitKey(text)
	local key, label = split and split[1], split and split[2] or text
	local gap = MRP.SH(8)
	local kw = key and (MRP.TextWidth(key, font) + MRP.SH(12)) or 0
	local tw, th = MRP.TextSize(label, font)
	local rowH = math.max(th, MRP.SH(18))
	local x = (ScrW() - (kw + (key and gap or 0) + tw)) / 2
	local cy = y + rowH / 2

	local pushed = St.Push(ScrW() / 2, cy, 1 + 0.2 * St.Bounce(St.Since(stHint.key), 0.3))

	if key then
		St.Key(key, x, cy, true, MRP.Brand.Coral)
		x = x + kw + gap
	end

	St.Text(label, font, x, cy, MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	St.Pop(pushed)

	if sub then
		St.Text(sub, MRP.Font.HudText, ScrW() / 2, y + rowH + MRP.SH(6), MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end
end

 
local function stickerHint(text, strong, sub, y)
	local St = MRP.Sticker
	if not (St and St.Key) then return false end

	if MRP.Draw.Screen then
		MRP.Draw.Screen(stPaintHint, St, text, strong, sub, y)
	else
		stPaintHint(St, text, strong, sub, y)
	end

	return true
end

local function drawHint(text, strong, sub, yk)
	if stickerHint(text, strong, sub, math.floor(ScrH() * (yk or 0.7))) then return end

	local font = MRP.Font.HudStrong
	local w, h = MRP.TextSize(text, font)
	local padX, padY = MRP.SH(12), MRP.SH(7)
	local x = math.floor((ScrW() - w) / 2) - padX
	local y = math.floor(ScrH() * (yk or 0.7))

	Draw.RoundedBox(x, y, w + padX * 2, h + padY * 2, (h + padY * 2) / 2, MRP.Alpha(MRP.Color.Surface, 235))
	Draw.Text(text, font, x + padX, y + padY, strong and MRP.Color.Warning or MRP.Color.Text)

	if sub then
		Draw.Text(sub, MRP.Font.HudText, ScrW() / 2, y + h + padY * 2 + MRP.SH(6), MRP.Color.TextMuted,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end
end

local function bar(p)
	return (("%.1f bar"):format(p):gsub("%.", ","))
end

hook.Add("HUDPaint", "mrp_tuning.CompressorHint", function()
	if MRP.Overlay and MRP.Overlay.Active() then return end

	local me = LocalPlayer()
	if not IsValid(me) or not me:Alive() or me:InVehicle() then return end

	 
	local tr = me:GetEyeTrace()
	local ent = tr.Entity

	if T.IsCompressor(ent) and tr.HitPos:DistToSqr(me:GetShootPos()) < T.CompressorConfig.UseReach ^ 2 then
		local on = ent:GetOn()
		local sub = ("Cuve à %s : alimente le pistolet et les outils pneumatiques à portée"):format(
			bar(T.CompressorPressure(ent)))

		if ent:Getowning_ent() ~= me and not T.IsMechanic(me) then
			return drawHint(on and "Compresseur en marche" or "Compresseur à l'arrêt", false, sub)
		end

		return drawHint(useKey() .. (on and " : arrêter le compresseur" or " : démarrer le compresseur"), true, sub)
	end

	 
	local wep = me:GetActiveWeapon()

	 
	if T.CompressorRequired and not T.CompressorRequired() then return end

	if T.SprayClass and IsValid(wep) and wep:GetClass() == T.SprayClass and not T.CompressorFor(me) then
		drawHint("Pistolet non alimenté : la carrosserie se peint dans une cabine de peinture en marche", false,
			("%s au coffret de la cabine, sur son flanc : marche et arrêt"):format(useKey()), 0.78)
	end
end)

