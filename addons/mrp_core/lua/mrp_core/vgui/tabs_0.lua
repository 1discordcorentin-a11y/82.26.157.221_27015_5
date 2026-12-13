-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/vgui/tabs.lua
























local PANEL = {}

 
 
local ROW_H = 50

 
local HEADER_H = 34

 
local PIN_S    = 16
local PIN_GRAB = 30

 
 
 
local BAR_W    = 3
local BAR_PAD  = 2
local BAR_GRAB = 14
local BAR_MIN  = 24

AccessorFunc(PANEL, "m_vertical", "Vertical")

function PANEL:Init()
	self.m_vertical = false
	self.m_tabs = {}

	





	self.m_visible = self.m_tabs
	self.m_filter = nil

	self.m_active = nil
	self.m_scroll = 0
	self.m_barHover = 0

	self:SetTall(MRP.S(56))
end

 
 
 
 
 
 
 
 

 
function PANEL:RowTall(tab)
	return MRP.S(tab.header and HEADER_H or ROW_H)
end

 
 
 
function PANEL:RowOffsets()
	local cache = self.m_offsets

	if cache and cache.list == self.m_visible and cache.n == #self.m_visible and cache.scale == MRP.S(ROW_H) then
		return cache
	end

	cache = { list = self.m_visible, n = #self.m_visible, scale = MRP.S(ROW_H), total = 0 }

	local y = 0

	for i, tab in ipairs(self.m_visible) do
		cache[i] = y
		y = y + self:RowTall(tab)
	end

	cache.total = y
	self.m_offsets = cache

	return cache
end

 
function PANEL:ContentTall()
	if not self.m_vertical then return 0 end

	return self:RowOffsets().total
end

 
function PANEL:MaxScroll()
	return math.max(0, self:ContentTall() - self:GetTall())
end

function PANEL:SetScroll(value)
	local clamped = math.Clamp(value, 0, self:MaxScroll())
	local delta = clamped - self.m_scroll

	if delta == 0 then return end

	self.m_scroll = clamped

	 
	 
	 
	 
	local store = self.MRPMotion

	if store and store.indY then MRP.MotionSet(self, "indY", store.indY - delta) end
end

 
 
 
function PANEL:BarGeometry()
	local max = self:MaxScroll()

	if max <= 0 then return end

	local h = self:GetTall()
	local width = MRP.S(BAR_W) * (1 + (self.m_barHover or 0))

	 
	 
	 
	local thumb = math.max(MRP.S(BAR_MIN), h * h / self:ContentTall())

	return self:GetWide() - width - MRP.S(BAR_PAD), width,
		(h - thumb) * self.m_scroll / max, thumb
end

 
function PANEL:OverBar(mx)
	return self:MaxScroll() > 0 and mx >= self:GetWide() - MRP.S(BAR_GRAB)
end

 
function PANEL:ScrollFromBar(my)
	local _, _, _, thumb = self:BarGeometry()

	if not thumb then return end

	local span = self:GetTall() - thumb

	if span <= 0 then return end

	self:SetScroll((my - (self.m_dragOffset or 0)) / span * self:MaxScroll())
end

function PANEL:OnMouseWheeled(delta)
	if self:MaxScroll() <= 0 then return false end

	self:SetScroll(self.m_scroll - delta * MRP.S(ROW_H))

	return true
end

 
 
 
 
 
function PANEL:ScrollIntoView(tab)
	if self:MaxScroll() <= 0 then return end

	local index

	for i, visible in ipairs(self.m_visible) do
		if visible == tab then index = i break end
	end

	 
	 
	if not index then return end

	local h = self:RowTall(tab)
	local top = self:RowOffsets()[index]

	if top < self.m_scroll then
		self:SetScroll(top)
	elseif top + h > self.m_scroll + self:GetTall() then
		self:SetScroll(top + h - self:GetTall())
	end
end

 
function PANEL:PerformLayout()
	self:SetScroll(self.m_scroll)

	 
	 
	 
	 
	if self.m_viewed then return end

	self.m_viewed = true

	for _, tab in ipairs(self.m_tabs) do
		if tab.id == self.m_active then
			self:ScrollIntoView(tab)
			break
		end
	end
end

 
 
 
 
function PANEL:AddTab(id, label, icon)
	local tab = { id = id, label = label, icon = icon, group = self.m_group }

	self.m_tabs[#self.m_tabs + 1] = tab
	self.m_offsets = nil

	if self.m_group then self.m_group.count = (self.m_group.count or 0) + 1 end

	if not self.m_active then
		self.m_active = id
	end

	 
	 
	 
	if self.m_filter then
		self:SetFilter(self.m_filter)
	else
		self.m_visible = self:VisibleAll()
	end

	return tab
end

 
 
function PANEL:VisibleAll()
	if not self.m_hasCollapsible then return self.m_tabs end

	local out = {}

	for _, tab in ipairs(self.m_tabs) do
		if tab.header or not (tab.group and tab.group.collapsed) then out[#out + 1] = tab end
	end

	return out
end

 
 
 
 
 
 
 
 
 
 
function PANEL:AddHeader(label, opts)
	local tab = { id = "\0header" .. (#self.m_tabs + 1), label = label, header = true }

	if istable(opts) and opts.collapsible then
		tab.collapsible = true
		tab.collapsed = opts.collapsed == true
		self.m_hasCollapsible = true
	end

	self.m_group = tab
	self.m_tabs[#self.m_tabs + 1] = tab
	self.m_offsets = nil

	if self.m_filter then
		self:SetFilter(self.m_filter)
	else
		self.m_visible = self:VisibleAll()
	end

	return tab
end

 
function PANEL:ToggleHeader(tab)
	if not (istable(tab) and tab.collapsible) then return end

	tab.collapsed = not tab.collapsed

	if not self.m_filter then self.m_visible = self:VisibleAll() end

	self.m_offsets = nil
	self:SetScroll(self.m_scroll)
	self:InvalidateLayout()
	self:OnHeaderToggled(tab)
end

function PANEL:OnHeaderToggled(tab) end

 
 
 
 
 
function PANEL:SetPinnable(on)
	self.m_pinnable = on and true or false

	return self
end

 
 
 
 
 
 
 
 
 
 
 
function PANEL:SetFilter(text)
	local needle = isstring(text) and MRP.Fold(text) or ""

	if needle == "" then
		self.m_filter = nil
		self.m_visible = self:VisibleAll()
	else
		self.m_filter = text

		local out = {}

		for _, tab in ipairs(self.m_tabs) do
			if not tab.header then
				local hay = MRP.Fold(table.concat({
					tab.label or "", tab.id or "", tab.terms or "",
				}, " "))

				if string.find(hay, needle, 1, true) then out[#out + 1] = tab end
			end
		end

		self.m_visible = out
	end

	self.m_offsets = nil

	 
	 
	self:SetScroll(self.m_scroll)
	self.m_viewed = false

	self:InvalidateLayout()

	local n = 0

	for _, tab in ipairs(self.m_visible) do
		if not tab.header then n = n + 1 end
	end

	return n
end

function PANEL:GetFilter()
	return self.m_filter
end

 
function PANEL:VisibleTabs()
	return self.m_visible
end

function PANEL:GetActiveTab()
	return self.m_active
end

function PANEL:SetActiveTab(id, silent)
	if id == self.m_active then return end

	for _, tab in ipairs(self.m_tabs) do
		if tab.id == id and not tab.header then
			self.m_active = id

			self:RememberTab()
			self:ScrollIntoView(tab)

			if not silent then self:OnTabChanged(id, tab) end

			return
		end
	end
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
function PANEL:SetMemory(key)
	self.m_memory = key

	local saved = MRP.Recall.Get("tab." .. tostring(key))

	if saved then self:SetActiveTab(saved, true) end

	return self
end

function PANEL:GetMemory()
	return self.m_memory
end

 
 
 
 
function PANEL:RememberTab()
	if not self.m_memory or not self.m_active then return end

	MRP.Recall.Set("tab." .. tostring(self.m_memory), self.m_active)
end

 
function PANEL:OnTabChanged(id, tab) end

 
function PANEL:TabGeometry(index)
	if self.m_vertical then
		local tab = self.m_visible[index]
		if not tab then return 0, 0, 0, 0 end

		return 0, self:RowOffsets()[index] - self.m_scroll, self:GetWide(), self:RowTall(tab)
	end

	local cell = self:RowLayout()[index]
	if not cell then return 0, 0, 0, 0 end

	return cell.x, 0, cell.w, self:GetTall()
end












local ROW_STEPS = {
	{ pad = "LG" },
	{ pad = "MD" },
	{ pad = "SM" },
	{ pad = "MD", compact = true },
	{ pad = "SM", compact = true },
}

 
 
 
 
function PANEL:RowLayout()
	local wide = self:GetWide()
	local icon = MRP.S(22)
	local cache = self.m_row

	if cache and cache.list == self.m_visible and cache.n == #self.m_visible
		and cache.wide == wide and cache.active == self.m_active and cache.icon == icon then
		return cache
	end

	local font = MRP.Font.BodyStrong
	local gap = MRP.S(MRP.Space.SM)

	surface.SetFont(font)

	local text = {}

	for i, tab in ipairs(self.m_visible) do
		text[i] = surface.GetTextSize(tab.label or "")
	end

	local function labelled(tab, compact)
		return not (compact and tab.icon and tab.id ~= self.m_active)
	end

	 
	local function width(i, pad, compact, cap)
		local tab = self.m_visible[i]
		local w = pad * 2

		if labelled(tab, compact) then
			w = w + math.min(text[i], cap or math.huge)
			if tab.icon then w = w + icon + gap end
		elseif tab.icon then
			w = w + icon
		end

		return w
	end

	local function total(pad, compact, cap)
		local sum = 0

		for i = 1, #self.m_visible do sum = sum + width(i, pad, compact, cap) end

		return sum
	end

	local pad, compact, cap

	 
	if wide <= 0 then
		pad = MRP.S(MRP.Space.LG)
	else
		for _, step in ipairs(ROW_STEPS) do
			pad, compact = MRP.S(MRP.Space[step.pad]), step.compact

			if total(pad, compact) <= wide then break end
		end

		 
		if total(pad, compact) > wide then
			local lo, hi = 0, 0

			for i = 1, #text do hi = math.max(hi, text[i]) end

			while hi - lo > 1 do
				local mid = math.floor((lo + hi) / 2)

				if total(pad, compact, mid) <= wide then lo = mid else hi = mid end
			end

			cap = lo
		end
	end

	cache = {
		list = self.m_visible, n = #self.m_visible, wide = wide,
		active = self.m_active, icon = icon, pad = pad,
	}

	 
	 
	local spare = 0

	if compact and wide > 0 and #self.m_visible > 0 then
		spare = math.max(0, math.floor((wide - total(pad, compact, cap)) / #self.m_visible))
	end

	local x = 0

	for i, tab in ipairs(self.m_visible) do
		local inner = width(i, pad, compact, cap) - pad * 2
		local w = inner + pad * 2 + spare
		local show = labelled(tab, compact)
		local label = tab.label or ""

		if show and cap and text[i] > cap then label = MRP.Truncate(label, font, cap) end

		cache[i] = {
			x = x, w = w, inner = inner,
			label = show and label or nil, short = not show or label ~= tab.label,
		}
		x = x + w
	end

	self.m_row = cache

	return cache
end

 
 
 
 
 
function PANEL:MRPGuideRects()
	local prefix = self.MRPGuideTabs

	if not isstring(prefix) then return nil end

	local out = {}

	for i, tab in ipairs(self.m_visible or {}) do
		if not tab.header then
			local x, y, w, h = self:TabGeometry(i)

			out[prefix .. ":" .. tostring(tab.id)] = { x = x, y = y, w = w, h = h }
		end
	end

	return out
end

 
function PANEL:TabAt(mx, my)
	for i = 1, #self.m_visible do
		local x, y, w, h = self:TabGeometry(i)

		if mx >= x and mx <= x + w and my >= y and my <= y + h then return i end
	end
end

function PANEL:OnCursorMoved(mx, my)
	if self.m_dragging then
		self:ScrollFromBar(my)
		return
	end

	 
	 
	local index = self:TabAt(mx, my)
	local tab = index and self.m_visible[index]

	 
	 
	if not self.m_vertical then
		local cell = index and self:RowLayout()[index]

		if cell and cell.short then
			self.MRPTooltipText = tab.label
			self.MRPTooltipAnchorX = cell.x + cell.w / 2
		else
			self.MRPTooltipText = nil
		end
	end

	self:SetCursor((self:OverBar(mx) or (tab and (not tab.header or tab.collapsible))) and "hand" or "arrow")
end

function PANEL:OnMouseReleased()
	if not self.m_dragging then return end

	self.m_dragging = false
	self:MouseCapture(false)
end

 
function PANEL:OverPin(index, mx)
	if not self.m_pinnable or not self.m_vertical then return false end

	local x, _, w = self:TabGeometry(index)
	local right = x + w - MRP.S(BAR_GRAB)

	return mx >= right - MRP.S(PIN_GRAB) and mx <= right
end

function PANEL:OnMousePressed(code)
	local mx, my = self:CursorPos()

	if code == MOUSE_RIGHT then
		local index = self:TabAt(mx, my)
		local tab = index and self.m_visible[index]

		if tab and not tab.header then self:OnTabRightClicked(tab.id, tab) end

		return
	end

	if code ~= MOUSE_LEFT then return end

	



	if self:OverBar(mx) then
		local _, _, ty, thumb = self:BarGeometry()

		 
		 
		 
		self.m_dragOffset = (my >= ty and my <= ty + thumb) and (my - ty) or thumb / 2
		self.m_dragging = true

		self:MouseCapture(true)
		self:ScrollFromBar(my)

		return
	end

	local index = self:TabAt(mx, my)
	if not index then return end

	local tab = self.m_visible[index]

	if tab.header then
		if tab.collapsible and not self.m_filter then
			MRP.Play("Select")
			self:ToggleHeader(tab)
		end

		return
	end

	if self:OverPin(index, mx) then
		MRP.Play("Select")
		self:OnTabPinned(tab.id, tab)
		return
	end

	if tab.id ~= self.m_active then
		MRP.Play("Tab")
		self:SetActiveTab(tab.id)
	else
		self:OnActiveClicked(tab.id, tab)
	end
end

 
function PANEL:OnActiveClicked(id, tab) end

 
function PANEL:OnTabPinned(id, tab) end

 
function PANEL:OnTabRightClicked(id, tab) end

 
function PANEL:Clear()
	self.m_tabs = {}
	self.m_visible = self.m_tabs
	self.m_group = nil
	self.m_hasCollapsible = nil
	self.m_offsets = nil
	self.m_row = nil
	self.m_active = nil
	self.m_scroll = 0
end








function PANEL:PaintTabBackground(x, y, w, h, hover, active)
	local inset = MRP.S(self.m_vertical and 3 or 6)
	local bx, by = x, y + inset
	local bw, bh = w, h - inset * 2

	if not self.m_vertical then
		local side = MRP.S(MRP.Space.XS)

		bx, bw = x + side, w - side * 2
	end

	if bw <= 0 or bh <= 0 then return end

	local r = MRP.S(MRP.Radius.SM)

	 
	 
	 
	 
	if hover > 0.01 then
		MRP.Draw.RoundedBox(bx, by, bw, bh, r,
			MRP.Alpha(MRP.Color.HoverWash, MRP.Color.HoverWash.a * hover))
	end

	if active > 0.01 then
		local fill = self.m_vertical and MRP.Color.SurfaceHover or MRP.Color.Text

		MRP.Draw.RoundedBox(bx, by, bw, bh, r, MRP.Alpha(fill, fill.a * active))
	end
end

 
function PANEL:PaintHeader(tab, x, y, w, h)
	local label = string.upper(tab.label or "")
	local bottom = y + h - MRP.S(MRP.Space.XS)

	MRP.Draw.Text(label, MRP.Font.Caption, x + MRP.S(MRP.Space.MD), bottom, MRP.Color.TextMuted,
		TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)

	 
	if tab.collapsible and not self.m_filter then
		local s = MRP.S(14)

		MRP.Icon(tab.collapsed and "chevrondown" or "chevronup", x + w - s - MRP.S(BAR_GRAB),
			bottom - s, s, MRP.Color.TextMuted)

		if tab.collapsed and tab.count then
			MRP.Draw.Text(tostring(tab.count), MRP.Font.Caption,
				x + MRP.S(MRP.Space.MD) + MRP.TextWidth(label, MRP.Font.Caption) + MRP.S(MRP.Space.SM), bottom,
				MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		end
	end
end

 
function PANEL:PaintRail(h)
	local n = #self.m_visible
	if n == 0 then return end

	local x, _, w = self:TabGeometry(n)
	local inset = MRP.S(2)

	MRP.Draw.RoundedBox(0, inset, x + w, h - inset * 2, MRP.S(MRP.Radius.MD), MRP.Color.ControlBg)
end

 
 
 
 
function PANEL:PaintScrollBar()
	local x, width, ty, thumb = self:BarGeometry()

	if not x then return end

	local r = width / 2

	MRP.Draw.RoundedBox(x, 0, width, self:GetTall(), r,
		MRP.Alpha(MRP.Color.BorderStrong, 70 + self.m_barHover * 60))

	MRP.Draw.RoundedBox(x, ty, width, thumb, r,
		MRP.Mix(MRP.Alpha(MRP.Color.TextDisabled, 210), MRP.Color.TextMuted, self.m_barHover))
end

function PANEL:Paint(w, h)
	local mx, my = self:CursorPos()
	local overBar = self:IsHovered() and self:OverBar(mx)

	 
	 
	self.m_barHover = MRP.Motion(self, "barHover",
		(self.m_dragging or overBar) and 1 or 0, MRP.Speed.Fast)

	local hovered = not overBar and self:IsHovered() and self:TabAt(mx, my)

	if not self.m_vertical then self:PaintRail(h) end

	for i, tab in ipairs(self.m_visible) do
		local x, y, tw, th = self:TabGeometry(i)

		 
		 
		if self.m_vertical and (y + th < 0 or y > h) then continue end

		if tab.header then
			self:PaintHeader(tab, x, y, tw, th)
			continue
		end

		local isActive = tab.id == self.m_active
		local isHover = hovered == i

		




		tab.m_hover = MRP.Approach(tab.m_hover or 0,
			(isHover and not isActive) and 1 or 0, MRP.Speed.Fast)
		tab.m_active = MRP.Approach(tab.m_active or 0, isActive and 1 or 0, MRP.Speed.Fast)

		self:PaintTabBackground(x, y, tw, th, tab.m_hover, tab.m_active)

		local col = MRP.Mix(MRP.Color.TextMuted, MRP.Color.Text, math.max(tab.m_hover, tab.m_active))
		local iconCol = col

		if self.m_vertical then
			iconCol = MRP.Mix(col, MRP.Color.Accent, tab.m_active)
		else
			 
			col = MRP.Mix(col, MRP.Color.TextInverse, tab.m_active)
			iconCol = col
		end

		local cell = not self.m_vertical and self:RowLayout()[i]
		local contentX = x + (cell and (tw - cell.inner) / 2 or MRP.S(MRP.Space.MD))

		 
		 
		if self.m_vertical then
			contentX = contentX + tab.m_hover * MRP.S(3)
		end

		if tab.icon then
			local s = MRP.S(22)

			MRP.Icon(tab.icon, contentX, y + (th - s) / 2, s, iconCol)
			contentX = contentX + s + MRP.S(MRP.Space.SM)
		end

		 
		 
		 
		local label = tab.label

		 
		 
		if cell then label = cell.label end

		 
		 
		local pin = self.m_pinnable and self.m_vertical and (tab.pinned or isHover)

		if self.m_vertical then
			local room = x + tw - contentX - MRP.S(MRP.Space.SM)

			if self.m_pinnable then room = room - MRP.S(PIN_GRAB) - MRP.S(BAR_GRAB) + MRP.S(MRP.Space.SM) end

			label = MRP.Truncate(label, MRP.Font.BodyStrong, math.max(room, 0))
		end

		if label then
			MRP.Draw.Text(label, MRP.Font.BodyStrong, contentX, y + th / 2, col,
				TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end

		if pin then
			local s = MRP.S(PIN_S)
			local right = x + tw - MRP.S(BAR_GRAB)
			local overPin = isHover and self:OverPin(i, mx)
			local pinCol = tab.pinned and MRP.Color.Accent
				or (overPin and MRP.Color.Text or MRP.Color.TextDisabled)

			MRP.Icon("pin", right - MRP.S(PIN_GRAB) + (MRP.S(PIN_GRAB) - s) / 2, y + (th - s) / 2, s, pinCol)
		end
	end

	self:PaintScrollBar()
end

vgui.Register("MRPTabs", PANEL, "Panel")

