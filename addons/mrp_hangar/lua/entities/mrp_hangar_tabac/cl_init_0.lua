-- oink.industries
-- lua source: addons/mrp_hangar/lua/entities/mrp_hangar_tabac/cl_init.lua
include("shared.lua")















local function T() return MRP_Hangar and MRP_Hangar.Tabac end

 
 
 
local valid = {}
local function has(model)
	if valid[model] == nil then valid[model] = isstring(model) and file.Exists(model, "GAME") or false end
	return valid[model]
end

local function csm(self, key, model)
	self.mrpCs = self.mrpCs or {}
	local m = self.mrpCs[key]
	if not IsValid(m) then
		m = ClientsideModel(model, RENDERGROUP_OPAQUE)
		if not IsValid(m) then return end
		m:SetNoDraw(true)
		self.mrpCs[key] = m
	end
	return m
end

local function duree(s)
	local t = T()
	return t and t.Duree and t.Duree(s) or (math.ceil(s) .. " s")
end

local function carried()
	return IsValid(LocalPlayer()) and LocalPlayer():GetNW2Int("mrp_hangar.Cartouches", 0) or 0
end

local MACHINE_NAMES = { "Rouleuse d'atelier", "Machine semi-automatique", "Ligne automatique" }
local ETENDOIR_NAMES = { "Petit étendoir", "Étendoir moyen", "Grand étendoir" }

 
 
local function grown(ent)
	local t = T()
	if not t then return 0 end
	return t.Grown(ent:GetGrown(), ent:GetGrownAt(), ent:GetWetUntil(), CurTime())
end

local function progress(ent)
	if ent:GetLeaves() >= 0 then return 1 end
	return math.Clamp(grown(ent) / math.max(1, ent:GetGrowDur()), 0, 1)
end

local function flowering(ent)
	local t = T()
	return t and ent:GetLeaves() < 0 and not ent:GetTopped() and progress(ent) >= t.FLOWER_AT
end

local function wet(ent) return ent:GetWetUntil() > CurTime() end

 
local function updateBac(plate, ent)
	plate.icon = "clock"
	plate.tone, plate.progress, plate.progressLabel = "default", nil, nil
	if not ent:GetPlanted() then
		local seeds = ent:GetSeeds()
		plate.title = "Pot vide"
		if seeds > 0 then
			plate.subtitle = ("{touche:+use} : planter (%d graine%s au hangar)"):format(seeds, seeds > 1 and "s" or "")
		else
			plate.subtitle = "Plus de graines : commandez un sachet au pupitre du tabac"
			plate.tone = "warning"
		end
		return
	end
	local n = ent:GetLeaves()
	if n >= 0 then
		plate.title = "Tabac mûr"
		plate.subtitle = ("%d feuille(s) · {touche:+use} : cueillir une feuille (elle part sur l'étendoir)"):format(n)
		plate.tone = "success"
		return
	end
	local t = T()
	local need = ent:GetGrowDur() - grown(ent)
	local left = t and t.TimeToGrow(need, ent:GetWetUntil() - CurTime()) or need
	plate.title = "Tabac en pousse"
	plate.progress = progress(ent)
	plate.progressLabel = duree(left)
	if not wet(ent) then
		plate.subtitle = "Terre sèche, il pousse deux fois moins vite · {touche:+use} : arroser"
		plate.tone = "warning"
	elseif flowering(ent) then
		plate.subtitle = ("En fleur · {touche:+use} : écimer (%d feuilles au lieu de %d)"):format(
			t and t.Cfg.FeuillesEcime() or 6, t and t.Cfg.Feuilles() or 4)
		plate.tone = "warning"
	else
		plate.subtitle = ("Arrosé, humide encore %s%s"):format(duree(ent:GetWetUntil() - CurTime()),
			ent:GetTopped() and " · écimé" or "")
	end
end

local function updateSechoir(plate, ent)
	plate.icon = "clock"
	plate.title = ETENDOIR_NAMES[math.Clamp(ent:GetLevel(), 1, 3)]
	local fresh, cap = ent:GetFresh(), math.max(1, ent:GetCap())
	plate.tone = "default"
	if fresh > 0 then
		plate.subtitle = ("%d / %d feuilles sèchent · sèches, elles tombent dans la machine"):format(fresh, cap)
		local left = ent:GetNextDry() - CurTime()
		plate.progress = fresh / cap
		plate.progressLabel = left > 0 and ("prochaines dans " .. duree(left)) or "sèches"
	else
		plate.subtitle = ("Vide · %d feuilles au plus"):format(cap)
		plate.progress, plate.progressLabel = nil, nil
	end
end

local STATE_LABEL = { [0] = "Attend du tabac sec", [1] = "En marche", [2] = "En pause", [3] = "À l'arrêt" }

local function updateMachine(plate, ent)
	local lv = math.Clamp(ent:GetLevel(), 1, 3)
	local state = ent:GetState()
	plate.icon = "settings"
	plate.title = MACHINE_NAMES[lv]
	plate.progress = math.Clamp(ent:GetPacks() / math.max(1, ent:GetCartonCap()), 0, 1)
	plate.progressLabel = ("carton %d / %d"):format(ent:GetPacks(), ent:GetCartonCap())
	plate.tone = state == 1 and "success" or state == 2 and "warning" or "default"
	local parts = { STATE_LABEL[state] or "" }
	if state == 2 then
		parts[1] = lv >= 2 and "En pause : le coffre de l'organisation est plein" or "Carton plein : emportez-le chez le receleur"
	end
	if ent:GetHopper() > 0 then parts[#parts + 1] = ("%d feuille(s) dans la trémie"):format(ent:GetHopper()) end
	if lv >= 2 then
		parts[#parts + 1] = ("palette %d / %d"):format(ent:GetCartons(), ent:GetPaletteCap())
	elseif ent:GetPacks() > 0 then
		parts[#parts + 1] = ("{touche:+use} : prendre le carton (%d sur vous)"):format(carried())
	end
	plate.subtitle = table.concat(parts, " · ")
end

local function updatePupitre(plate, ent)
	plate.icon = "settings"
	plate.title = "Pupitre du tabac"
	plate.subtitle = "{touche:+use} : gérer et agrandir la culture"
	plate.tone, plate.progress, plate.progressLabel = "default", nil, nil
end

local UPDATE = { bac = updateBac, sechoir = updateSechoir, machine = updateMachine, pupitre = updatePupitre }

 
 
local SPOTS = {
	{ chute0 = Vector(0, 21.2, 31.0), sortie = Vector(0, 30.2, 11.8), carton = Vector(0, 38, 0), travel = 0.9 },
	{ chute0 = Vector(0, 41.5, 22.4), sortie = Vector(0, 59.5, 22.4), carton = Vector(0, 69, 12), palette = Vector(0, 108, 0), travel = 2.0 },
	{ chute0 = Vector(0, 61.5, 22.4), sortie = Vector(0, 91.5, 22.4), carton = Vector(0, 101, 12), palette = Vector(0, 142, 0), travel = 3.0 },
}

function ENT:Initialize()
	 
	local mins, maxs = self:OBBMins(), self:OBBMaxs()
	self:SetRenderBounds(mins - Vector(30, 30, 0), maxs + Vector(30, 60, 70))
	 
	if not has(self:GetModel()) then self:DrawShadow(false) end
	MRP.World.Attach(self, {
		icon = "clock", center = true, maxDist = 140,
		update = function(plate, ent)
			local fn = UPDATE[ent:GetKind()]
			if fn then fn(plate, ent) end
		end,
	})
end

function ENT:OnRemove()
	MRP.World.Detach(self)
	for _, m in pairs(self.mrpCs or {}) do if IsValid(m) then m:Remove() end end
	if IsValid(self.mrpWorker) then self.mrpWorker:Remove() end
	if self.mrpWorkerSet and MRP_Accessories and MRP_Accessories.RemoveMerged then MRP_Accessories.RemoveMerged(self.mrpWorkerSet) end
	if self.mrpLoop then self.mrpLoop:Stop() end
end

 
local GREEN = Vector(0.85, 1, 0.8)
local WHITE = Vector(1, 1, 1)

local function drawAt(m, pos, ang, scale, tint)
	m:SetModelScale(scale or 1, 0)
	m:SetRenderOrigin(pos)
	m:SetRenderAngles(ang)
	m:SetupBones()
	tint = tint or WHITE
	render.SetColorModulation(tint.x, tint.y, tint.z)
	m:DrawModel()
	render.SetColorModulation(1, 1, 1)
end

local function bodygroupIds(m, names)
	m.mrpGroups = m.mrpGroups or {}
	for _, n in ipairs(names) do
		if m.mrpGroups[n] == nil then m.mrpGroups[n] = m:FindBodygroupByName(n) end
	end
	return m.mrpGroups
end

 
 
 
local function setLeaves(m, yield, p, leaves)
	local first, last = 1, math.Clamp(math.ceil(6 * math.min(1, 0.25 + p * 1.5)), 1, 6)
	if leaves >= 0 then
		local keep = math.Clamp(math.ceil(6 * leaves / math.max(1, yield)), 0, 6)
		first, last = 7 - keep, 6
	end
	local g = bodygroupIds(m, { "f1", "f2", "f3", "f4", "f5", "f6", "fleur" })
	for i = 1, 6 do
		local id = g["f" .. i]
		if id and id >= 0 then m:SetBodygroup(id, (i >= first and i <= last) and 0 or 1) end
	end
end

 
 
 
local SOIL_R = 12.4
local SOIL_TINT = Vector(0.62, 0.45, 0.32)
local soilMat, soilMesh
local function soilFallback(pos, ang, wetNow)
	if not soilMat then
		soilMat = CreateMaterial("mrp_hangar_terreau_secours", "UnlitGeneric", {
			["$basetexture"] = "nature/dirtfloor003a",
		})
	end
	if not soilMesh then
		soilMesh = Mesh()
		local seg = 24
		mesh.Begin(soilMesh, MATERIAL_TRIANGLES, seg)
		for i = 0, seg - 1 do
			local a0, a1 = i / seg * math.pi * 2, (i + 1) / seg * math.pi * 2
			for _, v in ipairs({ { 0, 0 }, { math.cos(a1), math.sin(a1) }, { math.cos(a0), math.sin(a0) } }) do
				mesh.Position(Vector(v[1] * SOIL_R, v[2] * SOIL_R, 0))
				mesh.TexCoord(0, 0.5 + v[1] * 0.4, 0.5 + v[2] * 0.4)
				mesh.Color(255, 255, 255, 255)
				mesh.AdvanceVertex()
			end
		end
		mesh.End()
	end
	local light = render.ComputeLighting(pos + ang:Up() * 2, ang:Up()) + render.GetAmbientLightColor()
	local k = wetNow and 0.55 or 1
	soilMat:SetVector("$color", Vector(math.min(1, light.x * k * SOIL_TINT.x), math.min(1, light.y * k * SOIL_TINT.y),
		math.min(1, light.z * k * SOIL_TINT.z)))
	render.SetMaterial(soilMat)
	local mtx = Matrix()
	mtx:SetTranslation(pos)
	mtx:SetAngles(ang)
	cam.PushModelMatrix(mtx)
	soilMesh:Draw()
	cam.PopModelMatrix()
end

local function drawBac(self)
	local t = T()
	if not t then return end
	local up = self:GetUp()
	if not has(self:GetModel()) and t.POT_FALLBACK then
		 
		local m = csm(self, "pot_old", t.POT_FALLBACK)
		if IsValid(m) then drawAt(m, self:GetPos(), self:GetAngles(), 1.3) end
	end
	local soilPos = self:GetPos() + up * t.POT_SOIL_Z

	if has(t.TERRE_MODEL) then
		local soil = csm(self, "terreau", t.TERRE_MODEL)
		if IsValid(soil) then
			soil:SetSkin(wet(self) and 1 or 0)
			drawAt(soil, soilPos, self:GetAngles(), 1)
		end
	else
		soilFallback(soilPos, self:GetAngles(), wet(self))
	end
	if not self:GetPlanted() then return end

	local p = progress(self)
	local ang = self:GetAngles()
	ang:RotateAroundAxis(up, self:GetSlot() * 47)

	 
	local model = has(t.PLANT_MODEL) and t.PLANT_MODEL or (t.PLANT_OLD and has(t.PLANT_OLD) and t.PLANT_OLD)
	if not model then
		local m = csm(self, "plant_old", t.PLANT_FALLBACK)
		if IsValid(m) then drawAt(m, self:GetPos() + up * 15, ang, 0.85 * (0.2 + 0.8 * p), GREEN) end
		return
	end

	local m = csm(self, "plant_" .. model, model)
	if not IsValid(m) then return end
	setLeaves(m, math.max(1, self:GetYield()), p, self:GetLeaves())
	local g = bodygroupIds(m, { "fleur" })
	if g.fleur and g.fleur >= 0 then m:SetBodygroup(g.fleur, flowering(self) and 1 or 0) end
	m:SetSkin(self:GetLeaves() >= 0 and 1 or 0)
	drawAt(m, soilPos + up * 0.5, ang, 0.3 + 0.7 * p)
end

 
local function parseLots(s)
	local out = {}
	for n, r in string.gmatch(s or "", "(%d+):(%-?%d+)") do out[#out + 1] = { n = tonumber(n), ready = tonumber(r) } end
	return out
end

 
local function drawSechoirOld(self)
	local t = T()
	local ang = self:GetAngles()
	ang:RotateAroundAxis(ang:Up(), 90)
	local rack = csm(self, "rack_old", t.ETENDOIR_FALLBACK)
	if IsValid(rack) and self:GetModel() ~= t.ETENDOIR_FALLBACK then drawAt(rack, self:GetPos(), ang, 1) end
	local n = self:GetFresh()
	if n <= 0 then return end
	local m = csm(self, "botte_old", t.PLANT_FALLBACK)
	if not IsValid(m) then return end
	 
	local scale = 0.2
	local bmins = m:GetModelBounds()
	local z = 40.9 - bmins.z * scale
	local bottes = math.Clamp(math.ceil(8 * n / math.max(1, self:GetCap())), 1, 8)
	for i = 1, bottes do
		local pos = LocalToWorld(Vector(-40 + (i - 1) * (80 / 7), -1 + ((i % 2) * 2 - 1) * 4, z), angle_zero, self:GetPos(), ang)
		local a = Angle(ang.p, ang.y, ang.r)
		a:RotateAroundAxis(a:Up(), i * 40)
		drawAt(m, pos, a, scale, GREEN)
	end
end

local LATH_GROUPS = { "f2", "f3", "f4", "f5", "f6" }

 
 
 
local function drawHung(self, slots, model)
	local t = T()
	local supports = {}
	for _, l in ipairs(parseLots(self:GetLots())) do
		local n = l.n
		while n > 0 do
			local cur = supports[#supports]
			if not cur or cur.n >= t.PAR_LATTE then
				if #supports >= #slots then break end
				cur = { n = 0, ready = l.ready }
				supports[#supports + 1] = cur
			end
			local k = math.min(n, t.PAR_LATTE - cur.n)
			cur.n, n = cur.n + k, n - k
		end
	end
	if #supports == 0 then return end
	local m = csm(self, "suspendu_" .. model, model)
	if not IsValid(m) then return end
	local g = bodygroupIds(m, LATH_GROUPS)
	local dur = math.max(1, self:GetGrowDur())
	local base, ang, now = self:GetPos(), self:GetAngles(), CurTime()
	for i, su in ipairs(supports) do
		local cure = 1 - (su.ready - now) / dur
		m:SetSkin(cure < 0.4 and 0 or cure < 0.85 and 1 or 2)
		for k, name in ipairs(LATH_GROUPS) do
			local id = g[name]
			if id and id >= 0 then m:SetBodygroup(id, su.n >= k + 1 and 0 or 1) end
		end
		local a = Angle(ang.p, ang.y, ang.r)
		a:RotateAroundAxis(a:Right(), math.sin(now * 0.6 + i * 1.3) * 1.0)
		drawAt(m, LocalToWorld(slots[i], angle_zero, base, ang), a, 1)
	end
end

local function drawSechoir(self)
	local t = T()
	if not t then return end
	local lv = math.Clamp(self:GetLevel(), 1, 3)
	 
	if self:GetModel() == t.ETENDOIR_MODEL[lv] and has(t.ETENDOIR_MODEL[lv]) and has(t.BARRE_MODEL) then
		return drawHung(self, t.RACK_BARS[lv], t.BARRE_MODEL)
	end
	 
	local old = t.ETENDOIR_OLD and t.ETENDOIR_OLD[lv]
	if old and has(old) and has(t.LATTE_MODEL) then
		local frame = csm(self, "etendoir_bois", old)
		if IsValid(frame) then drawAt(frame, self:GetPos(), self:GetAngles(), 1) end
		return drawHung(self, t.LATTES[lv], t.LATTE_MODEL)
	end
	return drawSechoirOld(self)
end

 
local NEAR = 1600
local PACK_ANG_BELT = Angle(-90, 90, 0)    
local PACK_ANG_BOX = Angle(-90, 0, 0)      
local PL, PW = 5.5, 2.9                    

 
 
 
 
local BOX_SCALE, PAL_SCALE = 1.4, 1.6

 
 
 
local function cartonSlot(box, i)
	local nx = math.max(1, math.floor((box.size.x * BOX_SCALE - 0.8) / PL))
	local ny = math.max(1, math.floor((box.size.y * BOX_SCALE - 0.8) / PW))
	local per = nx * ny
	local layer = math.floor((i - 1) / per)
	local k = (i - 1) % per
	local ix, iy = k % nx, math.floor(k / nx)
	local x = -nx * PL / 2 + PL / 2 + ix * PL
	local y = -ny * PW / 2 + PW / 2 + iy * PW
	 
	local jx, jy, jr = math.sin(i * 12.9898) * 0.35, math.cos(i * 78.233) * 0.3, math.sin(i * 3.7) * 7
	return Vector(x + jx, y + jy, 0.25 * BOX_SCALE + layer * 1.36 + 0.675), jr
end

 
local function packOrigin(c) return c + Vector(PL / 2, 0, 0) end

local function drawPack(self, lpos, lang)
	local t = T()
	if not has(t.PAQUET_MODEL) then return end
	local p = csm(self, "paquet", t.PAQUET_MODEL)
	if not IsValid(p) then return end
	local pos, ang = LocalToWorld(lpos, lang, self:GetPos(), self:GetAngles())
	drawAt(p, pos, ang, 1)
end

local CARTON_GRID = {}
for i = 0, 7 do
	local layer, k = math.floor(i / 4), i % 4
	CARTON_GRID[i + 1] = Vector(-7 + (k % 2) * 14, -7 + math.floor(k / 2) * 14, 3.8 + layer * 8) * PAL_SCALE
end

local function boxOf(lv)
	local t = T()
	return lv <= 1 and t.CARTONS.petit or t.CARTONS.grand
end

local function drawCarton(self, box, lpos, closed, blend, scale)
	local m = csm(self, (closed and "carton_f" or "carton_o") .. box.model, box.model)
	if not IsValid(m) then return end
	local g = bodygroupIds(m, { "rabats" })
	if g.rabats and g.rabats >= 0 then m:SetBodygroup(g.rabats, closed and 1 or 0) end
	local pos, ang = LocalToWorld(lpos, angle_zero, self:GetPos(), self:GetAngles())
	if blend then render.SetBlend(blend) end
	drawAt(m, pos, ang, scale or (closed and PAL_SCALE or BOX_SCALE))
	if blend then render.SetBlend(1) end
end

 
local SPIN = { couteau = 900, bobine = -70, tambour = 160, tambour2 = -240, tambour3 = 240, tambour4 = -240, tambour5 = 240 }
local LOOP = { "modernlyrp/hangar/presse1_loop_01.wav", "modernlyrp/hangar/presse2_loop_01.wav", "modernlyrp/hangar/presse3_loop_01.wav" }

local function animateRig(self, lv, running, dt)
	local b = self.mrpBones
	if not b or b.model ~= self:GetModel() then
		b = { model = self:GetModel(), spin = {}, run = {} }
		for name in pairs(SPIN) do
			local id = self:LookupBone(name)
			if id then b.spin[name] = id end
		end
		b.niveau = self:LookupBone("niveau")
		self.mrpBones = b
	end
	for name, id in pairs(b.spin) do
		if running then b.run[name] = ((b.run[name] or 0) + SPIN[name] * dt) % 360 end
		self:ManipulateBoneAngles(id, Angle(0, 0, b.run[name] or 0))
	end
	if b.niveau then
		local full = ({ 30, 60, 90 })[lv] or 60
		self:ManipulateBoneScale(b.niveau, Vector(1, 1, math.Clamp(self:GetHopper() / full, 0.03, 1)))
	end
end

local function machineSound(self, lv, running)
	if running and EyePos():DistToSqr(self:GetPos()) < 900 * 900 then
		if not self.mrpLoop or self.mrpLoopLv ~= lv then
			if self.mrpLoop then self.mrpLoop:Stop() end
			self.mrpLoop = CreateSound(self, LOOP[lv] or LOOP[1])
			self.mrpLoopLv = lv
		end
		if not self.mrpLoop:IsPlaying() then self.mrpLoop:PlayEx(0.55, 125) end
	elseif self.mrpLoop and self.mrpLoop:IsPlaying() then
		self.mrpLoop:FadeOut(0.6)
	end
end

 
 
local function track(self, lv, now)
	local packs = self:GetPacks()
	self.mrpFalls = self.mrpFalls or {}
	local last = self.mrpPacks
	if last == nil or self.mrpPackLv ~= lv then last = packs end
	if packs > last then
		for i = last + 1, packs do self.mrpFalls[#self.mrpFalls + 1] = { slot = i, t0 = now + (i - last - 1) * 0.12 } end
	elseif packs < last then
		self.mrpFalls = {}
	end
	self.mrpPacks, self.mrpPackLv = packs, lv

	local cartons = self:GetCartons()
	self.mrpMoves = self.mrpMoves or {}
	if self.mrpCartons ~= nil and cartons > self.mrpCartons then
		for i = self.mrpCartons + 1, cartons do self.mrpMoves[#self.mrpMoves + 1] = { slot = i, t0 = now } end
	end
	self.mrpCartons = cartons

	local shipped = self:GetShipped()
	if self.mrpShipped ~= nil and shipped ~= self.mrpShipped then
		self.mrpShip = self:GetShipAt()
		self.mrpMoves = {}
		local t = T()
		if t and t.StartShip then t.StartShip(self, lv, self.mrpShip) end
	end
	self.mrpShipped = shipped
	if self.mrpShip and now - self.mrpShip > 12 then self.mrpShip = nil end
end

local function drawMachine(self)
	local t = T()
	if not t then return end
	local lv = math.Clamp(self:GetLevel(), 1, 3)
	local spots = SPOTS[lv]
	local box = boxOf(lv)
	local now = CurTime()
	local dt = math.min(0.1, now - (self.mrpLast or now))
	self.mrpLast = now
	local running = self:GetState() == 1
	animateRig(self, lv, running, dt)
	machineSound(self, lv, running)
	track(self, lv, now)
	if EyePos():DistToSqr(self:GetPos()) > NEAR * NEAR then return end
	local ship = self.mrpShip and now - self.mrpShip or nil

	 
	local cpos = spots.carton
	local inflight = 0
	for i = #self.mrpFalls, 1, -1 do
		local f = self.mrpFalls[i]
		local k = (now - f.t0) / 0.5
		if k >= 1 then
			table.remove(self.mrpFalls, i)
		else
			inflight = inflight + 1
			if k >= 0 then
				local c = cpos + cartonSlot(box, f.slot)
				local p = LerpVector(k, spots.sortie, packOrigin(c))
				p.z = p.z + math.sin(k * math.pi) * 3
				local a = LerpAngle(k, PACK_ANG_BELT, PACK_ANG_BOX)
				a.r = a.r + (1 - k) * 30
				drawPack(self, p, a)
			end
		end
	end
	local moving = 0
	for i = #self.mrpMoves, 1, -1 do
		if now - self.mrpMoves[i].t0 > 0.9 then table.remove(self.mrpMoves, i) else moving = moving + 1 end
	end
	 
	if has(box.model) then
		drawCarton(self, box, cpos, false)
		for i = 1, math.max(0, self:GetPacks() - inflight) do
			local c, jr = cartonSlot(box, i)
			drawPack(self, packOrigin(cpos + c), Angle(-90, jr, 0))
		end
	end

	 
	if running and self:GetNextPack() > 0 then
		local left = self:GetNextPack() - now
		if left > 0 and left < spots.travel then
			local k = 1 - left / spots.travel
			drawPack(self, LerpVector(k, spots.chute0, spots.sortie) + Vector(0, 0, 0.7), PACK_ANG_BELT)
		end
	end

	 
	 
	 
	if lv >= 2 and spots.palette and has(t.PALETTE_MODEL) and has(box.model) then
		local pal = spots.palette
		local back = t.SHIP_BACK or 5.6
		local a = not ship and 1 or math.Clamp(ship - back, 0, 1)
		local m = csm(self, "palette", t.PALETTE_MODEL)
		if IsValid(m) and a > 0 then
			if a < 1 then render.SetBlend(a) end
			drawAt(m, LocalToWorld(pal, angle_zero, self:GetPos(), self:GetAngles()), self:GetAngles(), PAL_SCALE)
			render.SetBlend(1)
		end
		local shown = self:GetCartons() - moving
		for i = 1, math.Clamp(shown, 0, #CARTON_GRID) do
			if a > 0 then drawCarton(self, box, pal + CARTON_GRID[i], true, a < 1 and a or nil) end
		end
		for _, mv in ipairs(self.mrpMoves) do
			local k = math.Clamp((now - mv.t0) / 0.9, 0, 1)
			local dest = pal + CARTON_GRID[math.Clamp(mv.slot, 1, #CARTON_GRID)]
			local p = LerpVector(k, cpos, dest)
			p.z = p.z + math.sin(k * math.pi) * 8
			drawCarton(self, box, p, true, nil, Lerp(k, BOX_SCALE, PAL_SCALE))
		end
	end
end

 















local FORK_MODEL = "models/props_vehicles/thedivision/forkliftglide.mdl"
local WHEELS = {
	{ "models/props_vehicles/thedivision/forklift_wheel_small.mdl", Vector(-41, 24, -31.45), 9 },
	{ "models/props_vehicles/thedivision/forklift_wheel_small.mdl", Vector(-41, -24, -31.45), 9 },
	{ "models/props_vehicles/thedivision/forklift_wheel.mdl", Vector(33, 24, -28.2), 12 },
	{ "models/props_vehicles/thedivision/forklift_wheel.mdl", Vector(33, -24, -28.2), 12 },
}
local FORK_GROUND = 42    
local FORK_REACH = 70     
local LIFT = 4            
local SPEED = 150         
 
local SHUT = { x0 = -640, x1 = -320, z0 = -60, z1 = 180, y = -364 }
 
local TL = { film = 1.8, come = 2.2, at = 3.8, lifted = 4.4, back = 5.6, turn = 0.8 }
do local t = T() if t then t.SHIP_BACK = TL.back end end

local SHIPS = {}
local shipCs = {}
local function ccs(key, model)
	local m = shipCs[key]
	if not IsValid(m) then
		if not has(model) then return end
		m = ClientsideModel(model, RENDERGROUP_OPAQUE)
		if not IsValid(m) then return end
		m:SetNoDraw(true)
		shipCs[key] = m
	end
	return m
end

local function startShip(ent, lv, t0)
	local spots = SPOTS[lv]
	if not spots or not spots.palette then return end
	local ang = ent:GetAngles()
	SHIPS[#SHIPS + 1] = { t0 = t0, lv = lv, box = boxOf(lv), pal = ent:LocalToWorld(spots.palette), ang = Angle(0, ang.y, 0) }
end
do local t = T() if t then t.StartShip = startShip end end

 
local function prepare(s)
	local shell = AptInst and AptInst.CurrentShell and AptInst.CurrentShell()
	local H = MRP_Hangar
	if not IsValid(shell) or not H or shell:GetStyle() ~= H.Style then return false end
	local o = shell:GetPos()
	local fwd = s.ang:Forward()
	s.yaw0 = s.ang.y + 180                        
	s.pick = s.pal + fwd * FORK_REACH
	s.start = s.pick + fwd * 90
	local function W(x, y) return Vector(o.x + x, o.y + y, s.pal.z) end
	 
	local lane = math.Clamp((s.start - o).y, -250, 1100)
	s.path = { s.start, W(-150, lane), W(-480, lane), W(-480, -300), W(-480, -470) }
	s.len = { 0 }
	for i = 2, #s.path do s.len[i] = s.len[i - 1] + s.path[i]:Distance(s.path[i - 1]) end
	s.tPath = TL.back + TL.turn
	s.tDoor = s.tPath + s.len[4] / SPEED
	s.tEnd = s.tPath + s.len[5] / SPEED
	s.door = Vector(o.x + (SHUT.x0 + SHUT.x1) / 2, o.y + SHUT.y, o.z + (SHUT.z0 + SHUT.z1) / 2)
	s.o = o
	s.odo = 0
	return true
end

local function yawOf(v) return math.deg(math.atan2(v.y, v.x)) end

 
local function along(s, d)
	d = math.Clamp(d, 0, s.len[#s.len])
	for i = 2, #s.path do
		if d <= s.len[i] or i == #s.path then
			local k = (d - s.len[i - 1]) / math.max(1, s.len[i] - s.len[i - 1])
			return LerpVector(math.Clamp(k, 0, 1), s.path[i - 1], s.path[i]), i
		end
	end
end

local function forkPose(s, t)
	local fwd = s.ang:Forward()
	if t < TL.at then
		local k = math.Clamp((t - TL.come) / (TL.at - TL.come), 0, 1)
		k = 1 - (1 - k) * (1 - k)
		return LerpVector(k, s.start, s.pick), s.yaw0, 0, math.Clamp((t - TL.come) / 0.6, 0, 1)
	elseif t < TL.lifted then
		return s.pick, s.yaw0, LIFT * (t - TL.at) / (TL.lifted - TL.at), 1
	elseif t < TL.back then
		local k = (t - TL.lifted) / (TL.back - TL.lifted)
		k = k * k * (3 - 2 * k)
		return LerpVector(k, s.pick, s.start), s.yaw0, LIFT, 1
	elseif t < s.tPath then
		 
		local k = (t - TL.back) / TL.turn
		local yaw = yawOf(s.path[2] - s.path[1])
		return s.start, Lerp(k * k * (3 - 2 * k), s.yaw0, s.yaw0 + math.NormalizeAngle(yaw - s.yaw0)), LIFT, 1
	end
	local d = (t - s.tPath) * SPEED
	local pos = along(s, d)
	local ahead = along(s, d + 40)
	local yaw = (ahead - pos):LengthSqr() > 1 and yawOf(ahead - pos) or yawOf(s.path[#s.path] - s.path[#s.path - 1])
	s.yaw = s.yaw and (s.yaw + math.NormalizeAngle(yaw - s.yaw) * math.min(1, FrameTime() * 6)) or yaw
	 
	local a = t < s.tDoor and 1 or 1 - math.Clamp((t - s.tDoor) / math.max(0.1, s.tEnd - s.tDoor), 0, 1)
	return pos, s.yaw, LIFT, a
end

local function drawLoad(s, pos, ang, a, filmK)
	local t = T()
	local box = s.box
	local pal = ccs("palette", t.PALETTE_MODEL)
	if a < 1 then render.SetBlend(a) end
	if IsValid(pal) then drawAt(pal, pos, ang, PAL_SCALE) end
	local c = ccs("carton_" .. box.model, box.model)
	if IsValid(c) then
		local g = bodygroupIds(c, { "rabats" })
		if g.rabats and g.rabats >= 0 then c:SetBodygroup(g.rabats, 1) end
		for i = 1, #CARTON_GRID do drawAt(c, LocalToWorld(CARTON_GRID[i], angle_zero, pos, ang), ang, PAL_SCALE) end
	end
	local film = ccs("film", t.FILM_MODEL)
	if IsValid(film) and filmK > 0 then
		local id = film:LookupBone("film")
		if id then film:ManipulateBoneScale(id, Vector(1, 1, math.Clamp(filmK, 0.02, 1))) end
		drawAt(film, pos, ang, PAL_SCALE)
	end
	render.SetBlend(1)
end

 
local shutMat
local function drawShutter(s, k)
	if k <= 0 then return end
	if not shutMat then
		shutMat = CreateMaterial("mrp_hangar_rideau_tabac", "UnlitGeneric", { ["$basetexture"] = "metal/metaldoor046a", ["$nocull"] = 1 })
	end
	local o, y = s.o, s.o.y + SHUT.y
	local x0, x1, z0, z1 = o.x + SHUT.x0, o.x + SHUT.x1, o.z + SHUT.z0, o.z + SHUT.z1
	 
	render.SetColorMaterial()
	local night = Color(8, 10, 16)
	render.DrawQuad(Vector(x0, y + 0.4, z0), Vector(x1, y + 0.4, z0), Vector(x1, y + 0.4, z1), Vector(x0, y + 0.4, z1), night)
	render.DrawQuad(Vector(x0, y + 0.4, z1), Vector(x1, y + 0.4, z1), Vector(x1, y + 0.4, z0), Vector(x0, y + 0.4, z0), night)
	 
	local zb = z0 + (z1 - z0) * k
	if zb >= z1 - 0.5 then return end
	local light = render.ComputeLighting(s.door + Vector(0, 20, 0), Vector(0, 1, 0)) + render.GetAmbientLightColor()
	local l = math.Clamp(math.max(light.x, light.y, light.z), 0.22, 1)
	shutMat:SetVector("$color", Vector(l, l, l * 1.02))
	render.SetMaterial(shutMat)
	local TILE = 128                              
	local roll = (zb - z0) / TILE
	mesh.Begin(MATERIAL_QUADS, 1)
		mesh.Position(Vector(x0, y + 0.8, zb)) mesh.TexCoord(0, 0, (z1 - z0) / TILE) mesh.Color(255, 255, 255, 255) mesh.AdvanceVertex()
		mesh.Position(Vector(x1, y + 0.8, zb)) mesh.TexCoord(0, (x1 - x0) / TILE, (z1 - z0) / TILE) mesh.Color(255, 255, 255, 255) mesh.AdvanceVertex()
		mesh.Position(Vector(x1, y + 0.8, z1)) mesh.TexCoord(0, (x1 - x0) / TILE, roll) mesh.Color(255, 255, 255, 255) mesh.AdvanceVertex()
		mesh.Position(Vector(x0, y + 0.8, z1)) mesh.TexCoord(0, 0, roll) mesh.Color(255, 255, 255, 255) mesh.AdvanceVertex()
	mesh.End()
end

local function drawForklift(s, pos, yaw, lift, a)
	local body = ccs("chariot", FORK_MODEL)
	if not IsValid(body) then return end
	local ang = Angle(0, yaw, 0)
	local origin = pos + Vector(0, 0, FORK_GROUND)
	 
	if s.last then
		local d = origin - s.last
		local sign = d:Dot(ang:Forward()) >= 0 and 1 or -1
		s.odo = s.odo + d:Length() * sign
	end
	s.last = origin
	local carriage = body:LookupBone("carriage")
	if carriage then body:ManipulateBonePosition(carriage, Vector(0, 0, lift)) end
	if a < 1 then render.SetBlend(a) end
	drawAt(body, origin, ang, 1)
	for i, w in ipairs(WHEELS) do
		local m = ccs("roue" .. i, w[1])
		if IsValid(m) then
			local wa = Angle(ang.p, ang.y, ang.r)
			wa:RotateAroundAxis(ang:Right(), -math.deg(s.odo / w[3]))
			drawAt(m, LocalToWorld(w[2], angle_zero, origin, ang), wa, 1)
		end
	end
	render.SetBlend(1)
end

hook.Add("PostDrawTranslucentRenderables", "mrp_hangar.TabacExpedition", function(depth, sky)
	if depth or sky or #SHIPS == 0 then return end
	local t = T()
	if not t then return end
	local now = CurTime()
	for i = #SHIPS, 1, -1 do
		local s = SHIPS[i]
		local dt = now - s.t0
		if s.ok == nil then s.ok = prepare(s) and has(FORK_MODEL) or false end
		local filmK = math.Clamp(dt / TL.film, 0, 1)
		local palAng = Angle(0, s.ang.y, 0)
		if not s.ok then
			 
			local a = dt < 2.6 and 1 or 1 - (dt - 2.6) / 1.4
			if a > 0 then drawLoad(s, s.pal, palAng, a, filmK) end
			if dt > 4.2 then table.remove(SHIPS, i) end
		else
			if dt < TL.at then drawLoad(s, s.pal, palAng, 1, filmK) end
			if dt >= TL.come then
				local pos, yaw, lift, a = forkPose(s, dt)
				if dt >= TL.at then
					local ang = Angle(0, yaw, 0)
					local load = pos + ang:Forward() * FORK_REACH + Vector(0, 0, lift)
					if a > 0 then drawLoad(s, load, Angle(0, yaw + (s.ang.y - s.yaw0), 0), a, 1) end
				end
				if a > 0 and dt < s.tEnd then drawForklift(s, pos, yaw, lift, a) end
			end
			 
			local open0 = s.tDoor - 2.2
			local k
			if dt < s.tEnd + 0.4 then k = math.Clamp((dt - open0) / 1.8, 0, 1)
			else k = 1 - math.Clamp((dt - s.tEnd - 0.4) / 2.2, 0, 1) end
			if k > 0 and not s.opened then
				s.opened = true
				sound.Play("doors/doormove2.wav", s.door, 75, 90)
			end
			if dt > s.tEnd + 0.4 and not s.closing then
				s.closing = true
				sound.Play("doors/doormove2.wav", s.door, 75, 80)
			end
			drawShutter(s, k)
			if dt > s.tEnd + 3 then table.remove(SHIPS, i) end
		end
	end
end)

 
 
local function drawMachineOld(self)
	local t = T()
	local lv = math.Clamp(self:GetLevel(), 1, 3)
	local spots = SPOTS[lv]
	local m = csm(self, "machine_old", t.MACHINE_FALLBACK)
	if IsValid(m) then drawAt(m, self:GetPos() + self:GetUp() * 10, self:GetAngles(), 1) end
	local box = csm(self, "carton_old", t.CARTON_FALLBACK)
	if not IsValid(box) then return end
	local bmins = box:GetModelBounds()
	local function boxAt(lpos)
		drawAt(box, LocalToWorld(lpos - Vector(0, 0, bmins.z), angle_zero, self:GetPos(), self:GetAngles()), self:GetAngles(), 1)
	end
	boxAt(spots.carton)
	if self:GetPacks() > 0 then
		local n = math.min(self:GetPacks(), 8)
		for i = 1, n do
			drawPack(self, spots.carton + Vector(-4 + (i % 4) * 2.2, -3 + math.floor((i - 1) / 4) * 3, -bmins.z * 2 + 0.5), Angle(-90, i * 9, 0))
		end
	end
	if lv >= 2 and spots.palette then
		local pal = csm(self, "palette_old", t.PALETTE_FALLBACK)
		local top = 4
		if IsValid(pal) then
			local pmins, pmaxs = pal:GetModelBounds()
			top = pmaxs.z - pmins.z
			drawAt(pal, LocalToWorld(spots.palette - Vector(0, 0, pmins.z), angle_zero, self:GetPos(), self:GetAngles()), self:GetAngles(), 1)
		end
		local h = -bmins.z * 2
		for i = 1, math.min(self:GetCartons(), 8) do
			local k = i - 1
			boxAt(spots.palette + Vector(-8 + (k % 2) * 16, -8 + math.floor(k % 4 / 2) * 16, top + math.floor(k / 4) * h))
		end
	end
end

 
local S = MRP.Screen
local function Col(n) return S.Col(n) end
 
local DOWN = Vector(0.7593, 0, -0.6508)
local SURF = {
	origin = Vector(-2.923, -9.0, 51.182) - Vector(0, 1, 0) * 0.4 - DOWN * 0.4,
	right = Vector(0, 1, 0),
	down = DOWN,
	width = 18.8, height = 11.3,
}
local SW = 480
local SH = math.floor(SW * SURF.height / SURF.width)

 
 
 
 
if MRP.IconImage and MRP.Icons and not MRP.Icons.grow_pots then
	for _, k in ipairs({ "grow_pots", "grow_seeds", "grow_harvest", "grow_sell" }) do MRP.IconImage(k, "ic26_" .. k .. ".png") end
end

local PILL = {
	[0] = { "ATTEND DU TABAC", "TextMuted" },
	[1] = { "EN MARCHE", "Success" },
	[2] = { "EN PAUSE", "Warning" },
	[3] = { "À L'ARRÊT", "Danger" },
}

local function pill(text, col, right, cy)
	local font = MRP.Font.Micro
	local w = S.TextW(text, font) + 26
	S.Rect(right - w, cy - 11, w, 22, MRP.Radius.Pill, MRP.Alpha(col, 38))
	S.Circle(right - w + 10, cy, 3, col)
	S.Text(text, font, right - w + 18, cy, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	return w
end

local function icon(name, fallback, x, y, size, col)
	if not S.Icon(name, x, y, size, col) and fallback then S.Icon(fallback, x, y, size, col) end
end

 
local function tile(x, y, w, h, ic, fb, label, value, frac, col)
	S.Rect(x, y, w, h, MRP.Radius.MD, Col("Raise"))
	icon(ic, fb, x + 10, y + 10, 18, col or Col("Soft"))
	S.Text(MRP.Upper(label), MRP.Font.Micro, x + 34, y + 19, Col("Soft"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	S.Text(S.Fit(value, MRP.Font.BodyStrong, w - 20), MRP.Font.BodyStrong, x + 10, y + 46, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	if frac then
		local bw = w - 20
		S.Rect(x + 10, y + h - 14, bw, 5, MRP.Radius.Pill, Col("Track"))
		if frac > 0 then S.Rect(x + 10, y + h - 14, math.max(5, bw * math.Clamp(frac, 0, 1)), 5, MRP.Radius.Pill, col or Col("Text")) end
	end
end

local function sendPupitre(ent, action)
	net.Start("mrp_hangar.Tabac")
		net.WriteEntity(ent)
		net.WriteString(action)
		MRP.Net.WriteTable({})
	net.SendToServer()
end

local function paintPupitre(ent, cx, cy, tier)
	S.Begin(ent, cx, cy, tier)
	local state = ent:GetState()
	local pl = PILL[state] or PILL[0]
	local scol = MRP.Color[pl[2]] or Col("Muted")
	local lv = math.Clamp(ent:GetLevel(), 1, 3)
	local pad = 16
	S.Rect(0, 0, SW, SH, MRP.Radius.None, Col("Bg"))
	S.Rect(0, 0, SW, 3, MRP.Radius.None, scol)

	 
	local hy = 30
	local pw = pill(pl[1], scol, SW - pad, hy)
	S.Rect(pad, hy - 13, 4, 26, MRP.Radius.Pill, MRP.Color.Primary or scol)
	S.Text("Culture de tabac", MRP.Font.Title, pad + 14, hy - 4, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	S.Text(S.Fit(MACHINE_NAMES[lv] .. " · " .. ETENDOIR_NAMES[math.Clamp(ent:GetEtendoir(), 1, 3)], MRP.Font.Micro, SW - pad * 2 - pw - 20),
		MRP.Font.Micro, pad + 14, hy + 16, Col("Muted"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	 
	local ty, th, gap = 62, 72, 8
	local tw = (SW - pad * 2 - gap * 3) / 4
	local cap = math.max(1, ent:GetCap())
	local full = ({ 30, 60, 90 })[lv] or 60
	local seeds = ent:GetSeeds()
	tile(pad, ty, tw, th, "grow_pots", "layers", "Pots", ("%d pots"):format(ent:GetPots()), nil,
		seeds > 0 and MRP.Color.Success or MRP.Color.Warning)
	S.Text(("%d graine%s"):format(seeds, seeds > 1 and "s" or ""), MRP.Font.Micro, pad + 10, ty + th - 13,
		seeds > 0 and Col("Soft") or MRP.Color.Warning, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	tile(pad + (tw + gap), ty, tw, th, "grow_harvest", "clock", "Étendoir", ("%d / %d"):format(ent:GetFresh(), cap),
		ent:GetFresh() / cap, MRP.Color.Success)
	tile(pad + (tw + gap) * 2, ty, tw, th, "layers", nil, "Trémie", ("%d feuille%s"):format(ent:GetHopper(),
		ent:GetHopper() > 1 and "s" or ""), ent:GetHopper() / full, MRP.Color.Warning)
	tile(pad + (tw + gap) * 3, ty, tw, th, "box", nil, "Carton", ("%d / %d"):format(ent:GetPacks(), ent:GetCartonCap()),
		ent:GetPacks() / math.max(1, ent:GetCartonCap()), Col("Text"))

	 
	local y = ty + th + 18
	local C = T() and T().Cfg
	if lv >= 2 then
		local n, max = ent:GetCartons(), math.max(1, ent:GetPaletteCap())
		S.Text(MRP.Upper("Palette"), MRP.Font.Label, pad, y + 6, Col("Soft"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		S.Text(("%d / %d cartons"):format(n, max), MRP.Font.H3, pad, y + 30, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		if C then
			local v = MRP_Hangar.FormatMoney(C.Carton() * C.Palette() * C.PrixExpedition())
			S.Text(v .. " à l'expédition", MRP.Font.SmallStrong, SW - pad, y + 30, Col("Soft"), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
		S.Bar(pad, y + 48, SW - pad * 2, 10, n / max, MRP.Grad.Ruban)
	else
		local n, max = ent:GetPacks(), math.max(1, ent:GetCartonCap())
		S.Text(MRP.Upper("Carton pour le receleur"), MRP.Font.Label, pad, y + 6, Col("Soft"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		S.Text(("%d / %d paquets"):format(n, max), MRP.Font.H3, pad, y + 30, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		if C then
			S.Text(MRP_Hangar.FormatMoney(n * C.Prix()), MRP.Font.SmallStrong, SW - pad, y + 30, Col("Soft"), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
		S.Bar(pad, y + 48, SW - pad * 2, 10, n / max, MRP.Grad.Ruban)
	end

	 
	if S.Button("tabac_ameliorer", pad, SH - 52, SW - pad * 2, 38, "Graines et améliorations", { variant = "ghost", icon = "settings" }) then
		ent:EmitSound("modernlyrp/hangar/bip_01.ogg", 60)
		sendPupitre(ent, "refresh")
	end
	S.End()
end

local function drawPupitre(self)
	if not S then return end
	local eye = EyePos()
	local dist = eye:DistToSqr(self:GetPos())
	if dist > MRP.Device.DrawDist ^ 2 then return end
	local o, ang, right, down, normal = S.Place(self, SURF)
	if (eye - o):Dot(normal) <= 0 then return end
	local cx, cy
	if dist < MRP.Device.FullDist ^ 2 then cx, cy = S.Aim(self, o, right, down, normal, SURF.width, SW, SH) end
	local tier = S.Resolution and S.Resolution(self, o, right, SURF.width, SW) or 1
	cam.Start3D2D(o, ang, S.Scale(SURF.width, SW, tier))
		paintPupitre(self, cx, cy, tier)
	cam.End3D2D()
end

local DRAW = { bac = drawBac, sechoir = drawSechoir, machine = drawMachine, pupitre = drawPupitre }

 
function ENT:Think()
	if not self.mrpPlateGone and self:GetKind() == "ouvrier" then
		self.mrpPlateGone = true
		MRP.World.Detach(self)
	end
end

function ENT:Draw()
	local t = T()
	local kind = self:GetKind()
	if kind == "ouvrier" then return end
	 
	 
	 
	local mine = has(self:GetModel())
	if mine then self:DrawModel() end
	if not t or EyePos():DistToSqr(self:GetPos()) > 1500 * 1500 then return end
	if kind == "machine" and not mine then return drawMachineOld(self) end
	if kind == "sechoir" and not mine then return drawSechoir(self) end
	local fn = DRAW[kind]
	if fn then fn(self) end
end



 










local WORKER = {
	faces = { "male_02", "male_04", "male_05", "male_03" },
	 
	 
	 
	hauts = { 1186, 1207, 1187, 1205 },     
	bas = { 3117, 3118, 3104, 3106 },       
	bandana = { 0, 0, 0, 0 },               
	bonnet = { 5, 4, 8, 5 },                
	repli = "models/player/group03/male_04.mdl",  
}
local ACT_SEQ = {
	planter = "cidle_all", cueillir = "cidle_all", arroser = "idle_slam", ecimer = "idle_magic",
	accrocher = "idle_dual", attendre = "idle_all_01", asseoir = "sit", lever = "sit",
}
local ACT_SOUND = {
	planter = "physics/surfaces/sand_impact_bullet1.wav", arroser = "ambient/water/water_splash1.wav",
	ecimer = "npc/barnacle/neck_snap1.wav", cueillir = "player/footsteps/grass2.wav",
	accrocher = "physics/cardboard/cardboard_box_impact_soft2.wav",
}

local function workerModel(self)
	local m = self.mrpWorker
	if IsValid(m) then return m end
	local i = math.Clamp(self:GetSlot(), 1, 4)
	local face = WORKER.faces[i]
	local f = MRP_Char and MRP_Char.Faces and MRP_Char.Faces[face]
	local model = f and f.model
	 
	 
	if not model or not has(model) or (MRP_Char.ModelMissing and MRP_Char.ModelMissing(model)) then
		model, f = WORKER.repli, nil
	end
	m = ClientsideModel(model, RENDERGROUP_OPAQUE)
	if not IsValid(m) then return end
	m:SetNoDraw(true)
	if f and MRP_Char.Apply then pcall(MRP_Char.Apply, m, face, { haut = WORKER.hauts[i], bas = WORKER.bas[i] }) end
	local A = MRP_Accessories
	if f and A and A.DrawSet then
		self.mrpWorkerSet = { entries = { { id = "bandana01", skin = WORKER.bandana[i] }, { id = "beanie", skin = WORKER.bonnet[i] } } }
	end
	self.mrpWorker = m
	return m
end

local pathCache = {}
local function parsePath(s, z)
	local key = s .. "|" .. math.floor(z)
	local c = pathCache[key]
	if c then return c end
	local pts = {}
	for x, y in string.gmatch(s or "", "(%-?%d+) (%-?%d+)") do pts[#pts + 1] = Vector(tonumber(x), tonumber(y), z) end
	local len = { 0 }
	for i = 2, #pts do len[i] = len[i - 1] + pts[i]:Distance(pts[i - 1]) end
	c = { pts = pts, len = len, total = len[#len] or 0 }
	pathCache[key] = c
	if table.Count(pathCache) > 256 then pathCache = {} end
	return c
end

local function alongPath(c, d)
	local pts = c.pts
	if #pts == 0 then return nil end
	if #pts == 1 then return pts[1], nil end
	d = math.Clamp(d, 0, c.total)
	for i = 2, #pts do
		if d <= c.len[i] or i == #pts then
			local seg = math.max(0.01, c.len[i] - c.len[i - 1])
			local k = math.Clamp((d - c.len[i - 1]) / seg, 0, 1)
			return LerpVector(k, pts[i - 1], pts[i]), (pts[i] - pts[i - 1]):Angle().y
		end
	end
end

local seqCache = {}
local function seq(m, name)
	local key = m:GetModel() .. name
	local v = seqCache[key]
	if v == nil then v = m:LookupSequence(name) seqCache[key] = v end
	return v
end

local function attachment(m, name)
	local id = m:LookupAttachment(name)
	if not id or id <= 0 then return end
	return m:GetAttachment(id)
end

local waterMat = Material("sprites/light_glow02_add")
local function drawWater(from, to, now)
	render.SetMaterial(waterMat)
	for k = 0, 9 do
		local f = (now * 1.8 + k / 10) % 1
		local p = LerpVector(f, from, to)
		p.z = p.z + math.sin(f * math.pi) * 2 - f * f * 3
		render.DrawSprite(p, 2.2 - f, 2.2 - f, Color(150, 190, 255, 150))
	end
end

local function drawWorker(self, now)
	local m = workerModel(self)
	if not IsValid(m) then return end
	local t = T()
	local floor = self:GetPos().z + self:OBBMins().z
	local c = parsePath(self:GetPath(), floor)
	local act = self:GetAction()
	local t0, t1 = self:GetT0(), math.max(self:GetT0() + 0.01, self:GetT1())
	local carry = self:GetCarry() > 0
	local pos, yaw, sq, cycle
	if act == "marcher" then
		local k = math.Clamp((now - t0) / (t1 - t0), 0, 1)
		local d = k * c.total
		pos, yaw = alongPath(c, d)
		yaw = yaw or self.mrpYaw or 0
		sq = seq(m, carry and "walk_dual" or "walk_all")
		if sq < 0 then sq = seq(m, "walk_all") end
		local gs = math.max(1, m:GetSequenceGroundSpeed(sq))
		local dur = math.max(0.1, m:SequenceDuration(sq))
		cycle = (d / (gs * dur)) % 1
	else
		pos = c.pts[#c.pts] or self:GetPos()
		yaw = self:GetYaw()
		local name = ACT_SEQ[act] or "idle_all_01"
		if act == "attendre" and carry then name = "idle_dual" end
		 
		 
		local sitZ = (t.REPOS and t.REPOS.assis_z) or 13
		if (act == "asseoir" or act == "lever") and #c.pts >= 2 then
			local k = math.Clamp((now - t0) / (t1 - t0), 0, 1)
			pos = LerpVector(k, c.pts[1], c.pts[#c.pts]) + Vector(0, 0, sitZ * (act == "asseoir" and k or 1 - k))
		elseif act == "assis" then
			pos = pos + Vector(0, 0, sitZ)
			name = math.floor((now + self:GetSlot() * 37) / 25) % 3 == 0 and "sit_camera" or "sit_pistol"
		end
		sq = seq(m, name)
		if sq < 0 then sq = seq(m, "idle_all_01") end
		cycle = (now / math.max(0.1, m:SequenceDuration(sq))) % 1
		 
		if self.mrpLastAct ~= act .. t0 then
			self.mrpLastAct = act .. t0
			if ACT_SOUND[act] then sound.Play(ACT_SOUND[act], pos, 55, 100, 0.5) end
		end
	end
	if not pos then return end
	self.mrpYaw = yaw
	 
	local ry = self.mrpRenderYaw or yaw
	ry = ry + math.NormalizeAngle(yaw - ry) * math.min(1, FrameTime() * 8)
	self.mrpRenderYaw = ry
	local ang = Angle(0, ry, 0)
	m:SetPos(pos)
	m:SetAngles(ang)
	if m:GetSequence() ~= sq then m:ResetSequence(sq) end
	m:SetCycle(cycle)
	m:SetPoseParameter("move_x", act == "marcher" and 1 or 0)
	m:SetPoseParameter("move_y", 0)
	m:InvalidateBoneCache()
	m:SetupBones()
	m:DrawModel()
	if self.mrpWorkerSet and MRP_Accessories and MRP_Accessories.DrawSet then
		pcall(MRP_Accessories.DrawSet, m, self.mrpWorkerSet, EyePos():DistToSqr(pos) < 400 * 400)
	end
	 
	if act == "assis" and t.PHONE_MODEL and has(t.PHONE_MODEL) then
		local rh = attachment(m, "anim_attachment_RH")
		local hb = m:LookupBone("ValveBiped.Bip01_Head1")
		local ph = csm(self, "telephone", t.PHONE_MODEL)
		if rh and hb and IsValid(ph) then
			local dir = rh.Pos - (m:GetBonePosition(hb) + Vector(0, 0, 2))
			if dir:LengthSqr() > 1 then drawAt(ph, rh.Pos, dir:Angle(), 1) end
		end
	end
	 
	if act == "arroser" and has(t.ARROSOIR_MODEL) then
		local rh = attachment(m, "anim_attachment_RH")
		local can = csm(self, "arrosoir", t.ARROSOIR_MODEL)
		if rh and IsValid(can) then
			local a = Angle(0, ry, 0)
			a:RotateAroundAxis(a:Right(), -30 - 8 * math.sin(now * 3))
			drawAt(can, rh.Pos, a, 1)
			local rose = LocalToWorld(Vector(12.6, 0, -4.2), angle_zero, rh.Pos, a)
			local soil = pos + Angle(0, yaw, 0):Forward() * 30 + Vector(0, 0, 14)
			drawWater(rose, soil, now)
		end
	end
	 
	if carry and act ~= "cueillir" and act ~= "planter" and has(t.BOTTE_MODEL) then
		local rh, lh = attachment(m, "anim_attachment_RH"), attachment(m, "anim_attachment_LH")
		local b = csm(self, "brassee", t.BOTTE_MODEL)
		if rh and lh and IsValid(b) then
			b:SetSkin(0)
			local mid = (rh.Pos + lh.Pos) / 2 + Angle(0, ry, 0):Forward() * 2 + Vector(0, 0, 4)
			local a = Angle(0, ry + 90, 0)
			drawAt(b, mid, a, 1.15)
		end
	end
end

hook.Add("PostDrawOpaqueRenderables", "mrp_hangar.TabacOuvriers", function(depth, sky)
	if depth or sky then return end
	local now = CurTime()
	local eye = EyePos()
	local iter, list, start
	if MRP.EachOfClass then iter, list, start = MRP.EachOfClass("mrp_hangar_tabac") else iter, list, start = ipairs(ents.FindByClass("mrp_hangar_tabac")) end
	for _, e in iter, list, start do
		if e:GetKind() == "ouvrier" and not e:IsDormant() and eye:DistToSqr(e:GetPos()) < 2500 * 2500 then
			local ok, err = pcall(drawWorker, e, now)
			if not ok and not e.mrpWorkerErr then e.mrpWorkerErr = true ErrorNoHalt("[mrp_hangar] ouvrier : " .. tostring(err) .. "\n") end
		end
	end
end)

