-- oink.industries
-- lua source: addons/mrp_hangar/lua/entities/mrp_hangar_trophee/cl_init.lua
include("shared.lua")







local function H() return MRP_Hangar end

local function def(self)
	local h = H()
	return h and h.Trophees and h.Trophees[self:GetIndex()]
end

 
function ENT:Initialize()
	if self:GetKind() == "palmares" then
		self:SetRenderBounds(Vector(-4, -80, -40), Vector(4, 80, 40))
		return
	end
	MRP.World.Attach(self, {
		icon = "star", center = true, maxDist = 160,
		update = function(plate, ent)
			local t = def(ent)
			if not t then return end
			local h = H()
			if ent:GetAcquired() then
				plate.title = t.nom
				plate.subtitle = ("%s · obtenu le %s"):format(h.Raretes[t.rarete] or "", os.date("%d/%m/%Y", ent:GetDate()))
				plate.tone = t.rarete >= 4 and "warning" or "success"
			else
				plate.title = "Trophée à gagner"
				plate.subtitle = ("%s · %s"):format(h.Raretes[t.rarete] or "", h.TropheeCondition(t))
				plate.tone = "default"
			end
		end,
	})
end

function ENT:OnRemove()
	MRP.World.Detach(self)
	if IsValid(self.mrpTrophy) then self.mrpTrophy:Remove() end
end

local function trophyModel(self, t)
	local m = self.mrpTrophy
	if IsValid(m) and m:GetModel() == t.modele then return m end
	if IsValid(m) then m:Remove() end
	m = ClientsideModel(t.modele, RENDERGROUP_OPAQUE)
	if not IsValid(m) then return end
	m:SetNoDraw(true)
	local mi, ma = m:GetModelBounds()
	local size = ma - mi
	local s = math.Clamp(t.taille / math.max(size.x, size.y, size.z, 0.1), 0.02, 4)
	m.mrpScale = s
	m.mrpFoot = Vector((mi.x + ma.x) / 2, (mi.y + ma.y) / 2, mi.z) * s
	self.mrpTrophy = m
	return m
end

local function drawSocle(self)
	local t = def(self)
	if not t then return end
	local m = trophyModel(self, t)
	if not IsValid(m) then return end
	local top = self:LocalToWorld(Vector(0, 0, self:OBBMaxs().z + 0.5))
	local got = self:GetAcquired()
	local ang = Angle(0, self:GetAngles().y + (got and (CurTime() * 18) % 360 or 0), 0)
	local pos = LocalToWorld(-m.mrpFoot, Angle(), top, ang)
	m:SetModelScale(m.mrpScale, 0)
	m:SetRenderOrigin(pos)
	m:SetRenderAngles(ang)
	m:SetupBones()
	if got then
		m:DrawModel()
	else
		 
		local c = MRP.Color.Track or MRP.Color.TextMuted or Color(60, 60, 66)
		render.SetColorModulation(c.r / 255 * 0.4, c.g / 255 * 0.4, c.b / 255 * 0.4)
		render.SetBlend(0.7)
		m:DrawModel()
		render.SetBlend(1)
		render.SetColorModulation(1, 1, 1)
	end
end

 
local S = MRP.Screen
local SURF = { origin = Vector(0.3, -75, 35), right = Vector(0, 1, 0), down = Vector(0, 0, -1), width = 150, height = 70 }
local W = 600
local HH = math.floor(W * SURF.height / SURF.width)

local function paintBoard(self, tier)
	local Col = S.Col
	local data = self.mrpData
	local raw = self:GetText()
	if self.mrpRaw ~= raw then
		self.mrpRaw = raw
		data = util.JSONToTable(raw or "") or {}
		self.mrpData = data
	end
	data = data or {}
	local counts, last = data.c or {}, data.d or {}
	local h = H()

	S.Begin(self, nil, nil, tier)
	S.Rect(0, 0, W, HH, MRP.Radius and MRP.Radius.LG or 12, Col("Bg"))
	S.Grad(0, 0, W, 8, 0, MRP.Grad.Brand)
	S.Text("Palmarès", MRP.Font.Title, 24, 40, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	S.Text("Braquages réussis par l'organisation", MRP.Font.Small, W - 24, 40, Col("Muted"), TEXT_ALIGN_RIGHT,
		TEXT_ALIGN_CENTER)

	local colW = (W - 48) / 3
	for i, site in ipairs(h.Sites) do
		local x = 24 + (i - 1) * colW + colW / 2
		S.Text(tostring(counts[site.id] or 0), MRP.Font.H1 or MRP.Font.H2, x, 96, Col("Text"), TEXT_ALIGN_CENTER,
			TEXT_ALIGN_CENTER)
		S.Text(site.nom, MRP.Font.Small, x, 128, Col("Soft"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	local y = 160
	if #last == 0 then
		S.Text("Aucun coup pour l'instant.", MRP.Font.Small, 24, y + 14, Col("Muted"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	for _, l in ipairs(last) do
		local line = ("%s · %s · %s"):format(os.date("%d/%m", tonumber(l[1]) or 0), h.SiteNom[l[2]] or "?", l[3] or "")
		S.Text(S.Fit(line, MRP.Font.Small, W - 48), MRP.Font.Small, 24, y + 14, Col("Soft"), TEXT_ALIGN_LEFT,
			TEXT_ALIGN_CENTER)
		y = y + 26
	end
	S.End()
end

local function drawBoard(self)
	if not S or not H() or not H().Sites then return end
	local o, ang, right, _, normal = S.Place(self, SURF)
	if (EyePos() - o):Dot(normal) <= 0 then return end
	local tier = S.Resolution and S.Resolution(self, o, right, SURF.width, W) or 1
	cam.Start3D2D(o, ang, S.Scale(SURF.width, W, tier))
		paintBoard(self, tier)
	cam.End3D2D()
end

function ENT:Draw()
	if EyePos():DistToSqr(self:GetPos()) > 1500 * 1500 then
		if self:GetKind() ~= "palmares" then self:DrawModel() end
		return
	end
	if self:GetKind() == "palmares" then return drawBoard(self) end
	self:DrawModel()
	drawSocle(self)
end

