-- oink.industries
-- lua source: addons/mrp_saisons/lua/mrp_saisons/cl_decor.lua
















local S = MRP_Saisons

S.CvDecor = CreateClientConVar("mrp_saisons_decor", "1", true, false, "Décor des fêtes : 1 = affiché, 0 = coupé chez soi.", 0, 1)
S.CvLights = CreateClientConVar("mrp_saisons_lumieres", "1", true, false, "Lumières des fêtes : 1 = affichées, 0 = coupées chez soi.", 0, 1)
S.CvPreview = CreateClientConVar("mrp_saisons_apercu", "0", false, false, "Staff : voir le décor de toutes les fêtes.", 0, 1)

S.Data = S.Data or { decor = {}, lum = {} }
S.Shown = S.Shown or {}    

 
function S.Ecrase(id)
	local set = MRP.Sync and MRP.Sync.Get(S.SyncEcrases)
	 
	local back = set and (set[tonumber(id) or id] or set[tostring(id)])

	return back ~= nil and CurTime() < (tonumber(back) or 0)
end

 
function S.Visible(fete)
	if S.CvPreview:GetBool() then return true end

	return S.Actives()[fete] == true
end

local function vec(t) return Vector(tonumber(t and t[1]) or 0, tonumber(t and t[2]) or 0, tonumber(t and t[3]) or 0) end
local function ang(t) return Angle(tonumber(t and t[1]) or 0, tonumber(t and t[2]) or 0, tonumber(t and t[3]) or 0) end

S.Vec, S.Ang = vec, ang

 
S.BoundsCache = S.BoundsCache or {}

function S.ModelBounds(m)
	local c = S.BoundsCache[m]
	if c then return c[1], c[2] end

	local mn, mx = Vector(-16, -16, 0), Vector(16, 16, 64)

	if isstring(m) and util.IsValidModel(m) then
		local e = ClientsideModel(m, RENDERGROUP_OTHER)

		if IsValid(e) then
			mn, mx = e:GetModelRenderBounds()
			e:Remove()
		end
	end

	S.BoundsCache[m] = { mn, mx }

	return mn, mx
end

 
 
 
function S.LampHash(p)
	local h = (math.floor(p.x / 8) % 65536) * 31 + (math.floor(p.y / 8) % 65536)

	return math.floor(((h * 2654435761) % 4294967296) / 65536)
end

 
function S.LampPick(p, n)
	if n <= 1 then return true end

	return S.LampHash(p) % n == 0
end

local function litSig(m)
	local lit = S.DecorLit(m)
	if not lit then return "" end

	return table.concat({ lit.etoile or "", lit.etoile_haut, lit.etoile_avance, lit.etoile_taille, lit.relever and 1 or 0,
		lit.teinte or "" }, ",")
end

local function sigOf(d)
	return table.concat({ d.m or "", d.k or 0, d.b or "", d.s or 1, d.p and d.p[1] or 0, d.p and d.p[2] or 0,
		d.p and d.p[3] or 0, d.a and d.a[2] or 0, d.a and d.a[1] or 0, d.a and d.a[3] or 0, litSig(d.m) }, "|")
end

local function hide(id)
	local s = S.Shown[id]

	if s and IsValid(s.ent) then s.ent:Remove() end

	S.Shown[id] = nil
end

 
S.ModelOk = S.ModelOk or {}

function S.HasModel(m)
	local ok = S.ModelOk[m]

	if ok == nil then
		ok = isstring(m) and (util.IsValidModel(m) or file.Exists(m, "GAME")) or false
		S.ModelOk[m] = ok
	end

	return ok
end

 
 
function S.ShownModel(m, s)
	s = tonumber(s) or 1
	if S.HasModel(m) then return m, s end

	local fb = S.ModelFallback[m]
	if fb and S.HasModel(fb.m) then return fb.m, s * fb.s end
end

local function build(d)
	local m, sc = S.ShownModel(d.m, d.s)
	if not m then return end

	local e = ClientsideModel(m, RENDERGROUP_OPAQUE)
	if not IsValid(e) then return end

	 
	 
	e:DrawShadow(false)

	local lit = S.DecorLit(m)
	local a = ang(d.a)

	 
	if lit and lit.relever then a.r = a.r + 90 end

	e:SetPos(vec(d.p))
	e:SetAngles(a)
	e:SetModelScale(sc, 0)
	e:SetSkin(tonumber(d.k) or 0)

	 
	if lit and lit.teinte then
		local rgb

		if lit.teinte == "hasard" then
			rgb = S.GiftColors[S.LampHash(vec(d.p)) % #S.GiftColors + 1]
		else
			local spec = S.ColorByValue[lit.teinte]
			rgb = spec and spec.rgb
		end

		if rgb then e:SetColor(Color(rgb[1], rgb[2], rgb[3])) end
	end

	for part in string.gmatch(d.b or "", "[^,]+") do
		local k, v = string.match(part, "^(%d+)=(%d+)$")
		if k then e:SetBodygroup(tonumber(k), tonumber(v)) end
	end

	 
	 
	local mn, mx = e:GetModelRenderBounds()
	e:SetRenderBounds(mn * sc, mx * sc)

	 
	local star

	if lit and lit.etoile then
		local bg = e:FindBodygroupByName("star")
		if bg and bg >= 0 then e:SetBodygroup(bg, 1) end

		local z = lit.etoile_haut > 0 and lit.etoile_haut or (mx.z - lit.etoile_taille)
		local spec = S.ColorByValue[lit.etoile]

		star = {
			pos = e:GetPos() + a:Forward() * (lit.etoile_avance * sc) + a:Up() * (z * sc),
			size = lit.etoile_taille * sc,
			rgb = spec and spec.rgb or { 255, 190, 70 },
			phase = (e:GetPos().x + e:GetPos().y) * 0.01,
		}
	end

	return e, star
end

 
 
 

 
 
 

S.AutoDecor = S.AutoDecor or {}

 
 
local PIED_ECART = 40

 
 
local COURONNE_R = 28
local COURONNE_DOS = 6

 
local function wreathSkin(c)
	if c == "blanc_froid" or c == "bleu" or c == "violet" then return 1 end
	if c == "multicolore" or c == "vert" then return 2 end
	return 0
end

 
 
local function worldOnly(e) return e:IsWorld() end
local trGround = { mask = MASK_SOLID_BRUSHONLY, start = Vector(), endpos = Vector(), filter = worldOnly }
local trSeat = { mask = MASK_SOLID, start = Vector(), endpos = Vector() }

 
local function groundAt(x, y, z, up)
	trGround.start:SetUnpacked(x, y, z + (up or 40))
	trGround.endpos:SetUnpacked(x, y, z - 200)

	local tr = util.TraceLine(trGround)

	if tr.StartSolid or not tr.Hit then return nil end

	return tr.HitPos.z
end

 
local function rnd(seed, n)
	local x = math.sin(seed * 12.9898 + n * 78.233) * 43758.5453
	return x - math.floor(x)
end






local function giftsUnder(out)
	for _, d in ipairs(S.Data.decor or {}) do
		local lit = isstring(d.m) and S.DecorLit(d.m)

		if lit and lit.cadeaux > 0 then
			local sc = math.Clamp(tonumber(d.s) or 1, 0.1, 30)
			local mn, mx = S.ModelBounds(d.m)
			local R = math.min(mx.x - mn.x, mx.y - mn.y) * 0.5 * sc
			local p, a = vec(d.p), ang(d.a)
			local seed = S.LampHash(p) + 1
			local n = lit.cadeaux

			for i = 1, n do
				local yaw = a.y + (-100 + 200 * (i - 0.5) / n) + (rnd(seed, i) - 0.5) * 16
				local r = R * (0.85 + 0.2 * rnd(seed, i + 20))
				local dir = Angle(0, yaw, 0):Forward()
				local at = p + dir * r
				local z = groundAt(at.x, at.y, p.z, math.min(30 * sc, 60)) or p.z

				out[#out + 1] = {
					id = "cad_" .. tostring(d.id) .. "_" .. i, f = d.f, auto = true,
					p = { at.x, at.y, z }, a = { 0, rnd(seed, i + 40) * 360, 0 },
					s = math.Clamp(sc * (0.5 + 0.35 * rnd(seed, i + 60)), 0.3, 8), m = S.GiftModel, k = 0,
				}
			end
		end
	end
end

 
local function nearestLamp(p)
	local best, bestD

	for _, l in ipairs(S.Data.lampes or {}) do
		local q = vec(l.p)
		local d = (q.x - p.x) ^ 2 + (q.y - p.y) ^ 2

		if not bestD or d < bestD then best, bestD = q, d end
	end

	return best
end







local function benchDecor(out)
	local rows = S.BenchRows()
	local fete = S.LampFete()

	for i, b in ipairs(S.Data.bancs or {}) do
		local row = rows[b.m]

		if row then
			local p, a = vec(b.p), ang(b.a)
			local mn, mx = S.ModelBounds(b.m)
			local alongX = (mx.x - mn.x) >= (mx.y - mn.y)
			local half = (alongX and (mx.x - mn.x) or (mx.y - mn.y)) * 0.5
			local depth = (alongX and (mx.y - mn.y) or (mx.x - mn.x)) * 0.5
			local along = alongX and a:Forward() or -a:Right()
			local across = alongX and -a:Right() or a:Forward()
			local center = LocalToWorld(Vector((mn.x + mx.x) * 0.5, (mn.y + mx.y) * 0.5, 0), angle_zero, p, a)
			local h = S.LampHash(p)

			if row.dessus ~= "" and row.dessus_un_sur > 0 and h % row.dessus_un_sur == 0 then
				local spot = center + along * (half * 0.45 * ((h % 2 == 0) and 1 or -1))
				local seat

				for _, k in ipairs({ -0.35, 0.35 }) do
					local q = spot + across * (depth * k)
					trSeat.start:SetUnpacked(q.x, q.y, p.z + 90)
					trSeat.endpos:SetUnpacked(q.x, q.y, p.z - 4)

					local tr = util.TraceLine(trSeat)
					local z = tr.Hit and not tr.StartSolid and tr.HitPos.z - p.z

					if z and z >= 10 and z <= 30 and (not seat or tr.HitPos.z < seat.z) then seat = tr.HitPos end
				end

				if seat then
					out[#out + 1] = {
						id = "banc_d_" .. i, f = fete, auto = true,
						p = { seat.x, seat.y, seat.z }, a = { 0, a.y + rnd(h, 1) * 70 - 35, 0 },
						s = row.dessus_taille, m = row.dessus, k = 0,
					}
				end
			end

			if row.cote ~= "" and row.cote_un_sur > 0 and math.floor(h / 7) % row.cote_un_sur == 0 then
				local side = (math.floor(h / 3) % 2 == 0) and 1 or -1
				local at = center + along * ((half + 30 * row.cote_taille) * side)
				local z = groundAt(at.x, at.y, p.z, 50)

				 
				local from = center + along * ((half + 4) * side)
				trSeat.start:SetUnpacked(from.x, from.y, p.z + 30)
				trSeat.endpos:SetUnpacked(at.x, at.y, p.z + 30)

				local clear = not util.TraceLine(trSeat).Hit

				if z and math.abs(z - p.z) < 24 and clear then
					local lamp = nearestLamp(at)
					local yaw = lamp and (lamp - at):Angle().y or a.y

					out[#out + 1] = {
						id = "banc_c_" .. i, f = fete, auto = true,
						p = { at.x, at.y, z }, a = { 0, yaw, 0 },
						s = row.cote_taille, m = row.cote, k = 0,
					}
				end
			end
		end
	end
end









local FACADE_COTE = 50     
local FACADE_AVANT = 26    
local trWall = { mask = MASK_SOLID, start = Vector(), endpos = Vector(), filter = worldOnly }

local function traceWall(a, b)
	trWall.start:Set(a)
	trWall.endpos:Set(b)

	return util.TraceLine(trWall)
end

local UP = Vector(0, 0, 1)

 
local function clearUp(p, tall)
	local tr = traceWall(p + UP * 8, p + UP * tall)
	return not tr.Hit and not tr.StartSolid
end

 
local GLASS = { "glass", "window", "vitre" }

local function wallKind(tr)
	if not tr.Hit or tr.StartSolid then return nil end

	local t = string.lower(tr.HitTexture or "")
	if string.sub(t, 1, 2) == "**" then return nil end

	for _, w in ipairs(GLASS) do
		if string.find(t, w, 1, true) then return "vitre" end
	end

	return "mur"
end








local function besideDoor(F, s, off, m, sc)
	local mn, mx = S.ModelBounds(m)
	local tall = math.max(mx.z * sc, 20)
	local ang = Angle(0, F.yaw, 0)
	local corners = {}

	for _, x in ipairs({ mn.x * 0.7, mx.x * 0.7 }) do
		for _, y in ipairs({ mn.y * 0.7, mx.y * 0.7 }) do corners[#corners + 1] = Vector(x, y, 0) * sc end
	end

	local glass

	for step = 0, 6 do
		local o = off + step * 16
		local at = F.front + F.right * (o * s)
		local z = groundAt(at.x, at.y, F.base.z, 40)

		if z and math.abs(z - F.base.z) < 24 then
			local foot = Vector(at.x, at.y, z)
			local side = traceWall(F.front + UP * 30, foot + UP * 30)
			local ok = not side.Hit and not side.StartSolid and clearUp(foot, tall)

			for _, c in ipairs(corners) do
				if not ok then break end
				ok = clearUp(LocalToWorld(c, angle_zero, foot, ang), tall)
			end

			if ok then
				local kind = wallKind(traceWall(foot + UP * 60, foot + UP * 60 - F.n * (F.back + 40)))
				if kind == "mur" then return foot, o end
				if kind == "vitre" and not glass then glass = { foot, o } end
			end
		end
	end

	if glass then return glass[1], glass[2] end
end

 
local function onWall(at, n, wall)
	local tr = traceWall(at + n * 24, at - n * 24)
	if not tr.Hit or tr.StartSolid or tr.HitNormal:Dot(n) < 0.9 then return false end

	return math.abs((tr.HitPos - wall):Dot(n)) < 5
end

S.FacadeGarlands = {}

local function facadeDecor(out)
	local rows = S.FacadeRows()
	local fete = S.LampFete()
	local garlands = {}

	for i, f in ipairs(S.Data.fac or {}) do
		local row = isstring(f.k) and rows[f.k]

		if row then
			local base = vec(f.p)
			local a = Angle(0, tonumber(f.y) or 0, 0)
			local n, right, up = a:Forward(), a:Right(), Vector(0, 0, 1)
			local w = math.Clamp(tonumber(f.w) or 120, 20, 2000)
			local h = math.Clamp(tonumber(f.h) or 110, 40, 1000)
			local wd = tonumber(f.wd)
			local back = FACADE_AVANT + math.max(wd or 0, 0)
			local front = base + n * back
			local id = "fac_" .. i
			local F = { base = base, front = front, n = n, right = right, yaw = a.y, back = back }

			 
			for k, s in ipairs({ -1, 1 }) do
				if row.pied ~= "" then
					local foot = besideDoor(F, s, w * 0.5 + FACADE_COTE * row.pied_taille, row.pied, row.pied_taille)

					if foot then
						out[#out + 1] = {
							id = id .. "_p" .. k, f = fete, auto = true,
							p = { foot.x, foot.y, foot.z }, a = { 0, a.y, 0 }, s = row.pied_taille, m = row.pied, k = 0,
						}
					end
				end
			end

			 
			if wd then
				local wall = base + n * wd
				local R = math.Clamp(w * 0.28, 22, 44)
				local c = wall + up * (h + 10 + R)
				local wreath

				if row.couronne and onWall(c - right * R * 0.7, n, wall) and onWall(c + right * R * 0.7, n, wall)
					and onWall(c + up * R * 0.7, n, wall) and onWall(c - up * R * 0.7, n, wall) then
					local sc = R / COURONNE_R
					local at = c + n * (COURONNE_DOS * sc + 1)

					out[#out + 1] = {
						id = id .. "_c", f = fete, auto = true, wreath = true,
						p = { at.x, at.y, at.z }, a = { 0, a.y, 0 }, s = sc, m = S.WreathModel, k = wreathSkin(row.couleur),
					}

					wreath = at
				end

				if row.guirlande ~= "aucune" then
					local lift = n * 4
					local pa = wall + up * (h + 16) - right * (w * 0.5 + 30)
					local pb = wall + up * (h + 16) + right * (w * 0.5 + 30)

					if onWall(pa, n, wall) and onWall(pb, n, wall) then
						local g = { fete = fete, style = row.guirlande, color = row.couleur, key = f.k .. "|" .. i }

						if wreath then
							 
							g[1] = { pa + lift, wreath - right * R * 0.8 - up * R * 0.35, true, false }
							g[2] = { wreath + right * R * 0.8 - up * R * 0.35, pb + lift, false, true }
						else
							g[1] = { pa + lift, pb + lift, true, true }
						end

						garlands[#garlands + 1] = g
					end
				end
			end
		end
	end

	S.FacadeGarlands = garlands
end

 
function S.RebuildAuto()
	local out = {}

	if S.LampsOn() then
		local rows = S.LampRows()

		local fete = S.LampFete()
		local radiiBy = S.Data.lr or {}

		for i, l in ipairs(S.Data.lampes or {}) do
			local row = rows[l.m]
			local p, a = vec(l.p), ang(l.a)

			if row and row.pied ~= "" and row.pied_un_sur > 0 and S.LampPick(p, row.pied_un_sur) then
				 
				 
				 
				local mn, mx = S.ModelBounds(row.pied)
				local side = ((mn.y + mx.y) * 0.5 > 4) and -1 or 1
				local at = p + a:Forward() * (PIED_ECART * side)

				out[#out + 1] = {
					id = "auto_" .. i, f = fete, auto = true,
					p = { at.x, at.y, at.z }, a = { 0, a.y + 90, 0 },
					s = row.pied_taille, m = row.pied, k = 0,
				}
			end

			 
			 
			if row and row.motif == "couronne" then
				local sc = row.motif_taille / COURONNE_R
				local fwd, up = a:Forward(), a:Up()
				local poleR = S.PoleRadius(radiiBy[l.m], row.motif_haut)
				local c = p + up * row.motif_haut
				local skin = wreathSkin(row.motif_couleur)

				for k, sgn in ipairs({ 1, -1 }) do
					local at = c + fwd * ((poleR + COURONNE_DOS * sc + 0.5) * sgn)

					out[#out + 1] = {
						id = "cour_" .. i .. "_" .. k, f = fete, auto = true, wreath = true,
						p = { at.x, at.y, at.z }, a = { 0, a.y + (sgn > 0 and 0 or 180), 0 },
						s = sc, m = S.WreathModel, k = skin,
					}
				end
			end
		end

		benchDecor(out)
		facadeDecor(out)
	else
		S.FacadeGarlands = {}
	end

	giftsUnder(out)

	S.AutoDecor = out
end

 
local function syncShown()
	local byId = {}
	for _, d in ipairs(S.Data.decor or {}) do byId[tostring(d.id)] = d end
	for _, d in ipairs(S.AutoDecor) do byId[d.id] = d end

	for id, s in pairs(S.Shown) do
		local d = byId[id]
		if not d or sigOf(d) ~= s.sig then hide(id) end
	end
end

 
function S.RefreshIlluminations()
	S.RebuildAuto()
	syncShown()
	if S.RebuildLights then S.RebuildLights() end
end

net.Receive(S.NetData, function()
	local data = MRP.Net.ReadTable(256 * 1024)
	if not istable(data) then return end

	data.decor = istable(data.decor) and data.decor or {}
	data.lum = istable(data.lum) and data.lum or {}
	data.lampes = istable(data.lampes) and data.lampes or {}
	data.lr = istable(data.lr) and data.lr or {}
	data.lmod = istable(data.lmod) and data.lmod or {}
	data.arbres = istable(data.arbres) and data.arbres or {}
	data.bancs = istable(data.bancs) and data.bancs or {}
	data.amod = istable(data.amod) and data.amod or {}
	data.bmod = istable(data.bmod) and data.bmod or {}
	data.fac = istable(data.fac) and data.fac or {}
	data.fmod = istable(data.fmod) and data.fmod or {}
	data.nmod = istable(data.nmod) and data.nmod or {}
	data.nmodx = istable(data.nmodx) and data.nmodx or {}
	data.ncand = istable(data.ncand) and data.ncand or {}
	S.Data = data

	 
	if S.TreeSnowRefresh then S.TreeSnowRefresh() end

	S.RebuildAuto()

	 
	local models, seen = {}, {}
	for _, list in ipairs({ data.decor, S.AutoDecor }) do
		for _, d in ipairs(list) do
			local m = isstring(d.m) and S.ShownModel(d.m, d.s)
			if m and not seen[m] then seen[m] = true models[#models + 1] = m end
		end
	end

	local i = 0
	timer.Create("MRP_Saisons.Precache", 0, #models, function()
		i = i + 1
		if models[i] then util.PrecacheModel(models[i]) end
	end)

	syncShown()

	if S.RebuildLights then S.RebuildLights() end
end)

local REFRESH_KEYS = { lampadaires = true, lampes_on = true, lampes_fete = true, decor_illumine = true, arbres = true, bancs = true,
	facades = true, congeres = true, arbres_neige = true }

hook.Add("MRP.SettingChanged", "MRP_Saisons.Illuminations", function(addon, key)
	if addon ~= S.ID or not REFRESH_KEYS[key] then return end

	timer.Create("MRP_Saisons.Illuminations", 0.3, 1, S.RefreshIlluminations)
end)

hook.Add("InitPostEntity", "MRP_Saisons.Ask", function()
	timer.Simple(3, function()
		net.Start(S.NetAsk)
		net.SendToServer()
	end)
end)

 
if IsValid(LocalPlayer()) then
	timer.Simple(1, function()
		net.Start(S.NetAsk)
		net.SendToServer()
	end)
end

 
 
 

local BUILD_PER_STEP = 4

timer.Create("MRP_Saisons.Decor", 0.5, 0, function()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	if not S.CvDecor:GetBool() then
		for id in pairs(S.Shown) do hide(id) end
		return
	end

	local eye = ply:EyePos()
	local far = S.DecorDistance()
	local farSq, dropSq = far * far, (far * 1.15) ^ 2
	local built = 0
	local want = {}

	for _, list in ipairs({ S.Data.decor or {}, S.AutoDecor }) do
		for _, d in ipairs(list) do
			local id = tostring(d.id)

			if S.Visible(d.f) and not S.Ecrase(id) then
				 
				local v = d._v
				if not v then v = vec(d.p) d._v = v end
				local dist = v:DistToSqr(eye)
				local s = S.Shown[id]

				if s then
					if dist > dropSq then hide(id) else want[id] = true end
				elseif dist < farSq and built < BUILD_PER_STEP then
					local e, star = build(d)

					if e then
						S.Shown[id] = { ent = e, sig = sigOf(d), star = star }
						want[id] = true
						built = built + 1
					end
				end
			end
		end
	end

	for id in pairs(S.Shown) do
		if not want[id] then hide(id) end
	end
end)

 
 
 









local MAT_STAR = CreateMaterial("mrp_saisons_etoile", "UnlitGeneric", {
	["$basetexture"] = "color/white", ["$vertexcolor"] = 1, ["$model"] = 0, ["$nocull"] = 1,
})

local GLOW = Material("sprites/light_glow02_add")

local starMesh

local function buildStarMesh()
	local rim = {}

	for k = 0, 9 do
		local a = math.rad(90 + k * 36)
		local r = (k % 2 == 0) and 1 or 0.42
		rim[k + 1] = Vector(math.cos(a) * r, 0, math.sin(a) * r)
	end

	local front, back = Vector(0, 0.32, 0), Vector(0, -0.32, 0)
	local tris = {}
	local light = Vector(0.4, 0.75, 0.55)
	light:Normalize()

	local function face(p1, p2, p3)
		local n = (p2 - p1):Cross(p3 - p1)
		n:Normalize()
		 
		local k = 0.72 + 0.28 * math.abs(n:Dot(light))
		local c = Color(255 * k, 215 * k, 110 * k)

		tris[#tris + 1] = { pos = p1, color = c }
		tris[#tris + 1] = { pos = p2, color = c }
		tris[#tris + 1] = { pos = p3, color = c }
	end

	for k = 1, 10 do
		local a, b = rim[k], rim[k % 10 + 1]
		face(front, b, a)
		face(back, a, b)
	end

	starMesh = Mesh()
	starMesh:BuildFromTriangles(tris)
end

local starMatrix = Matrix()
local starAng = Angle()
local starScale = Vector()
local starCol = Color(255, 255, 255)

hook.Add("PostDrawOpaqueRenderables", "MRP_Saisons.Etoiles", function(depth, sky)
	if depth or sky or not S.CvDecor:GetBool() then return end

	if not starMesh then
		local ok = pcall(buildStarMesh)
		if not ok then return end
	end

	local t = CurTime()

	render.SetMaterial(MAT_STAR)

	for _, shown in pairs(S.Shown) do
		local st = shown.star

		if st and IsValid(shown.ent) then
			starAng:SetUnpacked(0, (t * 25 + st.phase * 57) % 360, 0)
			starScale:SetUnpacked(st.size, st.size, st.size)
			starMatrix:Identity()
			starMatrix:Translate(st.pos)
			starMatrix:Rotate(starAng)
			starMatrix:Scale(starScale)

			cam.PushModelMatrix(starMatrix)
			starMesh:Draw()
			cam.PopModelMatrix()
		end
	end
end)

local function glowStar(st, t, eye, glow)
	local r, g, b = st.rgb[1], st.rgb[2], st.rgb[3]
	local tw = 0.85 + 0.15 * math.sin(t * 3.1 + st.phase)
	local s = st.size

	 
	starCol.r, starCol.g, starCol.b, starCol.a = r, g, b, 255 * math.Clamp(0.75 * glow * tw, 0, 1)
	render.DrawSprite(st.pos, s * 9, s * 9, starCol)

	 
	starCol.r, starCol.g, starCol.b = math.min(255, r + 120), math.min(255, g + 120), math.min(255, b + 120)
	starCol.a = 255 * math.Clamp(glow * tw, 0, 1)
	render.DrawSprite(st.pos, s * 3, s * 3, starCol)

	 
	local n = eye - st.pos
	n:Normalize()
	local rays = 255 * math.Clamp(glow * (0.55 + 0.45 * math.sin(t * 2.3 + st.phase * 2)), 0, 1)

	starCol.r, starCol.g, starCol.b, starCol.a = math.min(255, r + 60), math.min(255, g + 60), math.min(255, b + 60), rays
	render.DrawQuadEasy(st.pos, n, s * 0.7, s * 16, starCol, (t * 8) % 360)
	render.DrawQuadEasy(st.pos, n, s * 0.7, s * 16, starCol, (t * 8 + 90) % 360)
	starCol.a = rays * 0.6
	render.DrawQuadEasy(st.pos, n, s * 0.5, s * 10, starCol, (t * 8 + 45) % 360)
	render.DrawQuadEasy(st.pos, n, s * 0.5, s * 10, starCol, (t * 8 + 135) % 360)
end

hook.Add("PostDrawTranslucentRenderables", "MRP_Saisons.Etoiles", function(depth, sky)
	if depth or sky or not S.CvDecor:GetBool() then return end

	local day = (MRP_Cycle and MRP_Cycle.Running and MRP_Cycle.Running() and MRP_Cycle.GetFactors()) or 1
	local glow = Lerp(day, S.LightNight(), S.LightDay())
	if glow <= 0.01 then return end

	local t = CurTime()
	local eye = EyePos()

	render.SetMaterial(GLOW)

	for _, shown in pairs(S.Shown) do
		local st = shown.star
		if st and IsValid(shown.ent) then glowStar(st, t, eye, glow) end
	end
end)

 
 
 

 
 
 
local TAS = Vector(1.7, 0.5, 1.7)
local TAS_BAS = 9

S.Tas = S.Tas or {}    

local function tasFin(id)
	local set = MRP.Sync and MRP.Sync.Get(S.SyncEcrases)
	local back = set and tonumber(set[tonumber(id) or id] or set[tostring(id)])
	if not back then return 0 end

	return back - S.SnowmenRespawn() * 60 + S.SnowmenPile()
end

local function dropTas(id)
	local e = S.Tas[id]
	if IsValid(e) then e:Remove() end
	S.Tas[id] = nil
end

local function buildTas(d)
	if not isstring(d.m) or not string.find(d.m, "/bonhomme_neige", 1, true) then return end

	local e = ClientsideModel(d.m, RENDERGROUP_OPAQUE)
	if not IsValid(e) then return end

	e:DrawShadow(false)
	e:SetPos(vec(d.p) - Vector(0, 0, TAS_BAS * (tonumber(d.s) or 1)))
	e:SetAngles(ang(d.a))
	e:SetModelScale(tonumber(d.s) or 1, 0)
	for _, bg in ipairs(e:GetBodyGroups() or {}) do
		if bg.name ~= "mybody" then e:SetBodygroup(bg.id, 1) end
	end
	e:ManipulateBoneScale(0, TAS)

	return e
end

timer.Create("MRP_Saisons.Tas", 0.25, 0, function()
	local want = {}

	if S.CvDecor:GetBool() then
		local now = CurTime()

		for _, d in ipairs(S.Data.decor or {}) do
			local id = tostring(d.id)

			if S.Ecrase(id) and S.Visible(d.f) and now < tasFin(id) then
				want[id] = true
				if not IsValid(S.Tas[id]) then S.Tas[id] = buildTas(d) end
			end
		end
	end

	for id in pairs(S.Tas) do
		if not want[id] then dropTas(id) end
	end
end)

 
if MRP.Sync and MRP.Sync.OnChange then
	MRP.Sync.OnChange(S.SyncEcrases, "MRP_Saisons.Decor", function()
		for id in pairs(S.Shown) do
			if S.Ecrase(id) then hide(id) end
		end
	end)
end

 
hook.Add("ShutDown", "MRP_Saisons.Decor", function()
	for id in pairs(S.Shown) do hide(id) end
end)

net.Receive(S.NetStatus, function()
	MRP.Confirm("État des fêtes", MRP.Net.ReadString(3000), nil, { confirmLabel = "Fermer", cancelLabel = "Retour" })
end)

 
 
 














local TREE_SNOW_SCALE = 2       
local TREE_SNOW_FORCE = 0.9
local TREE_BARK = { "bark", "trunk", "tronc", "ecorce", "wood", "stump", "root" }

S.TreeSnowOrig = S.TreeSnowOrig or {}    

local snowRT, treeSnowOn = nil, false
 
 
local snowPainted, snowDirty = false, true
local foliageMats = {}                   

 
local function modelMaterials(m)
	local f = file.Open(m, "rb", "GAME")
	if not f then return {} end

	local names, dirs = {}, {}

	pcall(function()
		f:Seek(204)
		local tc, to, dc, dof = f:ReadLong(), f:ReadLong(), f:ReadLong(), f:ReadLong()
		if tc < 0 or tc > 64 or dc < 0 or dc > 16 then return end

		local function str(at)
			f:Seek(at)
			return string.lower(string.match(f:Read(128) or "", "^[^%z]*"))
		end

		 
		for i = 0, tc - 1 do
			f:Seek(to + i * 64)
			names[#names + 1] = str(to + i * 64 + f:ReadLong())
		end

		for i = 0, dc - 1 do
			f:Seek(dof + i * 4)
			dirs[#dirs + 1] = string.gsub(str(f:ReadLong()), "\\", "/")
		end
	end)

	f:Close()

	local out = {}

	for _, n in ipairs(names) do
		for _, d in ipairs(dirs) do
			local mat = Material(d .. n)

			if not mat:IsError() then
				out[#out + 1] = mat
				break
			end
		end
	end

	return out
end

local function isFoliage(mat)
	local name = string.lower(mat:GetName())
	for _, w in ipairs(TREE_BARK) do if string.find(name, w, 1, true) then return false end end

	local sh = string.lower(mat:GetShader() or "")

	return string.find(sh, "vertexlitgeneric", 1, true) ~= nil or string.find(sh, "unlitgeneric", 1, true) ~= nil
end

 
local function paintSnow()
	 
	 
	snowRT = snowRT or GetRenderTargetEx("mrp_saisons_neige_arbres2", 256, 256, RT_SIZE_NO_CHANGE,
		MATERIAL_RT_DEPTH_NONE, 16, CREATERENDERTARGETFLAGS_AUTOMIPMAP or 2, IMAGE_FORMAT_RGBA8888)

	local seed = 7
	local function rand()
		seed = (seed * 1103515245 + 12345) % 2147483648
		return seed / 2147483648
	end

	local poly = {}
	for i = 1, 16 do poly[i] = { x = 0, y = 0 } end

	render.PushRenderTarget(snowRT)
	render.OverrideAlphaWriteEnable(true, true)
	render.Clear(255, 255, 255, 40)
	cam.Start2D()
	 
	render.OverrideBlend(true, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD, BLEND_ONE, BLEND_ONE, BLENDFUNC_ADD)
	draw.NoTexture()
	surface.SetDrawColor(255, 255, 255, 30)

	for _ = 1, 46 do
		local x, y, r = rand() * 256, rand() * 256, 8 + rand() * 30

		for k = 0, 4 do
			local rr = r * (1 - k * 0.19)

			for dx = -256, 256, 256 do
				for dy = -256, 256, 256 do
					local cx, cy = x + dx, y + dy

					if cx + rr > 0 and cx - rr < 256 and cy + rr > 0 and cy - rr < 256 then
						for i = 1, 16 do
							local a = (i - 1) / 16 * math.pi * 2
							poly[i].x, poly[i].y = cx + math.cos(a) * rr, cy + math.sin(a) * rr
						end

						surface.DrawPoly(poly)
					end
				end
			end
		end
	end

	render.OverrideBlend(false)
	cam.End2D()
	render.OverrideAlphaWriteEnable(false)
	render.PopRenderTarget()
end

local function snowOn(mat)
	local name = mat:GetName()
	if S.TreeSnowOrig[name] then return end

	local d = mat:GetTexture("$detail")

	S.TreeSnowOrig[name] = {
		mat = mat, detail = (d and not d:IsError()) and d or nil,
		mode = mat:GetInt("$detailblendmode"), factor = mat:GetFloat("$detailblendfactor"),
		scale = mat:GetFloat("$detailscale"),
	}

	mat:SetTexture("$detail", snowRT)
	mat:SetInt("$detailblendmode", 2)
	mat:SetFloat("$detailblendfactor", TREE_SNOW_FORCE)
	mat:SetFloat("$detailscale", TREE_SNOW_SCALE)
	mat:Recompute()
end

 
local function restoreMat(o)
	local mat = o.mat

	mat:SetFloat("$detailblendfactor", o.factor or 0)
	if o.mode then mat:SetInt("$detailblendmode", o.mode) else mat:SetUndefined("$detailblendmode") end
	if o.scale then mat:SetFloat("$detailscale", o.scale) else mat:SetUndefined("$detailscale") end
	if o.detail then mat:SetTexture("$detail", o.detail) else mat:SetUndefined("$detail") end
	mat:Recompute()
end

local function treeSnowOff()
	for _, o in pairs(S.TreeSnowOrig) do restoreMat(o) end

	S.TreeSnowOrig = {}
	treeSnowOn = false
end

local function matsOf(m)
	local mats = foliageMats[m]

	if not mats then
		mats = {}
		for _, mat in ipairs(modelMaterials(m)) do
			if isFoliage(mat) then mats[#mats + 1] = mat end
		end
		foliageMats[m] = mats
	end

	return mats
end

local function treeSnowApply()
	local flat = {}

	for _, m in ipairs(S.Data and S.Data.nmodx or {}) do
		if isstring(m) then
			for _, mat in ipairs(matsOf(m)) do flat[mat:GetName()] = true end
		end
	end

	 
	for name, o in pairs(S.TreeSnowOrig) do
		if flat[name] then
			restoreMat(o)
			S.TreeSnowOrig[name] = nil
		end
	end

	for _, m in ipairs(S.Data and S.Data.nmod or {}) do
		if isstring(m) then
			for _, mat in ipairs(matsOf(m)) do
				if not flat[mat:GetName()] then snowOn(mat) end
			end
		end
	end

	treeSnowOn = true
end

 
hook.Add("PreDrawSkyBox", "MRP_Saisons.NeigeArbres", function()
	if not treeSnowOn then return end
	for _, o in pairs(S.TreeSnowOrig) do o.mat:SetFloat("$detailblendfactor", 0) end
end)

hook.Add("PostDrawSkyBox", "MRP_Saisons.NeigeArbres", function()
	if not treeSnowOn then return end
	for _, o in pairs(S.TreeSnowOrig) do o.mat:SetFloat("$detailblendfactor", TREE_SNOW_FORCE) end
end)

 
hook.Add("PreRender", "MRP_Saisons.NeigeArbres", function()
	local want = S.CvDecor:GetBool() and S.TreeSnowOn() and S.GroundWhite()

	if not want then
		if treeSnowOn then treeSnowOff() end
		return
	end

	 
	 
	if treeSnowOn and not snowDirty then return end

	snowDirty = false

	if not snowPainted then
		paintSnow()
		snowPainted = true
	end

	treeSnowApply()
end)

 
function S.TreeSnowRefresh()
	snowDirty = true
end

hook.Add("OnScreenSizeChanged", "MRP_Saisons.NeigeArbres", function()
	snowPainted, snowDirty = false, true
end)

 
treeSnowOff()

