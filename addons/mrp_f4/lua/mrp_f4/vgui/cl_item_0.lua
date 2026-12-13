-- oink.industries
-- lua source: addons/mrp_f4/lua/mrp_f4/vgui/cl_item.lua
















local CFG = MRP_F4.Config

 
local M = {
	Chip     = 38,
	Card     = 214,
	Portrait = 96,
	Badge    = 28,

	 
	CardCompact     = 142,
	PortraitCompact = 64,

	 
	Bar     = 40,
	MaxCols = 6,      
	MinCard = 136,    
}

MRP_F4.CardHeight = M.Card
MRP_F4.CardCompactHeight = M.CardCompact
MRP_F4.ChipHeight = M.Chip

 
 
 

local CHIP = {}

function CHIP:Init()
	self:SetText("")
	self:SetCursor("hand")
	self:SetTall(MRP.S(M.Chip))
	self.m_label = ""
	self.m_active = false
end

function CHIP:Setup(label, active)
	self.m_label = label
	self.m_active = active
	self:SetWide(MRP.TextWidth(label, MRP.Font.SmallStrong) + MRP.S(MRP.Space.MD) * 2)

	return self
end

function CHIP:Paint(w, h)
	local hover = MRP.Motion(self, "hover", self:IsHovered() and 1 or 0, MRP.Speed.Fast)
	local on = MRP.Motion(self, "on", self.m_active and 1 or 0, MRP.Speed.Fast)

	 
	local squashed = false

	if MRP.Vif and MRP.Vif.On() and on > 0.01 and on < 0.99 then
		squashed = MRP.Vif.Scale(self, w / 2, h / 2, 1 - 0.1 * math.sin(on * math.pi))
	end

	self:PaintChip(w, h, hover, on)

	if squashed then MRP.Vif.EndPress(true) end
end

function CHIP:PaintChip(w, h, hover, on)

	MRP.Draw.RoundedBox(0, 0, w, h, h / 2, MRP.Mix(MRP.Color.ControlBg, MRP.Color.ControlBgHover, hover))

	if on > 0.01 then
		MRP.Draw.RoundedBox(0, 0, w, h, h / 2, MRP.Alpha(MRP.Color.Text, 255 * on))
	end

	MRP.Draw.Text(self.m_label, MRP.Font.SmallStrong, w / 2, h / 2,
		MRP.Mix(MRP.Color.TextSoft, MRP.Color.TextInverse, on), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

vgui.Register("MRPF4Chip", CHIP, "DButton")

 
 
 
 
 
 
function MRP_F4.LayoutChips(panel, w)
	local x, y = 0, 0
	local gap = MRP.S(MRP.Space.XS)
	local rowH = MRP.S(MRP_F4.ChipHeight)

	for _, chip in ipairs(panel:GetChildren()) do
		if x > 0 and x + chip:GetWide() > w then
			x, y = 0, y + rowH + gap
		end

		chip:SetVisible(true)
		chip:SetPos(x, y)
		x = x + chip:GetWide() + gap
	end

	local tall = y + rowH

	if panel:GetTall() ~= tall then
		panel:SetTall(tall)

		local parent = panel:GetParent()
		if IsValid(parent) then parent:InvalidateLayout() end
	end
end










function MRP_F4.RestoreScroll(list, y)
	list.m_scrollTo = (y and y > 0) and y or nil
	list.m_scrollUntil = RealTime() + 0.5
end

function MRP_F4.StepScroll(list)
	local y = list.m_scrollTo
	if not y then return end

	local bar = list:GetVBar()

	bar:SetScroll(y)

	if bar:GetScroll() >= y or RealTime() > list.m_scrollUntil then
		list.m_scrollTo = nil
	end
end

 
function MRP_F4.ScrollOf(list)
	return list.m_scrollTo or list:GetVBar():GetScroll()
end

 
function MRP_F4.KnownFilter(filter, categories, ...)
	for _, special in ipairs({ ... }) do
		if filter == special then return true end
	end

	for _, cat in ipairs(categories or {}) do
		if cat.name == filter then return true end
	end

	return false
end

 
 
 














local CARD = {}

function CARD:Init()
	self:SetText("")
	self:SetCursor("hand")
	self:SetTall(MRP.S(M.Card))

	self.m_title = ""
	self.m_line = ""
	self.m_lineColor = MRP.Color.TextMuted
	self.m_muted = false
	self.m_selected = false

	 
	 
	self.Model = self:Add("DModelPanel")
	self.Model:SetPaintedManually(true)
	self.Model:SetMouseInputEnabled(false)
	self.Model:SetVisible(MRP_F4.Opt("apercu_3d", false) == true)
	self.Model.LayoutEntity = function() end
end

 
 
 
 
function CARD:SetModel(path)
	self.m_look = nil
	self.m_thumb = path

	if path and MRP_F4.Opt("apercu_3d", false) then self.Model:SetModel(path) end

	return self
end

 
 
function CARD:SetWeapon(class)
	self.m_look, self.m_thumb = nil, nil

	if not IsValid(self.Weapon) then
		self.Weapon = self:Add("MRPWeaponView")
		self.Weapon:SetPaintedManually(true)
		self.Weapon:SetSpin(true)

		if MRP.Photo then
			MRP.Photo.Wrap(self.Weapon, {
				live = function() return self:IsHovered() end,
				ready = function(view) return view:PhotoReady() end,
				scene = function(view, rtw, rth, w, h) view:PhotoScene(rtw, rth, w, h) end,
				signature = function(view) return view:GetWeapon() end,
			})
		end

		self:InvalidateLayout()
	end

	self.Weapon:SetWeapon(class)

	return self
end

 
 
 
 
function CARD:SetLook(look)
	self.m_look = look

	return self
end

 
 
function CARD:SetCompact(on)
	self.m_compact = on and true or false
	self:SetTall(MRP.S(self.m_compact and M.CardCompact or M.Card))
	self:InvalidateLayout()

	return self
end

function CARD:Portrait()
	return MRP.S(self.m_compact and M.PortraitCompact or M.Portrait)
end

function CARD:SetSelected(on)
	self.m_selected = on
end

 
function CARD:Badge() end

function CARD:PerformLayout(w, h)
	local d = self:Portrait()

	self.Model:SetSize(d, d)
	self.Model:SetPos((w - d) / 2, MRP.S(MRP.Space.MD))

	if IsValid(self.Weapon) then
		self.Weapon:SetSize(d, d)
		self.Weapon:SetPos((w - d) / 2, MRP.S(MRP.Space.MD))
	end
end

 
local function vif() return MRP.Vif and MRP.Vif.On() end

function CARD:Paint(w, h)
	local hover = MRP.Motion(self, "hover", self:IsHovered() and 1 or 0, MRP.Speed.Fast)
	local r = MRP.S(MRP.Radius.LG)

	 
	 
	local pushed = false

	if vif() then
		local press = MRP.Motion(self, "press", self:IsDown() and 1 or 0, MRP.Speed.Snap)
		local sel = MRP.Motion(self, "sel", self.m_selected and 1 or 0, MRP.Speed.Fast)

		pushed = MRP.Vif.BeginPress(self, w, h, hover, press, 0)
		self.m_vifPushed = pushed

		MRP.Draw.RoundedBox(0, 0, w, h, r,
			MRP.Mix(MRP.Color.Surface, MRP.Color.SurfaceHover, math.max(hover * 0.5, sel)))

		MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Thin),
			MRP.Mix(MRP.Mix(MRP.Color.Border, MRP.Color.PrimaryEdge, hover), MRP.Color.Primary, sel))
	else
		self.m_vifPushed = false

		MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.Surface)

		if self.m_selected then
			MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Thin), MRP.Color.Text)
		else
			MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Hair),
				MRP.Mix(MRP.Color.Border, MRP.Color.BorderStrong, hover))
		end
	end

	 
	 
	local baseAlpha = surface.GetAlphaMultiplier()

	surface.SetAlphaMultiplier(baseAlpha * (self.m_muted and 0.45 or 1))

	 
	local d = self:Portrait()
	local px, py = (w - d) / 2, MRP.S(MRP.Space.MD)

	 
	local popped = false

	if vif() then
		local pop = MRP.Motion(self, "vifPortrait", self:IsHovered() and 1 or 0, MRP.Speed.Fast)
		local k = (MRP.VifStyle and MRP.VifStyle.Fx and MRP.VifStyle.Fx.PortraitPop) or 0.08
		local scale = 1 + k * MRP.Vif.Ease.pop(pop)

		if scale > 1.001 then popped = MRP.Vif.Scale(self, px + d / 2, py + d / 2, scale) end
	end

	MRP.Draw.Circle(px + d / 2, py + d / 2, d / 2, MRP.Color.SurfaceHover)

	MRP.Draw.MaskStart()
		MRP.Draw.Circle(px + d / 2, py + d / 2, d / 2, color_white)
	MRP.Draw.MaskContent()
		if IsValid(self.Weapon) and self.Weapon:HasWeapon() then
			self.Weapon:PaintManual()
		elseif MRP_F4.Opt("apercu_3d", false) and not self.m_look then
			self.Model:PaintManual()
		elseif self.m_look or self.m_thumb then
			MRP.Thumb.Draw(self.m_look or self.m_thumb, px, py, d, d)
		end
	MRP.Draw.MaskEnd()

	if popped then MRP.Vif.EndPress(true) end

	 
	local y = py + d + MRP.S(MRP.Space.SM)
	local inner = w - MRP.S(MRP.Space.SM) * 2
	local titleRole = self.m_compact and "SmallStrong" or "BodyStrong"
	local lineRole = self.m_compact and "Caption" or "Small"

	MRP.Draw.Text(MRP.Truncate(self.m_title, MRP.Font[titleRole], inner), MRP.Font[titleRole],
		w / 2, y, MRP.Color.Text, TEXT_ALIGN_CENTER)

	y = y + MRP.LineHeight(titleRole, 1.15)

	MRP.Draw.Text(MRP.Truncate(self.m_line, MRP.Font[lineRole], inner), MRP.Font[lineRole],
		w / 2, y, self.m_lineColor, TEXT_ALIGN_CENTER)

	 
	local text, col

	if not self.m_compact then text, col = self:Badge() end

	if text and text ~= "" then
		local ch = MRP.S(M.Badge)
		local cw = math.min(inner, MRP.TextWidth(text, MRP.Font.Caption) + MRP.S(MRP.Space.SM) * 2)
		local cy = h - ch - MRP.S(MRP.Space.MD)

		MRP.Draw.RoundedBox((w - cw) / 2, cy, cw, ch, ch / 2, MRP.Color.ControlBg)
		MRP.Draw.Text(MRP.Truncate(text, MRP.Font.Caption, cw - MRP.S(MRP.Space.XS) * 2), MRP.Font.Caption,
			w / 2, cy + ch / 2, col or MRP.Color.TextSoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	surface.SetAlphaMultiplier(baseAlpha)

	if self.m_vifPushed then MRP.Vif.EndPress(true) end
end

vgui.Register("MRPF4Card", CARD, "DButton")

 
 
 

 
 
 
function MRP_F4.Flow(texts, w, font, chipH, gap)
	local rows, row, rowW = {}, {}, 0
	local pad = MRP.S(MRP.Space.SM)

	for _, text in ipairs(texts) do
		local cw = math.min(w, MRP.TextWidth(text, font) + pad * 2)

		if #row > 0 and rowW + gap + cw > w then
			rows[#rows + 1] = { items = row, w = rowW }
			row, rowW = {}, 0
		end

		row[#row + 1] = { text = text, w = cw }
		rowW = rowW + (#row > 1 and gap or 0) + cw
	end

	if #row > 0 then rows[#rows + 1] = { items = row, w = rowW } end

	local out = {}

	for i, r in ipairs(rows) do
		local x = (w - r.w) / 2
		local y = (i - 1) * (chipH + gap)

		for _, item in ipairs(r.items) do
			out[#out + 1] = { x = x, y = y, w = item.w, text = item.text }
			x = x + item.w + gap
		end
	end

	return out, #rows > 0 and (#rows * chipH + (#rows - 1) * gap) or 0
end

 
 
 
function MRP_F4.DrawChips(chips, x0, y0, chipH, style)
	for _, c in ipairs(chips or {}) do
		local x, y = x0 + c.x, y0 + c.y
		local text = MRP.Truncate(c.text, MRP.Font.Caption, c.w - MRP.S(MRP.Space.XS) * 2)

		if style == "outline" then
			MRP.Draw.Outline(x, y, c.w, chipH, chipH / 2, MRP.S(MRP.Stroke.Thin), MRP.Color.Border)
			MRP.Draw.Text(text, MRP.Font.Caption, x + c.w / 2, y + chipH / 2, MRP.Color.TextSoft,
				TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		else
			MRP.Draw.RoundedBox(x, y, c.w, chipH, chipH / 2, MRP.Color.ControlBg)
			MRP.Draw.Text(text, MRP.Font.Caption, x + c.w / 2, y + chipH / 2, MRP.Color.Text,
				TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
end

 
 
 










local BAR = {}

function BAR:Init()
	self:SetTall(MRP.S(M.Bar))
	self.m_title = ""
	self.m_count = 0
end

function BAR:Paint(w, h)
	local r = MRP.S(MRP.Radius.MD)
	local pad = MRP.S(MRP.Space.MD)

	 
	 
	if MRP.Vif and MRP.Vif.On() then
		local mark = MRP.S(4)
		local tw = MRP.TextWidth(self.m_title, MRP.Font.SmallStrong)
		local cw = MRP.TextWidth(tostring(self.m_count), MRP.Font.Caption)
		local gap = MRP.S(MRP.Space.SM)

		MRP.Draw.RoundedBox(0, h / 2 - MRP.S(9), mark, MRP.S(18), mark / 2, MRP.Color.Primary)
		MRP.Draw.Text(self.m_title, MRP.Font.SmallStrong, mark + gap, h / 2, MRP.Color.Text,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		local x1, x2 = mark + gap * 2 + tw, w - cw - gap - MRP.S(MRP.Space.XS)

		if x2 > x1 then
			MRP.Draw.Box(x1, h / 2, x2 - x1, math.max(1, MRP.S(MRP.Stroke.Hair)), MRP.Color.Border)
		end

		MRP.Draw.Text(tostring(self.m_count), MRP.Font.Caption, w - MRP.S(MRP.Space.XS), h / 2, MRP.Color.TextMuted,
			TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		return
	end

	MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.Surface)
	MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Hair), MRP.Color.Border)

	MRP.Draw.Text(self.m_title, MRP.Font.SmallStrong, pad, h / 2, MRP.Color.Text,
		TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	MRP.Draw.Text(tostring(self.m_count), MRP.Font.Caption, w - pad, h / 2, MRP.Color.TextMuted,
		TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

vgui.Register("MRPF4SectionBar", BAR, "Panel")

 
 
 
function MRP_F4.AddSection(list, title, first, cols)
	local bar = list:Add("MRPF4SectionBar")
	bar:DockMargin(0, first and 0 or MRP.S(MRP.Space.LG), 0, MRP.S(MRP.Space.SM))
	bar.m_title = title

	local grid = list:Add("MRPGrid")
	grid:SetGap(MRP.Space.SM)
	grid:SetColumns((cols and cols > 0) and cols or M.MaxCols)

	return { bar = bar, grid = grid, cards = {} }
end

 
 
 
 
function MRP_F4.SectionColumns(groups, listW, current)
	local gap = MRP.S(MRP.Space.SM)
	local cols = math.Clamp(math.floor((listW + gap) / (MRP.S(M.MinCard) + gap)), 1, M.MaxCols)

	if cols ~= current then
		for _, g in ipairs(groups or {}) do
			g.grid:SetColumns(cols)
			g.grid:InvalidateLayout()
		end
	end

	return cols
end

 
 
 
 
function MRP_F4.FilterSections(groups, text)
	text = string.lower(text or "")

	local shown = 0

	for _, g in ipairs(groups or {}) do
		local n = 0

		for _, card in ipairs(g.cards) do
			local match = text == "" or card.m_search:find(text, 1, true) ~= nil

			card:SetVisible(match)
			if match then n = n + 1 end
		end

		g.bar.m_count = n
		g.bar:SetVisible(n > 0)
		g.grid:SetVisible(n > 0)
		g.grid:InvalidateLayout(true)

		shown = shown + n
	end

	return shown
end

