-- oink.industries
-- lua source: addons/mrp_tresors/lua/mrp_tresors/cl_fx.lua















local B = MRP_Tresors
local Fx = MRP.Fx

B.SignalState = B.SignalState or { s = 0, depth = 0, here = false, t = 0 }
B.BagState = B.BagState or { max = 10, items = {}, value = 0 }
B.SiteList = B.SiteList or {}
B.Marks = B.Marks or {}        
B.BeepLog = B.BeepLog or {}    

 
 
 

B.Sons = {
	bip = { "tresors_bip_01.mp3" },
	ici = { "tresors_ici_01.mp3" },
	pelle = { "tresors_pelle_01.mp3", "tresors_pelle_02.mp3", "tresors_pelle_03.mp3" },
	lourd = { "tresors_lourd_01.mp3", "tresors_lourd_02.mp3" },
	sortie = { "tresors_sortie_01.mp3" },
	dur = { "tresors_dur_01.mp3" },
}

local CANAUX = { bip = 4, pelle = 3, lourd = 2 }
local pools = B.SonPools or {}
B.SonPools = pools

local function baseURL()
	return (MRP.FxStyle and MRP.FxStyle.SonsURL) or "https://modernlyrp.fr/fx/sons/"
end

local function open(key, file, is3d, max)
	local id = file .. (is3d and "|3d" or "")
	local p = pools[id] or { chans = {}, pending = false }
	pools[id] = p
	if p.pending or #p.chans >= max then return p end
	p.pending = true
	 
	sound.PlayURL(baseURL() .. file, (is3d and "3d " or "") .. "noplay noblock", function(c)
		p.pending = false
		if not IsValid(c) then return end
		p.chans[#p.chans + 1] = c
		open(key, file, is3d, max)
	end)
	return p
end

function B.PrechargerSons()
	for key, files in pairs(B.Sons) do
		local is3d = key == "pelle" or key == "lourd" or key == "sortie" or key == "dur"
		for _, f in ipairs(files) do open(key, f, is3d, CANAUX[key] or 2) end
	end
end
hook.Add("InitPostEntity", "MRP_Tresors.Sons", function() B.PrechargerSons() end)
if IsValid(LocalPlayer()) then B.PrechargerSons() end

 
function B.Sound(key, opts)
	opts = opts or {}
	local files = B.Sons[key]
	if not files then return end
	local file = files[math.random(#files)]
	local is3d = isvector(opts.pos)
	local p = open(key, file, is3d, CANAUX[key] or 2)
	for _, c in ipairs(p.chans) do
		if IsValid(c) and c:GetState() ~= GMOD_CHANNEL_PLAYING and pcall(c.SetTime, c, 0) then
			if is3d then
				c:SetPos(opts.pos)
				c:Set3DFadeDistance(160, 0)
			end
			c:SetVolume(math.Clamp(opts.vol or 0.6, 0, 1))
			c:SetPlaybackRate(opts.rate or 1)
			c:Play()
			return
		end
	end
end

 
 
 

net.Receive("mrp_tresors.Signal", function()
	local st = B.SignalState
	local was = st.here
	st.s = net.ReadUInt(8) / 255
	st.depth = net.ReadUInt(2)
	st.here = net.ReadBool()
	st.t = RealTime()

	if st.here and not was then
		st.hereT = RealTime()
		B.Sound("ici", { vol = 0.55 })
	end
end)

net.Receive("mrp_tresors.Sac", function()
	local bag = { max = net.ReadUInt(8), items = {} }
	local n = net.ReadUInt(8)
	for i = 1, n do
		local f = B.Finds[net.ReadUInt(4)]
		local state = net.ReadUInt(7)
		if f then bag.items[#bag.items + 1] = { find = f, state = state } end
	end
	bag.value = net.ReadUInt(32)
	if #bag.items > #(B.BagState.items or {}) then bag.popT = RealTime() end
	B.BagState = bag
end)

net.Receive("mrp_tresors.Sites", function()
	local list = {}
	local n = net.ReadUInt(8)
	for i = 1, n do
		local pos = net.ReadVector()
		local radius = net.ReadUInt(16)
		local name = MRP.Net.ReadString(64)
		list[#list + 1] = { pos = pos, radius = radius, name = name }
	end
	B.SiteList = list
end)

 
 
 

function B.HoldingDetector(ply)
	ply = ply or LocalPlayer()
	if not IsValid(ply) or not ply:Alive() then return false end
	local w = ply:GetActiveWeapon()
	return IsValid(w) and w:GetClass() == B.Classes.detector
end

function B.LocalScanning()
	local ply = LocalPlayer()
	return B.HoldingDetector(ply) and ply:KeyDown(IN_ATTACK)
end

 
function B.LiveSignal()
	local st = B.SignalState
	if not B.LocalScanning() or RealTime() - st.t > 1.5 then return 0, st end
	return st.s, st
end

 
 
local TONE = { 1.18, 1.0, 0.82 }
local nextBeep = 0

local function beep(s, depth, vol, rate)
	B.Sound("bip", { vol = vol, rate = rate })
	local log = B.BeepLog
	log[#log + 1] = { t = RealTime(), s = s, depth = depth }
	if #log > 24 then table.remove(log, 1) end
end

hook.Add("Think", "MRP_Tresors.Beep", function()
	if not B.LocalScanning() then return end

	local now = RealTime()
	if now < nextBeep then return end

	local s, st = B.LiveSignal()
	local tone = TONE[st.depth] or 1

	if st.here and s > 0 then
		beep(1, st.depth, 0.75, tone * 1.06)
		nextBeep = now + 0.11
	elseif s > 0.005 then
		 
		beep(s, st.depth, 0.3 + 0.4 * s, tone * (1 + 0.08 * s))
		nextBeep = now + Lerp(math.sqrt(s), 1.0, 0.13)
	else
		 
		 
		 
		nextBeep = now + 0.1
	end
end)

 
 
 

 
 
 
B.ScreenSpec = { pos = Vector(5.90, 0, 0.343), ang = Angle(0, -90, 45), w = 2.9, h = 2.2 }

local SEG = 10

function B.DrawDetectorScreen(wep, mdl, view)
	if not wep.MRPScreenAtt or wep.MRPScreenAtt <= 0 then return end
	local sp = B.ScreenSpec
	local center, ang = LocalToWorld(sp.pos, sp.ang, mdl:GetPos(), mdl:GetAngles())
	if not view and center:DistToSqr(EyePos()) > 250 * 250 then return end
	local out, right, down = ang:Up(), ang:Forward(), ang:Right()

	local mine = IsValid(wep:GetOwner()) and wep:GetOwner() == LocalPlayer()
	local s, st = 0, B.SignalState
	if mine then s, st = B.LiveSignal() end
	local scanning = wep.IsScanning and wep:IsScanning()

	local scale = 0.01
	local W, H = sp.w / scale, sp.h / scale
	cam.Start3D2D(center + out * 0.03 - right * sp.w / 2 - down * sp.h / 2, ang, scale)
		local C = MRP.Color
		local now = RealTime()
		MRP.Draw.RoundedBox(0, 0, W, H, 12, C.Overlay)
		if not scanning then
			draw.SimpleText("PRÊT", MRP.Font.HudStrong, W / 2, H / 2, C.OverlayMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		elseif not mine then
			 
			for i = 1, SEG do
				local on = (math.floor(now * 6) + i) % 4 == 0
				MRP.Draw.RoundedBox(14 + (i - 1) * (W - 28) / SEG, H * 0.55, (W - 28) / SEG - 6, H * 0.3, 4, on and C.Accent or C.OverlayBg)
			end
		else
			local lit = math.floor(s * SEG + 0.5)
			local here = st.here and s > 0
			for i = 1, SEG do
				local col = i <= lit and (here and MRP.Brand.Coral or C.Accent) or C.OverlayBg
				local h = H * (0.18 + 0.32 * i / SEG)
				MRP.Draw.RoundedBox(14 + (i - 1) * (W - 28) / SEG, H * 0.88 - h, (W - 28) / SEG - 6, h, 4, col)
			end
			local label = here and ((now * 4) % 1 < 0.6 and "ICI" or "")
				or (s > 0.005 and ("PROF. " .. (st.depth or 0)) or "...")
			draw.SimpleText(label, MRP.Font.HudStrong, 16, 10, here and MRP.Brand.Coral or C.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end
	cam.End3D2D()
end

 
 
 

local SOFT = { [MAT_DIRT] = true, [MAT_GRASS] = true, [MAT_SAND] = true, [MAT_SNOW] = true, [MAT_FOLIAGE] = true, [MAT_SLOSH] = true }

local function ground(pos)
	local tr = util.TraceLine({ start = pos + Vector(0, 0, 12), endpos = pos - Vector(0, 0, 40), mask = MASK_SOLID_BRUSHONLY })
	if not tr.Hit then return { pos = pos, normal = Vector(0, 0, 1), mat = MAT_DIRT, tex = "" } end
	return { pos = tr.HitPos, normal = tr.HitNormal, mat = tr.MatType, tex = tr.HitTexture or "" }
end

 
 
local colors, queue = B.SolCouleurs or {}, {}
B.SolCouleurs = colors
local rt = nil

 
 
 
local function sample(tex)
	local mat = Material(tex)
	local base = mat and not mat:IsError() and mat:GetTexture("$basetexture")
	if not base or base:IsError() then colors[tex] = false return end
	rt = rt or GetRenderTargetEx("mrp_tresors_sol", 8, 8, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 0, 0, IMAGE_FORMAT_RGBA8888)
	local um = CreateMaterial("mrp_tresors_sol_" .. util.CRC(tex), "UnlitGeneric", { ["$basetexture"] = base:GetName() })
	render.PushRenderTarget(rt)
		render.Clear(0, 0, 0, 255, true, true)
		cam.Start2D()
			surface.SetMaterial(um)
			surface.SetDrawColor(255, 255, 255, 255)
			surface.DrawTexturedRect(0, 0, 8, 8)
		cam.End2D()
		render.CapturePixels()
		local r, g, b = 0, 0, 0
		for x = 0, 7 do
			for y = 0, 7 do
				local pr, pg, pb = render.ReadPixel(x, y)
				r, g, b = r + pr, g + pg, b + pb
			end
		end
	render.PopRenderTarget()
	colors[tex] = Color(r / 64, g / 64, b / 64)
end

hook.Add("HUDPaint", "MRP_Tresors.Sol", function()
	local tex = table.remove(queue, 1)
	if tex and colors[tex] == nil then
		local ok = pcall(sample, tex)
		if not ok then colors[tex] = false end
	end
end)

local function shade(c, k, light)
	local f = k * light
	return Color(math.min(255, c.r * f), math.min(255, c.g * f), math.min(255, c.b * f))
end

 
local function soilColor(g)
	local c = g.tex ~= "" and colors[g.tex]
	if c == nil and g.tex ~= "" then
		colors[g.tex] = nil
		if not table.HasValue(queue, g.tex) then queue[#queue + 1] = g.tex end
	end
	if not c then
		local P = MRP.FxStyle.Particules
		local list = g.mat == MAT_GRASS and P.feuilles or (SOFT[g.mat] and P.poussiere or P.eclats)
		c = list[1]
	end
	local l = render.GetLightColor(g.pos + g.normal * 4)
	local light = math.Clamp(math.max(l.x, l.y, l.z) * 1.7, 0.3, 1)
	return c, light
end

local function throwDirt(g, heavy, n, ply)
	local c, light = soilColor(g)
	local away = Vector(0, 0, 0)
	if IsValid(ply) then
		 
		away = (g.pos - ply:GetPos())
		away.z = 0
		away = away:GetNormalized():Cross(Vector(0, 0, 1)) * 0.6
	end
	local normal = (g.normal + away):GetNormalized()
	local f = heavy and 1.25 or 0.9
	if SOFT[g.mat] then
		Fx.Burst(g.pos + g.normal * 2, "eclats", { n = math.ceil(n * 0.6), force = f, normale = normal, couleur = shade(c, 0.55, light) })
		Fx.Burst(g.pos + g.normal * 2, "eclats", { n = math.ceil(n * 0.5), force = f * 0.8, normale = normal, couleur = shade(c, 0.85, light) })
		Fx.Burst(g.pos + g.normal * 3, "poussiere", { n = heavy and 5 or 3, force = 0.6, couleur = shade(c, 1.15, light) })
		if g.mat == MAT_GRASS or g.mat == MAT_FOLIAGE then
			Fx.Burst(g.pos + g.normal * 2, "feuilles", { n = heavy and 6 or 4, force = 0.7 })
		end
	else
		 
		Fx.Burst(g.pos + g.normal * 2, "eclats", { n = 5, force = 0.6, couleur = shade(c, 0.9, light) })
		Fx.Burst(g.pos + g.normal * 2, "poussiere", { n = 2, force = 0.4, couleur = shade(c, 1.1, light) })
	end
end

 
 
 
local pops = B.Pops or {}
B.Pops = pops

local function popFind(find, g, ply)
	local mdl = ClientsideModel(B.FindModel(find), RENDERGROUP_OPAQUE)
	if not IsValid(mdl) then return end
	mdl:SetModelScale(1.8, 0)
	mdl:SetPos(g.pos)
	pops[#pops + 1] = { ent = mdl, from = g.pos, t0 = RealTime(), ply = ply, rare = find.rarete }
end

hook.Add("Think", "MRP_Tresors.Trouvaille", function()
	if #pops == 0 then return end
	local now = RealTime()
	for i = #pops, 1, -1 do
		local p = pops[i]
		local age = now - p.t0
		if age > 1.6 or not IsValid(p.ent) then
			if IsValid(p.ent) then p.ent:Remove() end
			table.remove(pops, i)
		else
			local pos
			local spin = Angle(0, age * 360, math.sin(age * 4) * 12)
			if age < 0.45 then
				local k = age / 0.45
				pos = p.from + Vector(0, 0, 22 * (1 - (1 - k) ^ 3))
			elseif age < 1.1 then
				pos = p.from + Vector(0, 0, 22 + math.sin((age - 0.45) * 6) * 1.5)
			else
				local k = math.Clamp((age - 1.1) / 0.5, 0, 1)
				local target = IsValid(p.ply) and (p.ply:GetPos() + Vector(0, 0, 40)) or p.from
				pos = LerpVector(k * k, p.from + Vector(0, 0, 22), target)
				p.ent:SetModelScale(1.8 * (1 - k * 0.8), 0)
			end
			p.ent:SetPos(pos)
			p.ent:SetAngles(spin)
		end
	end
end)

net.Receive("mrp_tresors.Marque", function()
	local uid = net.ReadUInt(16)
	local state = net.ReadUInt(2)
	local pos = net.ReadVector()
	local depth = net.ReadUInt(2)
	local frac = net.ReadUInt(8) / 255
	local need = net.ReadUInt(8)
	local now = RealTime()

	local m = B.Marks[uid]
	if state == 2 then
		if m then m.goneT = m.goneT or now end
		return
	end
	if not m then
		local g = ground(pos)
		m = { uid = uid, g = g, depth = depth, t0 = now, frac = 0, need = need }
		B.Marks[uid] = m
		if state == 0 then
			Fx.FloatText(g.pos + Vector(0, 0, 14), "Creusez ici !", { ton = "ok", taille = 26 })
		end
	end
	m.depth, m.need, m.tUp = depth, need, now
	if frac > m.frac then m.hitT = now end
	m.frac = math.max(m.frac, frac)
	if state == 1 and not m.foundT then m.foundT, m.frac = now, 1 end
end)

net.Receive("mrp_tresors.Pelle", function()
	local ply = net.ReadEntity()
	local pos = net.ReadVector()
	local kind = net.ReadUInt(2)
	local heavy = net.ReadBool()
	local uid = net.ReadUInt(16)
	local frac = net.ReadUInt(8) / 255
	local find = B.Finds[net.ReadUInt(4)]

	local g = ground(pos)
	local soft = SOFT[g.mat]
	local pitch = math.Rand(0.94, 1.06)

	if kind == 3 or not soft then
		B.Sound("dur", { pos = g.pos, vol = 0.7, rate = pitch })
		throwDirt(g, heavy, 6, ply)
	else
		B.Sound(heavy and "lourd" or "pelle", { pos = g.pos, vol = heavy and 0.85 or 0.7, rate = pitch })
		throwDirt(g, heavy, kind == 0 and 6 or (heavy and 16 or 11), ply)
	end

	local m = uid > 0 and B.Marks[uid]
	if m then
		m.frac, m.hitT, m.tUp = math.max(m.frac, frac), RealTime(), RealTime()
		m.digger = IsValid(ply) and ply or m.digger
	end

	if kind == 2 then
		 
		throwDirt(g, true, 22, ply)
		if m then m.foundT, m.frac = m.foundT or RealTime(), 1 end
		timer.Simple(0.12, function() B.Sound("sortie", { pos = g.pos, vol = 0.8 }) end)
		if find then popFind(find, g, ply) end
	end
end)


























local FACES_VERS_LE_CIEL = false
local soilMats = B.SolMatieres or {}
B.SolMatieres = soilMats

 
local UNI = CreateMaterial("mrp_tresors_tas_uni", "UnlitGeneric", { ["$basetexture"] = "color/white", ["$vertexcolor"] = 1 })
 
local PAINT = Material("vgui/white")

local function soilMaterial(tex)
	if soilMats[tex] ~= nil then return soilMats[tex] end
	local mat = tex ~= "" and Material(tex)
	local base = mat and not mat:IsError() and mat:GetTexture("$basetexture")
	if not base or base:IsError() then soilMats[tex] = false return false end
	local m = CreateMaterial("mrp_tresors_tas_" .. util.CRC(tex), "UnlitGeneric", {
		["$basetexture"] = base:GetName(), ["$vertexcolor"] = 1,
	})
	soilMats[tex] = m
	return m
end

local RINGS, SEGS = 5, 18
local TAU = math.pi * 2
local sin, cos, min, max, rad, ceil, abs = math.sin, math.cos, math.min, math.max, math.rad, math.ceil, math.abs
local VP = Vector()

local function lumpy(uid, a, k) return 1 + k * sin(a * 3 + uid) + k * 0.6 * sin(a * 7 + uid * 2) end

 
 
 
local GX, GY, GZ, GS = {}, {}, {}, {}

local function soilGrid(rings, segs, cx, cy, cz, cr, cg, cb, light, f)
	local i = 0
	for ri = 0, rings do
		local rr = ri / rings
		for si = 0, segs do
			i = i + 1
			GX[i], GY[i], GZ[i], GS[i] = f(rr, si / segs * TAU)
		end
	end

	local function put(k)
		local x, y = cx + GX[k], cy + GY[k]
		VP:SetUnpacked(x, y, cz + GZ[k])
		mesh.Position(VP)
		mesh.TexCoord(0, x / 48, y / 48)
		local sk = GS[k] * light
		mesh.Color(cr * sk, cg * sk, cb * sk, 255)
		mesh.AdvanceVertex()
	end

	local row = segs + 1
	for ri = 0, rings - 1 do
		for si = 0, segs - 1 do
			local a = ri * row + si + 1
			local b, d = a + row, a + 1
			local c = b + 1
			if FACES_VERS_LE_CIEL then
				put(a) put(c) put(b)
				put(a) put(d) put(c)
			else
				put(a) put(b) put(c)
				put(a) put(c) put(d)
			end
		end
	end
end

 
 
local GROUND_TRIS = (4 + 4 + RINGS) * SEGS * 2







local function buildGround(m, mat, grow, life, k, light)
	local g, uid = m.g, m.uid
	local cr, cg, cb = 255, 255, 255
	if not mat then
		local c = soilColor(g)
		cr, cg, cb = c.r, c.g, c.b
	end

	local p = g.pos
	local radius, rim = (5 + 7 * grow) * life, (1 + 2.2 * grow) * k
	local mc = p + m.side * (20 + 4 * grow)
	local mr, mh = 6 + 8 * grow, (1 + 4.5 * grow) * k

	if m.gm and m.gmMat ~= mat then m.gm:Destroy() m.gm = nil end
	m.gm = m.gm or Mesh(mat or UNI)
	m.gmMat = mat

	mesh.Begin(m.gm, MATERIAL_TRIANGLES, GROUND_TRIS)
	local ok, err = pcall(function()
		soilGrid(4, SEGS, p.x, p.y, p.z, cr, cg, cb, light, function(rr, a)
			local r = radius * rr * lumpy(uid, a, 0.08 * rr)
			return cos(a) * r, sin(a) * r, 0.25 + 0.2 * rr, 0.14 + 0.5 * rr * rr
		end)
		soilGrid(4, SEGS, p.x, p.y, p.z, cr, cg, cb, light, function(rr, a)
			local r = radius * (0.92 + 0.95 * rr) * lumpy(uid, a, 0.1)
			local h = rim * sin(math.pi * min(1, rr * 1.25)) ^ 0.7 * lumpy(uid, a + 1.3, 0.25)
			return cos(a) * r, sin(a) * r, 0.2 + max(0, h), 0.62 + 0.38 * rr
		end)
		soilGrid(RINGS, SEGS, mc.x, mc.y, mc.z, cr, cg, cb, light, function(rr, a)
			local r = mr * rr * lumpy(uid, a, 0.12 * rr)
			return cos(a) * r, sin(a) * r, mh * (1 - rr * rr) ^ 0.8 - 0.4, 0.75 + 0.25 * (1 - rr)
		end)
	end)
	mesh.End()
	if not ok then ErrorNoHalt("[mrp_tresors] tas : " .. tostring(err) .. "\n") end
end






local FEATHER, FEATHER_ALPHA, ARC_ERROR = 0.6, 0.45, 0.3
local BX, BY, BR, BG, BB, BA, bn = {}, {}, {}, {}, {}, {}, 0

local function vtx(x, y, col, a)
	bn = bn + 1
	BX[bn], BY[bn], BR[bn], BG[bn], BB[bn], BA[bn] = x, y, col.r, col.g, col.b, a
end

local function smooth() return not MRP.Draw.IsSmooth or MRP.Draw.IsSmooth() end

 
local function arcSegments(radius, span)
	local byAngle = math.Clamp(ceil(abs(span) / 3), 2, 128)
	local byLength = ceil(abs(rad(span)) * radius / 2.5)
	local byError = byLength
	if radius > ARC_ERROR then
		byError = ceil(abs(rad(span)) / (2 * math.acos(1 - ARC_ERROR / radius)))
	end
	return math.Clamp(min(byLength, byError), 2, byAngle)
end

local function arcRaw(cx, cy, radius, thickness, a0, a1, col, a, seg)
	local span = a1 - a0
	local inner = max(0, radius - thickness)
	for i = 0, seg - 1 do
		local r1, r2 = rad(a0 + span * (i / seg)), rad(a0 + span * ((i + 1) / seg))
		local c1, s1, c2, s2 = cos(r1), sin(r1), cos(r2), sin(r2)
		 
		vtx(cx + c1 * inner, cy + s1 * inner, col, a)
		vtx(cx + c1 * radius, cy + s1 * radius, col, a)
		vtx(cx + c2 * radius, cy + s2 * radius, col, a)
		vtx(cx + c1 * inner, cy + s1 * inner, col, a)
		vtx(cx + c2 * radius, cy + s2 * radius, col, a)
		vtx(cx + c2 * inner, cy + s2 * inner, col, a)
	end
end

local function arc(cx, cy, radius, thickness, a0, a1, col, a)
	if abs(a1 - a0) < 0.01 then return end
	local seg = arcSegments(radius, a1 - a0)
	if smooth() then arcRaw(cx, cy, radius + FEATHER, thickness + FEATHER * 2, a0, a1, col, a * FEATHER_ALPHA, seg) end
	arcRaw(cx, cy, radius, thickness, a0, a1, col, a, seg)
end

local function fillCircle(cx, cy, r, col, a)
	local seg = math.Clamp(ceil(r * 1.6), 10, 72)
	local x1, y1 = cx + cos(rad(360 / seg)) * r, cy + sin(rad(360 / seg)) * r
	for i = 2, seg - 1 do
		local p1, p2 = rad(i / seg * 360), rad((i + 1) / seg * 360)
		vtx(x1, y1, col, a)
		vtx(cx + cos(p1) * r, cy + sin(p1) * r, col, a)
		vtx(cx + cos(p2) * r, cy + sin(p2) * r, col, a)
	end
end

local function circle(cx, cy, r, col, a)
	if smooth() then fillCircle(cx, cy, r + FEATHER, col, a * FEATHER_ALPHA) end
	fillCircle(cx, cy, r, col, a)
end

local function band(x1, y1, x2, y2, dx, dy, len, half, col, a)
	local nx, ny = -dy / len * half, dx / len * half
	vtx(x1 - nx, y1 - ny, col, a) vtx(x2 - nx, y2 - ny, col, a) vtx(x2 + nx, y2 + ny, col, a)
	vtx(x1 - nx, y1 - ny, col, a) vtx(x2 + nx, y2 + ny, col, a) vtx(x1 + nx, y1 + ny, col, a)
end

local function stroke(x1, y1, x2, y2, thickness, col, a)
	local dx, dy = x2 - x1, y2 - y1
	local len = math.sqrt(dx * dx + dy * dy)
	if len < 0.01 then return end
	local half = thickness / 2
	if smooth() then band(x1, y1, x2, y2, dx, dy, len, half + FEATHER, col, a * FEATHER_ALPHA) end
	band(x1, y1, x2, y2, dx, dy, len, half, col, a)
	circle(x1, y1, half, col, a)
	circle(x2, y2, half, col, a)
end

 
local function flush(im)
	if bn == 0 then return end
	if im then mesh.Begin(im, MATERIAL_TRIANGLES, bn / 3) else mesh.Begin(MATERIAL_TRIANGLES, bn / 3) end
	for i = 1, bn do
		VP:SetUnpacked(BX[i], BY[i], 0)
		mesh.Position(VP)
		mesh.Color(BR[i], BG[i], BB[i], BA[i])
		mesh.AdvanceVertex()
	end
	mesh.End()
end

local function buildPaint(m, s, frac, life)
	local C = MRP.Color
	bn = 0
	arc(0, 0, 230 * s, 10, 0, 360, C.OverlayText, 110 * life)
	if frac > 0 then arc(0, 0, 236 * s, 22, -90, -90 + 360 * frac, C.Accent, C.Accent.a * life) end
	local r = 120 * s
	stroke(-r, -r, r, r, 30, MRP.Brand.Coral, MRP.Brand.Coral.a * life)
	stroke(-r, r, r, -r, 30, MRP.Brand.Coral, MRP.Brand.Coral.a * life)

	local tris = bn / 3
	if m.pm and m.pmTris ~= tris then m.pm:Destroy() m.pm = nil end
	m.pm = m.pm or Mesh(PAINT)
	m.pmTris = tris
	flush(m.pm)
end

local function freeMark(m)
	if m.gm then m.gm:Destroy() m.gm = nil end
	if m.pm then m.pm:Destroy() m.pm = nil end
end
B.FreeMark = freeMark

local function planeAngle(normal)
	local a = normal:Angle()
	a:RotateAroundAxis(a:Right(), -90)
	return a
end

hook.Add("PostDrawTranslucentRenderables", "MRP_Tresors.Marques", function(depth, sky)
	if depth or sky or not next(B.Marks) then return end
	local eye = EyePos()
	local now = RealTime()
	local C = MRP.Color
	local st = B.SignalState

	 
	local waves
	if st.here and B.LocalScanning() then
		local me, best = LocalPlayer():GetPos(), nil
		for _, m in pairs(B.Marks) do
			if not m.foundT and not m.goneT then
				local d = m.g.pos:DistToSqr(me)
				if not best or d < best then waves, best = m, d end
			end
		end
	end

	for uid, m in pairs(B.Marks) do
		local g = m.g
		local life = 1
		if m.foundT then life = math.Clamp((m.foundT + 40 - now) / 3, 0, 1) end
		if m.goneT then life = math.min(life, math.Clamp(1 - (now - m.goneT) / 0.6, 0, 1)) end
		if not m.foundT and not m.goneT and now - (m.tUp or m.t0) > 150 then life = 0 end
		if life <= 0 then
			freeMark(m)
			B.Marks[uid] = nil
		elseif g.pos:DistToSqr(eye) < 2000 * 2000 then
			local _, light = soilColor(g)

			 
			if not m.side then
				local d = IsValid(m.digger) and (g.pos - m.digger:GetPos()) or VectorRand()
				d.z = 0
				m.side = d:GetNormalized()
			end
			local grow = m.foundT and 1 or m.frac
			if grow > 0 then
				local hit = m.hitT and math.Clamp(1 - (now - m.hitT) / 0.25, 0, 1) or 0
				local k = life * (1 + 0.15 * hit)
				 
				local lq = math.floor(light * 64 + 0.5) / 64
				local mat = soilMaterial(g.tex)
				if not m.gm or m.gGrow ~= grow or m.gLife ~= life or m.gK ~= k or m.gLight ~= lq or m.gmMat ~= mat then
					m.gGrow, m.gLife, m.gK, m.gLight = grow, life, k, lq
					buildGround(m, mat, grow, life, k, lq)
				end
				render.SetMaterial(mat or UNI)
				m.gm:Draw()
			end

			 
			if not m.foundT then
				local s = Fx.Pop(now - m.t0, 0.5)
				local sm = smooth()
				if not m.pm or m.pS ~= s or m.pFrac ~= m.frac or m.pLife ~= life or m.pSmooth ~= sm
					or m.pText ~= C.OverlayText or m.pAccent ~= C.Accent or m.pCoral ~= MRP.Brand.Coral then
					m.pS, m.pFrac, m.pLife, m.pSmooth = s, m.frac, life, sm
					m.pText, m.pAccent, m.pCoral = C.OverlayText, C.Accent, MRP.Brand.Coral
					buildPaint(m, s, m.frac, life)
				end
				m.pPos = m.pPos or (g.pos + g.normal * 0.6)
				m.pAng = m.pAng or planeAngle(g.normal)

				cam.Start3D2D(m.pPos, m.pAng, 0.1)
					render.SetMaterial(PAINT)
					if m == waves then
						 
						local w = (now * 2.2) % 1
						bn = 0
						arc(0, 0, 230 + 140 * w, 8, 0, 360, C.Accent, 160 * (1 - w) * life)
						flush(nil)
					end
					m.pm:Draw()
				cam.End3D2D()
			end
		end
	end
end)

hook.Add("PostCleanupMap", "MRP_Tresors.Marques", function()
	for _, m in pairs(B.Marks) do freeMark(m) end
	B.Marks = {}
end)

 
 
 

local function act(ent, n)
	net.Start("mrp_tresors.Act")
		net.WriteEntity(ent)
		net.WriteUInt(n, 3)
	net.SendToServer()
end

function B.OpenCarnet()
	if MRP.Metiers and MRP.Metiers.OuvrirCarnet then
		MRP.Metiers.OuvrirCarnet(B.ID)
	else
		MRP.Notify("Le carnet de fouilles arrive bientôt.", "info", 4)
	end
end

function B.AttachDealerPlate(ent)
	MRP.World.Attach(ent, {
		icon = "bag",
		maxDist = 260,
		speed = 9,
		select = true,
		actions = {
			{
				label = "Vendre mon sac", icon = "money", tone = "success",
				enabled = function() return B.IsHunter(LocalPlayer()) and #B.BagState.items > 0 end,
				why = function()
					if not B.IsHunter(LocalPlayer()) then return "Réservé aux chercheurs de trésors." end
					return "Votre sac est vide."
				end,
				onUse = function(e) act(e, 1) end,
			},
		},
		update = function(p)
			p.title = "Antiquaire"
			local me = LocalPlayer()
			if B.IsHunter(me) then
				local n = #B.BagState.items
				p.subtitle = n == 0 and "Rachète vos trouvailles"
					or ("%d trouvaille%s - environ %s"):format(n, n > 1 and "s" or "", MRP.Money(B.BagState.value))
				p.tone = n > 0 and "success" or "default"
			else
				p.subtitle, p.tone = "Objets anciens et curiosités", "default"
			end
		end,
	})
end

 
for _, e in ipairs(ents.FindByClass(B.Classes.dealer)) do
	MRP.World.Detach(e)
	B.AttachDealerPlate(e)
end

 
 
 

local UP_NAMES = {
	detecteur = { "Détecteur", "Portée", "search" },
	pelle = { "Pelle", "Avancée par pelletée", "tool" },
}

local frame

local function fmtMult(v)
	return ("×%s"):format((string.format("%.2f", v):gsub("0+$", ""):gsub("%.$", ""):gsub("%.", ",")))
end

local function buildWindow(data)
	if IsValid(frame) then frame:Remove() end

	frame = vgui.Create("MRPFrame")
	frame:SetTitle("Améliorations")
	frame:SetSubtitle("Chercheur de trésors - achetées pour ce personnage")
	frame:SetResponsiveSize(0.34, 0.42, 520, 360, 760, 560)
	frame:Open()

	if not data.available then
		local l = vgui.Create("DLabel", frame.Body)
		l:Dock(TOP)
		l:SetFont(MRP.Font.Body or "DermaDefault")
		l:SetTextColor(MRP.Color.TextSoft or color_white)
		l:SetWrap(true)
		l:SetAutoStretchVertical(true)
		l:SetText("L'antiquaire n'a pas encore reçu son matériel. Revenez bientôt.")
	end

	for _, up in ipairs({ "detecteur", "pelle" }) do
		local d = data[up]
		local names = UP_NAMES[up]

		local row = vgui.Create("DPanel", frame.Body)
		row:Dock(TOP)
		row:DockMargin(0, MRP.S(8), 0, 0)
		row:SetTall(MRP.S(76))
		row.Paint = function(_, w, h)
			MRP.Draw.RoundedBox(0, 0, w, h, MRP.S(10), MRP.Color.Surface or Color(30, 30, 36))
			draw.SimpleText(names[1] .. (" - niveau %d / %d"):format(d.level, #d.levels), MRP.Font.Title or "DermaLarge",
				MRP.S(16), MRP.S(14), MRP.Color.Text or color_white)
			local cur = d.level > 0 and d.levels[d.level].valeur or 1
			local nxt = d.levels[d.level + 1]
			local line = names[2] .. " " .. fmtMult(cur)
			if nxt then line = line .. "  →  " .. fmtMult(nxt.valeur) end
			if up == "detecteur" then
				line = line .. (" - profondeur %d"):format(math.Clamp(B.Num("detect_depth") + d.level, 1, 3))
			end
			draw.SimpleText(line, MRP.Font.Small or "DermaDefault", MRP.S(16), MRP.S(46), MRP.Color.TextSoft or color_white)
		end

		local nxt = d.levels[d.level + 1]
		local btn = vgui.Create("MRPButton", row)
		btn:SetLabel(nxt and ("Acheter - " .. MRP.Money(nxt.prix)) or "Niveau maximum")
		btn:SizeToLabel()
		btn:Dock(RIGHT)
		btn:DockMargin(0, MRP.S(18), MRP.S(14), MRP.S(18))
		if not nxt or not data.available then btn:SetEnabled(false) end
		btn.DoClick = function()
			net.Start("mrp_tresors.Buy")
				net.WriteEntity(B.DealerEnt)
				MRP.Net.WriteString(up, 16)
			net.SendToServer()
		end
	end
end

net.Receive("mrp_tresors.Upgrades", function()
	local data = { available = net.ReadBool() }
	for _, up in ipairs({ "detecteur", "pelle" }) do
		local d = { level = net.ReadUInt(3), levels = {} }
		local n = net.ReadUInt(3)
		for i = 1, n do d.levels[i] = { prix = net.ReadUInt(32), valeur = net.ReadFloat() } end
		d.level = math.min(d.level, n)
		data[up] = d
	end
	buildWindow(data)
end)

