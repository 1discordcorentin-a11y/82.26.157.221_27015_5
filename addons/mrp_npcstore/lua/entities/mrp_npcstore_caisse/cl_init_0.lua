-- oink.industries
-- lua source: addons/mrp_npcstore/lua/entities/mrp_npcstore_caisse/cl_init.lua
include("shared.lua")





















 
 
local SCREENS = {
	ecran_client = { w = 7.8, h = 4.6, ref = 1.05, dist = 320 },
	ecran_caissier = { w = 13.4, h = 8.8, ref = 1.25, dist = 320 },
	tpe = { w = 2.3, h = 2.0, ref = 0.5, dist = 160 },
}

 
local LIFT = 0.03

local FALLBACK = { w = 9, h = 4, ref = 1.2, dist = 420 }

function ENT:Initialize()
	if not MRP.World then return end

	MRP.World.Attach(self, {
		icon = "wallet",
		update = function(plate, ent) ent:UpdatePlate(plate) end,
	})
end

function ENT:OnRemove()
	if MRP.World then MRP.World.Detach(self) end
end

 
function ENT:Robbed()
	local npc = self:GetStoreNPC()

	return IsValid(npc) and npc.STATE_ROBBED and npc:GetStoreState() == npc.STATE_ROBBED, npc
end

function ENT:UpdatePlate(plate)
	local npc = self:GetStoreNPC()

	plate.title = self:StoreTitle() or "Caisse"
	plate.progress, plate.progressLabel = nil, nil

	local robbed = self:Robbed()

	if robbed then
		plate.tone = "danger"
		plate.subtitle = "Braquage en cours"
		plate.progress = npc:StateFraction()
		plate.progressLabel = MRP.Clock(npc:StateRemaining())

		return
	end

	local me = LocalPlayer()
	local clerk = self:GetClerk()
	local K = MRP_NPCStore.Clerk

	plate.tone = "default"

	if clerk == me and self:AwaitingAmount() then
		plate.subtitle = "Clic gauche : saisir le montant"
	elseif clerk == me then
		plate.subtitle = MRP.Keys.Bind("+use") .. " : rendre la caisse"
	elseif not IsValid(clerk) then
		plate.subtitle = (K and K.IsClerkJob(me)) and (MRP.Keys.Bind("+use") .. " : prendre la caisse") or "Caisse fermée"
	elseif self:GetCustomer() == me and self:AwaitingAmount() then
		plate.subtitle = "Le caissier saisit le montant"
	elseif self:GetCustomer() == me and self:DisplayState() == self.SALE_PAY then
		plate.subtitle = MRP.Keys.Bind("+use") .. " : payer par carte"
	elseif IsValid(self:GetCustomer()) then
		plate.subtitle = "Caisse occupée"
	else
		plate.subtitle = MRP.Keys.Bind("+use") .. " : poser votre panier"
	end
end

 
function ENT:AwaitingAmount()
	return self:DisplayState() == self.SALE_PAY and not (self.GetArmed and self:GetArmed())
end

function ENT:StoreTitle()
	local npc = self:GetStoreNPC()
	local title = IsValid(npc) and npc.GetStoreTitle and npc:GetStoreTitle() or ""

	return title ~= "" and title or nil
end

function ENT:Draw()
	self:DrawModel()
end

 
 
 

local function fontHeight(font)
	surface.SetFont(font)

	local _, h = surface.GetTextSize("0")

	return math.max(h, 1)
end

 
local function fit(text, font, maxW)
	surface.SetFont(font)

	if surface.GetTextSize(text) <= maxW then return text end

	local s = text

	while #s > 1 do
		 
		s = s:gsub("[%z\1-\127\194-\244][\128-\191]*$", "")

		if surface.GetTextSize(s .. "…") <= maxW then return s .. "…" end
	end

	return s
end

local function text(str, font, x, y, color, ax, ay)
	MRP.Draw.Text(str, font, x, y, color, ax or TEXT_ALIGN_LEFT, ay or TEXT_ALIGN_TOP)
end

 
local function panel(w, h)
	local r = MRP.Radius and MRP.Radius.SM or 6

	MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.OverlayBg)
	MRP.Draw.Outline(0, 0, w, h, r, 1, MRP.Color.OverlayBorder)
end

 
 
 

function ENT:DrawClientScreen(w, h)
	panel(w, h)

	local F, C = MRP.Font, MRP.Color
	local pad = math.floor(h * 0.1)
	local state = self:DisplayState()
	local store = self:StoreTitle()

	if store then text(fit(store, F.HudMicro, w - pad * 2), F.HudMicro, pad, pad, C.OverlayMuted) end

	if not IsValid(self:GetClerk()) and state == self.SALE_IDLE then
		text("Caisse fermée", F.HudTitle, w / 2, h / 2, C.OverlayMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		return
	end

	if state == self.SALE_IDLE then
		text("Bonjour !", F.HudTitle, w / 2, h * 0.55, C.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		return
	end

	local total = MRP.Money(self:GetTotal())

	if state == self.SALE_PAID then
		text("Merci !", F.HudTitle, w / 2, h * 0.42, C.OverlayText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		text(total, F.HudText, w / 2, h - pad, C.Money, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)

		return
	end

	local top, color = self:GetLastItem(), C.OverlaySoft

	if state == self.SALE_PAY and self:AwaitingAmount() then
		top, color = "Un instant, s'il vous plaît", C.OverlaySoft
	elseif state == self.SALE_PAY then
		top, color = "Présentez votre carte", C.Warning
	elseif top == "" then
		top = "Bonjour !"
	end

	text(fit(top, F.HudText, w - pad * 2), F.HudText, pad, h * 0.38, color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	text(total, F.HudNumber, w - pad, h - pad * 0.6, state == self.SALE_PAY and C.Warning or C.OverlayText,
		TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
end

function ENT:DrawClerkScreen(w, h)
	panel(w, h)

	local F, C = MRP.Font, MRP.Color
	local pad = math.floor(h * 0.07)
	local state = self:DisplayState()
	local clerk = self:GetClerk()

	text(fit(self:StoreTitle() or "Caisse", F.HudTitle, w * 0.62), F.HudTitle, pad, pad, C.OverlayText)

	local status, scolor

	if self:Robbed() then
		status, scolor = "Braquage", C.Danger
	elseif not IsValid(clerk) then
		status, scolor = "Fermée", C.OverlayMuted
	elseif self:AwaitingAmount() then
		status, scolor = "Montant au terminal", C.Warning
	elseif state == self.SALE_PAY then
		status, scolor = "Paiement carte", C.Warning
	elseif state == self.SALE_PAID then
		status, scolor = "Payé", C.Success
	elseif state == self.SALE_SCAN then
		status, scolor = "Scan", C.OverlaySoft
	else
		status, scolor = "Ouverte", C.Success
	end

	text(status, F.HudMicro, w - pad, pad + 2, scolor, TEXT_ALIGN_RIGHT)

	local lineY = pad + fontHeight(F.HudTitle) + pad * 0.6

	MRP.Draw.RoundedBox(pad, lineY, w - pad * 2, 1, 0, MRP.Color.OverlayBorder)

	if not IsValid(clerk) then
		text("Personne à la caisse", F.HudText, w / 2, h * 0.6, C.OverlayMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		return
	end

	text(fit(IsValid(clerk) and clerk:Nick() or "", F.HudMicro, w - pad * 2), F.HudMicro, pad, lineY + pad * 0.6,
		C.OverlayMuted)

	if state == self.SALE_IDLE then
		text("En attente d'un client", F.HudText, w / 2, h * 0.62, C.OverlaySoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		return
	end

	local last = self:GetLastItem()
	local bodyY = lineY + pad * 0.6 + fontHeight(F.HudMicro) + pad * 0.8

	text(fit(last ~= "" and last or "Scannez les articles", F.HudText, w - pad * 2), F.HudText, pad, bodyY, C.OverlaySoft)
	text(("Articles  %d / %d"):format(self:GetScanned(), self:GetScanned() + self:GetRemaining()), F.HudMicro,
		pad, bodyY + fontHeight(F.HudText) + pad * 0.4, C.OverlayMuted)

	local total = MRP.Money(self:GetTotal())
	local tcolor = state == self.SALE_PAID and C.Money or (state == self.SALE_PAY and C.Warning or C.OverlayText)

	text("Total", F.HudMicro, pad, h - pad, C.OverlayMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	text(total, F.HudNumber, w - pad, h - pad * 0.5, tcolor, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
end

function ENT:DrawTerminal(w, h)
	local state = self:DisplayState()

	 
	if state ~= self.SALE_PAY and state ~= self.SALE_PAID then return end

	panel(w, h)

	local F, C = MRP.Font, MRP.Color

	if state == self.SALE_PAID then
		text("OK", F.HudTitle, w / 2, h / 2, C.Success, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		return
	end

	 
	if self:AwaitingAmount() then
		local blink = math.floor(CurTime() * 2) % 2 == 0 and "_" or " "

		text("$ " .. blink, F.HudTitle, w / 2, h * 0.42, C.OverlaySoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		text("Montant", F.HudMicro, w / 2, h * 0.8, C.OverlayMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		return
	end

	text(fit(MRP.Money(self:GetTotal()), F.HudTitle, w - 4), F.HudTitle, w / 2, h * 0.42, C.Warning,
		TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	text("Carte", F.HudMicro, w / 2, h * 0.8, C.OverlaySoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local DRAWERS = {
	ecran_client = ENT.DrawClientScreen,
	ecran_caissier = ENT.DrawClerkScreen,
	tpe = ENT.DrawTerminal,
}

 
 
 

 
function ENT:ScreenAttachment(name)
	local model = self:GetModel()

	if self.mrpAttModel ~= model then
		self.mrpAttModel, self.mrpAtt = model, {}
	end

	local id = self.mrpAtt[name]

	if id == nil then
		id = self:LookupAttachment(name) or 0
		self.mrpAtt[name] = id
	end

	if id <= 0 then return nil end

	local att = self:GetAttachment(id)

	return att and att.Pos, att and att.Ang
end

 
local function drawFlat(ent, spec, pos, ang, eye, drawer)
	if eye:DistToSqr(pos) > spec.dist * spec.dist then return end

	local normal = ang:Up()

	 
	if (eye - pos):Dot(normal) <= 0 then return end

	local scale = spec.ref / fontHeight(MRP.Font.HudNumber)

	cam.Start3D2D(pos + normal * LIFT, ang, scale)
		drawer(ent, math.floor(spec.w / scale), math.floor(spec.h / scale))
	cam.End3D2D()
end

function ENT:DrawTranslucent()
	if not MRP or not MRP.Draw or not MRP.Font or not MRP.Color then return end

	local eye = EyePos()

	if eye:DistToSqr(self:GetPos()) > 520 * 520 then return end

	local any = false

	for name, spec in pairs(SCREENS) do
		local pos, ang = self:ScreenAttachment(name)

		if pos then
			any = true
			drawFlat(self, spec, pos, ang, eye, DRAWERS[name])
		end
	end

	if any then return end

	 
	local ang = self:GetAngles()

	ang:RotateAroundAxis(ang:Up(), 90)
	ang:RotateAroundAxis(ang:Forward(), 75)

	local pos = self:GetPos() + self:GetUp() * (self:OBBMaxs().z + 7)
		- ang:Forward() * (FALLBACK.w / 2) - ang:Right() * (FALLBACK.h / 2)

	drawFlat(self, FALLBACK, pos, ang, eye, self.DrawClientScreen)
end

ENT.RenderGroup = RENDERGROUP_BOTH

