-- oink.industries
-- lua source: addons/mrp_egouts/lua/mrp_egouts/sh_style.lua














local E = MRP_Egouts
local STYLE = "egouts"
E.Style = STYLE

 
local G
if E.GeoJSON then
	G = util.JSONToTable(E.GeoJSON) or {}
	E.GeoJSON = nil
	if SERVER then G.faces = nil end  
	E.Geo = G
else
	G = E.Geo or {}
end

local function V(t) return Vector(t[1], t[2], t[3]) end

 
local matNames = {}
for i, m in ipairs(G.materials or {}) do
	matNames[i] = "!mrp_egouts_" .. m.key
	if CLIENT then
		local params = { ["$basetexture"] = m.tex, ["$model"] = 0 }
		if m.key == "grille" then
			params["$alphatest"] = 1
			params["$nocull"] = 1
		end
		if m.scroll then
			 
			params["$color"] = "[0.42 0.45 0.34]"  
			params["Proxies"] = { TextureScroll = { texturescrollvar = "$basetexturetransform",
				texturescrollrate = 0.06, texturescrollangle = 90 } }
		end
		 
		 
		 
		local mat = CreateMaterial("mrp_egouts_" .. m.key, "LightmappedGeneric", params)
		if mat and m.tex then
			mat:SetTexture("$basetexture", m.tex)
			if params["$color"] then mat:SetVector("$color", Vector(0.42, 0.45, 0.34)) end
			mat:Recompute()
		end
	end
end

 
 
local function lightValue(L, p)
	local d = V(L.pos) - p
	local dist = math.max(d:Length(), 1)
	return math.max(L.color[1], L.color[2], L.color[3]) / (dist * dist)
end

 
local function cellAt(pt)
	local g = G.grid
	if not g then return nil end
	local nx, ny, nz = g.size[1], g.size[2], g.size[3]
	local bx = math.Round((pt.x - g.origin[1]) / g.step)
	local by = math.Round((pt.y - g.origin[2]) / g.step)
	local bz = math.Round((pt.z - g.origin[3]) / g.step)
	local best, bd
	for dz = -1, 1 do for dy = -2, 2 do for dx = -2, 2 do
		local x, y, z = bx + dx, by + dy, bz + dz
		if x >= 0 and y >= 0 and z >= 0 and x < nx and y < ny and z < nz then
			local c = g.cells[1 + x + y * nx + z * nx * ny]
			if istable(c) then
				local d = dx * dx + dy * dy + dz * dz
				if not bd or d < bd then best, bd = c, d end
			end
		end
	end end end
	return best
end

local function propEntry(p)
	local center = V(p.pos)
	local c = cellAt(center)
	local cube = {}
	for k = 0, 5 do
		cube[k + 1] = c and { c[k * 3 + 1], c[k * 3 + 2], c[k * 3 + 3] } or { 0.01, 0.01, 0.01 }
	end
	local order = {}
	for i, L in ipairs(G.lights) do
		local v = lightValue(L, center)
		if v > 1e-4 then order[#order + 1] = { i = i, v = v } end
	end
	table.sort(order, function(a, b) return a.v > b.v end)
	local lights = {}
	for n = 1, math.min(4, #order) do lights[n] = order[n].i - 1 end  
	return {
		kind = "static", model = p.model, pos = p.pos, ang = p.ang, skin = 0,
		solid = 0, scale = p.scale or { 1, 1, 1 }, cube = cube, lights = lights,
	}
end

local function buildMeta()
	if not G.bounds then return nil end
	local props = {}
	if CLIENT then
		for i, p in ipairs(G.props) do props[i] = propEntry(p) end
	end
	return {
		name = STYLE,
		origin = { 0, 0, 0 },
		mins = G.bounds[1], maxs = G.bounds[2],
		materials = matNames, matinfo = {}, fullbright = {},
		kinds = { "world" },
		props = props,
		lights = G.lights,
		light_grid = G.grid,
		 
		ents = { doors = {}, fires = {}, sprites = {}, mirrors = {}, skybuttons = {}, exits = {} },
	}
end

 
local function push(out, x, y, z, n, s, t, tu, tv, lu, lv)
	local k = #out
	out[k + 1], out[k + 2], out[k + 3] = x, y, z
	out[k + 4], out[k + 5], out[k + 6] = n[1], n[2], n[3]
	out[k + 7], out[k + 8], out[k + 9] = s[1], s[2], s[3]
	out[k + 10], out[k + 11], out[k + 12] = t[1], t[2], t[3]
	out[k + 13], out[k + 14] = tu, tv
	out[k + 15], out[k + 16] = lu, lv
	out[k + 17] = 0
end

 
 
 
 
local batches
local function buildBatches()
	if batches then return batches end
	local byMat = {}
	for _, f in ipairs(G.faces or {}) do
		local mi = f[1]
		local n = { f[2], f[3], f[4] }
		local s = { f[5], f[6], f[7] }
		local t = { f[8], f[9], f[10] }
		local k = f[11]
		local out = byMat[mi] or {}
		byMat[mi] = out
		local function vert(j)
			local b = 11 + (j - 1) * 7
			push(out, f[b + 1], f[b + 2], f[b + 3], n, s, t, f[b + 4], f[b + 5], f[b + 6], f[b + 7])
		end
		for i = 2, k - 1 do
			vert(1) vert(i + 1) vert(i)
		end
	end
	batches = {}
	for mi = 1, #G.materials do
		if byMat[mi] then batches[#batches + 1] = { mi = mi - 1, verts = byMat[mi] } end
	end
	return batches
end
E.BuildBatches = buildBatches

local function convexes()
	if E.CollisionsJSON then E.Convexes = nil end  
	if E.Convexes then return E.Convexes end
	local raw = E.CollisionsJSON and util.JSONToTable(E.CollisionsJSON) or {}
	E.CollisionsJSON = nil
	local out = {}
	for _, cv in ipairs(raw) do
		local c = {}
		for j, p in ipairs(cv) do c[j] = Vector(p[1], p[2], p[3]) end
		out[#out + 1] = c
	end
	E.Convexes = out
	return out
end

local function geometry(onBatch)
	if CLIENT then
		for _, b in ipairs(buildBatches()) do
			onBatch(b.mi, 0, #b.verts / AptInst.STRIDE, AptInst.FloatReader(b.verts))
		end
	end
	 
	return convexes()
end

 
 
function E.Reload()
	timer.Create("mrp_egouts.Reload", 0, 1, function() include("mrp_egouts/sh_style.lua") end)
end

 
if G.spawn then
	AptInst.Config.SpawnViews[STYLE] = { pos = V(G.spawn.pos), yaw = G.spawn.yaw }
end

AptInst.RegisterProcedural(STYLE, {
	name = "Égouts",
	kind = "Égouts",
	Meta = buildMeta,
	Geometry = geometry,
	LoadHeading = function() return "Égouts" end,
	LoadTitle = function() return "Sous les rues de Rockford" end,
})

 
 
 
 
if CLIENT then
	E.LMReady = nil  
	local DIR = "mrp_egouts"
	local got = {}             
	local asked = 0

	local function variant()
		local cv = GetConVar("aptinst_lightmap")
		local v = cv and cv:GetString() or "auto"
		if v == "ldr" or v == "hdr" then return v end
		if v == "hdrf" then return "hdr" end
		return render.GetHDREnabled() and "hdr" or "ldr"
	end

	 
	 
	 
	E.LMTry = E.LMTry or 0
	local function lmPath(v, crc)
		return DIR .. "/lm_" .. v .. "_" .. crc .. (E.LMTry > 0 and ("_" .. E.LMTry) or "") .. ".png"
	end

	local function install(v, crc)
		local path = lmPath(v, crc)
		if not file.Exists(path, "DATA") then return false end
		local m = Material("../data/" .. path, "smooth")
		local tex = m and m:GetTexture("$basetexture")
		if not tex or tex:IsError() then
			file.Delete(path)
			E.LMTry = E.LMTry + 1
			return false
		end
		AptInst.Render = AptInst.Render or {}
		AptInst.Render.lmCache = AptInst.Render.lmCache or {}
		AptInst.Render.lmCache[STYLE .. "_" .. v] = tex
		if v == "hdr" then AptInst.Render.lmCache[STYLE .. "_hdrf"] = tex end
		E.LMReady = v .. "_" .. crc
		return true
	end
	E.InstallLM = install

	 
	 
	 
	 
	do
		AptInst.Render = AptInst.Render or {}
		local cache = AptInst.Render.lmCache or {}
		AptInst.Render.lmCache = cache
		local black = Material("tools/toolsblack"):GetTexture("$basetexture")
		for _, v in ipairs({ "ldr", "hdr", "hdrf" }) do
			if black and not cache[STYLE .. "_" .. v] then cache[STYLE .. "_" .. v] = black end
		end
	end

	local function send(what, v)
		net.Start("mrp_egouts.LM") net.WriteString(what) net.WriteString(v) net.SendToServer()
	end

	net.Receive("mrp_egouts.LM", function()
		local what, v, crc = net.ReadString(), net.ReadString(), net.ReadString()
		if what == "info" then
			net.ReadUInt(32)
			 
			if not install(v, crc) then timer.Simple(0.6, function() send("get", v) end) end
		elseif what == "part" then
			local total, off = net.ReadUInt(32), net.ReadUInt(32)
			local data = net.ReadData(net.ReadUInt(16))
			local g = got[v]
			if not g or g.crc ~= crc then g = { crc = crc, total = total, parts = {}, have = 0 } got[v] = g end
			if not g.parts[off] then
				g.parts[off] = data
				g.have = g.have + #data
			end
			if g.have >= g.total then
				local keys = table.GetKeys(g.parts)
				table.sort(keys)
				local buf = {}
				for i, k in ipairs(keys) do buf[i] = g.parts[k] end
				file.CreateDir(DIR)
				file.Write(lmPath(v, crc), table.concat(buf))
				got[v] = nil
				install(v, crc)
			end
		end
	end)

	 
	timer.Create("mrp_egouts.LM", 1, 0, function()
		local lp = LocalPlayer()
		if not IsValid(lp) or lp:GetNW2Int("AptInstID", 0) == 0 then return end
		local v = variant()
		if E.LMReady and E.LMReady:sub(1, #v) == v then return end
		local inside = false
		for _, sh in MRP.EachOfClass("aptinst_shell") do
			if sh.GetStyle and sh:GetStyle() == STYLE and sh.GetInstanceID and sh:GetInstanceID() == lp:GetNW2Int("AptInstID", 0) then
				inside = true
				break
			end
		end
		if not inside or RealTime() < asked then return end
		asked = RealTime() + 5
		send("ask", v)
	end)
	E.LMAskNow = function() asked = 0 end
end

 
 
local W = G.water
local WADE = {}
for i = 1, 8 do WADE[i] = "player/footsteps/wade" .. i .. ".wav" end

local shellCache, shellCacheAt = {}, {}
local function sewerShell(ply)
	local id = ply:GetNW2Int("AptInstID", 0)
	if id == 0 then return nil end
	local now = CurTime()
	if (shellCacheAt[id] or 0) > now and IsValid(shellCache[id]) then return shellCache[id] end
	shellCacheAt[id] = now + 1
	shellCache[id] = nil
	for _, sh in MRP.EachOfClass("aptinst_shell") do
		if sh.GetStyle and sh:GetStyle() == STYLE and sh:GetInstanceID() == id then shellCache[id] = sh break end
	end
	return shellCache[id]
end
E.SewerShell = sewerShell

 
local function waterDist(lp)
	if not W then return math.huge end
	local best = math.huge
	for _, r in ipairs(W.rects) do
		local dx = math.max(r[1] - lp.x, 0, lp.x - r[3])
		local dy = math.max(r[2] - lp.y, 0, lp.y - r[4])
		local d = dx * dx + dy * dy
		if d < best then best = d end
	end
	return math.sqrt(best)
end

local function inWater(ply, pos)
	local sh = sewerShell(ply)
	if not sh or not W then return false end
	local lp = pos - sh:GetPos()
	return lp.z < W.z + 4 and waterDist(lp) == 0, sh
end
E.InWater = inWater

 
 
 
 
local function emitFor(ply, pos, snd, lvl, vol, scale)
	local ed = EffectData()
	ed:SetOrigin(pos)
	ed:SetScale(scale)
	if SERVER then
		local rf = RecipientFilter()
		rf:AddPAS(pos)
		rf:RemovePlayer(ply)
		ply:EmitSound(snd, lvl, math.random(94, 106), vol, CHAN_BODY, 0, 0, rf)
		util.Effect("watersplash", ed, true, rf)
	elseif IsFirstTimePredicted() then
		ply:EmitSound(snd, lvl, math.random(94, 106), vol, CHAN_BODY)
		util.Effect("watersplash", ed)
	end
end

hook.Add("PlayerFootstep", "mrp_egouts.Eau", function(ply, pos, foot, snd, vol)
	local wet, sh = inWater(ply, pos)
	if not wet then return end
	emitFor(ply, Vector(pos.x, pos.y, sh:GetPos().z + W.z), WADE[math.random(#WADE)], 60, math.Clamp(vol, 0.15, 0.45), 2)
	return true
end)

 
hook.Add("OnPlayerHitGround", "mrp_egouts.Eau", function(ply, inWaterEngine, onFloater, speed)
	if speed < 180 then return end
	local wet, sh = inWater(ply, ply:GetPos())
	if not wet then return end
	local p = ply:GetPos()
	emitFor(ply, Vector(p.x, p.y, sh:GetPos().z + W.z), "ambient/water/water_splash" .. math.random(1, 3) .. ".wav", 65, 0.45, 6)
end)

if CLIENT then
	 
	 
	 
	 
	 
	if E.AmbLoops then for _, snd in pairs(E.AmbLoops) do if snd then snd:Stop() end end end
	E.AmbLoops = {}
	E.AmbNext = {}
	local loops = E.AmbLoops
	local LOOPS = {
		air = { "ambient/atmosphere/sewer_air1.wav", 0.1 },
		eau = { "ambient/water/water_flow_loop1.wav", 0 },
	}
	local nextDrip = 0

	 
	 
	 
	local function waterVolume(rel)
		local best = 0
		for _, src in ipairs(W and W.sources or {}) do
			local dx = math.max(src[1] - rel.x, 0, rel.x - src[3])
			local dy = math.max(src[2] - rel.y, 0, rel.y - src[4])
			local v = src[6] * math.Clamp(1 - math.sqrt(dx * dx + dy * dy) / src[5], 0, 1)
			if v > best then best = v end
		end
		return best
	end

	local function stopAll()
		for k, s in pairs(loops) do if s then s:Stop() end loops[k] = nil end
		E.AmbNext = {}
	end

	timer.Create("mrp_egouts.Ambiance", 0.25, 0, function()
		local lp = LocalPlayer()
		local sh = IsValid(lp) and sewerShell(lp)
		if not sh then
			if next(loops) then stopAll() end
			return
		end
		local rel = lp:GetPos() - sh:GetPos()
		for k, def in pairs(LOOPS) do
			local s = loops[k]
			if not s then
				s = CreateSound(lp, def[1])
				loops[k] = s
			end
			local vol = def[2]
			if k == "eau" then vol = waterVolume(rel) end
			 
			 
			if not s:IsPlaying() and (E.AmbNext[k] or 0) < CurTime() then
				s:PlayEx(vol, 100)
				E.AmbNext[k] = CurTime() + math.max(SoundDuration(def[1]) or 0, 2)
			else
				s:ChangeVolume(vol, 0.3)
			end
		end
		if CurTime() > nextDrip then
			nextDrip = CurTime() + math.Rand(3, 8)
			local near = math.random() < 0.6
			local snd = near and ("ambient/water/drip" .. math.random(1, 4) .. ".wav")
				or ("ambient/water/distant_drip" .. math.random(1, 4) .. ".wav")
			local off = VectorRand() * (near and 220 or 600)
			off.z = math.abs(off.z) * 0.3 + 60
			sound.Play(snd, lp:GetPos() + off, near and 55 or 65, math.random(90, 110), near and 0.2 or 0.25)
		end
	end)
end

 
 
 
 
 
if CLIENT then
	local DIR = "mrp_egouts"
	local parts, have, total, crc0 = {}, 0, 0, nil

	local function useBlob(blob, crc)
		local all = util.Decompress(blob)
		local cut = all and string.find(all, "\1", 1, true)
		if not cut then return false end
		E.GeoJSON = string.sub(all, 1, cut - 1)
		E.CollisionsJSON = string.sub(all, cut + 1)
		E.GeoCRC = crc
		include("mrp_egouts/sh_style.lua")
		return true
	end

	net.Receive("mrp_egouts.Geo", function()
		local what, crc = net.ReadString(), net.ReadString()
		if what == "info" then
			net.ReadUInt(32)
			if E.GeoCRC == crc then return end
			local path = DIR .. "/geo_" .. crc .. ".dat"
			local blob = file.Exists(path, "DATA") and file.Read(path, "DATA")
			if blob and useBlob(blob, crc) then return end
			 
			timer.Simple(0.6, function() net.Start("mrp_egouts.Geo") net.WriteString("get") net.SendToServer() end)
		elseif what == "part" then
			local tot, off = net.ReadUInt(32), net.ReadUInt(32)
			local data = net.ReadData(net.ReadUInt(16))
			if crc0 ~= crc then parts, have, total, crc0 = {}, 0, tot, crc end
			if not parts[off] then parts[off] = data have = have + #data end
			if have >= total then
				local keys = table.GetKeys(parts)
				table.sort(keys)
				local buf = {}
				for i, k in ipairs(keys) do buf[i] = parts[k] end
				local blob = table.concat(buf)
				parts, have, crc0 = {}, 0, nil
				file.CreateDir(DIR)
				file.Write(DIR .. "/geo_" .. crc .. ".dat", blob)
				useBlob(blob, crc)
			end
		end
	end)

	 
	 
	timer.Remove("mrp_egouts.GeoAsk")
	hook.Remove("InitPostEntity", "mrp_egouts.Geo")
end

 
 
 
 
if CLIENT then
	hook.Add("PreDrawTranslucentRenderables", "mrp_egouts.Lampe", function(depth, sky)
		if depth or sky or not render.RenderFlashlights then return end
		local sh = AptInst.CurrentShell and AptInst.CurrentShell()
		if not IsValid(sh) or sh:GetStyle() ~= STYLE then return end
		local data = AptInst.Render and AptInst.Render.data and AptInst.Render.data[STYLE]
		if not data then return end
		local base = sh:GetPos()
		render.RenderFlashlights(function()
			local m = Matrix()
			m:SetTranslation(base)
			cam.PushModelMatrix(m)
			for _, b in ipairs(data.opaque) do
				render.SetMaterial(b.mat)
				for _, msh in ipairs(b.meshes) do msh:Draw() end
			end
			cam.PopModelMatrix()
		end)
	end)
end

 
 
 
 
 
if CLIENT then
	local PATTERNS = {
		"mmamammmmammamamaaamammma",                     
		"mmmmmmmmmmmmmmmmmmmmammmmamaaammmmmmmmmmmmmm",  
	}
	local RATE = 6             
	local MAX_PT = 3           
	local NEAR = 1600          
	local GLOW = Material("sprites/light_glow02_add")  
	local WARM = Color(255, 178, 96)

	local function level(L, i)
		local pat = PATTERNS[L.flicker] or PATTERNS[1]
		local k = math.floor(CurTime() * RATE + i * 7.3) % #pat + 1
		return (pat:byte(k) - 97) / 12           
	end

	if E.FlickerPT then for _, pt in pairs(E.FlickerPT) do if IsValid(pt) then pt:Remove() end end end
	E.FlickerPT = {}
	local pts = E.FlickerPT

	local function clear()
		for k, pt in pairs(pts) do if IsValid(pt) then pt:Remove() end pts[k] = nil end
	end

	local function sewerBase()
		local sh = AptInst.CurrentShell and AptInst.CurrentShell()
		if not IsValid(sh) or sh:GetStyle() ~= STYLE then return nil end
		return sh:GetPos()
	end

	hook.Add("Think", "mrp_egouts.Gresille", function()
		local base = sewerBase()
		if not base or not G.lights then
			if next(pts) then clear() end
			return
		end
		local eye = EyePos()
		local near = {}
		for i, L in ipairs(G.lights) do
			if L.flicker then
				local wp = base + V(L.pos)
				local d = wp:DistToSqr(eye)
				if d < NEAR * NEAR then near[#near + 1] = { i = i, L = L, wp = wp, d = d } end
			end
		end
		table.sort(near, function(a, b) return a.d < b.d end)
		local used = {}
		for n = 1, math.min(MAX_PT, #near) do
			local it = near[n]
			used[it.i] = true
			local pt = pts[it.i]
			if not IsValid(pt) then
				pt = ProjectedTexture()
				pt:SetTexture("effects/flashlight/soft")
				pt:SetEnableShadows(false)
				pt:SetFOV(150)
				pt:SetNearZ(4)
				pt:SetFarZ(460)
				pt:SetColor(WARM)
				pt:SetPos(it.wp)
				pt:SetAngles(Angle(90, 0, 0))
				pts[it.i] = pt
			end
			pt:SetBrightness(1.1 * level(it.L, it.i))
			pt:Update()
		end
		for k, pt in pairs(pts) do
			if not used[k] then
				if IsValid(pt) then pt:Remove() end
				pts[k] = nil
			end
		end
	end)

	 
	hook.Add("PostDrawTranslucentRenderables", "mrp_egouts.Halos", function(depth, sky)
		if depth or sky then return end
		local base = sewerBase()
		if not base or not G.lights then return end
		local eye = EyePos()
		render.SetMaterial(GLOW)
		for i, L in ipairs(G.lights) do
			if L.kind == "neon" then
				local wp = base + V(L.pos)
				if wp:DistToSqr(eye) < NEAR * NEAR then
					local v = L.flicker and level(L, i) or 1
					if v > 0.05 then
						render.DrawSprite(wp + Vector(0, 0, 4), 30, 30, Color(WARM.r, WARM.g, WARM.b, 70 * v))
					end
				end
			end
		end
	end)
end

 








if CLIENT then
	timer.Create("mrp_egouts.Coque", 1, 0, function()
		if not AptInst.GetMeta(STYLE) then return end
		for _, sh in MRP.EachOfClass("aptinst_shell") do
			if sh.GetStyle and sh:GetStyle() == STYLE and sh.BuildPhysics and (sh.EgoutsRebuilt or 0) < RealTime() then
				local phys = sh:GetPhysicsObject()
				if sh.PhysStyle ~= STYLE or not IsValid(phys) or sh:GetSolid() ~= SOLID_VPHYSICS then
					sh.EgoutsRebuilt = RealTime() + 5
					sh.PhysStyle = nil
					sh:BuildPhysics()
				end
			end
		end
	end)
end

 













if CLIENT then
	local since = {}   
	local fixedAt = {}  
	local WAIT = { coque = 3, lieu = 3, suivi = 4, rendu = 2, lumiere = 15 }
	local AGAIN = 8    

	local function sewerShell(id)
		for _, sh in MRP.EachOfClass("aptinst_shell") do
			if sh.GetStyle and sh:GetStyle() == STYLE and sh.GetInstanceID and sh:GetInstanceID() == id then
				return sh
			end
		end
	end

	local function report(what, state)
		net.Start("mrp_egouts.Garde")
			net.WriteString(what)
			net.WriteString(string.sub(state, 1, 240))
		net.SendToServer()
	end

	timer.Create("mrp_egouts.Garde", 1, 0, function()
		local lp = LocalPlayer()
		local sid = GetGlobal2Int("mrp_egouts.Inst", 0)
		if not IsValid(lp) or sid == 0 or lp:GetNW2Int("AptInstID", 0) ~= sid then
			if next(since) then since = {} end
			return
		end

		local now = RealTime()
		local sh = sewerShell(sid)
		local okShell = IsValid(sh) and not sh:IsDormant()
		local meta = AptInst.GetMeta(STYLE) ~= nil
		local cur = AptInst.CurrentShell and AptInst.CurrentShell()
		local followed = okShell and cur == sh
		local R = AptInst.Render
		local built = R and R.data and R.data[STYLE] and true or false
		local loading = AptInst.Loading and true or false
		local lit = E.LMReady ~= nil

		 
		local missing
		if not okShell then missing = "coque"
		elseif not meta then missing = "lieu"
		elseif not followed then missing = "suivi"
		elseif not built and not loading then missing = "rendu"
		elseif not lit then missing = "lumiere" end

		for k in pairs(since) do if k ~= missing then since[k] = nil end end
		if not missing then return end
		since[missing] = since[missing] or now
		if now - since[missing] < WAIT[missing] or (fixedAt[missing] or 0) > now then return end
		fixedAt[missing] = now + AGAIN

		local pos = IsValid(sh) and (lp:GetPos() - sh:GetPos()) or lp:GetPos()
		local state = string.format("coque=%s dormante=%s lieu=%s suivie=%s autre=%s rendu=%s charge=%s %s lum=%s geo=%s pos=%d,%d,%d",
			tostring(IsValid(sh)), tostring(IsValid(sh) and sh:IsDormant()), tostring(meta), tostring(followed),
			tostring(IsValid(cur) and cur ~= sh), tostring(built), tostring(loading), tostring(AptInst.LoadLabel or "-"),
			tostring(E.LMReady or "-"), tostring(E.GeoCRC or "-"), pos.x, pos.y, pos.z)
		report(missing, state)

		if missing == "lieu" then
			net.Start("mrp_egouts.Geo") net.WriteString("ask") net.SendToServer()
		elseif missing == "rendu" then
			AptInst.StartLoad(sh)
		elseif missing == "lumiere" then
			if E.LMAskNow then E.LMAskNow() end
		end
		 
		 
	end)
end

