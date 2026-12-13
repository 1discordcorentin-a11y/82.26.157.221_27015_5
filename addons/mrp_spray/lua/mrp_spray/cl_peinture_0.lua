-- oink.industries
-- lua source: addons/mrp_spray/lua/mrp_spray/cl_peinture.lua
















local S = MRP_Spray

local TEXTURES = { "spot1", "spot2", "spot3", "spot4", "seg", "end" }
local SEG, FIN = S.SEG, S.FIN
local PAQUET = 128
local MAX_TACHES = 120000
local DISTANCE_VUE = 3000
local RECONSTRUCTIONS = 8  

local mats = {}
for i, nom in ipairs(TEXTURES) do
	mats[i] = CreateMaterial("mrp_spray_tache_" .. i, "UnlitGeneric", {
		["$basetexture"] = "modernlyrp/spray/" .. nom,
		["$translucent"] = 1,
		["$vertexcolor"] = 1,
		["$vertexalpha"] = 1,
		["$nocull"] = 1,
	})
end

 
 
 
local graffitis = {}
local total = 0
local profondeur = 0
local animations = {}  

local function graffiti(id)
	local g = graffitis[id]
	if not g then
		g = { pts = {}, types = {}, coul = {} }
		graffitis[id] = g
	end
	return g
end

local function etendre(o, p)
	if not o.mins then
		o.mins, o.maxs = Vector(p), Vector(p)
	else
		o.mins.x, o.mins.y, o.mins.z = math.min(o.mins.x, p.x), math.min(o.mins.y, p.y), math.min(o.mins.z, p.z)
		o.maxs.x, o.maxs.y, o.maxs.z = math.max(o.maxs.x, p.x), math.max(o.maxs.y, p.y), math.max(o.maxs.z, p.z)
	end
end

local function boiteTouche(o, pos, r)
	return o.mins and pos.x >= o.mins.x - r and pos.x <= o.maxs.x + r and pos.y >= o.mins.y - r and pos.y <= o.maxs.y + r
		and pos.z >= o.mins.z - r and pos.z <= o.maxs.z + r
end

 
local function lumiere(pos, n)
	local l = render.ComputeLighting(pos + n * 2, n)
	local function f(v) return math.Clamp(math.sqrt(math.max(v, 0)) * 1.15, 0.06, 1) end
	return f(l.x), f(l.y), f(l.z)
end

local function ajouterTache(g, type, pos, n, col, lum, taille, coulure)
	if total >= MAX_TACHES then return end

	local liste = g.types[type]
	if not liste then liste = {} g.types[type] = liste end
	local p = liste[#liste]
	if not p or p.n >= PAQUET then
		p = { q = {}, n = 0, sale = true }
		liste[#liste + 1] = p
	end

	local ang = n:Angle()
	local r, u = ang:Right(), ang:Up()
	local w, h = taille, taille
	if type == SEG then
		w = taille * 0.6
	elseif type ~= FIN then
		local a = math.Rand(0, math.pi * 2)
		local cs, sn = math.cos(a), math.sin(a)
		r, u = r * cs + u * sn, u * cs - r * sn
	end

	profondeur = (profondeur + 1) % 50
	local c = pos + n * (0.12 + profondeur * 0.002)
	local hr, hu = r * (w / 2), u * (h / 2)

	p.n = p.n + 1
	p.q[p.n] = { c - hr + hu, c + hr + hu, c + hr - hu, c - hr - hu,
		col.r * lum[1], col.g * lum[2], col.b * lum[3], pos, coulure }
	p.sale = true
	etendre(p, pos)
	etendre(g, pos)
	total = total + 1
end

 

local function tache(g, pt, pos)
	ajouterTache(g, math.random(4), pos, pt.n, pt.col, pt.lum, pt.taille * math.Rand(0.96, 1.04))
end

 
local function combler(g, a, b)
	local espace = b.taille * 0.18
	local ecart = a.pos:Distance(b.pos)
	if ecart <= espace then return end
	local n = math.min(math.floor(ecart / espace), 20)
	for k = 1, n do tache(g, b, LerpVector(k / (n + 1), a.pos, b.pos)) end
end

local function recevoirPoint()
	local id = net.ReadUInt(16)
	local i = net.ReadUInt(11)
	local pos = net.ReadVector()
	local n = net.ReadNormal()
	local col = S.CouleurDe(net.ReadUInt(4) + 1)
	local taille = S.TAILLES[net.ReadUInt(2) + 1] or S.TAILLES[2]
	local lien = net.ReadBool()

	local g = graffiti(id)
	if g.pts[i] then return end  

	local pt = { pos = pos, n = n, col = col, taille = taille, l = lien }
	pt.lum = { lumiere(pos, n) }
	g.pts[i] = pt

	tache(g, pt, pos)
	local prec = g.pts[i - 1]
	if lien and prec then combler(g, prec, pt) end
	local suiv = g.pts[i + 1]
	if suiv and suiv.l then combler(g, pt, suiv) end
end

net.Receive(S.Net.Points, function()
	for _ = 1, net.ReadUInt(8) do recevoirPoint() end
end)

 

local function recevoirCoulure()
	local id = net.ReadUInt(16)
	local cid = net.ReadUInt(16)
	local pos = net.ReadVector()
	local n = net.ReadNormal()
	local col = S.CouleurDe(net.ReadUInt(4) + 1)
	local graine = net.ReadUInt(31)
	local petit = net.ReadBool()
	local age = net.ReadUInt(8)

	local g = graffiti(id)
	if g.coul[cid] then return end
	g.coul[cid] = true

	local pts, fin = S.CheminCoulure(pos, n, graine, petit)
	if #pts == 0 then return end

	local anim = { g = g, gid = id, id = cid, pts = pts, fin = fin, n = n, col = col, i = 1,
		lum = { lumiere(pos, n) }, debut = CurTime() - age }
	animations[anim] = true
end

net.Receive(S.Net.Coulure, function()
	for _ = 1, net.ReadUInt(8) do recevoirCoulure() end
end)

 
hook.Add("Think", "MRP_Spray.Coulures", function()
	if next(animations) == nil then return end
	local now = CurTime()
	for a in pairs(animations) do
		if graffitis[a.gid] ~= a.g or not a.g.coul[a.id] then
			animations[a] = nil
		else
			local t = now - a.debut
			while a.i <= #a.pts and a.pts[a.i][3] <= t do
				local p = a.pts[a.i]
				ajouterTache(a.g, SEG, p[1], p[2], a.col, a.lum, 1.6, a.id)
				a.i = a.i + 1
			end
			if a.i > #a.pts then
				if a.fin then ajouterTache(a.g, FIN, a.fin, a.n, a.col, a.lum, 1.9, a.id) end
				animations[a] = nil
			end
		end
	end
end)

 

local function detruire(p)
	if p.maillage then p.maillage:Destroy() p.maillage = nil end
end

local function retirerSi(g, types, garder)
	for _, type in ipairs(types) do
		for _, p in ipairs(g.types[type] or {}) do
			local i = 1
			while i <= p.n do
				if not garder(p.q[i]) then
					p.q[i] = p.q[p.n]
					p.q[p.n] = nil
					p.n = p.n - 1
					total = total - 1
					p.sale = true
				else
					i = i + 1
				end
			end
		end
	end
end

local TOUS = { 1, 2, 3, 4, SEG, FIN }
local COULURES = { SEG, FIN }

net.Receive(S.Net.Effacer, function()
	local pos = net.ReadVector()
	local rayon = net.ReadUInt(6)
	local coulsSeules = net.ReadBool()
	local r2 = rayon * rayon

	local parGraffiti = {}
	for _ = 1, net.ReadUInt(8) do
		local id, cid = net.ReadUInt(16), net.ReadUInt(16)
		parGraffiti[id] = parGraffiti[id] or {}
		parGraffiti[id][cid] = true
	end

	for id, cids in pairs(parGraffiti) do
		local g = graffitis[id]
		if g then
			for cid in pairs(cids) do g.coul[cid] = nil end
			retirerSi(g, COULURES, function(q) return not (q[9] and cids[q[9]]) end)
		end
	end

	if coulsSeules then return end

	for _, g in pairs(graffitis) do
		if boiteTouche(g, pos, rayon) then
			for _, type in ipairs(TOUS) do
				for _, p in ipairs(g.types[type] or {}) do
					if boiteTouche(p, pos, rayon) then
						local i = 1
						while i <= p.n do
							if p.q[i][8]:DistToSqr(pos) <= r2 then
								p.q[i] = p.q[p.n]
								p.q[p.n] = nil
								p.n = p.n - 1
								total = total - 1
								p.sale = true
							else
								i = i + 1
							end
						end
					end
				end
			end
		end
	end
end)

local function retirerGraffiti(id)
	local g = graffitis[id]
	if not g then return end
	for _, liste in pairs(g.types) do
		for _, p in ipairs(liste) do
			detruire(p)
			total = total - p.n
		end
	end
	g.coul = {}
	graffitis[id] = nil
end

net.Receive(S.Net.Retirer, function()
	for _ = 1, net.ReadUInt(8) do retirerGraffiti(net.ReadUInt(16)) end
end)

local function vider()
	for id in pairs(graffitis) do retirerGraffiti(id) end
	graffitis, animations, total = {}, {}, 0
end

net.Receive(S.Net.Vider, vider)
hook.Add("PostCleanupMap", "MRP_Spray.Vider", vider)

 

local UV = { { 0, 0 }, { 1, 0 }, { 1, 1 }, { 0, 1 } }

local function construire(p, mat)
	detruire(p)
	p.sale = false
	if p.n == 0 then return end

	p.maillage = Mesh(mat)
	mesh.Begin(p.maillage, MATERIAL_QUADS, p.n)
	for i = 1, p.n do
		local q = p.q[i]
		for v = 1, 4 do
			mesh.Position(q[v])
			mesh.TexCoord(0, UV[v][1], UV[v][2])
			mesh.Color(q[5], q[6], q[7], 255)
			mesh.AdvanceVertex()
		end
	end
	mesh.End()
end

local visibles = {}

hook.Add("PreDrawTranslucentRenderables", "MRP_Spray.Dessin", function(_, ciel, ciel3d)
	if ciel or ciel3d or total <= 0 then return end

	local oeil = EyePos()
	local d2 = DISTANCE_VUE * DISTANCE_VUE
	local nv = 0
	for _, g in pairs(graffitis) do
		if g.mins then
			local centre = (g.mins + g.maxs) * 0.5
			local demi = (g.maxs - g.mins):Length() * 0.5
			if centre:DistToSqr(oeil) <= (DISTANCE_VUE + demi) ^ 2 or demi * demi > d2 then
				nv = nv + 1
				visibles[nv] = g
			end
		end
	end
	for k = nv + 1, #visibles do visibles[k] = nil end
	if nv == 0 then return end

	local budget = RECONSTRUCTIONS
	for type = 1, #mats do
		local mat = mats[type]
		render.SetMaterial(mat)
		for k = 1, nv do
			local liste = visibles[k].types[type]
			if liste then
				for _, p in ipairs(liste) do
					if p.sale and budget > 0 then
						construire(p, mat)
						budget = budget - 1
					end
					if p.maillage and p.n > 0 then p.maillage:Draw() end
				end
			end
		end
	end
end)

 
function S.EtatClient()
	return table.Count(graffitis), total
end

