-- oink.industries
-- lua source: addons/mrp_weapons/lua/mrp_weapons/cl_atelier.lua

















MRP_Weapons = MRP_Weapons or {}

local NET = "mrp_weapons.Atelier"

 
local G = {
	Largeur = 760,
	Ecart = 150,      
	Marge = 16,
	Tete = 44,
	Puce = 30,        
	Piece = 40,       
	Icone = 26,       
	Espace = 6,
	Lignes = 3,       
}

local function canUse()
	local ply = LocalPlayer()

	return IsValid(ply) and MRP.HasAccess(ply, MRP_Weapons.FreePrivilege) == true
end

local function heldTFA()
	local ply = LocalPlayer()
	local wep = IsValid(ply) and ply:GetActiveWeapon()

	return (IsValid(wep) and wep.IsTFAWeapon) and wep or nil
end

local function send(att, mount)
	net.Start(NET)
		MRP.Net.WriteString(att, MRP_Weapons.Config.MaxAttLength)
		net.WriteBool(mount == true)
	net.SendToServer()
end

 
local function wrap(children, x0, y0, width, h, gap)
	local x, y = x0, y0

	for _, c in ipairs(children) do
		local w = c:GetWide()

		if x > x0 and x + w > x0 + width then
			x = x0
			y = y + h + gap
		end

		c:SetPos(x, y)
		x = x + w + gap
	end

	return #children > 0 and (y - y0 + h) or 0
end

 
 
 

local PANEL = {}

function PANEL:Init()
	self.m_slots = {}
	self.m_slot = 1
	self:SetAlpha(0)

	MRP.Tween(MRP.Duration.Fast, MRP.Ease.OutCubic, function(v)
		if IsValid(self) then self:SetAlpha(v * 255) end
	end, nil, self)

	self.m_close = vgui.Create("DButton", self)
	self.m_close:SetText("")
	self.m_close.Paint = function(s, w, h)
		MRP.Icon("close", (w - MRP.S(18)) / 2, (h - MRP.S(18)) / 2, MRP.S(18),
			s:IsHovered() and MRP.Color.OverlayText or MRP.Color.OverlayMuted)
	end
	self.m_close.DoClick = function() MRP_Weapons.CloseAtelier() end

	self.m_clear = vgui.Create("DButton", self)
	self.m_clear:SetText("")
	self.m_clear.Paint = function(s, w, h)
		MRP.Draw.Text("Tout retirer", MRP.Font.Caption, w, h / 2,
			s:IsHovered() and MRP.Color.OverlayText or MRP.Color.OverlayMuted,
			TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
	self.m_clear.DoClick = function() send("", false) end

	self.m_list = vgui.Create("DScrollPanel", self)
	self.m_list:GetVBar():SetWide(MRP.S(4))
	self.m_list:GetVBar().Paint = nil
	self.m_list:GetVBar().btnUp.Paint = nil
	self.m_list:GetVBar().btnDown.Paint = nil
	self.m_list:GetVBar().btnGrip.Paint = function(_, w, h)
		MRP.Draw.RoundedBox(0, 0, w, h, w / 2, MRP.Color.OverlayBorder)
	end
end

 
function PANEL:SetWeapon(wep)
	self.m_wep = wep
	self.m_class = wep:GetClass()

	for _, b in ipairs(self.m_slots) do b:Remove() end
	self.m_slots = {}

	local slots = {}

	for _, s in ipairs(MRP.Weapon.Slots(self.m_class)) do
		if #s.atts > 0 then slots[#slots + 1] = s end
	end

	self.m_data = slots
	self.m_slot = math.Clamp(self.m_slot, 1, math.max(1, #slots))

	local info = MRP.Weapon.Info(self.m_class)
	self.m_title = (info and info.name) or wep:GetPrintName() or self.m_class

	for i, s in ipairs(slots) do
		local b = vgui.Create("DButton", self)
		b:SetText("")
		b.label = MRP.Weapon.SlotLabel(self.m_class, s)
		b:SetSize(MRP.TextWidth(b.label, MRP.Font.Small) + MRP.S(28), MRP.S(G.Puce))
		b.Paint = function(p, w, h)
			local actif = self.m_slot == i
			local bg = actif and MRP.Color.OverlayRaise or (p:IsHovered() and MRP.Color.OverlayGlass or nil)

			if bg then MRP.Draw.RoundedBox(0, 0, w, h, MRP.S(MRP.Radius.MD), bg) end

			MRP.Draw.Outline(0, 0, w, h, MRP.S(MRP.Radius.MD), MRP.S(MRP.Stroke.Hair),
				actif and MRP.Color.OverlayTrack or MRP.Color.OverlayBorder)

			 
			local monte = false

			for _, att in ipairs(s.atts) do
				if MRP_Weapons.IsMounted(self.m_wep, att) then monte = true break end
			end

			local tx = w / 2

			if monte then
				MRP.Draw.Circle(MRP.S(10), h / 2, MRP.S(3), MRP.Brand.Coral)
				tx = tx + MRP.S(4)
			end

			MRP.Draw.Text(p.label, MRP.Font.Small, tx, h / 2,
				actif and MRP.Color.OverlayText or MRP.Color.OverlaySoft,
				TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		b.DoClick = function()
			self.m_slot = i
			self:BuildPieces()
		end
		b.OnMouseWheeled = function(_, d) return self:OnMouseWheeled(d) end

		self.m_slots[i] = b
	end

	self:BuildPieces()
end

 
function PANEL:BuildPieces()
	self.m_list:Clear()
	self.m_pieces = {}

	local slot = self.m_data[self.m_slot]

	if slot then
		for _, att in ipairs(slot.atts) do
			local ai = MRP.Weapon.AttInfo(att)
			local b = self.m_list:GetCanvas():Add("DButton")
			b:SetText("")
			b.label = (ai and ai.name) or att

			 
			local icon = ai and ai.icon and MRP.Draw.Mat(ai.icon) or nil
			if icon and icon:IsError() then icon = nil end

			local pad = MRP.S(14)
			local iw = icon and (MRP.S(G.Icone) + MRP.S(MRP.Space.XS)) or 0

			b:SetSize(math.min(MRP.TextWidth(b.label, MRP.Font.Small) + pad * 2 + iw,
				MRP.S(G.Largeur - G.Marge * 2)), MRP.S(G.Piece))
			b:SetTooltip(att)
			b.Paint = function(p, w, h)
				local monte = MRP_Weapons.IsMounted(self.m_wep, att)
				local r = MRP.S(MRP.Radius.MD)

				 
				if monte then
					MRP.Draw.GradientRounded(0, 0, w, h, r, MRP.Grad.Brand)
				else
					MRP.Draw.RoundedBox(0, 0, w, h, r, p:IsHovered() and MRP.Color.OverlayRaise or MRP.Color.OverlayGlass)
					MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Hair), MRP.Color.OverlayBorder)
				end

				local x = pad

				if icon then
					local is = MRP.S(G.Icone)

					MRP.Draw.Image(icon, x, (h - is) / 2, is, is,
						MRP.Alpha(MRP.Color.White, (monte or p:IsHovered()) and 255 or 200))
					x = x + iw
				end

				MRP.Draw.Text(p.label, MRP.Font.Small, x, h / 2,
					monte and MRP.Color.OverlayInk or MRP.Color.OverlayText,
					TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
			b.DoClick = function()
				send(att, not MRP_Weapons.IsMounted(self.m_wep, att))
			end

			self.m_pieces[#self.m_pieces + 1] = b
		end
	end

	self:InvalidateLayout(true)
end

function PANEL:PerformLayout()
	local m = MRP.S(G.Marge)
	local gap = MRP.S(G.Espace)
	local w = MRP.S(G.Largeur)
	local inner = w - m * 2

	self.m_close:SetSize(MRP.S(28), MRP.S(28))
	self.m_close:SetPos(w - m - MRP.S(28) + MRP.S(6), m - MRP.S(2))

	self.m_clear:SetSize(MRP.S(110), MRP.S(28))
	self.m_clear:SetPos(w - m - MRP.S(28) - MRP.S(116), m - MRP.S(2))

	local y = m + MRP.S(G.Tete)

	local hs = wrap(self.m_slots, m, y, inner, MRP.S(G.Puce), gap)
	if hs > 0 then y = y + hs + MRP.S(MRP.Space.SM) end

	local full = wrap(self.m_pieces or {}, 0, 0, inner, MRP.S(G.Piece), gap)
	self.m_list:GetCanvas():SetTall(full)

	local maxh = MRP.S(G.Piece) * G.Lignes + gap * (G.Lignes - 1)
	local lh = math.min(full, maxh)

	self.m_list:SetPos(m, y)
	self.m_list:SetSize(inner + (full > maxh and MRP.S(8) or 0), lh)

	 
	if lh == 0 then lh = MRP.S(#(self.m_data or {}) == 0 and 60 or 20) end

	local h = y + lh + m

	self:SetSize(w, h)
	self:SetPos(math.floor((ScrW() - w) / 2), ScrH() - MRP.S(G.Ecart) - h)
end

 
 
function PANEL:OnMouseWheeled(delta)
	local n = #self.m_data
	if n < 2 then return end

	self.m_slot = (self.m_slot - 1 - delta) % n + 1
	self:BuildPieces()

	return true
end

function PANEL:Think()
	local wep = heldTFA()

	if not wep or not canUse() or not LocalPlayer():Alive() then
		return MRP_Weapons.CloseAtelier()
	end

	if wep ~= self.m_wep then self:SetWeapon(wep) end
end

function PANEL:Paint(w, h)
	local r = MRP.S(MRP.Radius.XL)
	local m = MRP.S(G.Marge)

	MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.OverlayBg)
	MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Hair), MRP.Color.OverlayBorder)

	MRP.Draw.Text(self.m_title or "", MRP.Font.BodyStrong, m, m + MRP.S(2),
		MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	MRP.Draw.Text("Atelier du staff - pièces libres, hors coffret", MRP.Font.Micro, m, m + MRP.S(24),
		MRP.Color.OverlayMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	 
	if #(self.m_data or {}) == 0 then
		local pad = MRP.S(MRP.Space.SM)
		local y, bw, bh = m + MRP.S(G.Tete), w - m * 2, MRP.S(60)
		local ts = MRP.S(38)
		local is = math.floor(ts * 0.5)

		MRP.Draw.Dashed(m, y, bw, bh, MRP.S(MRP.Radius.MD), MRP.Color.OverlayTrack, false)
		MRP.Draw.RoundedBox(m + pad, y + (bh - ts) / 2, ts, ts, MRP.S(MRP.Radius.SM), MRP.Color.OverlayRaise)
		MRP.Icon("weapon", m + pad + (ts - is) / 2, y + (bh - ts) / 2 + (ts - is) / 2, is, MRP.Color.OverlayMuted)

		local tx = m + pad + ts + pad
		local room = m + bw - pad - tx

		MRP.Draw.Text(MRP.Truncate(MRP.Upper("Aucun emplacement"), MRP.Font.Micro, room), MRP.Font.Micro,
			tx, y + bh / 2 - MRP.S(10), MRP.Color.OverlaySoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		MRP.Draw.Text(MRP.Truncate("Cette arme ne prend aucun accessoire", MRP.Font.Small, room), MRP.Font.Small,
			tx, y + bh / 2 + MRP.S(11), MRP.Color.OverlayMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	MRP.Draw.Spark(0, 0, MRP.Spark.Small)
end

vgui.Register("MRPWeaponsAtelier", PANEL, "EditablePanel")

 
 
 

local panel

function MRP_Weapons.CloseAtelier()
	if IsValid(panel) then panel:Remove() end

	if panel ~= nil then gui.EnableScreenClicker(false) end

	panel = nil
end

function MRP_Weapons.OpenAtelier()
	if IsValid(panel) then return MRP_Weapons.CloseAtelier() end

	if not canUse() then return MRP.Notify("Accès refusé.", "warning") end

	local wep = heldTFA()

	if not wep then return MRP.Notify("Prenez une arme TFA en main.", "warning") end

	panel = vgui.Create("MRPWeaponsAtelier")
	panel:SetWeapon(wep)

	 
	gui.EnableScreenClicker(true)
end

concommand.Add("mrp_weapons_atelier", function()
	 
	 
	timer.Simple(0, MRP_Weapons.OpenAtelier)
end)

 
 
 

local function provide()
	if not MRP_Context or not MRP_Context.Provide then return end

	MRP_Context.Provide("mrp_weapons.atelier", {
		label = "Accessoires", icon = "weapon", order = 89,
		canSee = function() return canUse() and heldTFA() ~= nil end,
		run = function() timer.Simple(0, MRP_Weapons.OpenAtelier) end,
	})
end

hook.Add("Initialize", "MRP_Weapons.Atelier", function() timer.Simple(0, provide) end)
provide()

