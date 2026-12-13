-- oink.industries
-- lua source: addons/mrp_heist/lua/entities/mrp_jewelry_case/cl_init.lua
include("shared.lua")

















local J = MRP_Jewelry

 
 
 

local models = {}
local mats = {}

 
local function model(path)
	local m = models[path]

	if IsValid(m) then return m end

	m = ClientsideModel(path, RENDERGROUP_OPAQUE)
	if not IsValid(m) then return nil end

	m:SetNoDraw(true)
	models[path] = m

	return m
end

local function mat(path)
	local m = mats[path]

	if not m then
		m = Material(path)
		mats[path] = m
	end

	return m
end

 
local function drawModel(path, pos, ang, scale)
	local m = model(path)
	if not m then return end

	m:SetPos(pos)
	m:SetAngles(ang)

	if scale and scale ~= 1 then
		local mtx = Matrix()
		mtx:Scale(Vector(scale, scale, scale))
		m:EnableMatrix("RenderMultiply", mtx)
	end

	m:SetupBones()
	m:DrawModel()
end

 
 
 






local function surfaceZ(ent)
	if ent.mrpSurfaceZ then return ent.mrpSurfaceZ end

	local _, maxs = ent:GetModelBounds()
	local id = ent:LookupAttachment(J.SurfaceAttachment)

	if id and id > 0 then
		local att = ent:GetAttachment(id)

		if att then
			ent.mrpSurfaceZ = ent:WorldToLocal(att.Pos).z
			return ent.mrpSurfaceZ
		end
	end

	return maxs.z
end

 
 
local function box(ent)
	local mins, maxs = ent:GetModelBounds()
	local h = J.GlassHeightOf(ent:GetKind())
	local frame = J.GlassFrame and J.GlassFrame[ent:GetKind()]

	 
	 
	if J.IsPackModel(ent:GetModel()) then
		h = J.GlassHeight[ent:GetKind()] or J.GlassHeight.case

		local inset = 1.2

		return Vector(mins.x + inset, mins.y + inset, mins.z),
			Vector(maxs.x - inset, maxs.y - inset, maxs.z - h), h, maxs.z - h
	end

	if frame then
		mins = Vector(frame[1], frame[3], mins.z)
		maxs = Vector(frame[2], frame[4], frame.z)
	else
		local inset = 1.2

		mins = Vector(mins.x + inset, mins.y + inset, mins.z)
		maxs = Vector(maxs.x - inset, maxs.y - inset, maxs.z)
	end

	return mins, maxs, h, surfaceZ(ent)
end

 
 
 
local function outline(ent)
	local custom = J.GlassOutline[ent:GetKind()]

	if custom then
		local pts = {}
		for i, p in ipairs(custom) do pts[i] = { p[1], p[2] } end
		return pts, custom.fan or 5
	end

	local mins, maxs = box(ent)

	return { { mins.x, mins.y }, { maxs.x, mins.y }, { maxs.x, maxs.y }, { mins.x, maxs.y } }, 1
end

function ENT:Initialize()
	local mins, maxs = self:GetModelBounds()

	 
	 
	 
	self:SetRenderBounds(mins, maxs + Vector(0, 0, 32))

	self.mrpAttached = false
	self.mrpSeed = self:EntIndex() * 7.31
end

 
 
 






local function rectSlots(r, n, out)
	local x0, x1, y0, y1 = r[1], r[2], r[3], r[4]
	local alongY = (y1 - y0) >= (x1 - x0)
	local len = alongY and (y1 - y0) or (x1 - x0)
	local wid = alongY and (x1 - x0) or (y1 - y0)
	local rows = (n > 1 and wid >= 14 and n > math.max(1, math.floor(len / 11))) and 2 or 1
	local per = math.ceil(n / rows)

	for i = 0, n - 1 do
		local row = i % rows
		local col = math.floor(i / rows)
		local u = (col + 0.5) / per
		local v = rows == 2 and (row == 0 and 0.25 or 0.75) or 0.5

		if alongY then
			out[#out + 1] = Vector(Lerp(v, x0, x1), Lerp(u, y0, y1), 0)
		else
			out[#out + 1] = Vector(Lerp(u, x0, x1), Lerp(v, y0, y1), 0)
		end
	end
end

local function slots(ent, n)
	local key = ent:GetKind() .. ":" .. n

	if ent.mrpSlotsKey == key then return ent.mrpSlots end

	local rects = J.Layout[ent:GetKind()] or J.Layout.case
	local area, total = {}, 0

	for i, r in ipairs(rects) do
		area[i] = math.max(1, (r[2] - r[1]) * (r[4] - r[3]))
		total = total + area[i]
	end

	local out, left = {}, n

	for i, r in ipairs(rects) do
		local share = i == #rects and left or math.min(left, math.ceil(n * area[i] / total))

		if share > 0 then rectSlots(r, share, out) end
		left = left - share
	end

	ent.mrpSlotsKey, ent.mrpSlots = key, out

	return out
end

 
local function pieces(ent)
	local raw = ent:GetPieces()

	if ent.mrpPiecesRaw ~= raw then
		ent.mrpPiecesRaw = raw
		ent.mrpPiecesList = raw ~= "" and string.Explode(",", raw) or {}
	end

	return ent.mrpPiecesList
end

 
local function drawSlot(ent, piece, i, lp, top, filled)
	local looks = J.PieceLooks[piece]
	if not looks then return end

	local look = looks[(i - 1) % #looks + 1]
	local base = ent:LocalToWorld(Vector(lp.x, lp.y, top))
	local a = ent:GetAngles()
	local face = Angle(a.p, a.y + J.FaceYaw, a.r)
	local stand = look.stand and J.Stands[look.stand]

	if stand then
		drawModel(stand.model, base, face)

		if filled then
			local pos, ang = LocalToWorld(stand.jewel, stand.ang, base, face)
			drawModel(look.model, pos, ang)
		end
	elseif filled then
		drawModel(look.model, base, Angle(a.p, a.y + J.FaceYaw + (look.yaw or 0), a.r))
	end
end

local function drawStock(ent)
	if ent:GetLocked() then return end

	local tier = J.TierOfKind(ent:GetKind())
	local _, _, _, top = box(ent)
	local stock = ent:GetStock()

	if tier == "prestige" then
		if stock <= 0 then return end

		 
		 
		local a = ent:GetAngles()
		local spin = Angle(a.p, a.y + (CurTime() * 25) % 360, a.r)

		drawModel(J.JewelModels.heart, ent:LocalToWorld(Vector(0, 0, top + 0.1)), spin, 1)

		return
	end

	local list = pieces(ent)
	local places = slots(ent, #list)

	for i, piece in ipairs(list) do
		if places[i] then drawSlot(ent, piece, i, places[i], top, i <= stock) end
	end
end

 
 
 

local function drawShutter(ent)
	if not ent:GetLocked() then return end

	local mins, maxs, h = box(ent)
	local f = math.Clamp((CurTime() - ent:GetLockedAt()) / 1.2, 0, 1)

	 
	local top = maxs.z + h + 0.5
	local lo = Vector(mins.x - 0.5, mins.y - 0.5, top - h * MRP.Ease.OutQuad(f) - 0.5)
	local hi = Vector(maxs.x + 0.5, maxs.y + 0.5, top)

	render.SetMaterial(mat(J.ShutterMaterial))
	render.DrawBox(ent:GetPos(), ent:GetAngles(), lo, hi, color_white)
end

function ENT:Draw()
	self:DrawModel()

	 
	if not J.IsPackModel(self:GetModel()) then drawStock(self) end

	drawShutter(self)
end

 
 
 

local function quad(pos, ang, a, b, c, d, col)
	render.DrawQuad(LocalToWorld(a, angle_zero, pos, ang), LocalToWorld(b, angle_zero, pos, ang),
		LocalToWorld(c, angle_zero, pos, ang), LocalToWorld(d, angle_zero, pos, ang), col)
end

local function drawGlass(ent)
	local glass = ent:GetGlass()
	local _, maxs, h = box(ent)
	local pos, ang = ent:GetPos(), ent:GetAngles()
	local L = J.Look
	local pts, fan = outline(ent)
	local z0, z1 = maxs.z, maxs.z + h

	local function at(p, z) return LocalToWorld(Vector(p[1], p[2], z), angle_zero, pos, ang) end

	 
	local edgeCol = glass == J.GLASS_BROKEN and L.frame or L.glassEdge

	for i, p in ipairs(pts) do
		local q = pts[i % #pts + 1]

		render.DrawLine(at(p, z0), at(p, z1), edgeCol, true)
		render.DrawLine(at(p, z1), at(q, z1), edgeCol, true)
	end

	if glass == J.GLASS_BROKEN then return end

	render.SetColorMaterial()

	local col = L.glass

	 
	for i, p in ipairs(pts) do
		local q = pts[i % #pts + 1]

		quad(pos, ang, Vector(p[1], p[2], z0), Vector(q[1], q[2], z0), Vector(q[1], q[2], z1), Vector(p[1], p[2], z1), col)
		quad(pos, ang, Vector(p[1], p[2], z1), Vector(q[1], q[2], z1), Vector(q[1], q[2], z0), Vector(p[1], p[2], z0), col)
	end

	 
	 
	if glass == J.GLASS_INTACT then
		local c = pts[fan]

		for k = 1, #pts - 2 do
			local p = pts[(fan + k - 1) % #pts + 1]
			local q = pts[(fan + k) % #pts + 1]
			local a, b, d = Vector(c[1], c[2], z1), Vector(p[1], p[2], z1), Vector(q[1], q[2], z1)

			quad(pos, ang, a, b, d, d, col)
			quad(pos, ang, d, b, a, a, col)
		end
	else
		local r = (J.Layout[ent:GetKind()] or J.Layout.case)[1]
		local c = Vector((r[1] + r[2]) / 2, (r[3] + r[4]) / 2, z1)
		local rad = math.max(4, math.min(r[2] - r[1], r[4] - r[3]) * 0.4)
		local prev

		for k = 0, 24 do
			local t = k / 24 * math.pi * 2
			local p = LocalToWorld(c + Vector(math.cos(t) * rad, math.sin(t) * rad, 0), angle_zero, pos, ang)

			if prev then render.DrawLine(prev, p, L.glassEdge, true) end
			prev = p
		end
	end
end

local function drawLasers(ent)
	if not ent:GetLasers() or ent:GetLocked() then return end

	local mins, maxs, h = box(ent)
	local pos, ang = ent:GetPos(), ent:GetAngles()
	local t = CurTime()

	render.SetMaterial(mat(J.LaserMaterial))

	 
	for k = 1, 5 do
		local z = maxs.z + h * (0.2 + 0.15 * k / 5 * 4) + math.sin(t * 1.3 + k) * 1.2
		local a = LocalToWorld(Vector(mins.x + 0.5, Lerp(k / 6, mins.y, maxs.y), z), angle_zero, pos, ang)
		local b = LocalToWorld(Vector(maxs.x - 0.5, Lerp(1 - k / 6, mins.y, maxs.y), z), angle_zero, pos, ang)

		render.DrawBeam(a, b, 0.8, 0, 1, J.Look.laser)
	end
end

local function drawGlints(ent)
	local stock = ent:GetStock()
	if stock <= 0 or ent:GetLocked() then return end

	local _, _, _, top = box(ent)
	local t = CurTime()
	local places

	if J.TierOfKind(ent:GetKind()) == "prestige" then
		places = { Vector(0, 0, 0), Vector(0.8, 0.6, 1), Vector(-0.6, -0.5, 2) }
	else
		places = slots(ent, #pieces(ent))
	end

	render.SetMaterial(mat(J.GlintMaterial))

	local g = J.Look.glint

	 
	 
	for k = 1, math.min(stock, #places, 6) do
		local phase = (t * 0.7 + ent.mrpSeed + k * 1.7) % 3

		if phase < 0.35 then
			local f = math.sin(phase / 0.35 * math.pi)
			local lp = places[k]
			local p = ent:LocalToWorld(Vector(lp.x, lp.y, top + 2.5 + lp.z))

			render.DrawSprite(p, 5 * f, 5 * f, Color(g.r, g.g, g.b, 200 * f))
		end
	end
end

function ENT:DrawTranslucent()
	 
	local pack = J.IsPackModel(self:GetModel())

	if not pack then drawGlass(self) end

	drawLasers(self)

	if not pack then drawGlints(self) end
end

 
 
 

local function plateText(ent)
	local stock = ent:GetStock()
	local glass = ent:GetGlass()
	local tier = J.TierOfKind(ent:GetKind())

	if stock <= 0 then return nil end

	if glass ~= J.GLASS_INTACT then
		return ("%d pièce%s. Tenir {touche:+use}, sac en main"):format(stock, stock > 1 and "s" or ""), "warning"
	end

	if tier == "prestige" then
		if ent:GetLocked() then return "Rideau blindé baissé", "danger" end
		if ent:GetLasers() then return "Verre blindé, sous lasers", "danger" end

		return "{touche:+use}, coupe-verre en main", "warning"
	end

	if J.IsRobberJob(LocalPlayer()) then
		return "{touche:+use}, coupe-verre en main, ou frapper au marteau", "default"
	end

	return nil
end

 
 
local HUM_RANGE = 700

local function laserHum(ent)
	local me = LocalPlayer()
	local want = ent:GetLasers() and IsValid(me)
		and me:GetPos():DistToSqr(ent:GetPos()) < HUM_RANGE * HUM_RANGE

	if want and not ent.mrpHum then
		local H = MRP_Heist
		local snd, vol

		 
		 
		if H and H.LoopSound then snd, vol = H.LoopSound(ent, "laserHum") end

		if snd then
			snd:PlayEx(vol, 100)
			ent.mrpHum = snd
		end
	elseif not want and ent.mrpHum then
		ent.mrpHum:Stop()
		ent.mrpHum = nil
	end
end

function ENT:Think()
	laserHum(self)

	local want = plateText(self) ~= nil

	if want and not self.mrpAttached then
		self.mrpAttached = true

		MRP.World.Attach(self, {
			icon = "sparkle",
			 
			 
			offset = 4,
			maxDist = 240,
			update = function(plate, ent)
				local def = J.Kinds[ent:GetKind()]
				plate.title = def and def.label or "Vitrine"
				plate.subtitle, plate.tone = plateText(ent)
			end,
		})
	elseif not want and self.mrpAttached then
		self.mrpAttached = false
		MRP.World.Detach(self)
	end

	self:SetNextClientThink(CurTime() + 0.25)

	return true
end

function ENT:OnRemove()
	MRP.World.Detach(self)

	if self.mrpHum then self.mrpHum:Stop() end
end

