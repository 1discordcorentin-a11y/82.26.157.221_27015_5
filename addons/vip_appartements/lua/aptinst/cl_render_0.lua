-- oink.industries
-- lua source: addons/vip_appartements/lua/aptinst/cl_render.lua














local C = AptInst.Config

local cv_variant = CreateClientConVar("aptinst_lightmap", "auto", true, false,
	"Encodage des lightmaps : auto, ldr, hdr, hdrf")
local cv_scale = CreateClientConVar("aptinst_lightscale", "1", true, false,
	"Multiplicateur d'éclairage des modèles")
local cv_bumplm = CreateClientConVar("aptinst_bumplightmaps", "1", true, false,
	"Utilise les lightmaps directionnelles (bump)")
local cv_propdist = CreateClientConVar("aptinst_propdistance", "3000", true, false,
	"Distance max d'affichage des meubles")

AptInst.Render = AptInst.Render or {}
local R = AptInst.Render

 
local function lightmapVariant()
	local v = cv_variant:GetString()
	if v == "ldr" or v == "hdr" or v == "hdrf" then return v end
	return render.GetHDREnabled() and "hdr" or "ldr"
end

 
 
 
 
local function lightmapTexture(style)
	 
	local proc = AptInst.Procedural and AptInst.Procedural[style]
	if proc and proc.Lightmap then style = proc.Lightmap end
	local key = style .. "_" .. lightmapVariant()
	R.lmCache = R.lmCache or {}
	if R.lmCache[key] == nil then
		local m = CreateMaterial("aptinst_lm_" .. key, "UnlitGeneric", {
			["$basetexture"] = "aptinst/lm/" .. key,
		})
		local tex = m:GetTexture("$basetexture")
		R.lmCache[key] = (tex and not tex:IsError()) and tex or false
	end
	return R.lmCache[key] or nil
end

 
local TRANSLUCENT_FLAGS = 0x200000 + 0x80  

local function vec(t) return Vector(t[1], t[2], t[3]) end

 
 
local function buildLight(l, base)
	return {
		spot = l.type == 2,
		pos = vec(l.pos) + base,
		color = vec(l.color),
		c = l.c, l = l.l, q = l.q, radius = l.radius or 0,
		dir = l.dir and vec(l.dir),
		stopdot = l.inner and math.cos(math.rad(l.inner / 2)),
		stopdot2 = l.outer and math.cos(math.rad(l.outer / 2)),
		exponent = l.exponent,
	}
end

 
local function localLight(L, p)
	local d = L.pos - p
	local dist = math.max(d:Length(), 1)
	if L.radius > 0 and dist > L.radius then return nil end
	local att = L.c + L.l * dist + L.q * dist * dist
	if att <= 0 then return nil end
	local k = 1 / att
	if L.spot then
		local dot = -(d / dist):Dot(L.dir)
		if dot <= L.stopdot2 then return nil end
		if dot < L.stopdot then
			local f = (dot - L.stopdot2) / math.max(L.stopdot - L.stopdot2, 1e-4)
			if L.exponent and L.exponent ~= 0 and L.exponent ~= 1 then f = f ^ L.exponent end
			k = k * f
		end
	end
	return {
		type = MATERIAL_LIGHT_POINT,
		color = L.color * k,
		pos = L.pos,
		constantFalloff = 1, linearFalloff = 0, quadraticFalloff = 0,
	}
end

local function localLights(list, p)
	local out = {}
	for _, L in ipairs(list) do
		local ll = localLight(L, p)
		if ll then out[#out + 1] = ll end
	end
	return out
end

local function applyLighting(cube, lights)
	local s = cv_scale:GetFloat()
	render.SuppressEngineLighting(true)
	for i = 0, 5 do
		render.SetModelLighting(i, cube[i * 3 + 1] * s, cube[i * 3 + 2] * s, cube[i * 3 + 3] * s)
	end
	render.SetLocalModelLights(lights or {})
end

 
local function lightingAt(shell, pos)
	local style = shell:GetStyle()
	local cell = AptInst.LightAt(style, pos - shell:GetPos())
	if not cell then return { 0.2, 0.2, 0.2, 0.2, 0.2, 0.2, 0.2, 0.2, 0.2, 0.2, 0.2, 0.2, 0.2, 0.2, 0.2, 0.2, 0.2, 0.2 }, {} end
	local src = {}
	local all = R.lights
	for i = 19, #cell do
		local l = all and all[-cell[i]]
		if l then src[#src + 1] = l end
	end
	return cell, localLights(src, pos)
end
AptInst.LightingAt = lightingAt

 
 
 
 
 
 
 
 
 
 
 
 
 
 
local imposed = true

local function lightEntity(shell, ent)
	local cube, lights = lightingAt(shell, ent:WorldSpaceCenter())
	applyLighting(cube, lights)
	imposed = true
end

local function restoreLighting()
	if not imposed then return end
	imposed = false
	render.SetLocalModelLights({})
	render.SuppressEngineLighting(false)
end
AptInst.RestoreLighting = restoreLighting

 
 
 
local loadDeadline
local function maybeYield()
	if loadDeadline and SysTime() > loadDeadline and coroutine.running() then
		coroutine.yield()
	end
end

local function setProgress(frac, label)
	AptInst.LoadProgress = frac
	if label then AptInst.LoadLabel = label end
end

 
function AptInst.GetRenderData(style)
	R.data = R.data or {}
	if R.data[style] ~= nil then return R.data[style] or nil end
	local meta = AptInst.GetMeta(style)
	if not meta then return nil end

	local t0 = SysTime()
	local chunk = C.MeshChunk
	local bump = cv_bumplm:GetBool()
	local opaque, translucent = {}, {}
	local nverts = 0

	 
	 
	 
	local fix = AptInst.FixFor(style)
	local full = fix ~= nil
	for _, name in ipairs(fix and fix.lightmaps or {}) do
		local tex = lightmapTexture(name)
		if not tex or tex:IsError() then full = false end
	end
	local function applies(e)
		return not e.only or (e.only == "lm") == full
	end
	local cuts
	for _, box in ipairs(AptInst.FixCuts(style) or {}) do
		if applies(box) then
			cuts = cuts or {}
			cuts[#cuts + 1] = box
		end
	end
	local ncut = 0

	 
	local function readVertex(f, t)
		for k = 1, 17 do t[k] = f:ReadFloat() end
	end

	local function emitVertex(t, px, py, pz)
		mesh.Position(Vector(px or t[1], py or t[2], pz or t[3]))
		mesh.Normal(Vector(t[4], t[5], t[6]))
		mesh.TangentS(Vector(t[7], t[8], t[9]))
		mesh.TangentT(Vector(t[10], t[11], t[12]))
		mesh.TexCoord(0, t[13], t[14])
		mesh.TexCoord(1, t[15], t[16])
		if bump then mesh.TexCoord(2, t[17], 0) end
		mesh.Color(255, 255, 255, 255)
		mesh.AdvanceVertex()
	end

	 
	 
	 
	local function isCut(a, b, c)
		for _, box in ipairs(cuts) do
			local lo, hi = box.mins, box.maxs
			local inside = true
			for _, t in ipairs({ a, b, c }) do
				if t[1] < lo[1] or t[1] > hi[1] or t[2] < lo[2] or t[2] > hi[2] or t[3] < lo[3] or t[3] > hi[3] then
					inside = false
					break
				end
			end
			if inside then return true end
		end
		return false
	end

	local function addEntry(matname, kindname, meshes, lm)
		local mat = Material(matname)
		local info = meta.matinfo and meta.matinfo[matname]
		local trans = bit.band(mat:GetInt("$flags") or 0, TRANSLUCENT_FLAGS) ~= 0
			or (info and (info.translucent or info.additive))
		local entry = { mat = mat, meshes = meshes, kind = kindname, name = matname, lm = lm }
		if trans or kindname == "water" then
			translucent[#translucent + 1] = entry
		else
			opaque[#opaque + 1] = entry
		end
	end

	local va, vb, vc = {}, {}, {}

	AptInst.ReadGeometry(style, function(mi, kind, nv, f)
		local matname = meta.materials[mi + 1]
		local kindname = meta.kinds[kind + 1]
		local mat = Material(matname)
		local meshes = {}
		local left = nv
		while left > 0 do
			local n = math.min(left, chunk)
			local m = Mesh(mat)
			mesh.Begin(m, MATERIAL_TRIANGLES, n / 3)
			for _ = 1, n / 3 do
				readVertex(f, va) readVertex(f, vb) readVertex(f, vc)
				if cuts and isCut(va, vb, vc) then
					ncut = ncut + 1
					emitVertex(va) emitVertex(vb, va[1], va[2], va[3]) emitVertex(vc, va[1], va[2], va[3])
				else
					emitVertex(va) emitVertex(vb) emitVertex(vc)
				end
			end
			mesh.End()
			meshes[#meshes + 1] = m
			left = left - n
			setProgress(0.5 * f:Tell() / math.max(f:Size(), 1), "Construction de l'appartement")
			maybeYield()
		end
		nverts = nverts + nv
		addEntry(matname, kindname, meshes)
	end)

	 
	local nadd = 0
	for _, add in ipairs(fix and fix.add or {}) do
		if applies(add) then
			local m = Mesh(Material(add.mat))
			mesh.Begin(m, MATERIAL_TRIANGLES, #add.verts / 3)
			for _, t in ipairs(add.verts) do emitVertex(t) end
			mesh.End()
			nverts = nverts + #add.verts
			nadd = nadd + 1
			addEntry(add.mat, "world", { m }, add.lm)
		end
	end
	if fix then
		MsgN(string.format("[AptInst] %s : corrections %s, %d triangle(s) effacé(s), %d lot(s) ajouté(s)",
			style, full and "complètes" or "de repli", ncut, nadd))
	end

	local data = { opaque = opaque, translucent = translucent, meta = meta }
	R.data[style] = data
	MsgN(string.format("[AptInst] %s : %d sommets, %d lots, %.0f ms", style, nverts,
		#opaque + #translucent, (SysTime() - t0) * 1000))
	return data
end

 
 
 
 
local cv_lights = CreateClientConVar("aptinst_modellights", "2", true, false,
	"Lampes dynamiques par meuble (0-4), le reste est intégré à l'ambiance")

local DIRS6 = { Vector(1, 0, 0), Vector(-1, 0, 0), Vector(0, 1, 0), Vector(0, -1, 0), Vector(0, 0, 1), Vector(0, 0, -1) }
local transCache = {}

local function modelIsTranslucent(ent)
	local model = ent:GetModel()
	if transCache[model] == nil then
		transCache[model] = false
		for _, m in ipairs(ent:GetMaterials()) do
			if bit.band(Material(m):GetInt("$flags") or 0, TRANSLUCENT_FLAGS) ~= 0 then
				transCache[model] = true
				break
			end
		end
	end
	return transCache[model]
end

 
local function splitLights(lights, cube, center, n)
	table.sort(lights, function(a, b)
		return math.max(a.color.x, a.color.y, a.color.z) > math.max(b.color.x, b.color.y, b.color.z)
	end)
	local keep = {}
	for i, l in ipairs(lights) do
		if i <= n then
			keep[#keep + 1] = l
		else
			local L = (l.pos - center):GetNormalized()
			for k = 1, 6 do
				local w = math.max(0, DIRS6[k]:Dot(L))
				cube[k * 3 - 2] = cube[k * 3 - 2] + l.color.x * w
				cube[k * 3 - 1] = cube[k * 3 - 1] + l.color.y * w
				cube[k * 3] = cube[k * 3] + l.color.z * w
			end
		end
	end
	return keep
end

local function clearProps()
	for _, list in pairs(R.props or {}) do
		if istable(list) then
			for _, d in ipairs(list) do
				if IsValid(d.ent) then d.ent:Remove() end
			end
		end
	end
	R.props = nil
	if IsValid(R.sky) then R.sky:Remove() end
	R.sky = nil
end

local function buildProps(shell)
	clearProps()
	local meta = AptInst.GetMeta(shell:GetStyle())
	local base = shell:GetPos()
	R.lights = {}
	for i, l in ipairs(meta.lights or {}) do R.lights[i] = buildLight(l, base) end
	local nl = math.Clamp(cv_lights:GetInt(), 0, 4)

	local opaque, translucent = {}, {}
	local total = #meta.props
	for i, p in ipairs(meta.props) do
		setProgress(0.5 + 0.4 * i / total, "Installation des meubles")
		maybeYield()
		local ent = ClientsideModel(p.model, RENDERGROUP_OTHER)
		if IsValid(ent) then
			ent:SetNoDraw(true)
			ent:DrawShadow(false)  
			local ang = Angle(p.ang[1], p.ang[2], p.ang[3])
			ent:SetPos(base + vec(p.pos))
			ent:SetAngles(ang)
			ent:SetSkin(p.skin or 0)
			if p.body and p.body ~= 0 then ent:SetBodyGroups(tostring(p.body)) end
			local sc = istable(p.scale) and p.scale or { p.scale or 1, p.scale or 1, p.scale or 1 }
			if sc[1] ~= 1 or sc[2] ~= 1 or sc[3] ~= 1 then
				local m = Matrix()
				m:Scale(Vector(sc[1], sc[2], sc[3]))
				ent:EnableMatrix("RenderMultiply", m)
			end
			ent:SetupBones()

			local mins, maxs = ent:GetModelBounds()
			local wc = (mins + maxs) * 0.5
			wc:Rotate(ang)
			local center = base + vec(p.pos) + wc
			local c = p.cube
			local cube = { c[1][1], c[1][2], c[1][3], c[2][1], c[2][2], c[2][3], c[3][1], c[3][2], c[3][3],
				c[4][1], c[4][2], c[4][3], c[5][1], c[5][2], c[5][3], c[6][1], c[6][2], c[6][3] }
			local src = {}
			for _, li in ipairs(p.lights or {}) do src[#src + 1] = R.lights[li + 1] end
			local lights = splitLights(localLights(src, center), cube, center, nl)

			local d = {
				ent = ent, center = center,
				radius = (maxs - mins):Length() * 0.5 * math.max(sc[1], sc[2], sc[3]),
				color = p.tint and (p.tint[1] < 255 or p.tint[2] < 255 or p.tint[3] < 255)
					and { p.tint[1] / 255, p.tint[2] / 255, p.tint[3] / 255 } or nil,
				cube = cube, lights = lights,
				fade = (p.fade or 0) > 0 and p.fade or nil,
			}
			if modelIsTranslucent(ent) then translucent[#translucent + 1] = d else opaque[#opaque + 1] = d end
		end
	end
	R.props = { opaque = opaque, translucent = translucent, shell = shell }
	 
	R.sky = meta.skysphere and ClientsideModel(meta.skysphere.model, RENDERGROUP_OTHER) or nil
	if IsValid(R.sky) then R.sky:SetNoDraw(true) R.sky:DrawShadow(false) end
	MsgN(string.format("[AptInst] %d meubles (%d translucides)", #opaque + #translucent, #translucent))
end

 
local function visibleFrom(eye, fwd, cosHalf, d, maxDist)
	local dir = d.center - eye
	local dist = dir:Length()
	if dist <= d.radius then return true end
	if dist - d.radius > maxDist then return false end
	if d.fade and dist - d.radius > d.fade then return false end
	local r = d.radius / dist
	if r < 0.0025 then return false end  
	local c = fwd:Dot(dir) / dist
	local s = math.sqrt(math.max(0, 1 - c * c))
	local cr = math.sqrt(math.max(0, 1 - r * r))
	return c * cr + s * r >= cosHalf
end

local drawErrorSaid = {}  

local function drawProps(list)
	 
	 
	 
	 
	local view = AptInst.ViewOverride or (render.GetViewSetup and render.GetViewSetup()) or {}
	local eye = view.origin or EyePos()
	local fwd = (view.angles or EyeAngles()):Forward()
	local fov = view.fov or 90
	local aspect = view.aspect or (ScrW() / ScrH())
	 
	 
	local wide = math.max(1, aspect * 0.75)
	local half = math.atan(math.tan(math.rad(fov) / 2) * wide * math.sqrt(1 + 1 / (aspect * aspect)))
	local cosHalf = math.cos(math.min(half + math.rad(10), math.pi * 0.49))
	local maxDist = cv_propdist:GetFloat()
	local s = cv_scale:GetFloat()

	render.SuppressEngineLighting(true)
	 
	 
	local ok, err = pcall(function()
	for i = 1, #list do
		local d = list[i]
		if visibleFrom(eye, fwd, cosHalf, d, maxDist) then
			local cube = d.cube
			for k = 0, 5 do
				render.SetModelLighting(k, cube[k * 3 + 1] * s, cube[k * 3 + 2] * s, cube[k * 3 + 3] * s)
			end
			render.SetLocalModelLights(d.lights)
			if d.color then
				render.SetColorModulation(d.color[1], d.color[2], d.color[3])
				d.ent:DrawModel()
				render.SetColorModulation(1, 1, 1)
			else
				d.ent:DrawModel()
			end
		end
	end
	end)
	render.SetColorModulation(1, 1, 1)
	render.SetLocalModelLights({})
	render.SuppressEngineLighting(false)
	if not ok and not drawErrorSaid[tostring(err)] then
		drawErrorSaid[tostring(err)] = true
		ErrorNoHalt("[AptInst] meubles du lieu : " .. tostring(err) .. "\n")
	end
end

cvars.AddChangeCallback("aptinst_modellights", function()
	if R.props and IsValid(R.props.shell) then buildProps(R.props.shell) end
end, "AptInst")

 
local current

function AptInst.CurrentShell()
	 
	if R.view and R.view.capturing then return nil end
	return IsValid(current) and current or nil
end










local SHELL = "aptinst_shell"

local function registry()
	return MRP and MRP.EntsRegistry and MRP.EachOfClass
end

local function registryHas(e)
	for _, s in MRP.EachOfClass(SHELL) do
		if s == e then return true end
	end
	return false
end

 
local function eachShell(need)
	if registry() and (need == nil or registryHas(need)) then return MRP.EachOfClass(SHELL) end
	return ipairs(ents.FindByClass(SHELL))
end

 
local function noShell()
	if not registry() then return false end
	for _ in MRP.EachOfClass(SHELL) do return false end
	return true
end

local function shellAt(pos, list, ...)
	for _, e in list, ... do
		 
		if e.ContainsPoint and e:GetStyle() ~= "" and e:ContainsPoint(pos, 32) then return e end
	end
end

local function findShell(pos)
	local found = shellAt(pos, eachShell(AptInst.CurrentShell()))
	if found or not registry() then return found end

	 
	 
	local lp = LocalPlayer()
	if IsValid(lp) and lp:GetNW2Int("AptInstID", 0) ~= 0 then
		return shellAt(pos, ipairs(ents.FindByClass(SHELL)))
	end
end

 
 
local function entityOverride(self, flags)
	 
	 
	if self:GetRenderMode() == RENDERMODE_NONE then return end
	 
	 
	 
	 
	if self.AptDrawing then
		if self:IsWeapon() and self.DrawWorldModel then self:DrawWorldModel(flags)
		elseif self.Draw then self:Draw(flags)
		else self:DrawModel(flags) end
		return
	end
	local sh = AptInst.CurrentShell()
	if sh then lightEntity(sh, self) end
	self.AptDrawing = true
	local ok, err
	if self.AptOrigDraw then ok, err = pcall(self.AptOrigDraw, self, flags) else ok, err = pcall(self.DrawModel, self, flags) end
	self.AptDrawing = nil
	restoreLighting()
	if not ok then ErrorNoHalt(tostring(err) .. "\n") end
end

local function takeOver(e)
	if e.AptOwned then return end
	e.AptOwned = true
	local ro = e.RenderOverride
	e.AptOrigRO = ro  
	if ro then
		e.AptOrigDraw = function(self, flags) ro(self, flags) end
	elseif e:IsWeapon() then
		 
		 
		 
		e.AptOrigDraw = function(self, flags)
			if self.RenderGroup == RENDERGROUP_TRANSLUCENT and self.DrawWorldModelTranslucent then
				self:DrawWorldModelTranslucent(flags)
			elseif self.DrawWorldModel then
				self:DrawWorldModel(flags)
			else
				self:DrawModel(flags)
			end
		end
	elseif e.Draw then
		e.AptOrigDraw = e.Draw
	end
	e.RenderOverride = entityOverride
end

local function release(e)
	if not IsValid(e) or not e.AptOwned then return end
	e.AptOwned = nil
	if e.RenderOverride == entityOverride then e.RenderOverride = e.AptOrigRO end
	e.AptOrigDraw, e.AptOrigRO = nil, nil
end

local nextScan = 0
hook.Add("Think", "AptInst.Track", function()
	if CurTime() < nextScan then return end
	nextScan = CurTime() + 0.2
	local shell = findShell(EyePos())
	if shell ~= current then
		current = shell
		restoreLighting()
		clearProps()
		for _, e in ipairs(R.instEnts or {}) do release(e) end
		R.instEnts = nil
		if shell then AptInst.StartLoad(shell) end
		hook.Run("AptInst.ShellChanged", shell)
	elseif shell and not AptInst.Loading and (not R.props or R.props.shell ~= shell) then
		AptInst.StartLoad(shell)
	end
	if not shell then return end

	local mins, maxs = AptInst.GetBounds(shell:GetStyle())
	local base = shell:GetPos()
	local list, seen = {}, {}
	for _, e in ipairs(ents.FindInBox(base + mins - Vector(32, 32, 32), base + maxs + Vector(32, 32, 32))) do
		if e ~= shell and not e:IsPlayer() and e:EntIndex() > 0 and e:GetClass() ~= "viewmodel"
			and e:GetClass() ~= "gmod_hands" then
			takeOver(e)
			list[#list + 1] = e
			seen[e] = true
		end
	end
	for _, e in ipairs(R.instEnts or {}) do
		if not seen[e] then release(e) end
	end
	R.instEnts = list
end)

 
 
 
 
local L

 
 
 
local failedShell

local function loadFailed(shell, style)
	failedShell = shell
	L, AptInst.Loading = nil, false
	MRP.Notify(("Les données de l'appartement « %s » n'ont pas pu être chargées. Retour à l'entrée, réessayez dans un instant.")
		:format(AptInst.StyleName and AptInst.StyleName(style) or style), "danger", 8)
	AptInst.Send("leave")
end

 








 
 
 
 
AptInst.PreferData = AptInst.PreferData or {}
local function forgetData(style)
	if AptInst.ForgetData then return AptInst.ForgetData(style) end
	if AptInst.Cache then AptInst.Cache[style] = nil end
	if R.data then R.data[style] = nil end
end

AptInst.DataCRC = AptInst.DataCRC or {}  
local Dl = {}                              
local DL_TIMEOUT = 15                      

local function fileCRC(path, where)
	local f = file.Open(path, "rb", where)
	if not f then return nil end
	local s = f:Read(f:Size())
	f:Close()
	return s and util.CRC(s)
end

 
function AptInst.EnsureData(style)
	local crcs = AptInst.DataCRC[style]
	 
	if not crcs then return AptInst.GetMeta(style) ~= nil end
	local d = Dl[style]
	if d then
		if d.failed then return nil end
		if not d.done and SysTime() - d.last > DL_TIMEOUT then
			d.failed = true
			return nil
		end
		return d.done
	end
	local missing = {}
	for name, crc in pairs(crcs) do
		if fileCRC("data_static/aptinst/" .. name, "GAME") == crc then
			AptInst.PreferData[name] = nil
		elseif fileCRC("aptinst/" .. name, "DATA") == crc then
			AptInst.PreferData[name] = true
		else
			missing[#missing + 1] = name
		end
	end
	forgetData(style)
	d = { done = #missing == 0, want = #missing, written = 0, files = {}, last = SysTime() }
	Dl[style] = d
	if d.done then return true end
	net.Start("AptInst.DataAsk")
	net.WriteString(style)
	net.WriteUInt(#missing, 3)
	for _, name in ipairs(missing) do net.WriteString(name) end
	net.SendToServer()
	return false
end

 
function AptInst.DataPending(style)
	local d = Dl[style]
	return d ~= nil and not d.done and not d.failed and SysTime() - d.last <= DL_TIMEOUT
end

local function dataProgress(style)
	local d = Dl[style]
	if not d or d.want == 0 then return 1 end
	local part = 0
	for _, f in pairs(d.files) do
		if f.total and f.total > 0 then part = part + f.got / f.total end
	end
	return math.Clamp((d.written + part) / d.want, 0, 1)
end

net.Receive("AptInst.Data", function()
	local style, name, crc = net.ReadString(), net.ReadString(), net.ReadString()
	local total, len = net.ReadUInt(32), net.ReadUInt(16)
	local part = net.ReadData(len)
	local d = Dl[style]
	if not d or d.done or d.failed or AptInst.DataCRC[style] == nil or AptInst.DataCRC[style][name] ~= crc then return end
	d.last = SysTime()
	local f = d.files[name]
	if not f then
		f = { parts = {}, got = 0, total = total }
		d.files[name] = f
	end
	f.parts[#f.parts + 1] = part
	f.got = f.got + len
	if f.got < f.total then return end

	d.files[name] = nil
	local raw = util.Decompress(table.concat(f.parts))
	if not raw or util.CRC(raw) ~= crc then
		d.failed = true
		ErrorNoHalt("[AptInst] données reçues invalides : " .. name .. "\n")
		return
	end
	file.CreateDir("aptinst")
	local out = file.Open("aptinst/" .. name, "wb", "DATA")
	if not out then
		d.failed = true
		ErrorNoHalt("[AptInst] impossible d'écrire data/aptinst/" .. name .. "\n")
		return
	end
	out:Write(raw)
	out:Close()
	AptInst.PreferData[name] = true
	d.written = d.written + 1
	if d.written >= d.want then
		d.done = true
		forgetData(style)
	end
end)

function AptInst.StartLoad(shell)
	local style = shell:GetStyle()
	 
	if shell == failedShell then return end
	local ready = AptInst.EnsureData(style)
	if ready == false then
		 
		L = { shell = shell, style = style, stage = "data", t0 = SysTime(), stable = 0 }
		AptInst.Loading = true
		setProgress(0, "Réception de l'appartement")
		return
	end
	if not ready or not AptInst.GetMeta(style) then return loadFailed(shell, style) end
	L = { shell = shell, style = style, stage = "build", t0 = SysTime(), stable = 0 }
	AptInst.Loading = true
	setProgress(0, "Construction de l'appartement")
	L.co = coroutine.create(function()
		AptInst.GetRenderData(style)
		buildProps(shell)
	end)
end

local function finishLoad()
	L.stage = "done"
	L.doneAt = SysTime()
	AptInst.Loading = false
	net.Start("AptInst.Ready")
	net.SendToServer()
end

 
net.Receive("AptInst.Entering", function()
	local style = net.ReadString()
	local crcs = {}
	for _ = 1, net.ReadUInt(3) do crcs[net.ReadString()] = net.ReadString() end
	if next(crcs) then
		 
		local old = AptInst.DataCRC[style] or {}
		for name, crc in pairs(crcs) do
			if old[name] ~= crc then Dl[style] = nil end
		end
		AptInst.DataCRC[style] = crcs
	end
	 
	if Dl[style] and Dl[style].failed then Dl[style] = nil end
	failedShell = nil
	L = { stage = "wait", style = style, t0 = SysTime(), stable = 0 }
	AptInst.Loading = true
	setProgress(0, "Ouverture de la porte")
	 
	AptInst.EnsureData(style)
end)

hook.Add("Think", "AptInst.Loader", function()
	if not L then return end
	if L.stage == "wait" then
		 
		if AptInst.DataPending(L.style) then
			setProgress(0.4 * dataProgress(L.style), "Réception de l'appartement")
		elseif SysTime() - L.t0 > 8 then
			L, AptInst.Loading = nil, false
		end
		return
	end
	if not IsValid(L.shell) or L.shell ~= current then
		L, loadDeadline, AptInst.Loading = nil, nil, false
		return
	end
	if L.stage == "data" then
		local ready = AptInst.EnsureData(L.style)
		if ready then
			AptInst.StartLoad(L.shell)
		elseif ready == nil then
			loadFailed(L.shell, L.style)
		else
			setProgress(0.4 * dataProgress(L.style), "Réception de l'appartement")
		end
	elseif L.stage == "build" then
		loadDeadline = SysTime() + 0.010
		local ok, err = coroutine.resume(L.co)
		loadDeadline = nil
		if not ok then
			ErrorNoHalt("[AptInst] chargement : ", tostring(err), "\n")
		end
		if not ok or coroutine.status(L.co) == "dead" then
			L.stage = "warm"
			L.warmStart = SysTime()
			setProgress(0.9, "Chargement des textures")
		end
	elseif L.stage == "warm" then
		 
		 
		L.stable = FrameTime() < 1 / 25 and L.stable + 1 or 0
		setProgress(0.9 + 0.1 * math.min(L.stable / 30, 1))
		if L.stable >= 30 or SysTime() - L.warmStart > 12 then finishLoad() end
	elseif L.stage == "done" and SysTime() - L.doneAt > 0.6 then
		L = nil
	end
end)

 
 
 
 
 
 
 
 
hook.Add("DrawOverlay", "AptInst.Loader", function()
	if not L then return end
	local a = 1
	if L.stage == "done" then a = 1 - math.Clamp((SysTime() - L.doneAt) / 0.6, 0, 1) end
	local w, h = ScrW(), ScrH()

	surface.SetAlphaMultiplier(a)

	MRP.Draw.Ambient(0, 0, w, h, "dark")

	local cy = h / 2
	local mark = MRP.S(MRP.LogoSize.Screen)
	local mw = MRP.Logo.MarkWidth(mark)
	if mw > 0 then
		MRP.Logo.DrawMark(w / 2 - mw / 2, cy - MRP.S(100) - mark, mark, nil, true)
	end

	 
	local proc = AptInst.Procedural[L.style]
	local heading = proc and proc.LoadHeading and proc.LoadHeading(L.shell) or AptInst.Cfg.ResidenceName()
	MRP.Draw.Text(heading, MRP.Font.H1, w / 2, cy - MRP.S(56),
		MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	local title = proc and proc.LoadTitle and proc.LoadTitle(L.shell) or ("Appartement %s"):format(AptInst.StyleName(L.style))
	MRP.Draw.Text(title, MRP.Font.BodyLarge, w / 2,
		cy - MRP.S(14), MRP.Color.OverlaySoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	local bw, bh = math.min(MRP.S(480), w * 0.6), MRP.S(6)
	local bx, by = w / 2 - bw / 2, cy + MRP.S(28)
	local frac = math.Clamp(AptInst.LoadProgress or 0, 0, 1)
	MRP.Draw.RoundedBox(bx, by, bw, bh, bh / 2, MRP.Color.OverlayTrack)
	if frac > 0 then
		MRP.Draw.RoundedBox(bx, by, math.max(bw * frac, bh), bh, bh / 2, MRP.Color.OverlayText)
	end

	MRP.Draw.Text((AptInst.LoadLabel or "") .. "…", MRP.Font.Small, w / 2, by + MRP.S(34),
		MRP.Color.OverlayMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	surface.SetAlphaMultiplier(1)
end)

 
 
local function noFog()
	if AptInst.CurrentShell() then
		render.FogMode(MATERIAL_FOG_NONE)
		return true
	end
end
hook.Add("SetupWorldFog", "AptInst.NoFog", noFog)
hook.Add("SetupSkyboxFog", "AptInst.NoFog", noFog)

 



















local VIEW_SIZE = 1024
local VIEW_FOV = 90
local VIEW_FACES = {
	Angle(0, 0, 0), Angle(0, 90, 0), Angle(0, 180, 0), Angle(0, 270, 0),
	Angle(-90, 0, 0), Angle(90, 0, 0),
}
local cv_view = CreateClientConVar("aptinst_vue", "1", true, false,
	"Fenêtres des appartements : 1 = la vraie ville, 0 = l'ancien ciel", 0, 1)

R.view = R.view or { faces = {}, done = 0, rev = -1 }
local V = R.view

local function viewFace(i)
	local f = V.faces[i]
	if f then return f end
	local rt = GetRenderTargetEx("aptinst_vue_" .. i, VIEW_SIZE, VIEW_SIZE, RT_SIZE_LITERAL,
		MATERIAL_RT_DEPTH_SEPARATE, bit.bor(4, 8, 256), 0, IMAGE_FORMAT_RGB888)  
	local mat = CreateMaterial("aptinst_vue_" .. i, "UnlitGeneric", {
		["$basetexture"] = rt:GetName(),
		["$vertexcolor"] = 1,
		["$nocull"] = 1,
		["$ignorez"] = 1,
	})
	f = { rt = rt, mat = mat }
	V.faces[i] = f
	return f
end

local function viewWanted(shell, meta)
	return cv_view:GetBool() and GetGlobal2Bool("AptVue", false) and meta and meta.skysphere ~= nil
end

hook.Add("PostRender", "AptInst.Vue", function()
	if V.capturing or AptInst.Loading then return end
	local shell = AptInst.CurrentShell()
	if not shell then return end
	local meta = AptInst.GetMeta(shell:GetStyle())
	if not viewWanted(shell, meta) then return end

	local rev = GetGlobal2Int("AptVueRev", 0)
	 
	if V.rev ~= rev or V.shell ~= shell then
		 
		V.shell, V.rev, V.done, V.next, V.failed = shell, rev, 0, 1, nil
	elseif V.done >= #VIEW_FACES then
		return
	end

	local i = V.next or 1
	local f = viewFace(i)
	V.capturing = true
	render.PushRenderTarget(f.rt)
		render.Clear(0, 0, 0, 255, true, true)
		local ok, err = pcall(render.RenderView, {
			origin = GetGlobal2Vector("AptVuePos"), angles = VIEW_FACES[i],
			x = 0, y = 0, w = VIEW_SIZE, h = VIEW_SIZE, fov = VIEW_FOV, aspect = 1,
			 
			 
			znear = 4, zfar = 60000, drawviewmodel = false, drawhud = false, drawmonitors = false,
			dopostprocess = false,
		})
	render.PopRenderTarget()
	V.capturing = false
	if not ok then
		ErrorNoHalt("[AptInst] vue des fenêtres : " .. tostring(err) .. "\n")
		 
		V.done, V.next, V.failed = #VIEW_FACES, nil, true
		return
	end
	V.next, V.done = i + 1, i
end)

local WHITE = Color(255, 255, 255)
local NIGHT = Color(70, 80, 115)

 
 
local function drawView(shell)
	local style = shell:GetStyle()
	local C = AptInst.Config
	 
	 
	local rotRaw = GetGlobal2String("AptVueRot", "")
	if V.rotRaw ~= rotRaw then V.rotRaw, V.rot = rotRaw, util.JSONToTable(rotRaw) or {} end
	local rot = AptInst.ViewKey and V.rot[AptInst.ViewKey(style)]
	if not rot then
		local winYaw = (C.WindowYaw and C.WindowYaw[style]) or C.WindowYawDefault or 0
		rot = GetGlobal2Float("AptVueYaw", 0) - winYaw
	end
	local ang = EyeAngles()
	ang.y = ang.y + rot
	local col = shell:GetNight() and NIGHT or WHITE
	local d = 16
	cam.Start3D(vector_origin, ang, nil, nil, nil, nil, nil, 1, 100)
		for i, a in ipairs(VIEW_FACES) do
			local fw, rt, up = a:Forward() * d, a:Right() * d, a:Up() * d
			render.SetMaterial(V.faces[i].mat)
			render.DrawQuad(fw - rt + up, fw + rt + up, fw + rt - up, fw - rt - up, col)
		end
	cam.End3D()
end

 
local function drawSky(shell, meta)
	if not V.failed and viewWanted(shell, meta) and V.done >= #VIEW_FACES and V.rev == GetGlobal2Int("AptVueRev", 0) then
		return drawView(shell)
	end
	local sky = R.sky
	if not IsValid(sky) then return end
	local o = meta.origin
	local lp = EyePos() - shell:GetPos()
	local eyeOrig = Vector(lp.x + o[1], lp.y + o[2], lp.z + o[3])
	local skyEye = vec(meta.skycam.origin) + eyeOrig / meta.skycam.scale
	sky:SetPos(vec(meta.skysphere.origin))
	sky:SetSkin(shell:GetNight() and 1 or 0)

	cam.Start3D(skyEye, EyeAngles(), nil, nil, nil, nil, nil, 0.5, 60000)
		render.SuppressEngineLighting(true)
		render.ResetModelLighting(1, 1, 1)
		sky:DrawModel()
		render.SuppressEngineLighting(false)
	cam.End3D()
end

 
 
 
 
local NOLM_SHADE = "[0.32 0.32 0.32]"
local function unlitFallback(b)
	if b.unlit == nil then
		local src = b.mat
		local params = { ["$basetexture"] = src:GetString("$basetexture") or "dev/graygrid", ["$color"] = NOLM_SHADE }
		for _, k in ipairs({ "$translucent", "$alphatest", "$additive", "$nocull" }) do
			local v = src:GetInt(k)
			if v and v ~= 0 then params[k] = tostring(v) end
		end
		local ref = src:GetFloat("$alphatestreference")
		if ref and ref > 0 then params["$alphatestreference"] = tostring(ref) end
		if not R.nolmCount then
			MRP.Notify("L'éclairage de ce lieu n'a pas été téléchargé : tapez cl_downloadfilter all dans la console, puis reconnectez-vous.", "warning", 10)
		end
		R.nolmCount = (R.nolmCount or 0) + 1
		b.unlit = CreateMaterial("aptinst_nolm_" .. R.nolmCount, "UnlitGeneric", params)
	end
	return b.unlit
end

local function drawBatchList(list, lm)
	for _, b in ipairs(list) do
		local tex
		if b.lm then tex = lightmapTexture(b.lm) else tex = lm end
		if not tex or tex:IsError() then
			render.SetMaterial(unlitFallback(b))
		else
			render.SetMaterial(b.mat)
			render.SetLightmapTexture(tex)
		end
		for _, msh in ipairs(b.meshes) do msh:Draw() end
	end
end









local function drawBatches(list, lm, base)
	local m = Matrix()
	m:SetTranslation(base)
	cam.PushModelMatrix(m)
	local ok, err = pcall(drawBatchList, list, lm)
	cam.PopModelMatrix()
	if not ok and not drawErrorSaid[tostring(err)] then
		drawErrorSaid[tostring(err)] = true
		ErrorNoHalt("[AptInst] dessin du lieu : " .. tostring(err) .. "\n")
	end
end

 
 
 
 
hook.Add("PreDrawOpaqueRenderables", "AptInst.Clear", function(depth, sky, sky3d)
	if depth or sky then return end
	local shell = AptInst.CurrentShell()
	if not shell then return end
	render.Clear(0, 0, 0, 255, true, false)
	local meta = AptInst.GetMeta(shell:GetStyle())
	if meta then
		render.OverrideDepthEnable(true, false)
		drawSky(shell, meta)
		render.OverrideDepthEnable(false)
		render.ClearDepth()
	end
end)

 
 
hook.Add("PostDrawOpaqueRenderables", "AptInst.Draw", function(depth, sky, sky3d)
	if depth or sky then return end
	local shell = AptInst.CurrentShell()
	if not shell then return end
	local data = R.data and R.data[shell:GetStyle()]
	if not data then return end

	local clip = AptInst.ClipPlane
	if clip and not R.clipPushed then
		render.PushCustomClipPlane(clip[1], clip[2])
		R.clipPushed = true
	end
	drawBatches(data.opaque, lightmapTexture(shell:GetStyle()), shell:GetPos())
	if R.props then drawProps(R.props.opaque) end
end)

hook.Add("PostDrawTranslucentRenderables", "AptInst.DrawTrans", function(depth, sky, sky3d)
	if sky then return end
	local shell = AptInst.CurrentShell()
	local data = shell and not depth and R.data and R.data[shell:GetStyle()]
	if data then
		render.UpdateRefractTexture()
		drawBatches(data.translucent, lightmapTexture(shell:GetStyle()), shell:GetPos())
		if R.props then drawProps(R.props.translucent) end
		hook.Run("AptInst.DrawTranslucent", shell, data.meta)
	end
	if R.clipPushed then
		render.PopCustomClipPlane()
		R.clipPushed = nil
	end
end)

 
 
 
 
hook.Add("PreDrawSkyBox", "AptInst.NoSky", function()
	if AptInst.CurrentShell() then return true end
end)

 
hook.Add("PreRender", "AptInst.PreRender", function()
	if not AptInst.CurrentShell() then return end
	hook.Run("AptInst.PreRender", EyePos(), EyeAngles(), LocalPlayer():GetFOV())
end)

 
 
 
hook.Add("PrePlayerDraw", "AptInst.Light", function(ply)
	local shell = AptInst.CurrentShell()
	if not shell then return end
	 
	if not shell:ContainsPoint(ply:GetPos(), 64) then return true end
	lightEntity(shell, ply)
end)

hook.Add("PostPlayerDraw", "AptInst.Light", restoreLighting)

hook.Add("PreDrawViewModel", "AptInst.Light", function(vm, ply)
	local shell = AptInst.CurrentShell()
	if not shell or not IsValid(ply) then return end
	lightEntity(shell, ply)
end)

 
hook.Add("PostDrawViewModel", "AptInst.Light", restoreLighting)

 
 
 
hook.Add("PreDrawHUD", "AptInst.RestoreLighting", restoreLighting)
hook.Add("PostRender", "AptInst.RestoreLighting", restoreLighting)

 
 
 
 
local function soundInShell(pos, mine)
	for _, e in eachShell(mine) do
		if e.ContainsPoint and e:ContainsPoint(pos, 128) then return e end
	end
end

hook.Add("EntityEmitSound", "AptInst.Isolation", function(data)
	local mine = AptInst.CurrentShell()
	 
	if not mine and noShell() then return end
	local ent = data.Entity
	if not IsValid(ent) or ent:IsWorld() or ent == LocalPlayer() then return end
	local pos = data.Pos or ent:GetPos()
	if soundInShell(pos, mine) ~= mine then return false end
end)

 















local G = { since = {}, fixedAt = {}, repairs = 0 }
local GARDE_WAIT = { photo = 1, coque = 3, suivi = 3, rendu = 3 }
local GARDE_AGAIN = 6  
local GARDE_GIVE_UP = 3  

local function shellOfInstance(id)
	for _, sh in ipairs(ents.FindByClass(SHELL)) do
		if sh.GetInstanceID and sh:GetInstanceID() == id then return sh end
	end
end

local function gardeReport(what, state)
	net.Start("AptInst.Garde")
		net.WriteString(what)
		net.WriteString(string.sub(state, 1, 240))
	net.SendToServer()
end

timer.Create("AptInst.Garde", 1, 0, function()
	local lp = LocalPlayer()
	local id = IsValid(lp) and lp:GetNW2Int("AptInstID", 0) or 0
	if id == 0 or not lp:Alive() or lp:GetObserverMode() ~= OBS_MODE_NONE then
		if next(G.since) or G.repairs > 0 then G.since, G.fixedAt, G.repairs = {}, {}, 0 end
		return
	end

	local now = RealTime()
	 
	 
	local photo = R.view and R.view.capturing
	if photo then
		R.view.capturing = false
		R.view.done, R.view.next, R.view.failed = #VIEW_FACES, nil, true  
	end
	 
	if L and not photo then return end

	local sh = shellOfInstance(id)
	local okShell = IsValid(sh) and not sh:IsDormant() and sh:GetStyle() ~= ""
	local style = okShell and sh:GetStyle() or ""
	local followed = okShell and current == sh
	local built = followed and R.data and R.data[style] and R.props and R.props.shell == sh and true or false

	local missing
	if photo then missing = "photo"
	elseif not okShell then missing = "coque"
	elseif not followed then missing = "suivi"
	elseif not built then missing = "rendu" end

	for k in pairs(G.since) do if k ~= missing then G.since[k] = nil end end
	if not missing then
		G.repairs = 0
		return
	end
	G.since[missing] = G.since[missing] or now
	if now - G.since[missing] < GARDE_WAIT[missing] or (G.fixedAt[missing] or 0) > now then return end
	G.fixedAt[missing] = now + GARDE_AGAIN

	local pos = IsValid(sh) and (lp:GetPos() - sh:GetPos()) or lp:GetPos()
	local state = string.format("style=%s coque=%s dormante=%s suivie=%s autre=%s donnees=%s meubles=%s meta=%s chargement=%s pos=%d,%d,%d essai=%d",
		style, tostring(IsValid(sh)), tostring(IsValid(sh) and sh:IsDormant()), tostring(followed),
		tostring(IsValid(current) and current ~= sh), tostring(R.data and style ~= "" and R.data[style] ~= nil),
		tostring(R.props ~= nil and R.props.shell == sh), tostring(style ~= "" and AptInst.GetMeta(style) ~= nil),
		tostring(AptInst.LoadLabel or "-"), pos.x, pos.y, pos.z, G.repairs + 1)

	if missing ~= "photo" then G.repairs = G.repairs + 1 end
	if G.repairs > GARDE_GIVE_UP then
		gardeReport("abandon", state)
		G.since, G.fixedAt, G.repairs = {}, {}, 0
		MRP.Notify("L'appartement ne s'affiche pas chez vous. Retour à l'entrée, réessayez dans un instant.", "danger", 8)
		AptInst.Send("leave")
		return
	end
	gardeReport(missing, state)

	if missing == "suivi" then
		 
		if style ~= "" and AptInst.Cache then AptInst.Cache[style] = nil end
		nextScan = 0
	elseif missing == "rendu" then
		forgetData(style)
		clearProps()
		if sh == failedShell then failedShell = nil end
		AptInst.StartLoad(sh)
	end
	 
end)

 
concommand.Add("aptinst_reload_render", function()
	clearProps()
	for _, e in ipairs(R.instEnts or {}) do release(e) end
	R.instEnts = nil
	R.data = nil
	R.lmCache = nil
	for k in pairs(AptInst.Cache) do AptInst.Cache[k] = nil end
	current = nil
	MsgN("[AptInst] caches vidés")
end)

 
 
clearProps()
for _, e in ipairs(ents.GetAll()) do
	if e.AptOwned then
		e.AptOwned, e.AptOrigDraw, e.RenderOverride, e.AptOrigRO = nil, nil, e.AptOrigRO, nil
	end
end

