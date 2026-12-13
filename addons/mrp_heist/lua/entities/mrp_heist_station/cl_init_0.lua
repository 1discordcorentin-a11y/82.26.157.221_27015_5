-- oink.industries
-- lua source: addons/mrp_heist/lua/entities/mrp_heist_station/cl_init.lua
include("shared.lua")










local H = MRP_Heist

local ICONS = {
	entry = "lock", breaker = "gauge", terminal = "shield", vault = "bank", rack = "money",
}

local function countdown(ent)
	return math.max(0, math.ceil(ent:GetUntil() - CurTime()))
end

local TEXTS = {
	entry = function(ent, st)
		if st == 1 then
			if H.RequireCracker() then return "{touche:+use} avec un cracker de digicode", "default" end
			return "Tenir {touche:+use} pour forcer", "default"
		end
		if st == 4 then return "Sécurité renforcée : revenez plus tard", "default" end
		return "Forcé : la porte est ouverte", "danger"
	end,

	breaker = function(ent, st, plate)
		if st == 1 then return "Tenir {touche:+use} pour couper le courant", "warning" end

		if st == 2 then
			plate.progress = math.Clamp((ent:GetUntil() - CurTime()) / H.PowerOff(), 0, 1)
			return ("Courant coupé, secours dans %d s"):format(countdown(ent)), "success"
		end

		return "Hors service", "default"
	end,

	terminal = function(ent, st, plate)
		plate.progress = ent:GetProgress()
		plate.progressLabel = ("%d %%"):format(math.floor(ent:GetProgress() * 100))

		if st == 1 then return "{touche:+use} avec un boîtier de piratage", "warning" end
		if st == 4 then return "Alimenté : coupez d'abord le courant", "danger" end

		return "Sécurité désactivée", "success"
	end,

	vault = function(ent, st)
		if st == 1 then return "Portez une perceuse ici et appuyez sur {touche:+use}", "warning" end
		if st == 2 then return "Perçage en cours", "danger" end

		return "Ouvert", "success"
	end,

	rack = function(ent)
		local gold, cash = ent:GetGold(), ent:GetCash()

		if gold + cash <= 0 then return "Vide", "default" end

		local parts = {}
		if gold > 0 then parts[#parts + 1] = ("%d lingot%s"):format(gold, gold > 1 and "s" or "") end
		if cash > 0 then parts[#parts + 1] = ("%d liasse%s"):format(cash, cash > 1 and "s" or "") end

		return table.concat(parts, ", ") .. ". Tenir {touche:+use}", "warning"
	end,
}

function ENT:Initialize()
	self.mrpAttached = false
end

function ENT:Think()
	local kind = self:GetKind()
	local want = self:GetStatus() > 0 and TEXTS[kind] ~= nil

	 
	 
	if want and kind == "entry" then
		local site = self:GetNW2String("MRPAccessSite", "")

		if site ~= "" and site ~= "banque" and not (H.IsRobberJob and H.IsRobberJob(LocalPlayer())) then
			want = false
		end
	end

	if want and not self.mrpAttached then
		self.mrpAttached = true

		MRP.World.Attach(self, {
			icon = ICONS[kind] or "info",
			offset = 10,
			update = function(plate, ent)
				local k = ent:GetKind()
				local def = H.Kinds[k]

				plate.title = def and def.label or "Braquage"

				 
				if k == "entry" then
					local name = ent:GetNW2String("MRPAccessName", "")

					if name ~= "" then plate.title = name end
				end
				plate.progress = nil
				plate.progressLabel = nil

				local fn = TEXTS[k]

				if fn then
					plate.subtitle, plate.tone = fn(ent, ent:GetStatus(), plate)
				end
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
end

local GLOW = Material("sprites/light_glow02_add")

function ENT:Draw()
	self:DrawModel()

	 
	local at = self:GetNW2Float("MRPAccessFlash", 0)
	local age = CurTime() - at

	if at <= 0 or age < 0 or age > 1.5 then return end

	local look = H.Look or {}
	local col = self:GetNW2Bool("MRPAccessOk", false) and look.accessOk or look.accessDenied
	if not col then return end

	 
	if math.floor(age * 4) % 2 == 1 then return end

	local pos = self:WorldSpaceCenter() + self:GetForward() * (self:OBBMaxs().x + 0.6) + self:GetUp() * 3

	render.SetMaterial(GLOW)
	render.DrawSprite(pos, 10, 10, col)
end















local ACCESS_TAB = "mrp_heist_access"
local LINK_RANGE = 3000

local function accessEditing()
	local P = MRP.Pose
	if not (P and P.IsOpen and P.IsOpen() and P.C) then return false end

	local kind = P.C.kind or ""

	return P.C.tab == ACCESS_TAB or string.sub(kind, 1, 12) == "heist.access"
end

 
local links, linksAt = {}, 0

local function refreshLinks()
	if RealTime() - linksAt < 0.25 then return links end

	linksAt = RealTime()
	links = {}

	local eye = LocalPlayer():EyePos()

	for _, kp in ipairs(ents.FindByClass("mrp_heist_station")) do
		local id = kp:GetNW2Int("MRPAccessId", 0)

		if id > 0 and kp:GetPos():DistToSqr(eye) < LINK_RANGE * LINK_RANGE * 4 then
			local row = { ent = kp, id = id, title = kp:GetNW2String("MRPAccessTitle", ""), doors = {} }

			for n in string.gmatch(kp:GetNW2String("MRPAccessDoors", ""), "%d+") do
				local door = Entity(tonumber(n))

				if IsValid(door) then row.doors[#row.doors + 1] = door end
			end

			links[#links + 1] = row
		end
	end

	return links
end

 
local pickDoor

local function aimed()
	 
	if pickDoor and not vgui.CursorVisible() then pickDoor = nil end
	if IsValid(pickDoor) then return pickDoor end

	local P = MRP.Pose
	local tr = P and P.C and P.C.trace

	return tr and IsValid(tr.Entity) and tr.Entity or nil
end

local function linkColor(row)
	local target = aimed()
	local on = target == row.ent

	if not on and target then
		for _, door in ipairs(row.doors) do
			if door == target then on = true break end
		end
	end

	return on and MRP.Color.Accent or MRP.Color.Info, on
end

hook.Add("PostDrawTranslucentRenderables", "MRP_Heist.AccessLinks", function(_, skybox)
	if skybox or not accessEditing() then return end

	cam.IgnoreZ(true)
	render.SetColorMaterial()

	for _, row in ipairs(refreshLinks()) do
		if IsValid(row.ent) then
			local col, active = linkColor(row)
			local from = row.ent:WorldSpaceCenter()
			local c = Color(col.r, col.g, col.b, active and 255 or 150)

			for _, door in ipairs(row.doors) do
				if IsValid(door) then
					local to = door:WorldSpaceCenter()

					render.DrawBeam(from, to, active and 2 or 1, 0, 1, c)
					render.DrawSphere(to, active and 4 or 3, 10, 10, c)
				end
			end

			render.DrawSphere(from, active and 5 or 3, 10, 10, c)
		end
	end

	cam.IgnoreZ(false)
end)

local function tag(text, x, y, col)
	local font = MRP.Font.Caption
	local w, h = MRP.TextWidth(text, font) + MRP.S(MRP.Space.SM) * 2, MRP.S(26)

	if MRP.Sticker and MRP.Sticker.Pill then
		MRP.Sticker.Pill(x - w / 2, y - h / 2, w, h, MRP.Color.OverlayBg)
	else
		MRP.Draw.RoundedBox(x - w / 2, y - h / 2, w, h, MRP.S(MRP.Radius.SM), MRP.Color.OverlayBg)
	end

	MRP.Draw.Text(text, font, math.Round(x), math.Round(y), col or MRP.Color.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

hook.Add("HUDPaint", "MRP_Heist.AccessLinks", function()
	if not accessEditing() then return end
	if MRP.Overlay and MRP.Overlay.Active and MRP.Overlay.Active() then return end

	local eye = LocalPlayer():EyePos()
	local doorOf = {}

	for _, row in ipairs(refreshLinks()) do
		local col, active = linkColor(row)

		for _, door in ipairs(row.doors) do
			if IsValid(door) then
				doorOf[door] = doorOf[door] or {}
				table.insert(doorOf[door], { row = row, col = col, active = active })
			end
		end
	end

	 
	 
	for door, list in pairs(doorOf) do
		local pos = door:WorldSpaceCenter()

		if pos:DistToSqr(eye) < LINK_RANGE * LINK_RANGE then
			local sp = pos:ToScreen()

			if sp.visible then
				local names, col = {}, MRP.Color.Info

				for _, l in ipairs(list) do
					names[#names + 1] = l.row.title
					if l.active then col = MRP.Color.Accent end
				end

				tag("Ouverte par : " .. table.concat(names, " ou "), sp.x, sp.y, col)
			end
		end
	end

	 
	local P = MRP.Pose
	if IsValid(pickDoor) or P.C.grab or (P.C.tool and P.C.tool ~= "tag") then return end

	local target = aimed()
	local text

	if IsValid(target) and target:GetNW2Int("MRPAccessId", 0) > 0 then
		if P.C.tool ~= "tag" then return end

		text = "Cliquez une porte pour choisir ses digicodes"
	elseif IsValid(target) and P.TagKindFor and P.TagKindFor(target) and string.sub(P.TagKindFor(target).id, 1, 12) == "heist.access" then
		text = doorOf[target] and "Clic : choisir les digicodes de cette porte"
			or "Clic : lier cette porte à un digicode"
	elseif P.C.tool == "tag" then
		text = "Visez une porte de la carte"
	else
		return
	end

	tag(text, ScrW() / 2, ScrH() / 2 + MRP.S(88), MRP.Color.Accent)
end)





net.Receive("mrp_heist.AccessPick", function()
	local door = net.ReadEntity()
	local site = net.ReadString()
	local n = net.ReadUInt(6)
	local choices = {}

	for i = 1, n do
		local id = net.ReadUInt(16)
		local title = net.ReadString()
		local m = net.ReadUInt(12)
		local here = net.ReadBool()
		local linked = net.ReadBool()

		choices[i] = {
			label = ("%s  -  %d m, %s"):format(title, m, here and "votre côté" or "autre côté"),
			icon = linked and "check" or "lock",
			data = { id = id, linked = linked },
		}
	end

	if not IsValid(door) or n == 0 then return end

	pickDoor = door

	MRP.Choose(site ~= "" and ("Digicodes de cette porte - " .. site) or "Digicodes de cette porte", choices, function(_, _, data)
		pickDoor = nil

		net.Start("mrp_heist.AccessSet")
		net.WriteEntity(door)
		net.WriteUInt(data.id, 16)
		net.WriteBool(not data.linked)
		net.SendToServer()
	end, {
		subtitle = "Coché : l'ouvre déjà. Un clic lie ou détache.",
		onCancel = function() pickDoor = nil end,
	})
end)

