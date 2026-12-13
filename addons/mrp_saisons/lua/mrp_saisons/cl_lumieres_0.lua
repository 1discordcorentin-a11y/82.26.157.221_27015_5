-- oink.industries
-- lua source: addons/mrp_saisons/lua/mrp_saisons/cl_lumieres.lua


































local S = MRP_Saisons

local GLOW = Material("sprites/light_glow02_add")

local MAT_UNI = CreateMaterial("mrp_saisons_guirlande_uni", "UnlitGeneric", {
	["$basetexture"] = "color/white", ["$vertexcolor"] = 1, ["$model"] = 0,
})

local MAT_NEEDLES = CreateMaterial("mrp_saisons_guirlande_aiguilles", "UnlitGeneric", {
	["$basetexture"] = "models/mrp_saisons/noel/v2/aiguilles", ["$vertexcolor"] = 1, ["$alphatest"] = 1,
	["$alphatestreference"] = 0.5, ["$allowalphatocoverage"] = 1, ["$nocull"] = 1,
})

 
local MAT_SNOW = CreateMaterial("mrp_saisons_congere", "UnlitGeneric", {
	["$basetexture"] = "color/white", ["$vertexcolor"] = 1, ["$model"] = 0, ["$nocull"] = 1,
})

local function needlesOk()
	if S.NeedlesOk == nil then
		local tex = MAT_NEEDLES:GetTexture("$basetexture")
		S.NeedlesOk = tex ~= nil and not tex:IsError()
	end

	return S.NeedlesOk
end

S.Strands = S.Strands or {}

local function freeMeshes(st)
	if st.mesh then st.mesh:Destroy() end
	if st.meshN then st.meshN:Destroy() end
	if st.meshE then st.meshE:Destroy() end
	if st.meshS then st.meshS:Destroy() end
	st.mesh, st.meshN, st.meshE, st.meshS, st.built = nil, nil, nil, nil, nil
end







local BUILD_BUDGET = 0.001    
local buildCo, buildSt, buildEnd = nil, nil, 0

local function pause()
	if buildCo and SysTime() > buildEnd and coroutine.running() == buildCo then coroutine.yield() end
end

local function vec(t) return Vector(tonumber(t and t[1]) or 0, tonumber(t and t[2]) or 0, tonumber(t and t[3]) or 0) end

 
local function catenary(a, b, t, sag)
	local p = LerpVector(t, a, b)

	p.z = p.z - sag * 4 * t * (1 - t)

	return p
end

 
local function resample(path, gap)
	local out = { path[1] }
	local carry = 0

	for i = 1, #path - 1 do
		local a, b = path[i], path[i + 1]
		local seg = a:Distance(b)
		local d = gap - carry

		while d <= seg do
			out[#out + 1] = LerpVector(d / seg, a, b)
			d = d + gap
		end

		carry = seg - (d - gap)
	end

	return out
end

 
local function subdivide(path, step)
	local out = { path[1] }

	for i = 1, #path - 1 do
		local a, b = path[i], path[i + 1]
		local n = math.max(1, math.ceil(a:Distance(b) / step))

		for k = 1, n do out[#out + 1] = LerpVector(k / n, a, b) end
	end

	return out
end

local function rgbOf(st, i)
	if st.palette then
		local m = st.palette[(i % #st.palette) + 1]
		return m[1], m[2], m[3]
	end

	local spec = S.ColorByValue[st.color]

	if spec and spec.rgb then return spec.rgb[1], spec.rgb[2], spec.rgb[3] end

	local m = S.Multi[(i % #S.Multi) + 1]

	return m[1], m[2], m[3]
end

 
 
 



















local PITCH = 46    
local MOTIFS = { "flocon", "etoile", "sucre_orge", "sapin" }
local CANE = { { 235, 28, 36 }, { 255, 248, 240 } }

 
local function poleRadius(radii, z) return S.PoleRadius(radii, z) end

 
 
local function helix(base, fwd, left, up, z0, z1, pitch, radiusAt)
	local pts = {}
	local turns = (z1 - z0) / math.max(pitch, 1)
	local n = math.Clamp(math.ceil(turns * 20), 8, 400)

	for i = 0, n do
		local u = i / n
		local z = z0 + (z1 - z0) * u
		local a = u * turns * math.pi * 2
		local r = radiusAt(z)

		pts[i + 1] = base + up * z + fwd * (math.cos(a) * r) + left * (math.sin(a) * r)
	end

	return pts
end

 
local function rot(x, y, a)
	local c, s = math.cos(a), math.sin(a)
	return x * c - y * s, x * s + y * c
end

local function starPoly(cx, cy, r1, r2, n)
	local pts = {}

	for i = 0, n * 2 do
		local a = math.pi / 2 + i * math.pi / n
		local r = (i % 2 == 0) and r1 or r2
		pts[i + 1] = { cx + math.cos(a) * r, cy + math.sin(a) * r }
	end

	return pts
end

local TREE = {
	{ 0, 1 }, { 0.36, 0.42 }, { 0.17, 0.44 }, { 0.6, -0.2 }, { 0.3, -0.17 }, { 0.82, -0.78 }, { 0.12, -0.78 },
	{ 0.12, -1 }, { -0.12, -1 }, { -0.12, -0.78 }, { -0.82, -0.78 }, { -0.3, -0.17 }, { -0.6, -0.2 },
	{ -0.17, 0.44 }, { -0.36, 0.42 }, { 0, 1 },
}

local SHAPES = {}

function SHAPES.flocon()
	local hex = {}

	for k = 0, 6 do
		local a = math.pi / 2 + k * math.pi / 3
		hex[k + 1] = { math.cos(a) * 0.2, math.sin(a) * 0.2 }
	end

	local paths = { hex }

	for k = 0, 5 do
		local a = math.pi / 2 + k * math.pi / 3
		local dx, dy = math.cos(a), math.sin(a)
		local jx, jy = dx * 0.58, dy * 0.58
		local l1x, l1y = rot(dx, dy, 0.75)
		local l2x, l2y = rot(dx, dy, -0.75)

		paths[#paths + 1] = { { dx * 0.2, dy * 0.2 }, { dx, dy } }
		paths[#paths + 1] = { { jx + l1x * 0.28, jy + l1y * 0.28 }, { jx, jy }, { jx + l2x * 0.28, jy + l2y * 0.28 } }
	end

	return paths
end

function SHAPES.etoile()
	return { starPoly(0, 0, 1, 0.42, 5), starPoly(0, 0, 0.48, 0.2, 5) }
end

function SHAPES.sucre_orge()
	local p = { { 0.2, -1 }, { 0.2, 0.3 } }

	for i = 1, 10 do
		local a = i / 10 * math.pi
		p[#p + 1] = { -0.17 + math.cos(a) * 0.37, 0.3 + math.sin(a) * 0.37 }
	end

	p[#p + 1] = { -0.54, 0.12 }

	return { p }
end

function SHAPES.sapin() return { TREE } end

 
local function pathStrand(o)
	local bulbs = {}
	local mn, mx

	for _, path in ipairs(o.paths) do
		for _, p in ipairs(resample(path, o.gap)) do bulbs[#bulbs + 1] = p end

		for _, p in ipairs(path) do
			if mn then
				mn.x, mn.y, mn.z = math.min(mn.x, p.x), math.min(mn.y, p.y), math.min(mn.z, p.z)
				mx.x, mx.y, mx.z = math.max(mx.x, p.x), math.max(mx.y, p.y), math.max(mx.z, p.z)
			else
				mn, mx = Vector(p), Vector(p)
			end
		end
	end

	if not mn or #bulbs == 0 then return nil end

	o.bulbs = bulbs
	o.center = (mn + mx) * 0.5
	o.radius = (mx - mn):Length() * 0.5 + 16
	o.auto = true

	return o
end

local function push(out, st)
	if st then out[#out + 1] = st end
end

local function motifStrands(out, motif, row, fete, base, fwd, left, up, poleR, key)
	local R = row.motif_taille
	local shape = SHAPES[motif]()
	local minX = math.huge

	for _, path in ipairs(shape) do
		for _, q in ipairs(path) do minX = math.min(minX, q[1]) end
	end

	 
	local origin = base + up * row.motif_haut + left * (poleR + 3 - minX * R)

	local function place(path2d)
		local pts = {}
		for i, q in ipairs(path2d) do pts[i] = origin + left * (q[1] * R) + up * (q[2] * R) end
		return pts
	end

	local paths = {}
	for i, path in ipairs(shape) do paths[i] = place(path) end

	local k = R / 46
	local cane = motif == "sucre_orge"

	push(out, pathStrand({
		fete = fete, style = "cordon", color = row.motif_couleur, anim = row.anim,
		palette = cane and CANE or nil, size = (cane and 5 or 2.2) * k, glowSize = 1.8 * k,
		paths = paths, gap = math.max(12, R * 0.36), planeN = fwd,
		sig = table.concat({ "M", key, motif, row.motif_couleur, R, row.motif_haut }, "|"),
	}))

	 
	if motif == "sapin" then
		local accent = row.motif_couleur == "or" and "blanc_chaud" or "or"

		push(out, pathStrand({
			fete = fete, style = "cordon", color = accent, anim = "fixe", size = 2.2 * k, glowSize = 2.4 * k,
			paths = { place(starPoly(0, 1.14, 0.2, 0.085, 5)) }, gap = math.max(6, R * 0.12), planeN = fwd,
			sig = table.concat({ "E", key, accent, R, row.motif_haut }, "|"),
		}))
	end
end

local function lampStrands(out)
	if not S.LampsOn() then return end

	local rows = S.LampRows()
	local fete = S.LampFete()
	local radiiBy = S.Data.lr or {}

	for _, l in ipairs(S.Data.lampes or {}) do
		local row = rows[l.m]

		if row then
			local base, a = vec(l.p), S.Ang(l.a)
			local fwd, left, up = a:Forward(), -a:Right(), a:Up()
			local radii = radiiBy[l.m]
			local key = tostring(base) .. "|" .. math.Round(a.y)

			if row.guirlande ~= "aucune" and row.haut - row.bas >= 10 then
				local extra = row.guirlande == "sapin" and 2.5 or 1
				local path = helix(base, fwd, left, up, row.bas, row.haut, PITCH, function(z) return poleRadius(radii, z) + extra end)
				local bows

				if row.guirlande == "sapin" then
					bows = {
						{ base + up * (row.haut + 2) + left * (poleRadius(radii, row.haut) + 2), left },
						{ base + up * (row.bas - 2) + left * (poleRadius(radii, row.bas) + 2), left },
					}
				end

				push(out, pathStrand({
					fete = fete, style = row.guirlande, color = row.couleur, anim = row.anim, size = 1.3,
					paths = { path }, gap = 18, bows = bows,
					sig = table.concat({ "L", key, row.guirlande, row.couleur, row.bas, row.haut }, "|"),
				}))
			end

			local motif = row.motif
			 
			if motif == "hasard" then motif = MOTIFS[math.floor(S.LampHash(base) / 16) % #MOTIFS + 1] end

			if SHAPES[motif] then
				motifStrands(out, motif, row, fete, base, fwd, left, up, poleRadius(radii, row.motif_haut), key)
			end
		end
	end
end








local trClear = { mask = MASK_SOLID_BRUSHONLY, start = Vector(), endpos = Vector() }

local function clearLine(a, b)
	trClear.start:Set(a)
	trClear.endpos:Set(b)
	local tr = util.TraceLine(trClear)

	return not tr.Hit and not tr.StartSolid
end

 
local function decoratedLamps()
	local rows = S.LampRows()
	local lamps = {}

	for _, l in ipairs(S.Data.lampes or {}) do
		local row = rows[l.m]

		if row then
			local a = S.Ang(l.a)
			lamps[#lamps + 1] = { p = vec(l.p), fwd = a:Forward(), left = -a:Right(), up = a:Up(), row = row, m = l.m }
		end
	end

	return lamps
end

 
local function nextLamp(A, lamps, maxD)
	local best, bestD

	for _, B in ipairs(lamps) do
		if B ~= A then
			local d = B.p - A.p
			local dz = d.z
			d.z = 0
			local len = d:Length()

			if len > 60 and len <= maxD and math.abs(dz) < len * 0.25 then
				local dir = d / len

				if dir:Dot(A.fwd) > 0.9 and A.left:Dot(B.left) > 0.8 and (not bestD or len < bestD) then
					best, bestD = B, len
				end
			end
		end
	end

	return best
end

local function betweenStrands(out)
	if not S.LampsOn() then return end

	local fete = S.LampFete()
	local radiiBy = S.Data.lr or {}
	local lamps = decoratedLamps()

	for _, A in ipairs(lamps) do
		local row = A.row

		if row.entre ~= "aucune" and row.entre_max > 0 then
			local best = nextLamp(A, lamps, row.entre_max)

			if best then
				local B = best
				local dir = B.p - A.p
				dir.z = 0
				dir:Normalize()

				local pa = A.p + A.up * row.haut + dir * (poleRadius(radiiBy[A.m], row.haut) + 2)
				local hb = B.row.haut
				local pb = B.p + B.up * hb - dir * (poleRadius(radiiBy[B.m], hb) + 2)
				local len = pa:Distance(pb)
				local sag = math.min(len * S.GarlandSag(), 60)

				 
				local libre = S.GarlandClear()

				if libre > 0 then
					local m0 = (pa + pb) * 0.5
					trClear.start:Set(m0)
					trClear.endpos:Set(m0 - Vector(0, 0, 2000))
					local g = util.TraceLine(trClear)

					if g.Hit and not g.StartSolid then sag = math.max(0, math.min(sag, m0.z - g.HitPos.z - libre)) end
				end

				local mid = catenary(pa, pb, 0.5, sag)

				if clearLine(pa, mid) and clearLine(mid, pb) then
					local gap = row.entre == "sapin" and 26 or 22
					local n = math.max(1, math.floor(len / gap))
					local bulbs = {}

					for i = 0, n do bulbs[#bulbs + 1] = catenary(pa, pb, i / n, sag) end

					local st = {
						fete = fete, color = row.couleur, anim = row.anim, size = 1.3, style = row.entre,
						a = pa, b = pb, sag = sag, gap = gap, len = len,
						 
						bowA = row.guirlande ~= "sapin", bowB = B.row.guirlande ~= "sapin",
						bulbs = bulbs, auto = true,
						center = (pa + pb) * 0.5 - Vector(0, 0, sag * 0.5),
						radius = len * 0.5 + sag + 24,
					}

					st.sig = table.concat({ "G", tostring(pa), tostring(pb), sag, gap, row.entre, row.couleur, row.anim,
						tostring(st.bowA), tostring(st.bowB) }, "|")

					push(out, st)
				end
			end
		end
	end
end





local function facadeStrands(out)
	for _, g in ipairs(S.FacadeGarlands or {}) do
		for _, seg in ipairs(g) do
			local pa, pb = seg[1], seg[2]
			local len = pa:Distance(pb)

			if len > 8 then
				local sag = math.Clamp(len * 0.12, 6, 30)
				local gap = g.style == "sapin" and 20 or 16
				local n = math.max(1, math.floor(len / gap))
				local bulbs = {}

				for i = 0, n do bulbs[#bulbs + 1] = catenary(pa, pb, i / n, sag) end

				local st = {
					fete = g.fete, color = g.color, anim = "scintille", size = 1.3, style = g.style,
					a = pa, b = pb, sag = sag, gap = gap, len = len, bowA = seg[3], bowB = seg[4],
					bulbs = bulbs, auto = true,
					center = (pa + pb) * 0.5 - Vector(0, 0, sag * 0.5),
					radius = len * 0.5 + sag + 24,
				}

				st.sig = table.concat({ "F", tostring(pa), tostring(pb), sag, gap, g.style, g.color,
					tostring(seg[3]), tostring(seg[4]) }, "|")

				push(out, st)
			end
		end
	end
end










local CONGERE_MAX = 1700

local function snowBankStrands(out)
	if not S.SnowBanksOn() then return end

	local lamps = decoratedLamps()
	local links, into, from = {}, {}, {}

	for _, A in ipairs(lamps) do
		local B = nextLamp(A, lamps, CONGERE_MAX)

		if B then
			links[#links + 1] = { A, B }
			into[B], from[A] = true, true
		end
	end

	for _, l in ipairs(links) do
		local A, B = l[1], l[2]
		 
		local st = {
			style = "congere", snow = true, a = A.p, b = B.p, left = A.left,
			contA = into[A] == true, contB = from[B] == true,
			bulbs = {}, auto = true,
			center = (A.p + B.p) * 0.5, radius = A.p:Distance(B.p) * 0.5 + 200,
		}

		st.sig = table.concat({ "C", tostring(A.p), tostring(B.p), tostring(st.contA), tostring(st.contB) }, "|")

		push(out, st)
	end
end








local MODEL_LIGHTS = {}
local MODEL_LIGHT_COLOR = { [0] = "blanc_chaud", [1] = "blanc_froid", [2] = "or" }

MODEL_LIGHTS[S.WreathModel] = function()
	local pts = {}

	for k = 0, 19 do
		local a = 2 * math.pi * (k + 0.25) / 20
		local r = 20 + ((k % 2 == 1) and 4.6 or -4.2)
		pts[#pts + 1] = Vector(6.4, math.cos(a) * r, math.sin(a) * r)
	end

	return pts, 0.85
end

MODEL_LIGHTS[S.PlazaTreeModel] = function()
	local K, SLIM = 4.4, 0.86
	local Z0, Z1 = 14 * K, 88 * K
	local function R(z)
		local t = math.Clamp((z - Z0) / (Z1 - Z0), 0, 1)
		return (2 + 30 * (1 - t) ^ 1.02) * K * SLIM
	end

	local pts, prev = {}, nil
	local N, turns, gap, acc = 1200, 9, 5.5 * K * 0.72, 0

	for i = 0, N do
		local t = i / N
		local z = Z0 + 3 * K + (Z1 - Z0 - 7 * K) * t
		local a = 2 * math.pi * turns * t
		local r = R(z) * 0.93
		local p = Vector(math.cos(a) * r, math.sin(a) * r, z)

		if prev then
			acc = acc + p:Distance(prev)

			if acc >= gap then
				acc = 0
				local o = Vector(p.x, p.y, 0)
				o:Normalize()
				pts[#pts + 1] = p + o * (0.45 * K + 1.5) - Vector(0, 0, 0.35 * K)
			end
		end

		prev = p
	end

	return pts, 1.5
end

local lightCache = {}

local function modelLights(d, out)
	local m = d.m
	local gen = MODEL_LIGHTS[m]

	 
	if not gen or not S.HasModel(m) then return end

	local c = lightCache[m]
	if not c then
		local pts, glow = gen()
		c = { pts = pts, glow = glow }
		lightCache[m] = c
	end

	local sc = math.Clamp(tonumber(d.s) or 1, 0.05, 30)
	local p, a = vec(d.p), S.Ang(d.a)
	local bulbs = {}

	for i, q in ipairs(c.pts) do bulbs[i] = LocalToWorld(q * sc, angle_zero, p, a) end

	local mn, mx = S.ModelBounds(m)
	local center = LocalToWorld((mn + mx) * 0.5 * sc, angle_zero, p, a)

	push(out, {
		fete = d.f, style = "halo", glass = true, color = MODEL_LIGHT_COLOR[tonumber(d.k) or 0] or "blanc_chaud",
		anim = "scintille", size = c.glow * sc, bulbs = bulbs, haloEvery = #bulbs > 60 and 2 or 1,
		center = center, radius = (mx - mn):Length() * 0.5 * sc + 16, auto = true, decor = true,
	})
end

 
local function decorStrands(out)
	for _, list in ipairs({ S.Data.decor or {}, S.AutoDecor or {} }) do
		for _, d in ipairs(list) do
			 
			local m, shownS
			if isstring(d.m) then m, shownS = S.ShownModel(d.m, d.s) end
			local lit = m and S.DecorLit(m)

			if m then modelLights(d, out) end

			if lit and lit.guirlande and not lit.relever then
				local sc = math.Clamp(shownS, 0.05, 30)
				local mn, mx = S.ModelBounds(m)
				local top = mx.z

				 
				if lit.etoile and lit.etoile_haut > 0 then top = math.min(top, lit.etoile_haut - lit.etoile_taille * 0.6) end

				local H = top - mn.z

				if H > 8 then
					local p, a = vec(d.p), S.Ang(d.a)
					local fwd, left, up = a:Forward(), -a:Right(), a:Up()
					local Rb = math.min(mx.x - mn.x, mx.y - mn.y) * 0.5 * 0.9
					local axis = p + (fwd * ((mn.x + mx.x) * 0.5) + left * ((mn.y + mx.y) * 0.5)) * sc
					local zb, zt = mn.z + H * 0.14, mn.z + H * 0.88
					local path = helix(axis, fwd, left, up, zb * sc, zt * sc, (zt - zb) * sc / 6, function(z)
						local u = math.Clamp((z / sc - zb) / (top - zb), 0, 1)
						return (Rb * (1 - u) ^ 0.85 + 3) * sc
					end)

					push(out, pathStrand({
						fete = d.f, style = "ampoules", color = lit.guirlande, anim = "scintille", size = 1.2 * sc,
						paths = { path }, gap = 12 * sc, decor = true,
						sig = table.concat({ "T", tostring(p), math.Round(a.y), sc, m, lit.guirlande }, "|"),
					}))
				end
			end
		end
	end
end

 
 
local TREE_PERLES = 70










local NB, NS = 10, 12
local BARK = { "bark", "trunk", "tronc", "ecorce", "wood", "stump", "root" }
S.TreeSilhouettes = S.TreeSilhouettes or {}

local function isBark(mat)
	mat = string.lower(mat or "")
	for _, w in ipairs(BARK) do
		if string.find(mat, w, 1, true) then return true end
	end
	return false
end

local function readShape(m)
	local ok, meshes = pcall(util.GetModelMeshes, m, 0)
	if not ok or not istable(meshes) or #meshes == 0 then return false end

	local leaf, all = {}, {}

	for _, ms in ipairs(meshes) do
		local verts = istable(ms.verticies) and ms.verticies or ms.triangles
		local into = isBark(ms.material) and all or leaf

		if istable(verts) then
			for _, v in ipairs(verts) do
				if v.pos then into[#into + 1] = v.pos all[#all + 1] = v.pos end
			end
		end
	end

	if #leaf < 60 then leaf = all end
	if #leaf < 60 then return false end

	 
	local stride = math.max(1, math.floor(#leaf / 9000))
	local mn, mx = Vector(math.huge, math.huge, math.huge), Vector(-math.huge, -math.huge, -math.huge)

	for i = 1, #leaf, stride do
		local q = leaf[i]
		mn.x, mn.y, mn.z = math.min(mn.x, q.x), math.min(mn.y, q.y), math.min(mn.z, q.z)
		mx.x, mx.y, mx.z = math.max(mx.x, q.x), math.max(mx.y, q.y), math.max(mx.z, q.z)
	end

	local H = mx.z - mn.z
	if H < 20 then return false end

	local cx, cy = (mn.x + mx.x) * 0.5, (mn.y + mx.y) * 0.5
	local bins = {}
	for i = 1, NB * NS do bins[i] = {} end

	for i = 1, #leaf, stride do
		local q = leaf[i]
		local dx, dy = q.x - cx, q.y - cy
		local b = math.Clamp(math.floor((q.z - mn.z) / H * NB), 0, NB - 1)
		local sct = math.floor(((math.atan2(dy, dx) / (2 * math.pi)) % 1) * NS) % NS
		local list = bins[b * NS + sct + 1]
		list[#list + 1] = math.sqrt(dx * dx + dy * dy)
	end

	local r = {}

	for i = 1, NB * NS do
		local list = bins[i]

		if #list >= 3 then
			table.sort(list)
			r[i] = list[math.max(1, math.ceil(#list * 0.8))]
		else
			r[i] = 0
		end
	end

	 
	local rmn, rmx = S.ModelBounds(m)
	local cand = {
		{ mn.x, mx.x, mn.y, mx.y }, { -mx.y, -mn.y, mn.x, mx.x }, { -mx.x, -mn.x, -mx.y, -mn.y }, { mn.y, mx.y, -mx.x, -mn.x },
	}
	local turn, bestErr

	for k, c in ipairs(cand) do
		local err = math.abs(c[1] - rmn.x) + math.abs(c[2] - rmx.x) + math.abs(c[3] - rmn.y) + math.abs(c[4] - rmx.y)
		if not bestErr or err < bestErr * 0.85 then turn, bestErr = k - 1, err end
	end

	return { r = r, z0 = mn.z, H = H, cx = cx, cy = cy, turn = turn }
end







local shapeQueue = {}

local function treeShape(m)
	local c = S.TreeSilhouettes[m]

	if c == nil then
		if not shapeQueue[m] then
			shapeQueue[m] = true
			shapeQueue[#shapeQueue + 1] = m
		end

		if not timer.Exists("MRP_Saisons.Silhouettes") then
			timer.Create("MRP_Saisons.Silhouettes", 0.3, 0, function()
				local mq = table.remove(shapeQueue, 1)

				if mq then
					shapeQueue[mq] = nil

					if S.TreeSilhouettes[mq] == nil then
						local ok, sh = pcall(readShape, mq)
						S.TreeSilhouettes[mq] = ok and sh or false
						if not ok then ErrorNoHalt("[mrp_saisons] silhouette de " .. mq .. " : " .. tostring(sh) .. "\n") end
					end
				else
					timer.Remove("MRP_Saisons.Silhouettes")
					if S.RebuildLights then S.RebuildLights() end
				end
			end)
		end

		return nil
	end

	return c or nil
end

 
local function shapeRadius(sh, b, a)
	local f = ((a / (2 * math.pi)) % 1) * NS - 0.5
	local s0 = math.floor(f) % NS
	local s1 = (s0 + 1) % NS
	local w = f - math.floor(f)
	local r0, r1 = sh.r[b * NS + s0 + 1], sh.r[b * NS + s1 + 1]

	if r0 <= 0 then return r1 end
	if r1 <= 0 then return r0 end

	return r0 + (r1 - r0) * w
end

 
 
 
local function shapeBeads(sh, n, seed)
	local weights, total = {}, 0

	for b = 0, NB - 1 do
		local sum = 0
		for k = 0, NS - 1 do sum = sum + sh.r[b * NS + k + 1] end
		 
		local w = sum / NS
		if b == 0 then w = w * 0.4 end
		weights[b] = w
		total = total + w
	end

	if total <= 0 then return {} end

	local pts = {}
	local rot = sh.turn * math.pi / 2
	local cr, sr = math.cos(rot), math.sin(rot)

	for i = 1, n do
		local u = (i - 0.5) / n * total
		local b, acc = NB - 1, 0

		for k = 0, NB - 1 do
			if acc + weights[k] >= u then b = k break end
			acc = acc + weights[k]
		end

		local inBand = weights[b] > 0 and (u - acc) / weights[b] or 0.5
		local z = sh.z0 + (b + inBand) / NB * sh.H
		local a = i * 2.39996 + seed
		local r = shapeRadius(sh, b, a)

		if r > 4 then
			local x, y = sh.cx + math.cos(a) * r * 0.97, sh.cy + math.sin(a) * r * 0.97
			pts[#pts + 1] = Vector(x * cr - y * sr, x * sr + y * cr, z)
		end
	end

	return pts
end








local function treeStrands(out)
	if not S.LampsOn() then return end

	local rows = S.TreeRows()
	local fete = S.LampFete()
	local up = Vector(0, 0, 1)

	for _, t in ipairs(S.Data.arbres or {}) do
		local row = rows[t.m]
		local mn, mx

		if row then mn, mx = S.ModelBounds(t.m) end

		if row and mx.z - mn.z > 40 then
			local p, a = vec(t.p), S.Ang(t.a)
			local sh = treeShape(t.m)
			local st

			if sh then
				local bulbs = {}
				local cmn, cmx

				for _, q in ipairs(shapeBeads(sh, TREE_PERLES, S.LampHash(p) % 360)) do
					local w = LocalToWorld(q, angle_zero, p, a)
					bulbs[#bulbs + 1] = w

					if cmn then
						cmn.x, cmn.y, cmn.z = math.min(cmn.x, w.x), math.min(cmn.y, w.y), math.min(cmn.z, w.z)
						cmx.x, cmx.y, cmx.z = math.max(cmx.x, w.x), math.max(cmx.y, w.y), math.max(cmx.z, w.z)
					else
						cmn, cmx = Vector(w), Vector(w)
					end
				end

				if #bulbs >= 8 then
					 
					local axis = LocalToWorld(Vector(0, 0, sh.z0 + sh.H * 0.5), angle_zero, p, a)
					local cxy = (cmn + cmx) * 0.5

					st = {
						fete = fete, style = "perles", color = row.couleur, anim = row.anim, size = 1.5, glowSize = 1.25,
						paths = {}, bulbs = bulbs, haloEvery = 2, auto = true,
						center = Vector(cxy.x, cxy.y, axis.z), radius = (cmx - cmn):Length() * 0.5 + 16,
						sig = table.concat({ "A2", tostring(p), t.m, row.couleur, row.anim }, "|"),
					}
				end
			end

			if not st then
				local H = mx.z - mn.z
				local yaw = Angle(0, a.y, 0)
				local fwd, left = yaw:Forward(), -yaw:Right()
				local W = math.min(mx.x - mn.x, mx.y - mn.y) * 0.5
				local axis = p + fwd * ((mn.x + mx.x) * 0.5) + left * ((mn.y + mx.y) * 0.5)
				local path

				if row.forme == "cone" then
					local zb, zt = mn.z + H * 0.18, mn.z + H * 0.9
					local R0 = W * 0.85

					path = helix(axis, fwd, left, up, zb, zt, (zt - zb) / 7, function(z)
						local u = math.Clamp((z - zb) / (mx.z - zb), 0, 1)
						return R0 * (1 - u) ^ 0.9 + 4
					end)
				else
					local zc, hz = mn.z + H * 0.675, H * 0.325
					local R0 = W * 0.85

					path = helix(axis, fwd, left, up, zc - hz * 0.8, zc + hz * 0.85, hz * 1.65 / 6, function(z)
						local v = (z - zc) / hz
						return R0 * math.sqrt(math.max(0, 1 - v * v)) + 3
					end)
				end

				local len = 0
				for i = 2, #path do len = len + path[i]:Distance(path[i - 1]) end

				st = pathStrand({
					fete = fete, style = "perles", color = row.couleur, anim = row.anim, size = 1.5, glowSize = 1.25,
					paths = { path }, gap = math.max(14, len / TREE_PERLES), haloEvery = 2,
					sig = table.concat({ "A", tostring(p), t.m, row.forme, row.couleur, row.anim }, "|"),
				})
			end

			push(out, st)
		end
	end
end

 
local function adopt(st, old)
	local prev = st.sig and old[st.sig]
	if not prev then return end

	st.mesh, st.meshN, st.meshE, st.meshS, st.built, st.glowAt = prev.mesh, prev.meshN, prev.meshE, prev.meshS, prev.built, prev.glowAt
	st.light0, st.tint = prev.light0, prev.tint
	old[st.sig] = nil
end

function S.RebuildLights()
	 
	buildCo, buildSt = nil, nil

	local lights, byId, linked, linkedFrom = {}, {}, {}, {}

	for _, l in ipairs(S.Data.lum or {}) do
		local id = tostring(l.id)
		local o = {
			id = id, fete = l.f, pos = vec(l.p), lien = l.l and tostring(l.l) or nil,
			color = S.ColorByValue[l.c] and l.c or "blanc_chaud",
			anim = l.an or "scintille",
			style = (S.StyleByValue and S.StyleByValue[l.st]) and l.st or "ampoules",
			sag = math.Clamp(tonumber(l.m) or 30, 0, 300),
			gap = math.Clamp(tonumber(l.e) or 20, 6, 200),
			size = math.Clamp(tonumber(l.t) or 1.5, 0.3, 6),
		}

		lights[#lights + 1] = o
		byId[id] = o
	end

	for _, o in ipairs(lights) do
		if o.lien and byId[o.lien] then
			linked[o.id] = true
			linked[o.lien] = true
			linkedFrom[o.lien] = true
		end
	end

	 
	local old = {}
	for _, st in ipairs(S.Strands) do
		if st.sig then old[st.sig] = st end
	end

	local strands = {}

	for _, o in ipairs(lights) do
		local other = o.lien and byId[o.lien]

		if other then
			local a, b = o.pos, other.pos
			local len = a:Distance(b)
			local n = math.max(1, math.floor(len / o.gap))
			local bulbs = {}

			for i = 0, n do bulbs[#bulbs + 1] = catenary(a, b, i / n, o.sag) end

			local st = {
				fete = o.fete, color = o.color, anim = o.anim, size = o.size, style = o.style,
				a = a, b = b, sag = o.sag, gap = o.gap, len = len,
				 
				bowA = not linkedFrom[o.id], bowB = not (other.lien and byId[other.lien]),
				bulbs = bulbs,
				center = (a + b) * 0.5 - Vector(0, 0, o.sag * 0.5),
				radius = len * 0.5 + o.sag + 24,
			}

			st.sig = table.concat({ tostring(a), tostring(b), o.sag, o.gap, o.size, o.style, o.color,
				tostring(st.bowA), tostring(st.bowB) }, "|")

			adopt(st, old)

			strands[#strands + 1] = st
		elseif not linked[o.id] then
			strands[#strands + 1] = {
				fete = o.fete, color = o.color, anim = o.anim, size = o.size * 1.6, style = "halo",
				bulbs = { o.pos }, center = o.pos, radius = 16, single = true,
			}
		end
	end

	 
	 
	local auto = {}
	local ok, err = pcall(function()
		lampStrands(auto)
		betweenStrands(auto)
		facadeStrands(auto)
		snowBankStrands(auto)
		decorStrands(auto)
		treeStrands(auto)
	end)

	if not ok then ErrorNoHalt("[mrp_saisons] illuminations : " .. tostring(err) .. "\n") end

	for _, st in ipairs(auto) do
		adopt(st, old)
		strands[#strands + 1] = st
	end

	 
	for _, st in pairs(old) do freeMeshes(st) end

	S.Strands = strands
end

 
 
 

local AX = {
	Vector(1, 0, 0), Vector(-1, 0, 0), Vector(0, 1, 0), Vector(0, -1, 0), Vector(0, 0, 1), Vector(0, 0, -1),
}

 
local function lightCube(pos)
	local cube = {}

	for i, n in ipairs(AX) do cube[i] = render.ComputeLighting(pos, n) end

	return cube
end

local function curve(v) return math.Clamp(v ^ 0.55 * 1.15, 0.07, 1.25) end

 
local function shade(cube, n, r, g, b)
	local x, y, z = n.x, n.y, n.z
	local cx = x >= 0 and cube[1] or cube[2]
	local cy = y >= 0 and cube[3] or cube[4]
	local cz = z >= 0 and cube[5] or cube[6]
	local lr = cx.x * x * x + cy.x * y * y + cz.x * z * z
	local lg = cx.y * x * x + cy.y * y * y + cz.y * z * z
	local lb = cx.z * x * x + cy.z * y * y + cz.z * z * z

	return math.min(255, r * curve(lr)), math.min(255, g * curve(lg)), math.min(255, b * curve(lb))
end

 
local function frame(p0, p1)
	local t = p1 - p0
	t:Normalize()

	local side = t:Cross(Vector(0, 0, 1))
	if side:LengthSqr() < 1e-4 then side = Vector(0, 1, 0) end
	side:Normalize()

	local up = side:Cross(t)

	return t, side, up
end

 
 
 
local POOL, poolN, poolUsed = {}, 0, 0

local function vert(pos, c, uv)
	poolN = poolN + 1
	local v = POOL[poolN]
	if not v then v = {} POOL[poolN] = v end
	v.pos, v.color = pos, c
	v.u, v.v = uv and uv[1] or 0, uv and uv[2] or 0
	return v
end

local function tri(out, p1, p2, p3, c1, c2, c3, uv1, uv2, uv3)
	local n = out.n + 1
	out[n] = vert(p1, c1, uv1)
	out[n + 1] = vert(p2, c2 or c1, uv2)
	out[n + 2] = vert(p3, c3 or c1, uv3)
	out.n = n + 2
end

local function quad(out, a, b, c, d, ca, cb, cc, cd, ua, ub, uc, ud)
	tri(out, a, b, c, ca, cb, cc, ua, ub, uc)
	tri(out, a, c, d, ca, cc, cd, ua, uc, ud)
end

 
 
 
 
local function tubeAlong(out, pts, r, k, cube, col, glowAt, planeN)
	local rings = {}

	for i = 1, #pts do
		local p0, p1 = pts[math.max(1, i - 1)], pts[math.min(#pts, i + 1)]
		local side, up

		if planeN then
			local t = p1 - p0
			t:Normalize()
			side = planeN
			up = planeN:Cross(t)
		else
			local _
			_, side, up = frame(p0, p1)
		end
		local ring = {}
		local gr, gg, gb

		if glowAt then gr, gg, gb = glowAt(i) end

		for j = 0, k - 1 do
			local a = j / k * math.pi * 2
			local n = side * math.cos(a) + up * math.sin(a)
			local c

			if glowAt then
				 
				local edge = 0.8 + 0.2 * math.abs(math.cos(a))
				c = Color(math.min(255, gr * edge + 45), math.min(255, gg * edge + 45), math.min(255, gb * edge + 45))
			else
				c = Color(shade(cube, n, col[1], col[2], col[3]))
			end

			ring[j + 1] = { p = pts[i] + n * r, c = c }
		end

		rings[i] = ring
		pause()
	end

	for i = 1, #pts - 1 do
		local A, B = rings[i], rings[i + 1]

		for j = 1, k do
			local j2 = j % k + 1
			quad(out, A[j].p, B[j].p, B[j2].p, A[j2].p, A[j].c, B[j].c, B[j2].c, A[j2].c)
		end
	end
end

 
local function lathe(out, base, axis, prof, k, cube, col, emissive)
	pause()

	local side = axis:Cross(Vector(0, 0, 1))
	if side:LengthSqr() < 1e-4 then side = axis:Cross(Vector(1, 0, 0)) end
	side:Normalize()

	local up = side:Cross(axis)
	local rings = {}

	for i, pr in ipairs(prof) do
		local ring = {}

		for j = 0, k - 1 do
			local a = j / k * math.pi * 2
			local radial = side * math.cos(a) + up * math.sin(a)
			local c

			if emissive then
				 
				local edge = 0.75 + 0.25 * math.abs(math.cos(a))
				c = Color(math.min(255, col[1] * edge + 50), math.min(255, col[2] * edge + 50), math.min(255, col[3] * edge + 50))
			else
				local n = radial * 0.85 + axis * (i == 1 and -0.5 or 0.2)
				n:Normalize()
				c = Color(shade(cube, n, col[1], col[2], col[3]))
			end

			ring[j + 1] = { p = base + axis * pr[2] + radial * pr[1], c = c }
		end

		rings[i] = ring
	end

	for i = 1, #prof - 1 do
		local A, B = rings[i], rings[i + 1]

		for j = 1, k do
			local j2 = j % k + 1
			quad(out, A[j].p, B[j].p, B[j2].p, A[j2].p, A[j].c, B[j].c, B[j2].c, A[j2].c)
		end
	end
end

 
local SOCKET = { { 0.34, 0 }, { 0.42, 0.1 }, { 0.42, 0.85 }, { 0.34, 1.0 } }
local BULB = { { 0.30, 0.95 }, { 0.48, 1.25 }, { 0.62, 1.75 }, { 0.58, 2.25 }, { 0.40, 2.65 }, { 0.12, 2.85 }, { 0, 2.9 } }
local LED = { { 0.22, 0 }, { 0.3, 0.25 }, { 0.3, 0.55 }, { 0.18, 0.8 }, { 0, 0.88 } }

local WIRE = { 22, 52, 30 }
local BOW = { 168, 18, 30 }

local function scaled(prof, s)
	local out = {}
	for n, pr in ipairs(prof) do out[n] = { pr[1] * s, pr[2] * s } end
	return out
end

local function bulbAt(out, outE, p, dir, s, st, i, cube, k)
	local r, g, b = rgbOf(st, i)

	lathe(out, p, dir, scaled(SOCKET, s), k, cube, WIRE)
	lathe(outE, p, dir, scaled(BULB, s), k, cube, { r, g, b }, true)
end

 
local function bowAt(out, p, f, s, cube)
	local side = f:Cross(Vector(0, 0, 1))
	if side:LengthSqr() < 1e-4 then side = Vector(0, 1, 0) end
	side:Normalize()

	local up = Vector(0, 0, 1)

	for _, sgn in ipairs({ -1, 1 }) do
		local loop = {}
		for i = 0, 10 do
			local a = i / 10 * math.pi * 2
			loop[#loop + 1] = p + side * (sgn * (3.2 + 3.0 * math.cos(a)) * s) + up * (math.sin(a) * 2.2 * s + 0.6 * s) + f * 0.6 * s
		end
		tubeAlong(out, loop, 0.8 * s, 5, cube, BOW)

		local tail = {}
		for i = 0, 4 do
			local t = i / 4
			tail[#tail + 1] = p + side * (sgn * (0.8 + 2.6 * t) * s) - up * (t * 7 * s) + f * (0.9 * s)
		end
		tubeAlong(out, tail, 0.65 * s, 4, cube, BOW)
	end

	lathe(out, p + f * 0.2 * s - up * 1.2 * s, up, { { 0, 0 }, { 1.2 * s, 0.4 * s }, { 1.3 * s, 1.6 * s }, { 1.1 * s, 2.4 * s }, { 0, 2.6 * s } }, 6, cube, BOW)
end

 
 
 
local function branchPair(outN, p, tan, side, up, L, W, cube, rnd, i)
	pause()

	for c = 0, 1 do
		rnd = (rnd * 1103515245 + 12345 + i * 7 + c) % 2147483648
		local roll = math.rad(c * 90 + (rnd % 360))
		local n = side * math.cos(roll) + up * math.sin(roll)
		local o = p - tan * (L * 0.45)
		local e = p + tan * (L * 0.55)
		local a1, a2 = o + n * (W * 0.5), o - n * (W * 0.5)
		local b1, b2 = e + n * (W * 0.5), e - n * (W * 0.5)
		 
		local fn = n:Cross(tan)
		local m1, m2 = o + fn * (W * 0.18), e + fn * (W * 0.18)
		local cc = Color(shade(cube, fn, 255, 255, 255))
		quad(outN, m1, a1, b1, m2, cc, cc, cc, cc, { 0, 0.5 }, { 0, 0 }, { 1, 0 }, { 1, 0.5 })
		quad(outN, m1, m2, b2, a2, cc, cc, cc, cc, { 0, 0.5 }, { 1, 0.5 }, { 1, 1 }, { 0, 1 })
	end

	return rnd
end

 
 
local OUT, OUTN, OUTE = { n = 0 }, { n = 0 }, { n = 0 }

local function lightLevel(v) return (v.x + v.y + v.z) / 3 end

local function clear(list)
	for i = 1, list.n do list[i] = nil end
	list.n = 0
end

local function bake(list)
	if list.n == 0 then return nil end

	local m = Mesh()
	m:BuildFromTriangles(list)
	clear(list)

	return m
end








local function buildPathMesh(st)
	local cube = lightCube(st.center)
	local out, outN, outE = OUT, OUTN, OUTE
	local style = st.style

	clear(out) clear(outN) clear(outE)
	poolN = 0
	st.light0 = lightLevel(cube[5])
	st.tint = 1

	if style == "sapin" and not needlesOk() then style = "ampoules" end

	local s = st.size / 1.5
	local rnd = 7
	local spec = S.ColorByValue[st.color]
	local pal = st.palette

	 
	local function ringRGB(i)
		if pal then
			local m = pal[(math.floor(i / 2) % #pal) + 1]
			return m[1], m[2], m[3]
		end

		if spec and spec.rgb then return spec.rgb[1], spec.rgb[2], spec.rgb[3] end

		local m = S.Multi[(math.floor(i / 6) % #S.Multi) + 1]
		return m[1], m[2], m[3]
	end

	for _, path in ipairs(st.paths) do
		if style == "ampoules" then
			tubeAlong(out, subdivide(path, 8), 0.32 * s, 4, cube, WIRE, nil, st.planeN)
		elseif style == "cordon" then
			tubeAlong(outE, subdivide(path, 4), 0.75 * s, 6, cube, nil, ringRGB, st.planeN)
		elseif style == "sapin" then
			local L, W = 15 * s, 10.5 * s
			local sp = resample(path, 5 * s)

			for i = 1, #sp do
				local tan, side, up = frame(sp[math.max(1, i - 1)], sp[math.min(#sp, i + 1)])
				rnd = branchPair(outN, sp[i], tan, side, up, L, W, cube, rnd, i)
			end
		end
	end

	st.glowAt = {}

	for i, p in ipairs(st.bulbs) do
		if style == "cordon" then
			st.glowAt[i] = p
		elseif style == "perles" then
			 
			local out2 = p - st.center
			out2.z = 0
			if out2:LengthSqr() < 1 then out2 = Vector(0, 0, 1) end
			out2:Normalize()
			out2.z = 0.35
			out2:Normalize()

			local r, g, b = rgbOf(st, i)
			lathe(outE, p, out2, scaled(LED, 2.4 * s), 4, cube, { r, g, b }, true)
			st.glowAt[i] = p + out2 * (1.2 * s)
		else
			rnd = (rnd * 1103515245 + 12345 + i) % 2147483648
			local lean = Angle((rnd % 40) - 20, rnd % 360, 0):Forward() * 0.35
			local dir = Vector(lean.x, lean.y, -1)
			dir:Normalize()
			local base = p + dir * (style == "sapin" and 2.5 * s or 0.2 * s)
			bulbAt(out, outE, base, dir, s * 1.05, st, i, cube, 6)
			st.glowAt[i] = base + dir * 1.9 * s * 1.05
		end
	end

	if style == "sapin" then
		for _, bw in ipairs(st.bows or {}) do bowAt(out, bw[1] + Vector(0, 0, 1.5 * s), bw[2], s * 1.1, cube) end
	end

	freeMeshes(st)

	st.mesh, st.meshN, st.meshE = bake(out), bake(outN), bake(outE)
	st.built = true
	poolUsed = RealTime()
end








local trCurb = { mask = MASK_SOLID_BRUSHONLY, start = Vector(), endpos = Vector() }

 
local function floorAt(x, y, z)
	trCurb.start:SetUnpacked(x, y, z + 24)
	trCurb.endpos:SetUnpacked(x, y, z - 64)

	local tr = util.TraceLine(trCurb)
	if tr.StartSolid or not tr.Hit or tr.HitNormal.z < 0.7 then return nil end

	return tr.HitPos.z
end

 
local function curbAt(P, X, hint)
	local zs = floorAt(P.x, P.y, P.z) or floorAt(P.x - X.x * 16, P.y - X.y * 16, P.z)
	if not zs then return nil end

	local function zAt(o) return floorAt(P.x + X.x * o, P.y + X.y * o, zs) end

	local o0, o1

	 
	if hint then
		local za, zb = zAt(hint - 12), zAt(hint + 12)
		if za and zb and math.abs(za - zs) < 3 and za - zb > 2.5 then o0, o1 = hint - 12, hint + 12 end
	end

	if not o0 then
		local prev = zs

		for o = 8, 160, 8 do
			local z = zAt(o)

			if not z then
				 
				if o > 24 then return nil end
			else
				if z > prev + 3 then return nil end
				if prev - z > 2.5 then o0, o1 = o - 8, o break end
				prev = z
			end
		end

		if not o0 then return nil end
	end

	local ztop = zAt(o0)
	if not ztop or math.abs(ztop - zs) > 4 then return nil end

	for _ = 1, 4 do
		local m = (o0 + o1) * 0.5
		local z = zAt(m)
		if not z then return nil end
		if ztop - z > 2.5 then o1 = m else o0 = m end
	end

	 
	local zr, zf = zAt(o1 + 6), zAt(o1 + 40)
	if not zr or not zf or math.abs(zf - zr) > 4 then return nil end

	local ch = ztop - zr
	if ch < 3 or ch > 20 then return nil end

	return (o0 + o1) * 0.5, ztop, zr
end

local function bumpy(x, y, k)
	return math.sin(x * 0.021 + y * 0.013 + k) * 0.5 + math.sin(x * 0.007 - y * 0.017 + k * 2.3) * 0.5
end

local SNOW_RGB = { 236, 241, 250 }
local CONGERE_PAS = 20
local CONGERE_BOUT = 60    

local function buildSnowMesh(st)
	local out = OUT
	clear(out)
	poolN = 0

	local up = Vector(0, 0, 1)
	local dir = st.b - st.a
	dir.z = 0
	local len = dir:Length()
	dir:Normalize()

	local X = dir:Cross(up)
	if X:Dot(st.left) < 0 then X = -X end

	st.light0 = lightLevel(render.ComputeLighting(st.center, up))
	st.tint = 1

	 
	local n = math.max(2, math.ceil(len / CONGERE_PAS))
	local step = len / n
	local rings, hint = {}, nil

	for j = 0, n do
		pause()
		local e, ztop, zr = curbAt(LerpVector(j / n, st.a, st.b), X, hint)

		if e then
			local P = LerpVector(j / n, st.a, st.b)
			rings[j] = { E = P + X * e, ztop = ztop, zr = zr }
		end

		hint = e
	end

	local cube
	local profU, profZ = {}, {}

	 
	local function ringPoints(r, t)
		local ch = r.ztop - r.zr
		local H = math.max(ch + 6, 15) * (0.92 + 0.15 * bumpy(r.E.x, r.E.y, 0))
		local W = 30 * (0.9 + 0.2 * bumpy(r.E.x, r.E.y, 3.1))
		local Ht, Wt = Lerp(t, 0.4, H), W * (0.35 + 0.65 * t)

		profU[1], profZ[1] = -8, r.ztop + 0.4 + math.max(0, r.zr + Ht - r.ztop) * 0.15
		profU[2], profZ[2] = -3, math.max(r.ztop + 0.4, r.zr + Ht * 0.97)
		profU[3], profZ[3] = 2, r.zr + Ht
		profU[4], profZ[4] = 2 + Wt * 0.33, r.zr + Ht * 0.9
		profU[5], profZ[5] = 2 + Wt * 0.6, r.zr + Ht * 0.6 + 0.4
		profU[6], profZ[6] = 2 + Wt * 0.82, r.zr + Ht * 0.27 + 0.4
		profU[7], profZ[7] = 2 + Wt, r.zr + 0.4

		local pts, cols, uvs = {}, {}, {}

		for k = 1, 7 do
			local p = Vector(r.E.x + X.x * profU[k], r.E.y + X.y * profU[k], profZ[k])
			local a, b = math.max(1, k - 1), math.min(7, k + 1)
			local du, dz = profU[b] - profU[a], profZ[b] - profZ[a]
			local nrm = X * -dz + up * du
			nrm:Normalize()

			local cr, cg, cb = shade(cube, nrm, SNOW_RGB[1], SNOW_RGB[2], SNOW_RGB[3])
			pts[k], cols[k], uvs[k] = p, Color(cr, cg, cb), { p.x / 72, p.y / 72 + p.z / 72 }
		end

		return pts, cols, uvs
	end

	 
	local j = 0

	while j <= n do
		if rings[j] then
			local j0 = j
			while rings[j + 1] do j = j + 1 end
			local j1 = j

			if j1 - j0 >= 2 then
				local prev

				for i = j0, j1 do
					local dA = (j0 == 0 and st.contA) and math.huge or (i - j0) * step
					local dB = (j1 == n and st.contB) and math.huge or (j1 - i) * step
					local t = math.Clamp(math.min(dA, dB) / CONGERE_BOUT, 0, 1)
					t = t * t * (3 - 2 * t)

					 
					if not cube or (i - j0) % 5 == 0 then cube = lightCube(rings[i].E + up * 12) end

					pause()
					local pts, cols, uvs = ringPoints(rings[i], t)

					if prev then
						for k = 1, 6 do
							quad(out, prev[1][k], prev[1][k + 1], pts[k + 1], pts[k],
								prev[2][k], prev[2][k + 1], cols[k + 1], cols[k],
								prev[3][k], prev[3][k + 1], uvs[k + 1], uvs[k])
						end
					end

					prev = { pts, cols, uvs }
				end
			end
		end

		j = j + 1
	end

	freeMeshes(st)

	st.meshS = bake(out)
	st.built = true
	poolUsed = RealTime()
end

local function buildMesh(st)
	if st.snow then return buildSnowMesh(st) end
	if st.paths then return buildPathMesh(st) end

	local cube = lightCube(st.center)
	local out, outN, outE = OUT, OUTN, OUTE
	local style = st.style

	 
	clear(out) clear(outN) clear(outE)
	poolN = 0
	 
	st.light0 = lightLevel(cube[5])
	st.tint = 1

	if style == "sapin" and not needlesOk() then style = "ampoules" end

	local s = st.size / 1.5
	local len = st.len
	local samples = math.Clamp(math.floor(len / 8), 6, 160)
	local path = {}

	for i = 0, samples do path[i + 1] = catenary(st.a, st.b, i / samples, st.sag) end

	if style == "ampoules" or style == "stalactites" then
		tubeAlong(out, path, 0.32 * s, 4, cube, WIRE)
	end

	local rnd = 7
	st.glowAt = {}

	if style == "sapin" then
		 
		local count = math.max(2, math.floor(len / 5))
		local L, W = 15 * s, 10.5 * s

		for i = 0, count do
			local t = i / count
			local p = catenary(st.a, st.b, t, st.sag)
			local q = catenary(st.a, st.b, math.min(1, t + 0.02), st.sag)
			if t >= 0.98 then q = p + (p - catenary(st.a, st.b, t - 0.02, st.sag)) end
			local tan, side, up = frame(p, q)

			rnd = branchPair(outN, p, tan, side, up, L, W, cube, rnd, i)
		end
	end

	for i, p in ipairs(st.bulbs) do
		if style == "stalactites" then
			 
			local drop = ({ 6, 16, 10, 22, 8, 14 })[(i % 6) + 1] * s
			local tip = p - Vector(0, 0, drop)
			tubeAlong(out, { p, tip }, 0.22 * s, 3, cube, WIRE)
			local r, g, b = rgbOf(st, i)
			lathe(outE, tip, Vector(0, 0, -1), scaled(LED, s * 1.3), 5, cube, { r, g, b }, true)
			st.glowAt[i] = tip - Vector(0, 0, 0.6 * s)
		else
			 
			rnd = (rnd * 1103515245 + 12345 + i) % 2147483648
			local lean = Angle((rnd % 40) - 20, rnd % 360, 0):Forward() * 0.35
			local dir = Vector(lean.x, lean.y, -1)
			dir:Normalize()
			local base = p + dir * (style == "sapin" and 2.5 * s or 0.2 * s)
			bulbAt(out, outE, base, dir, s * 1.05, st, i, cube, 6)
			st.glowAt[i] = base + dir * 1.9 * s * 1.05
		end
	end

	if style == "sapin" then
		local f = (st.b - st.a):Cross(Vector(0, 0, 1))
		f:Normalize()
		if st.bowA then bowAt(out, st.a + Vector(0, 0, 1.5 * s), f, s * 1.1, cube) end
		if st.bowB then bowAt(out, st.b + Vector(0, 0, 1.5 * s), f, s * 1.1, cube) end
	end

	freeMeshes(st)

	st.mesh, st.meshN, st.meshE = bake(out), bake(outN), bake(outE)
	st.built = true
	poolUsed = RealTime()
end

 
 
 

local col = Color(255, 255, 255)

 
 
local function hue(h)
	local x = h / 60
	local sector = math.floor(x) % 6
	local f = x - math.floor(x)
	local p, q, u = 255 * 0.15, 255 * (1 - 0.85 * f), 255 * (1 - 0.85 * (1 - f))

	if sector == 0 then return 255, u, p
	elseif sector == 1 then return q, 255, p
	elseif sector == 2 then return p, 255, u
	elseif sector == 3 then return p, q, 255
	elseif sector == 4 then return u, p, 255 end

	return 255, p, q
end

local function bulbColor(st, i, t)
	local r, g, b
	local spec = S.ColorByValue[st.color]

	if st.palette then
		local m = st.palette[(i % #st.palette) + 1]
		r, g, b = m[1], m[2], m[3]
	elseif st.anim == "couleurs" then
		r, g, b = hue((t * 40 + i * 28) % 360)
	elseif spec and spec.rgb then
		r, g, b = spec.rgb[1], spec.rgb[2], spec.rgb[3]
	else
		local m = S.Multi[(i % #S.Multi) + 1]
		r, g, b = m[1], m[2], m[3]
	end

	local k

	if st.anim == "scintille" then
		k = 0.72 + 0.28 * math.sin(t * 2.6 + i * 1.7)
	elseif st.anim == "chenillard" then
		k = ((i + math.floor(t * 7)) % 4 == 0) and 1 or 0.22
	elseif st.anim == "clignote" then
		k = ((math.floor(t * 1.6) + i) % 2 == 0) and 1 or 0.12
	else
		k = 1
	end

	return r, g, b, k
end

 
 
 

local visible, scan = {}, {}
local nVisible, scanN, nextScan = 0, 0, 0
local snowTex
local UP, TINT = Vector(0, 0, 1), Vector(1, 1, 1)

local function nearer(a, b) return a.dist < b.dist end

local function dayFactor()
	return (MRP_Cycle and MRP_Cycle.Running and MRP_Cycle.Running() and MRP_Cycle.GetFactors()) or 1
end

 
hook.Add("PostDrawOpaqueRenderables", "MRP_Saisons.Guirlandes", function(depth, sky)
	if depth or sky then return end

	nVisible = 0

	if not S.CvLights or not S.CvLights:GetBool() then return end

	local strands = S.Strands
	if #strands == 0 then return end

	local far = S.LightDistance()
	local now = RealTime()
	 
	local snowy = S.GroundWhite() and S.SnowBanksOn()

	 
	if now >= nextScan then
		nextScan = now + 0.15
		 
		 
		local ex, ey, ez = EyePos():Unpack()
		local fx, fy, fz = EyeAngles():Forward():Unpack()
		local sqrt = math.sqrt
		local n = 0
		 
		local decorFar = math.min(far, S.DecorDistance())

		for _, st in ipairs(strands) do
			if st.snow and not snowy then
				if st.built then freeMeshes(st) end
			elseif st.snow or S.Visible(st.fete) then
				local cx, cy, cz = st.center:Unpack()
				cx, cy, cz = cx - ex, cy - ey, cz - ez
				local dist = sqrt(cx * cx + cy * cy + cz * cz)

				if st.decor and dist > decorFar then
					if st.built and now - (st.seen or 0) > 600 then freeMeshes(st) end
				elseif dist - st.radius < far * 1.25 then
					 
					 
					 
					st.seen = now

					if dist - st.radius < far and (dist < st.radius * 1.5 or cx * fx + cy * fy + cz * fz > -st.radius * 1.5) then
						n = n + 1
						scan[n] = st
						st.dist = dist

						 
						if st.built and st.light0 and now >= (st.tintAt or 0) then
							st.tintAt = now + 1
							local cur = lightLevel(render.ComputeLighting(st.center, UP))
							st.tint = math.Clamp(curve(cur) / curve(st.light0), 0.15, 2.5)
						end
					end
				elseif st.built and now - (st.seen or 0) > 600 then
					 
					freeMeshes(st)
				end
			end
		end

		for i = n + 1, #scan do scan[i] = nil end
		table.sort(scan, nearer)
		scanN = n

		 
		if poolUsed > 0 and now - poolUsed > 20 and not buildCo then
			POOL, poolN, poolUsed = {}, 0, 0
		end
	end

	for i = 1, scanN do visible[i] = scan[i] end
	for i = scanN + 1, #visible do visible[i] = nil end
	nVisible = scanN
	if nVisible == 0 then return end

	 
	 
	if not buildCo then
		for i = 1, nVisible do
			local st = visible[i]

			if not st.built and st.style ~= "halo" and not st.single and st.dist < far * 0.75 then
				buildCo, buildSt = coroutine.create(buildMesh), st
				break
			end
		end
	end

	if buildCo then
		local co, st = buildCo, buildSt
		buildEnd = SysTime() + BUILD_BUDGET

		local ok, err = coroutine.resume(co, st)

		if not ok then
			st.built = true
			ErrorNoHalt("[mrp_saisons] guirlande : " .. tostring(err) .. "\n")
		end

		 
		if buildCo == co and coroutine.status(co) == "dead" then buildCo, buildSt = nil, nil end
	end

	 
	local solidFar = far * 0.75

	for i = 1, nVisible do
		local st = visible[i]

		if st.meshN and st.dist < solidFar then
			local k = st.tint or 1
			TINT:SetUnpacked(k, k, k)
			MAT_NEEDLES:SetVector("$color", TINT)
			render.SetMaterial(MAT_NEEDLES)
			st.meshN:Draw()
		end
	end

	for i = 1, nVisible do
		local st = visible[i]

		if st.mesh and st.dist < solidFar then
			local k = st.tint or 1
			TINT:SetUnpacked(k, k, k)
			MAT_UNI:SetVector("$color", TINT)
			render.SetMaterial(MAT_UNI)
			st.mesh:Draw()
		end
	end

	if snowy then
		local name = MRP_Cycle and MRP_Cycle.Meteo and MRP_Cycle.Meteo.SnowTexture and MRP_Cycle.Meteo.SnowTexture()

		if name and name ~= snowTex then
			local tex = Material(name):GetTexture("$basetexture")

			if tex and not tex:IsError() then
				MAT_SNOW:SetTexture("$basetexture", tex)
				snowTex = name
			end
		end

		for i = 1, nVisible do
			local st = visible[i]

			if st.meshS then
				local k = st.tint or 1
				TINT:SetUnpacked(k, k, k)
				MAT_SNOW:SetVector("$color", TINT)
				render.SetMaterial(MAT_SNOW)
				st.meshS:Draw()
			end
		end
	end

	 
	TINT:SetUnpacked(1, 1, 1)
	MAT_UNI:SetVector("$color", TINT)
	render.SetMaterial(MAT_UNI)

	for i = 1, nVisible do
		local st = visible[i]
		if st.meshE and st.dist < solidFar then st.meshE:Draw() end
	end
end)








local HX, HS, HR, HG, HB, HA = {}, {}, {}, {}, {}, {}
local hN = 0
local haloCol = Color(255, 255, 255)
local HALO_BATCH = 4000    

local function flushHalos()
	if hN == 0 then return end

	local normal = -EyeAngles():Forward()

	render.SetMaterial(GLOW)

	local i = 1

	while i <= hN do
		local n = math.min(hN - i + 1, HALO_BATCH)

		mesh.Begin(MATERIAL_QUADS, n)

		for k = i, i + n - 1 do
			haloCol.r, haloCol.g, haloCol.b, haloCol.a = HR[k], HG[k], HB[k], HA[k]
			mesh.QuadEasy(HX[k], normal, HS[k], HS[k], haloCol)
		end

		mesh.End()

		i = i + n
	end

	 
	for k = 1, hN do HX[k] = nil end
	hN = 0
end

 
 
local function haloRGB(st)
	local c = st.hrgb
	if c then return c end

	c = {}

	for k = 1, #st.bulbs do
		local r, g, b = rgbOf(st, k)
		c[3 * k - 2], c[3 * k - 1], c[3 * k] = r, g, b
	end

	st.hrgb = c

	return c
end

local ANIM = { scintille = 1, chenillard = 2, clignote = 3 }

 
 
 
hook.Add("PostDrawTranslucentRenderables", "MRP_Saisons.Lumieres", function(depth, sky)
	if depth or sky then return end
	if nVisible == 0 then return end

	local far = S.LightDistance()
	 
	local capUser, capAuto = S.LightCap(), S.LampCap()
	local day = dayFactor()
	local glow = Lerp(day, S.LightNight(), S.LightDay())

	if glow <= 0.01 then return end

	local t = CurTime()
	local sin, min = math.sin, math.min
	local chase, blink = math.floor(t * 7), math.floor(t * 1.6)
	local drawnUser, drawnAuto = 0, 0
	local n = 0

	for i = 1, nVisible do
		local st = visible[i]
		if not st then break end

		local auto = st.auto == true
		local cap = auto and capAuto or capUser
		local drawn = auto and drawnAuto or drawnUser

		 
		if drawn < cap and not st.snow then
			local dist = st.dist
			local fade = (far - dist) / (far * 0.25)
			fade = fade < 0 and 0 or (fade > 1 and 1 or fade)
			 
			local solid = st.mesh ~= nil or st.meshE ~= nil or st.glass == true
			local haloK = solid and Lerp(day, 1.0, 0.55) or 1
			local cordon = st.style == "cordon" or st.style == "perles"
			 
			 
			local farStep = (auto and dist > far * 0.5) and 2 or 1
			local step = farStep * (st.haloEvery or 1)
			local s = st.glowSize or st.size
			local big = s * 10 * glow * (farStep == 2 and 1.3 or 1)
			local bulbs, ga = st.bulbs, st.glowAt

			 
			local core = (dist > far * 0.5 or cordon) and 0 or (solid and 2 or 1)
			local coreS = core == 1 and s * 3 or s * 2.2
			local haloA = 255 * glow * fade * haloK
			local coreA = core == 1 and 255 * fade * math.max(glow, 0.8) or 400 * fade * glow

			local anim = ANIM[st.anim] or 0
			local rgb = (st.palette or st.anim ~= "couleurs") and haloRGB(st) or nil

			for k = 1, #bulbs, step do
				if drawn >= cap then break end

				local r, g, b

				if rgb then
					r, g, b = rgb[3 * k - 2], rgb[3 * k - 1], rgb[3 * k]
				else
					r, g, b = hue((t * 40 + k * 28) % 360)
				end

				local a

				if anim == 1 then
					a = 0.72 + 0.28 * sin(t * 2.6 + k * 1.7)
				elseif anim == 2 then
					a = ((k + chase) % 4 == 0) and 1 or 0.22
				elseif anim == 3 then
					a = ((blink + k) % 2 == 0) and 1 or 0.12
				else
					a = 1
				end

				local at = ga and ga[k] or bulbs[k]
				local ha = a * haloA

				if ha > 6 then
					n = n + 1
					HX[n], HS[n], HR[n], HG[n], HB[n], HA[n] = at, big, r, g, b, ha > 255 and 255 or ha
				end

				if core == 1 then
					 
					local ca = a * coreA
					n = n + 1
					HX[n], HS[n], HR[n], HG[n], HB[n], HA[n] = at, coreS,
						min(255, r + 120), min(255, g + 120), min(255, b + 120), ca > 255 and 255 or ca
				elseif core == 2 and a > 0.5 then
					 
					local ca = (a - 0.5) * coreA
					n = n + 1
					HX[n], HS[n], HR[n], HG[n], HB[n], HA[n] = at, coreS,
						min(255, r + 90), min(255, g + 90), min(255, b + 90), ca > 200 and 200 or ca
				end

				drawn = drawn + 1
			end

			if auto then drawnAuto = drawn else drawnUser = drawn end
		end
	end

	hN = n
	flushHalos()
end)

 
if S.Data and S.Data.lum then S.RebuildLights() end

