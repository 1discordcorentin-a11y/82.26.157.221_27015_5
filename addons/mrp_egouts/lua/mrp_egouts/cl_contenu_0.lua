-- oink.industries
-- lua source: addons/mrp_egouts/lua/mrp_egouts/cl_contenu.lua







local E = MRP_Egouts
local C = E.Cachette

local frame

local function close()
	if IsValid(frame) then frame:Close() end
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
		self.m_lines = MRP.WrapText(self.m_desc or "", MRP.Font.Small, tw)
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
	local block = m.titleH + m.between + #self.m_lines * m.lineH
	local ty = math.floor((h - block) / 2)
	MRP.Draw.Text(self.m_title or "", MRP.Font.BodyStrong, tx, ty + m.titleH / 2, MRP.Color.Text,
		TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	local ly = ty + m.titleH + m.between
	for i, line in ipairs(self.m_lines) do
		MRP.Draw.Text(line, MRP.Font.Small, tx, ly + (i - 1) * m.lineH + m.lineH / 2, MRP.Color.TextMuted,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

vgui.Register("MRPEgoutsCard", CARD, "Panel")

 
 
local function window(kind, title, subtitle, onClose)
	if IsValid(frame) and frame.EgoutsKind == kind then
		frame.List:Clear()
		if IsValid(frame.Hint) then frame.Hint:Remove() end
		return frame, false
	end
	close()
	frame = vgui.Create("MRPFrame")
	frame.EgoutsKind = kind
	frame:SetTitle(title)
	frame:SetSubtitle(subtitle)
	frame:SetResponsiveSize(0.36, 0.5, 580, 440, 780, 640)
	frame.OnClose = onClose
	local list = vgui.Create("MRPScrollPanel", frame.Body)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.SM)
	frame.List = list
	return frame, true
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

 
local function weaponName(class)
	local w = weapons.Get(class)
	local n = w and w.PrintName or class
	if isstring(n) and n:sub(1, 1) == "#" then n = language.GetPhrase(n:sub(2)) end
	return n
end

net.Receive("mrp_egouts.Cache", function()
	local box = {}
	for i = 1, net.ReadUInt(3) do box[i] = net.ReadString() end
	local held, refus = net.ReadString(), net.ReadString()

	local f, fresh = window("cache", "Cachette", ("Votre caisse : %d place(s) sur %d"):format(#box, C.PLACES), function()
		net.Start("mrp_egouts.CacheClose")
		net.SendToServer()
	end)
	if not fresh then f:SetSubtitle(("Votre caisse : %d place(s) sur %d"):format(#box, C.PLACES)) end
	hint(f, "La même caisse depuis toutes les cachettes des égouts. Personne d'autre ne l'ouvre, et elle reste pleine quand vous mourez.")

	local cards = {}
	local put = f.List:Add("MRPEgoutsCard")
	put:Setup("weapon", held ~= "" and weaponName(held) or "Rien en main", "L'arme que vous tenez.",
		refus ~= "" and refus or "Ranger", refus == "", function()
			net.Start("mrp_egouts.CacheAct")
				net.WriteUInt(1, 2)
				net.WriteUInt(0, 3)
			net.SendToServer()
		end)
	cards[#cards + 1] = put

	for i = 1, C.PLACES do
		local class = box[i]
		local card = f.List:Add("MRPEgoutsCard")
		card:Setup(class and "weapon" or "box", class and weaponName(class) or ("Place %d"):format(i),
			class and ("Place %d"):format(i) or "Vide.", class and "Reprendre" or "Vide", class ~= nil, function()
				net.Start("mrp_egouts.CacheAct")
					net.WriteUInt(2, 2)
					net.WriteUInt(i, 3)
				net.SendToServer()
			end)
		cards[#cards + 1] = card
	end

	if fresh then
		if MRP.StaggerIn then MRP.StaggerIn(cards, 0.03) end
		f:Open()
	end
end)

