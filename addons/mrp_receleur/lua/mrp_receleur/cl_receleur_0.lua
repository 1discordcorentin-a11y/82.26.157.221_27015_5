-- oink.industries
-- lua source: addons/mrp_receleur/lua/mrp_receleur/cl_receleur.lua











local Rc = MRP.Receleur

local frame

local function close(silent)
	if IsValid(frame) then
		frame.Silent = silent
		frame:Close()
	end
end

 
 
 
local CARD = {}

function CARD:Init()
	self.m_lines, self.m_linesWidth = {}, -1
	self.Act = vgui.Create("MRPButton", self)
	self.Act:SetVariant("secondary")
	self.Act:SetButtonSize("sm")
end

function CARD:Setup(icon, title, desc, label, enabled, onClick)
	self.m_icon, self.m_title, self.m_desc = icon, title, desc or ""
	self.Act:SetLabel(label)
	self.Act:SizeToLabel()
	self.Act:SetEnabled(enabled)
	self.Act.DoClick = onClick
	self.m_linesWidth = -1
	self:InvalidateLayout(true)
end

local function metrics()
	return {
		pad = MRP.S(MRP.Space.MD), gap = MRP.S(MRP.Space.MD), icon = MRP.S(28),
		titleH = MRP.LineHeight("BodyStrong", 1.25), between = MRP.S(MRP.Space.XXS),
		lineH = MRP.LineHeight("Small", 1.2),
	}
end

function CARD:PerformLayout(w, h)
	local m = metrics()
	local tw = w - m.pad * 2 - m.icon - m.gap * 2 - self.Act:GetWide()

	if tw > 0 and tw ~= self.m_linesWidth then
		self.m_lines = self.m_desc ~= "" and MRP.WrapText(self.m_desc, MRP.Font.Small, tw) or {}
		self.m_linesWidth = tw
	end

	local want = math.max(m.titleH + m.between + #self.m_lines * m.lineH, self.Act:GetTall(), m.icon) + m.pad * 2
	if h ~= want then self:SetTall(want) end

	self.Act:SetPos(w - m.pad - self.Act:GetWide(), math.floor((want - self.Act:GetTall()) / 2))
end

function CARD:Paint(w, h)
	local m = metrics()

	MRP.PaintSurface(self, 0, 0, w, h, "elevated", MRP.S(MRP.Radius.LG))

	local ix, iy = m.pad, math.floor((h - m.icon) / 2)

	MRP.Draw.RoundedBox(ix - MRP.S(6), iy - MRP.S(6), m.icon + MRP.S(12), m.icon + MRP.S(12),
		MRP.S(MRP.Radius.MD), MRP.Color.Sunken)
	MRP.Icon(self.m_icon or "box", ix, iy, m.icon, MRP.Color.TextSoft)

	local tx = m.pad + m.icon + m.gap
	local block = m.titleH + (#self.m_lines > 0 and m.between or 0) + #self.m_lines * m.lineH
	local ty = math.floor((h - block) / 2)

	MRP.Draw.Text(self.m_title or "", MRP.Font.BodyStrong, tx, ty + m.titleH / 2, MRP.Color.Text,
		TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local ly = ty + m.titleH + m.between

	for i, line in ipairs(self.m_lines) do
		MRP.Draw.Text(line, MRP.Font.Small, tx, ly + (i - 1) * m.lineH + m.lineH / 2, MRP.Color.TextMuted,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

vgui.Register("MRPReceleurCard", CARD, "Panel")

 

 
 
local function window()
	if IsValid(frame) then
		frame.List:Clear()
		if IsValid(frame.Hint) then frame.Hint:Remove() end
		if IsValid(frame.Back) then frame.Back:Remove() end
		return frame, false
	end

	frame = vgui.Create("MRPFrame")
	frame:SetTitle("Le Receleur")
	frame:SetSubtitle("Pas de questions, pas de reçu")
	frame:SetResponsiveSize(0.38, 0.62, 600, 480, 820, 760)

	frame.OnClose = function(self)
		if self.Silent then return end
		net.Start("mrp_receleur.Fermer")
		net.SendToServer()
	end

	local list = vgui.Create("MRPScrollPanel", frame.Body)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.SM)
	frame.List = list

	return frame, true
end

local function heading(list, text)
	local l = list:Add("MRPLabel")
	l:SetRole("Small")
	l:SetColor(MRP.Color.TextMuted)
	l:SetText(string.upper(text))
	l:SetTall(MRP.LineHeight("Small", 1.6))
	return l
end

local function hint(f, text)
	local l = vgui.Create("MRPLabel", f.Body)
	l:Dock(BOTTOM)
	l:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)
	l:SetRole("Small")
	l:SetColor(MRP.Color.TextMuted)
	l:SetWrap(true)
	l:SetAutoHeight(true)
	l:SetText(text)
	f.Hint = l
end

net.Receive("mrp_receleur.Fenetre", function()
	local rows = {}

	for _ = 1, net.ReadUInt(7) do
		rows[#rows + 1] = { key = net.ReadString(), prix = net.ReadUInt(32), refus = net.ReadString(), reste = net.ReadUInt(8) }
	end

	local armes = net.ReadBool()
	local tabac = net.ReadBool() and {
		porte = net.ReadUInt(16), vend = net.ReadUInt(16), prix = net.ReadUInt(32),
		pourVous = net.ReadUInt(32), coffre = net.ReadUInt(32),
	} or nil
	local taux = net.ReadUInt(7)

	local affaires = {}
	for _ = 1, net.ReadUInt(4) do affaires[#affaires + 1] = net.ReadString() end

	local f, fresh = window()

	hint(f, ("Un sac de braquage plein en main : je le rachète. Plein prix pendant le coup, %d %% une fois qu'il est fini, sans les lingots.")
		:format(taux))

	 
	if armes then
		local back = vgui.Create("MRPButton", f.Body)
		back:Dock(BOTTOM)
		back:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)
		back:SetVariant("secondary")
		back:SetIcon("shield")
		back:SetLabel("Retour aux armes")
		back.DoClick = function()
			close(true)
			net.Start("mrp_receleur.Armes")
			net.SendToServer()
		end
		f.Back = back
	end

	local cards = {}

	for _, rayon in ipairs(Rc.Rayons) do
		local any = false

		for _, r in ipairs(rows) do
			local info = Rc.Info(r.key)

			if info and info.rayon == rayon.key then
				if not any then heading(f.List, rayon.label) any = true end

				local desc = info.desc or ""
				if r.refus == "" and r.reste ~= 255 then
					desc = desc .. (desc ~= "" and " " or "") .. ("Encore %d aujourd'hui."):format(r.reste)
				end

				local card = f.List:Add("MRPReceleurCard")
				card:Setup(info.icon, info.label, desc, r.refus ~= "" and r.refus or MRP.Money(r.prix), r.refus == "", function()
					net.Start("mrp_receleur.Acheter")
						net.WriteString(r.key)
					net.SendToServer()
				end)
				cards[#cards + 1] = card
			end
		end
	end

	if tabac then
		heading(f.List, "Il rachète")

		local tab = f.List:Add("MRPReceleurCard")
		local k = tabac.vend
		local desc = ("Les paquets de cigarettes du hangar, %s l'un, sans poser de questions."):format(MRP.Money(tabac.prix))
		if k > 0 and tabac.coffre > 0 then
			desc = desc .. (" %s au coffre de l'organisation."):format(MRP.Money(tabac.coffre))
		end
		if tabac.porte > 0 and k < tabac.porte then
			desc = desc .. (k > 0 and (" Il n'en prend plus que %d pour l'heure."):format(k) or " Il n'en prend plus pour l'heure.")
		end

		tab:Setup("box", "Paquets de cigarettes", desc,
			tabac.porte > 0 and (k > 0 and ("Vendre %d (%s)"):format(k, MRP.Money(tabac.pourVous)) or "Plus pour l'heure") or "Aucun paquet",
			k > 0, function()
				net.Start("mrp_receleur.Tabac")
				net.SendToServer()
			end)
		cards[#cards + 1] = tab
	end

	local any = false

	for _, key in ipairs(affaires) do
		local a = Rc.Affaires[key]

		if a then
			if not any then heading(f.List, "Autres affaires") any = true end

			local card = f.List:Add("MRPReceleurCard")
			card:Setup(a.icon or "info", a.label or key, a.desc or "", a.bouton or "Voir", true, function()
				close(true)
				net.Start("mrp_receleur.Affaire")
					net.WriteString(key)
				net.SendToServer()
			end)
			cards[#cards + 1] = card
		end
	end

	if fresh then
		if MRP.StaggerIn then MRP.StaggerIn(cards, 0.03) end
		f:Open()
	end
end)

 
 
 
hook.Add("MRP_GunShop.PanelUI", "mrp_receleur", function(f, left, shop)
	if not shop or shop ~= Rc.MarcheNoir() then return end

	local b = vgui.Create("MRPButton", left)
	b:Dock(BOTTOM)
	b:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	b:SetVariant("secondary")
	b:SetIcon("bag")
	b:SetLabel("Matériel et rachat")
	b.DoClick = function()
		if MRP_GunShop.CloseScene then MRP_GunShop.CloseScene() end

		net.Start("mrp_receleur.Materiel")
		net.SendToServer()
	end
end)

