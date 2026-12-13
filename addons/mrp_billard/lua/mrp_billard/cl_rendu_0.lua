-- oink.industries
-- lua source: addons/mrp_billard/lua/mrp_billard/cl_rendu.lua



















local B = MRP_Billard
local C, G, Codec = B.Config, B.Geo, B.Codec
local E = { LIBRE = 0, ATTENTE = 1, VISE = 2, PLACE = 3, ROULE = 4, FIN = 5 }
B.E = E

B.Cl = B.Cl or {}

local R = G.R
local ZB = G.ZBed + R
local STROKE = 0.18           

local function etat(idx)
	local s = B.Cl[idx]
	if not s then
		s = { version = -1, etat = E.LIBRE, pos = {}, poches = {}, vis = {}, rot = {}, joueurs = {}, familles = {}, message = "" }
		B.Cl[idx] = s
	end
	return s
end
B.ClEtat = etat

 
 
 

local function appliquer(s, pos, poches)
	s.pos, s.poches = pos, poches
	s.vis = {}
	for n, p in pairs(pos) do s.vis[n] = { p[1], p[2] } end
	s.tombe = {}
end

net.Receive("mrp_billard.Etat", function()
	local idx = net.ReadUInt(16)
	local s = etat(idx)
	local version = net.ReadUInt(31)
	local e = net.ReadUInt(3)
	local p1, p2 = net.ReadEntity(), net.ReadEntity()
	local solo = net.ReadBool()
	local tour = net.ReadUInt(2)
	local f1, f2 = net.ReadUInt(2), net.ReadUInt(2)
	local casse = net.ReadBool()
	local restant = net.ReadFloat()
	local gagnant = net.ReadUInt(2)
	local message = MRP.Net.ReadString(160)
	local coup = net.ReadUInt(16)
	local pos, poches = Codec.ReadBalls()

	local avant = s.etat
	s.version, s.etat, s.solo, s.tour, s.casse, s.coup = version, e, solo, tour, casse, coup
	s.joueurs = { IsValid(p1) and p1 or nil, IsValid(p2) and p2 or nil }
	s.familles = { f1 > 0 and f1 or nil, f2 > 0 and f2 or nil }
	s.echeance = CurTime() + restant
	s.gagnant = gagnant > 0 and gagnant or nil
	if message ~= s.message then
		s.message = message
		s.msgT = RealTime()
	end

	if s.rejeu and not s.rejeu.fini then
		s.apres = { pos, poches }                        
	else
		local nouveau = e == E.LIBRE and avant ~= E.LIBRE
		appliquer(s, pos, poches)
		if nouveau then s.rot = {} end
	end

	hook.Run("MRP_Billard.Etat", idx, s, avant)
end)

 
local function pistes(frames)
	local tr = {}
	for _, f in ipairs(frames) do
		for n, p in pairs(f[2]) do
			local t = tr[n]
			if not t then t = {}; tr[n] = t end
			t[#t + 1] = { f[1], p[1], p[2] }
		end
	end
	return tr
end

net.Receive("mrp_billard.Coup", function()
	local idx = net.ReadUInt(16)
	local s = etat(idx)
	local id = net.ReadUInt(16)
	local ang = net.ReadFloat()
	local force = net.ReadUInt(10) / 1023
	local frames, events = Codec.Read()

	local fin = 0
	for _, f in ipairs(frames) do fin = math.max(fin, f[1]) end
	for _, ev in ipairs(events) do fin = math.max(fin, ev[1]) end

	s.rejeu = {
		id = id, ang = ang, force = force, t0 = RealTime() + STROKE, fin = fin,
		pistes = pistes(frames), curseur = {}, events = events, ei = 1,
		recul = (B.ReculLocal and B.ReculLocal(idx)) or (s.vue and RealTime() - s.vue.t < 2 and s.vue.recul) or force,
	}
	s.tombe = {}
	hook.Run("MRP_Billard.Coup", idx, s)
end)

net.Receive("mrp_billard.ViseVue", function()
	local idx = net.ReadUInt(16)
	local s = etat(idx)
	local ang, recul, mode = net.ReadFloat(), net.ReadUInt(8) / 255, net.ReadUInt(2)
	local x, y = net.ReadFloat(), net.ReadFloat()
	local v = s.vue or {}
	v.ang, v.recul, v.mode, v.x, v.y, v.t = ang, recul, mode, x, y, RealTime()
	v.angVis = v.angVis or ang
	s.vue = v
end)

 
 
 

local sonOk = {}
local function son(path, wpos, vol, pitch)
	if sonOk[path] == nil then sonOk[path] = file.Exists("sound/" .. path, "GAME") end
	if not sonOk[path] then return end
	sound.Play(path, wpos, 68, pitch or 100, math.Clamp(vol, 0.05, 1))
end

local function jouerEvenement(ent, s, ev)
	local kind, a = ev[2], ev[3]
	local p = s.vis[a] or s.pos[a]
	local wpos = p and ent:LocalToWorld(Vector(p[1], p[2], ZB)) or ent:GetPos()
	local f = ev[5] or 0
	if kind == B.Sim.EV_BILLE then
		local list = B.Sons.Bille
		son(list[math.random(#list)], wpos, 0.06 + f / 300, math.random(96, 106))
	elseif kind == B.Sim.EV_BANDE then
		son(B.Sons.Bande, wpos, 0.1 + f / 220, math.random(95, 104))
	elseif kind == B.Sim.EV_POCHE then
		son(B.Sons.Poche, wpos, 0.8, math.random(96, 104))
	end
end

 
 
 

 
local function axisAngle(ux, uy, a)
	local c, sn = math.cos(a), math.sin(a)
	local t = 1 - c
	return Matrix({
		{ t * ux * ux + c, t * ux * uy, sn * uy, 0 },
		{ t * ux * uy, t * uy * uy + c, -sn * ux, 0 },
		{ -sn * uy, sn * ux, c, 0 },
		{ 0, 0, 0, 1 },
	})
end

local function rouler(s, n, x, y)
	local last = s.vis[n]
	local rot = s.rot[n]
	if not rot then
		rot = Matrix()
		rot:Rotate(Angle(math.Rand(-180, 180), math.Rand(-180, 180), math.Rand(-180, 180)))
		s.rot[n] = rot
	end
	if last then
		local dx, dy = x - last[1], y - last[2]
		local d = math.sqrt(dx * dx + dy * dy)
		if d > 1e-4 and d < 20 then
			s.rot[n] = axisAngle(-dy / d, dx / d, d / R) * rot
		end
		last[1], last[2] = x, y
	else
		s.vis[n] = { x, y }
	end
end

 
 
 

local function posePiste(rj, n, t)
	local tr = rj.pistes[n]
	if not tr then return nil end
	local i = rj.curseur[n] or 1
	while tr[i + 1] and tr[i + 1][1] <= t do i = i + 1 end
	rj.curseur[n] = i
	local a, b = tr[i], tr[i + 1]
	if not b or t <= a[1] then return a[2], a[3] end
	local u = (t - a[1]) / math.max(1e-4, b[1] - a[1])
	return a[2] + (b[2] - a[2]) * u, a[3] + (b[3] - a[3]) * u
end

local DROP = 0.32

local function avancer(ent, s)
	local rj = s.rejeu
	if not rj or rj.fini then return end
	local t = RealTime() - rj.t0
	if t < 0 then return end

	while rj.events[rj.ei] and rj.events[rj.ei][1] <= t do
		local ev = rj.events[rj.ei]
		if ev[2] == B.Sim.EV_POCHE then
			local p = s.vis[ev[3]]
			s.tombe[ev[3]] = { k = ev[4], t = RealTime(), x = p and p[1] or 0, y = p and p[2] or 0 }
		end
		jouerEvenement(ent, s, ev)
		rj.ei = rj.ei + 1
	end
	if rj.ei == 1 and t >= 0 and not rj.clac then
		rj.clac = true
		local p = s.vis[0]
		if p then son(B.Sons.Queue, ent:LocalToWorld(Vector(p[1], p[2], ZB)), 0.25 + rj.force * 0.75, 100) end
	end

	for n in pairs(rj.pistes) do
		if not s.tombe[n] then
			local x, y = posePiste(rj, n, t)
			if x then rouler(s, n, x, y) end
		end
	end

	if t > rj.fin + DROP + 0.05 then
		rj.fini = true
		if s.apres then
			appliquer(s, s.apres[1], s.apres[2])
			s.apres = nil
		else
			for n, tb in pairs(s.tombe) do
				s.poches[n] = tb.k
				s.vis[n] = nil
			end
			s.tombe = {}
		end
	end
end

 
 
 

local function csModel(key, mdl)
	local cs = B[key]
	if IsValid(cs) then return cs end
	 
	 
	if not file.Exists(mdl, "GAME") then return nil end
	cs = ClientsideModel(mdl, RENDERGROUP_OTHER)
	if not IsValid(cs) then return nil end
	cs:SetNoDraw(true)
	B[key] = cs
	return cs
end

local matOmbre = Material(C.Ombre)
local colOmbre = Color(255, 255, 255, B.OmbreAlpha or 150)
local matSecours = Material("models/debug/debugwhite")

local CUP = {}
for layer = 0, 3 do
	for i = 0, 2 do
		local a = math.rad(90 + i * 120 + layer * 60)
		CUP[#CUP + 1] = { math.cos(a) * 1.3, math.sin(a) * 1.3, layer * 1.85 }
	end
end

local function dessinBoule(ent, cs, n, x, y, z, rot)
	local wpos = ent:LocalToWorld(Vector(x, y, z))
	if cs then
		cs:SetPos(wpos)
		cs:SetAngles(ent:LocalToWorldAngles(rot and rot:GetAngles() or angle_zero))
		cs:SetSkin(n)
		cs:SetupBones()
		cs:DrawModel()
	else
		render.SetMaterial(matSecours)
		render.DrawSphere(wpos, R, 12, 8, B.Teintes[n] or color_white)
	end
end

local function dessinOmbre(ent, x, y)
	render.SetMaterial(matOmbre)
	render.DrawQuadEasy(ent:LocalToWorld(Vector(x + 0.35, y - 0.25, G.ZBed + 0.04)), ent:GetUp(), R * 3.1, R * 3.1, colOmbre, 0)
end

local function dessinSecours(ent)
	render.SetMaterial(matSecours)
	local a = ent:GetAngles()
	local p = ent:GetPos()
	local tapis, bois = B.Teintes.Tapis, B.Teintes.Bois
	render.DrawBox(p, a, Vector(-G.L2 - 2, -G.W2 - 2, G.ZBed - 3), Vector(G.L2 + 2, G.W2 + 2, G.ZBed), tapis, tapis)
	for _, b in ipairs({
		{ Vector(-G.HX, -G.HY, G.ZBed - 6), Vector(G.HX, -G.W2 - 1.8, G.ZBed + G.RailTop) },
		{ Vector(-G.HX, G.W2 + 1.8, G.ZBed - 6), Vector(G.HX, G.HY, G.ZBed + G.RailTop) },
		{ Vector(-G.HX, -G.HY, G.ZBed - 6), Vector(-G.L2 - 1.8, G.HY, G.ZBed + G.RailTop) },
		{ Vector(G.L2 + 1.8, -G.HY, G.ZBed - 6), Vector(G.HX, G.HY, G.ZBed + G.RailTop) },
	}) do
		render.DrawBox(p, a, b[1], b[2], bois, bois)
	end
	for sx = -1, 1, 2 do
		for sy = -1, 1, 2 do
			local c = Vector(sx * (G.HX - 4), sy * (G.HY - 4), 0)
			render.DrawBox(p, a, c + Vector(-2, -2, 0), c + Vector(2, 2, G.ZBed - 6), bois, bois)
		end
	end
end

 
function B.DessinQueue(ent, cx, cy, ang, gap, alpha)
	local cs = csModel("QueueCS", C.ModelQueue)
	if not cs then return end
	local rad = math.rad(ang)
	local dx, dy = math.cos(rad), math.sin(rad)
	local tip = Vector(cx - dx * (R + gap), cy - dy * (R + gap), ZB + 0.15)
	cs:SetPos(ent:LocalToWorld(tip))
	cs:SetAngles(ent:LocalToWorldAngles(Angle(6, ang, 0)))
	cs:SetupBones()
	if alpha and alpha < 1 then render.SetBlend(alpha) end
	cs:DrawModel()
	if alpha and alpha < 1 then render.SetBlend(1) end
end

local function queueVisible(ent, s)
	 
	local rj = s.rejeu
	if rj then
		local t = RealTime() - (rj.t0 - STROKE)
		if t < STROKE + 0.7 then
			local start = (rj.recul or 0.4) * 9 + 1
			local p = s.pos[0] or s.vis[0]
			if not p then return end
			local org = rj.org or { p[1], p[2] }
			rj.org = org
			local gap
			if t < STROKE then gap = start * (1 - (t / STROKE) ^ 2) else gap = -math.min(2.2, (t - STROKE) * 9) end
			local alpha = t < STROKE + 0.3 and 1 or math.max(0, 1 - (t - STROKE - 0.3) / 0.4)
			if alpha > 0 then B.DessinQueue(ent, org[1], org[2], rj.ang, gap, alpha) end
			return
		end
	end
	if B.QueueLocale and B.QueueLocale(ent) then return end    
	local v = s.vue
	if v and (s.etat == E.VISE or s.etat == E.ATTENTE) and RealTime() - v.t < 1.5 and v.mode ~= 2 then
		local p = s.vis[0]
		if not p then return end
		v.angVis = v.angVis + math.AngleDifference(v.ang, v.angVis) * math.min(1, FrameTime() * 12)
		B.DessinQueue(ent, p[1], p[2], v.angVis, 1 + v.recul * 9, 1)
	end
end

function B.Draw(ent)
	local modeleOk = B.TableOk
	if modeleOk == nil then
		modeleOk = util.IsValidModel(C.ModelTable)
		B.TableOk = modeleOk
	end
	if modeleOk and ent:GetModel() == C.ModelTable then ent:DrawModel() else dessinSecours(ent) end

	local idx = ent:EntIndex()
	local s = B.Cl[idx]
	if not s or s.version ~= ent:GetVersion() then
		if RealTime() > (B.ClAsk and B.ClAsk[idx] or 0) then
			B.ClAsk = B.ClAsk or {}
			B.ClAsk[idx] = RealTime() + 1.5
			net.Start("mrp_billard.Demande")
				net.WriteEntity(ent)
			net.SendToServer()
		end
		if not s then return end
	end

	 
	if EyePos():DistToSqr(ent:GetPos()) > 2600 * 2600 then return end

	avancer(ent, s)
	local cs = csModel("BouleCS", C.ModelBoule)

	 
	local cache = B.CacheBalle
	for n = 0, 15 do
		local p = s.vis[n]
		if p and not s.tombe[n] and not (cache and cache(ent, n)) then
			dessinOmbre(ent, p[1], p[2])
			dessinBoule(ent, cs, n, p[1], p[2], ZB, s.rot[n])
		end
	end

	 
	local bottom = G.ZBed - G.CupDepth + R + 0.15
	for n, tb in pairs(s.tombe) do
		local pk = G.Pockets[tb.k]
		if pk then
			local u = math.Clamp((RealTime() - tb.t) / DROP, 0, 1)
			local x = tb.x + (pk.x - tb.x) * math.min(1, u * 1.6)
			local y = tb.y + (pk.y - tb.y) * math.min(1, u * 1.6)
			local z = ZB + (bottom - ZB) * u * u
			dessinBoule(ent, cs, n, x, y, z, s.rot[n])
		end
	end

	 
	local rang = {}
	for n = 0, 15 do
		local k = s.poches[n]
		local pk = k and G.Pockets[k]
		if pk then
			rang[k] = (rang[k] or 0) + 1
			local slot = CUP[math.min(rang[k], #CUP)]
			dessinBoule(ent, cs, n, pk.x + slot[1], pk.y + slot[2], bottom + slot[3], s.rot[n])
		end
	end

	queueVisible(ent, s)
	if B.DessinLocal then B.DessinLocal(ent, s) end
end

function B.ClInit(ent)
	local mins, maxs = ent:OBBMins(), ent:OBBMaxs()
	ent:SetRenderBounds(mins - Vector(70, 70, 0), maxs + Vector(70, 70, 30))
	local plaque = B.Plaque
	if plaque then plaque(ent) end
end

function B.ClRemove(ent, fullUpdate)
	if fullUpdate then return end
	B.Cl[ent:EntIndex()] = nil
	if B.SortirVisee then B.SortirVisee(ent) end
end

 
if IsValid(B.BouleCS) then B.BouleCS:Remove() end
if IsValid(B.QueueCS) then B.QueueCS:Remove() end
B.BouleCS, B.QueueCS, B.TableOk = nil, nil, nil

