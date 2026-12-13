-- oink.industries
-- lua source: addons/mrp_concession/lua/mrp_concession/cl_window.lua































MRP_Concession = MRP_Concession or {}

local C = MRP_Concession

C.Garage = C.Garage or {}

 
C.Limit = C.Limit or { n = 0, max = 0, gold = true }

 
 
local function garageFull(gold)
	local l = C.Limit
	if not (istable(l) and (tonumber(l.max) or 0) > 0) then return false end
	if gold and l.gold == false then return false end

	return (tonumber(l.n) or 0) >= l.max
end

 
local function limitText()
	local l = C.Limit
	if not (istable(l) and (tonumber(l.max) or 0) > 0) then return nil end

	local n = tonumber(l.n) or 0

	return ("%d véhicule%s sur %d"):format(n, n > 1 and "s" or "", l.max)
end

local LIST_W = 360
local SIDE_W = 410

local function S(n) return MRP.S(n) end

 
 
local function allVehicles()
	local data = MRP.Sync.Get("mrp_concession.catalog")

	return istable(data) and istable(data.vehicles) and data.vehicles or {}
end

 
 
local function catalog()
	local all = allVehicles()
	local id = C.Cat and C.Cat.id
	if not id then return all end

	local out = {}

	for _, v in ipairs(all) do
		for _, c in ipairs(v.cats or {}) do
			if c == id then out[#out + 1] = v break end
		end
	end

	return out
end

local function money()
	local ply = LocalPlayer()

	return IsValid(ply) and isfunction(ply.getDarkRPVar) and (ply:getDarkRPVar("money") or 0) or 0
end

 
local function isGold(v)
	return (v.gold or 0) > 0 and MRP_Gold ~= nil
end

 
 
local function goldOf(v)
	return C.GoldOf(v)
end

local function priceText(v)
	if not isGold(v) then return MRP.Money(v.price) end

	local g = goldOf(v)

	return g and MRP_Gold.Format(g) or "Hors vente"
end

 
local function onPromo(v)
	local Shop = MRP_Shop

	return isGold(v) and Shop ~= nil and isfunction(Shop.PromoActive) and isfunction(Shop.PriceEntry)
		and Shop.PromoActive(Shop.PriceEntry("prestige:" .. tostring(v.class)))
end

 
 
local function goldEnough(amount)
	local mine = MRP_Gold and MRP_Gold.Mien and MRP_Gold.Mien()
	if not (mine and mine.ok) then return nil end

	return math.max(mine.coffre or 0, mine.poche or 0) >= amount
end

 
local function myLevel()
	if not (MRP_Level and isfunction(MRP_Level.Level)) then return nil end

	return MRP_Level.Level(LocalPlayer())
end

 
local function priceKey(v)
	return isGold(v) and (1e12 + (goldOf(v) or v.gold)) or v.price
end

local function ownedClass(class)
	for _, row in ipairs(C.Garage) do
		if row.class == class then return row end
	end
end

 
 
 





local GAUGE = {}

function GAUGE:Init()
	self.m_label, self.m_value = "", "-"

	self.Bar = vgui.Create("MRPProgress", self)
	self.Bar:Dock(BOTTOM)
	self.Bar:SetTall(S(8))

	 
	 
	self:SetTall(S(44))
end

function GAUGE:Set(label, value, fraction)
	self.m_label, self.m_value = label, value
	self.Bar:SetFraction(fraction or 0)
end

function GAUGE:Paint(w)
	MRP.Draw.Text(self.m_label, MRP.Font.Small, 0, 0, MRP.Color.TextSoft)
	MRP.Draw.Text(self.m_value, MRP.Font.BodyStrong, w, 0, MRP.Color.Text, TEXT_ALIGN_RIGHT)
end

vgui.Register("MRPConcessionGauge", GAUGE, "Panel")

 
local FACT = {}

function FACT:Init()
	self.m_label, self.m_value = "", ""
	self:SetTall(S(34))
end

function FACT:Set(label, value)
	self.m_label, self.m_value = label, value or "-"
end

function FACT:Paint(w, h)
	MRP.Draw.Text(self.m_label, MRP.Font.Small, 0, h * 0.5, MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	MRP.Draw.Text(self.m_value, MRP.Font.SmallStrong, w, h * 0.5, MRP.Color.Text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

vgui.Register("MRPConcessionFact", FACT, "Panel")







local FACTS = {}

function FACTS:Init()
	self.m_items = {}
	self:SetTall(0)
end

local FACT_ROW = 48

function FACTS:SetItems(items)
	self.m_items = items or {}
	self:SetTall(math.ceil(#self.m_items / 2) * S(FACT_ROW))
end

function FACTS:Paint(w)
	local colW = w / 2

	for i, item in ipairs(self.m_items) do
		local col, row = (i - 1) % 2, math.floor((i - 1) / 2)
		local x, y = col * colW, row * S(FACT_ROW) + S(4)

		MRP.Draw.Text(item[1], MRP.Font.Caption, x, y, MRP.Color.TextMuted)
		MRP.Draw.Text(MRP.Truncate(item[2] or "-", MRP.Font.SmallStrong, colW - S(MRP.Space.SM)),
			MRP.Font.SmallStrong, x, y + S(20), MRP.Color.Text)
	end
end

vgui.Register("MRPConcessionFacts", FACTS, "Panel")







local SWATCHES = {}

local SWATCH, SWATCH_GAP = 34, 6

function SWATCHES:Init()
	self.m_selected = 1
	self.m_hover = nil
	self.m_custom = false
	self.m_customCol = nil
	self:SetTall(S(SWATCH + 10))
	self:SetCursor("hand")
end

 
function SWATCHES:Count()
	return #C.Paints + (self.m_custom and 1 or 0)
end

function SWATCHES:CustomIndex()
	return self.m_custom and (#C.Paints + 1) or nil
end

function SWATCHES:SetCustom(enabled, col)
	self.m_custom = enabled and true or false
	self.m_customCol = col
	self:InvalidateLayout()
end

function SWATCHES:PerRow()
	return math.max(1, math.floor((self:GetWide() + S(SWATCH_GAP)) / (S(SWATCH) + S(SWATCH_GAP))))
end

function SWATCHES:Geometry(i)
	local size, gap = S(SWATCH), S(SWATCH_GAP)
	local per = self:PerRow()
	local col, row = (i - 1) % per, math.floor((i - 1) / per)

	return col * (size + gap), S(5) + row * (size + gap), size
end

function SWATCHES:PerformLayout(w)
	local rows = math.ceil(self:Count() / self:PerRow())
	local want = rows * (S(SWATCH) + S(SWATCH_GAP)) + S(4)

	if math.abs(self:GetTall() - want) > 1 then
		self:SetTall(want)
		self:InvalidateParent()
	end
end

function SWATCHES:IndexAt(mx, my)
	for i = 1, self:Count() do
		local x, y, size = self:Geometry(i)
		if mx >= x and mx <= x + size and my >= y and my <= y + size then return i end
	end
end

function SWATCHES:OnCursorMoved(mx, my) self.m_hover = self:IndexAt(mx, my) end
function SWATCHES:OnCursorExited() self.m_hover = nil end

function SWATCHES:OnMousePressed(code)
	if code ~= MOUSE_LEFT then return end

	local i = self.m_hover
	if not i then return end

	 
	if i == self.m_selected and i ~= self:CustomIndex() then return end

	self.m_selected = i
	surface.PlaySound("ui/buttonclick.wav")
	self:OnPick(i, i == self:CustomIndex())
end

function SWATCHES:OnPick(i, custom) end

function SWATCHES:Paint(w, h)
	for i = 1, self:Count() do
		local x, y, size = self:Geometry(i)
		local r = size * 0.5
		local custom = i == self:CustomIndex()
		local col = custom and (self.m_customCol or MRP.Color.ControlBg) or C.Paints[i].col

		 
		if i == self.m_selected then
			MRP.Draw.Circle(x + r, y + r, r, MRP.Color.Text)
			MRP.Draw.Circle(x + r, y + r, r - S(3), MRP.Color.Surface)
			MRP.Draw.Circle(x + r, y + r, r - S(5), col)
		else
			MRP.Draw.Circle(x + r, y + r, r - S(3),
				i == self.m_hover and MRP.Color.BorderStrong or MRP.Color.Border)
			MRP.Draw.Circle(x + r, y + r, r - S(4), col)
		end

		if custom then
			local icon = S(16)
			MRP.Icon("palette", x + r - icon / 2, y + r - icon / 2, icon,
				self.m_customCol and MRP.OnColor(self.m_customCol) or MRP.Color.TextSoft)
		end
	end
end

vgui.Register("MRPConcessionSwatches", SWATCHES, "Panel")









local PICKER = {}

local function hsv(h, s, v)
	local c = HSVToColor(h % 360, s, v)
	return Color(c.r, c.g, c.b)
end

function PICKER:Init()
	self.m_h, self.m_s, self.m_v = 0, 0.8, 0.7
	self.m_drag = nil

	self:SetTall(S(168))

	local hexEntry = vgui.Create("MRPTextEntry", self)
	hexEntry:SetPlaceholder("#RRGGBB")
	hexEntry:SetMaximumCharCount(7)

	local function commit()
		local text = string.gsub(string.Trim(hexEntry:GetValue() or ""), "#", "")

		if string.match(text, "^%x%x%x%x%x%x$") then
			self:SetColor(MRP.Hex(text))
			self:Changed()
		else
			self:SyncHex()
		end
	end

	hexEntry.OnEnter = commit
	hexEntry.OnLoseFocus = commit

	self.Hex = hexEntry
end

function PICKER:GetColor()
	return hsv(self.m_h, self.m_s, self.m_v)
end

function PICKER:SetColor(col)
	local h, s, v = ColorToHSV(col)

	self.m_h, self.m_s, self.m_v = h, s, v
	self:SyncHex()
end

function PICKER:SyncHex()
	if self.Hex:HasFocus() then return end

	local c = self:GetColor()
	self.Hex:SetValue(C.Hex(c.r, c.g, c.b))
end

function PICKER:Changed()
	self:SyncHex()
	self:OnChange(self:GetColor())
end

function PICKER:OnChange(col) end

 
function PICKER:Geometry()
	local w, h = self:GetWide(), self:GetTall()
	local gap = S(MRP.Space.MD)
	local sq = math.min(math.floor(w * 0.5), h - S(8))

	local rx = sq + gap
	local rw = w - rx

	return {
		sv = { 0, S(4), sq, h - S(8) },
		hue = { rx, S(4), rw, S(22) },
		hex = { rx, S(40), math.min(rw, S(160)), S(44) },
		chip = { rx, S(96), rw, h - S(100) },
	}
end

function PICKER:PerformLayout()
	local g = self:Geometry()

	self.Hex:SetPos(g.hex[1], g.hex[2])
	self.Hex:SetSize(g.hex[3], g.hex[4])
end

local function inside(r, x, y)
	return x >= r[1] and x <= r[1] + r[3] and y >= r[2] and y <= r[2] + r[4]
end

function PICKER:DragTo(x, y)
	local g = self:Geometry()

	if self.m_drag == "sv" then
		local r = g.sv
		self.m_s = math.Clamp((x - r[1]) / r[3], 0, 1)
		self.m_v = 1 - math.Clamp((y - r[2]) / r[4], 0, 1)
	elseif self.m_drag == "hue" then
		local r = g.hue
		self.m_h = math.Clamp((x - r[1]) / r[3], 0, 1) * 360
	end

	self:Changed()
end

function PICKER:OnMousePressed(code)
	if code ~= MOUSE_LEFT then return end

	local x, y = self:CursorPos()
	local g = self:Geometry()

	 
	local hueGrab = { g.hue[1], g.hue[2] - S(6), g.hue[3], g.hue[4] + S(12) }

	self.m_drag = inside(g.sv, x, y) and "sv" or inside(hueGrab, x, y) and "hue" or nil
	if not self.m_drag then return end

	self:MouseCapture(true)
	self:DragTo(x, y)
end

function PICKER:OnCursorMoved(x, y)
	if self.m_drag then self:DragTo(x, y) end
end

function PICKER:OnMouseReleased()
	if not self.m_drag then return end

	self.m_drag = nil
	self:MouseCapture(false)
end

local function paintSV(x, y, w, h, hue)
	local base = hsv(hue, 1, 1)
	local step = 2

	 
	for i = 0, w - 1, step do
		local t = i / math.max(w - 1, 1)
		surface.SetDrawColor(Lerp(t, 255, base.r), Lerp(t, 255, base.g), Lerp(t, 255, base.b), 255)
		surface.DrawRect(x + i, y, math.min(step, w - i), h)
	end

	 
	for j = 0, h - 1, step do
		surface.SetDrawColor(0, 0, 0, 255 * j / math.max(h - 1, 1))
		surface.DrawRect(x, y + j, w, math.min(step, h - j))
	end
end

local function paintHue(x, y, w, h)
	local step = 2

	for i = 0, w - 1, step do
		local c = hsv(360 * i / math.max(w - 1, 1), 1, 1)
		surface.SetDrawColor(c.r, c.g, c.b, 255)
		surface.DrawRect(x + i, y, math.min(step, w - i), h)
	end
end

function PICKER:Paint(w, h)
	local g = self:Geometry()
	local r = S(MRP.Radius.MD)

	local sv = g.sv
	MRP.Draw.Clip(sv[1], sv[2], sv[3], sv[4], r, paintSV, sv[1], sv[2], sv[3], sv[4], self.m_h)
	MRP.Draw.Outline(sv[1], sv[2], sv[3], sv[4], r, S(MRP.Stroke.Hair), MRP.Color.Border)

	local kx, ky = sv[1] + self.m_s * sv[3], sv[2] + (1 - self.m_v) * sv[4]
	MRP.Draw.Circle(kx, ky, S(8), MRP.Color.Paper)
	MRP.Draw.Circle(kx, ky, S(6), self:GetColor())

	local hu = g.hue
	MRP.Draw.Clip(hu[1], hu[2], hu[3], hu[4], hu[4] / 2, paintHue, hu[1], hu[2], hu[3], hu[4])

	local hx = hu[1] + self.m_h / 360 * hu[3]
	MRP.Draw.Circle(hx, hu[2] + hu[4] / 2, S(10), MRP.Color.Paper)
	MRP.Draw.Circle(hx, hu[2] + hu[4] / 2, S(7), hsv(self.m_h, 1, 1))

	 
	local chip = g.chip
	if chip[4] > S(20) then
		local col = self:GetColor()

		MRP.Draw.RoundedBox(chip[1], chip[2], chip[3], chip[4], r, col)
		MRP.Draw.Outline(chip[1], chip[2], chip[3], chip[4], r, S(MRP.Stroke.Hair), MRP.Color.Border)
		MRP.Draw.Text("Aperçu sur le modèle", MRP.Font.Caption, chip[1] + S(MRP.Space.SM), chip[2] + chip[4] / 2,
			MRP.OnColor(col), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

vgui.Register("MRPConcessionPicker", PICKER, "Panel")

 
 
 

 
local function columns(parent)
	local list = vgui.Create("Panel", parent)
	list:Dock(LEFT)
	list:SetWide(S(LIST_W))
	list:DockMargin(0, 0, S(MRP.Space.LG), 0)

	local side = vgui.Create("MRPPanel", parent)
	side:Dock(RIGHT)
	side:SetWide(S(SIDE_W))
	side:SetVariant("surface")
	side:SetPadding(MRP.Space.LG)
	side:DockMargin(S(MRP.Space.LG), 0, 0, 0)

	local center = vgui.Create("Panel", parent)
	center:Dock(FILL)

	return list, center, side
end









local LIGHTS = {
	{ "studio", "Studio", "camera", "Lumière blanche et neutre : la vraie teinte de la peinture." },
	{ "night", "Nuit", "moon", "Studio sombre, phares allumés." },
}

local function stage(center, frame)
	 
	local box = vgui.Create("Panel", center)
	box:Dock(FILL)
	center.Stage = box

	local bar = vgui.Create("Panel", box)
	bar:Dock(BOTTOM)
	bar:SetTall(S(42))
	bar:DockMargin(0, S(MRP.Space.SM), 0, 0)

	local viewer, studio = C.CreateViewer(box)
	viewer:Dock(FILL)

	if not studio then
		bar:SetVisible(false)

		return viewer
	end

	local function button(label, icon, tip, fn)
		local b = vgui.Create("MRPButton", bar)
		b:Dock(LEFT)
		b:DockMargin(0, 0, S(MRP.Space.XS), 0)
		b:SetButtonSize("sm")
		b:SetVariant("ghost")
		b:SetIcon(icon)
		b:SetLabel(label)
		b:SizeToLabel()
		b:MRPTooltip(tip)
		b.DoClick = fn

		return b
	end

	local buttons = {}

	 
	viewer.SyncLight = function(self, mode)
		self:SetLight(mode)

		for id, b in pairs(buttons) do b:SetVariant(id == self:GetLight() and "secondary" or "ghost") end
	end

	for _, l in ipairs(LIGHTS) do
		buttons[l[1]] = button(l[2], l[3], l[4], function()
			cookie.Set("mrp_concession_light", l[1])

			for _, v in ipairs(frame.m_stages) do
				if IsValid(v) then v:SyncLight(l[1]) end
			end
		end)
	end

	button("Recadrer", "refresh", "Revenir à la vue de départ.", function() viewer:Recenter() end)

	viewer:SyncLight(viewer:GetLight())

	frame.m_stages[#frame.m_stages + 1] = viewer

	return viewer
end

 
local function titleBlock(parent)
	local head = vgui.Create("Panel", parent)
	head:Dock(TOP)
	head:SetTall(S(78))
	head.m_kicker, head.m_title = "", ""

	head.Paint = function(self, w)
		MRP.Draw.Text(string.upper(self.m_kicker), MRP.Font.Caption, 0, 0, MRP.Color.Accent)
		MRP.Draw.Text(self.m_title, MRP.Font.H1, 0, S(22), MRP.Color.Text)
	end

	return head
end

local function rowsFor(list, items, selected, makeRow)
	list.Scroll:Clear()

	if #items == 0 then return end

	for _, item in ipairs(items) do
		local row = list.Scroll:Add("MRPListItem")
		row:Dock(TOP)
		row:DockMargin(0, 0, 0, S(MRP.Space.XXS))

		makeRow(row, item)

		row:SetSelected(item == selected)
		row.m_item = item
	end
end

 
 
 

local SORTS = {
	{ label = "Prix croissant", fn = function(a, b) return priceKey(a) < priceKey(b) end },
	{ label = "Prix décroissant", fn = function(a, b) return priceKey(a) > priceKey(b) end },
	{ label = "Plus rapides", fn = function(a, b)
		return ((a.spec or {}).vmax or 0) > ((b.spec or {}).vmax or 0)
	end },
	{ label = "Nom", fn = function(a, b) return string.lower(a.name) < string.lower(b.name) end },
}

 
 
local function ranges(list)
	local out = {}

	for _, def in ipairs(C.Gauges) do
		local lo, hi = math.huge, -math.huge

		for _, v in ipairs(list) do
			local x = v.spec and v.spec[def.key]

			if isnumber(x) then lo, hi = math.min(lo, x), math.max(hi, x) end
		end

		out[def.key] = { lo = lo, hi = hi }
	end

	return out
end

local function fraction(def, value, range)
	if not isnumber(value) or not range or range.hi < range.lo then return 0 end
	if range.hi - range.lo < 1e-6 then return 1 end

	local f = (value - range.lo) / (range.hi - range.lo)
	if def.better == "low" then f = 1 - f end

	 
	return 0.12 + f * 0.88
end

 
C.UI = { columns = columns, stage = stage, titleBlock = titleBlock, rowsFor = rowsFor, ranges = ranges, fraction = fraction }

local function buildCatalog(page, frame)
	local list, center, side = columns(page)

	 
	local search = vgui.Create("MRPSearch", list)
	search:Dock(TOP)
	search:SetPlaceholder("Rechercher un véhicule")

	local filters = vgui.Create("Panel", list)
	filters:Dock(TOP)
	filters:SetTall(S(48))
	filters:DockMargin(0, S(MRP.Space.SM), 0, S(MRP.Space.SM))

	local catBox = vgui.Create("MRPComboBox", filters)
	catBox:Dock(LEFT)
	catBox:SetWide(S(LIST_W * 0.5 - MRP.Space.XS * 0.5))

	local sortBox = vgui.Create("MRPComboBox", filters)
	sortBox:Dock(FILL)
	sortBox:DockMargin(S(MRP.Space.XS), 0, 0, 0)

	for i, s in ipairs(SORTS) do sortBox:AddChoice(s.label, i, i == 1) end

	local count = vgui.Create("MRPLabel", list)
	count:Dock(TOP)
	count:SetRole("Caption")
	count:SetColor(MRP.Color.TextMuted)
	count:SetTall(S(22))
	count:DockMargin(0, 0, 0, S(MRP.Space.XS))

	list.Scroll = vgui.Create("MRPScrollPanel", list)
	list.Scroll:Dock(FILL)

	local empty = vgui.Create("MRPEmptyState", center)
	empty:Dock(FILL)
	empty:SetIcon("search")
	empty:SetTitle("Aucun véhicule")
	empty:SetDescription("Rien ne correspond à la recherche, ou rien n'est encore en vente.")
	empty:SetVisible(false)

	 
	local head = titleBlock(center)

	 
	 
	 
	local paintRow = vgui.Create("Panel", center)
	paintRow:Dock(BOTTOM)
	paintRow:SetTall(S(84))
	paintRow:DockMargin(0, S(MRP.Space.MD), 0, 0)

	paintRow.PerformLayout = function(self)
		local h = 0

		for _, child in ipairs(self:GetChildren()) do
			if child:IsVisible() then
				local _, top, _, bottom = child:GetDockMargin()
				h = h + child:GetTall() + top + bottom
			end
		end

		if math.abs(self:GetTall() - h) > 1 then
			self:SetTall(h)
			self:InvalidateParent()
		end
	end

	local paintName = vgui.Create("MRPLabel", paintRow)
	paintName:Dock(TOP)
	paintName:SetRole("Small")
	paintName:SetColor(MRP.Color.TextSoft)
	paintName:SetTall(S(26))

	local swatches = vgui.Create("MRPConcessionSwatches", paintRow)
	swatches:Dock(TOP)

	local picker = vgui.Create("MRPConcessionPicker", paintRow)
	picker:Dock(TOP)
	picker:DockMargin(0, S(MRP.Space.SM), 0, 0)
	picker:SetVisible(false)

	local viewer = stage(center, frame)

	 
	 
	 
	 
	local sideTitle = vgui.Create("MRPSectionTitle", side)
	sideTitle:Dock(TOP)
	sideTitle:SetText("Fiche technique")

	local buy = vgui.Create("MRPButton", side)
	buy:Dock(BOTTOM)
	buy:SetButtonSize("lg")
	buy:SetIcon("wallet")

	local note = vgui.Create("MRPLabel", side)
	note:Dock(BOTTOM)
	note:SetRole("Caption")
	note:SetWrap(true)
	note:SetAutoHeight(true)
	note:SetColor(MRP.Color.Warning)
	note:DockMargin(0, 0, 0, S(MRP.Space.SM))

	local price = vgui.Create("Panel", side)
	price:Dock(BOTTOM)
	price:SetTall(S(64))
	price:DockMargin(0, S(MRP.Space.SM), 0, 0)
	price.m_text, price.m_extra = "", nil
	price.Paint = function(self, w, h)
		MRP.Draw.Box(0, 0, w, S(MRP.Stroke.Hair), MRP.Color.Border)

		local labelY = self.m_extra and h * 0.38 or h * 0.5
		MRP.Draw.Text("Prix", MRP.Font.Small, 0, labelY, MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		if self.m_extra then
			MRP.Draw.Text(self.m_extra, MRP.Font.Caption, 0, h * 0.72, MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end

		MRP.Draw.Text(self.m_text, MRP.Font.MoneyLarge, w, h * 0.5, MRP.Color.Text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	local body = vgui.Create("MRPScrollPanel", side)
	body:Dock(FILL)
	body:DockMargin(0, S(MRP.Space.XS), 0, 0)

	local gauges = {}

	for _, def in ipairs(C.Gauges) do
		local g = body:Add("MRPConcessionGauge")
		g:Dock(TOP)
		g:DockMargin(0, S(MRP.Space.SM), 0, 0)
		gauges[def.key] = g
	end

	local divider = body:Add("MRPDivider")
	divider:Dock(TOP)
	divider:DockMargin(0, S(MRP.Space.MD), 0, S(MRP.Space.SM))

	local facts = body:Add("MRPConcessionFacts")
	facts:Dock(TOP)

	local function customAllowed()
		return MRP.Settings.Get("mrp_concession", "custom_paint") ~= false
	end

	local function surcharge()
		return math.max(0, math.floor(tonumber(MRP.Settings.Get("mrp_concession", "custom_paint_price")) or 0))
	end

	 
	local lastCustom = MRP.Hex(cookie.GetString("mrp_concession_custom", "C0AC84"))

	 
	local focus = C.Cat and C.Cat.focus
	local state = { selected = isstring(focus) and { class = focus } or nil, paint = 1, sort = 1, category = nil, query = "" }

	local updateBuy

	local function showPaint()
		local paint = C.Paint(state.paint) or C.Paint(1)

		viewer:SetPaint(paint.col)
		paintName:SetText("Couleur : " .. paint.name)

		if updateBuy then updateBuy() end
	end

	swatches:SetCustom(customAllowed(), C.IsCustomPaint(state.paint) and (C.Paint(state.paint) or {}).col or nil)

	picker:SetColor(lastCustom)

	picker.OnChange = function(_, col)
		state.paint = C.CustomPaint(col.r, col.g, col.b)
		swatches:SetCustom(customAllowed(), col)
		cookie.Set("mrp_concession_custom", string.sub(C.Hex(col.r, col.g, col.b), 2))
		showPaint()
	end

	local function showVehicle(v)
		state.selected = v

		for _, row in ipairs(list.Scroll:GetCanvas():GetChildren()) do
			if row.SetSelected then row:SetSelected(row.m_item == v) end
		end

		head.m_kicker = v.category or ""
		head.m_title = v.name

		viewer:SetVehicle(v.view, v.class)
		showPaint()

		local spec = v.spec or {}
		local r = state.ranges or {}

		for _, def in ipairs(C.Gauges) do
			gauges[def.key]:Set(def.label, C.FormatGauge(def, spec[def.key]),
				fraction(def, spec[def.key], r[def.key]))
		end

		facts:SetItems({
			{ "Type", C.TypeLabels[v.vtype] or "-" },
			{ "Transmission", spec.drive },
			{ "Boîte", spec.gears and (spec.gears .. " rapports") or nil },
			{ "Places", spec.seats and tostring(spec.seats) or nil },
			{ "Masse", spec.mass and (MRP.Number(spec.mass) .. " kg") or nil },
			{ "Réservoir", spec.fuel and (spec.fuel .. " L") or nil },
			{ "Niveau exigé", (v.level or 0) > 1 and (tostring(v.level) .. (isGold(v) and " (aucun pour un Ultra)" or "")) or nil },
		})
		body:InvalidateLayout()

		updateBuy()

		local warn = ""
		if C.License == false and (v.vtype == 1 or v.vtype == 2) then
			warn = "Sans permis, vous ne pourrez pas conduire ce véhicule."
		end

		note:SetText(warn)
		note:SetVisible(warn ~= "")
	end

	 
	 
	updateBuy = function()
		local v = state.selected
		if not v then return end

		local gold = isGold(v)
		 
		local goldPrice = gold and goldOf(v) or nil
		 
		local extra = (not gold and C.IsCustomPaint(state.paint)) and surcharge() or 0
		local total = v.price + extra
		local level = myLevel()

		price.m_text = gold and priceText(v) or MRP.Money(total)
		price.m_extra = extra > 0 and ("dont " .. MRP.Money(extra) .. " de peinture")
			or (gold and not goldPrice and "Retiré de la vente pour le moment")
			or (gold and onPromo(v) and "Véhicule de prestige, en promotion")
			or (gold and "Véhicule de prestige, payé en Gold") or nil

		local owned = ownedClass(v.class)

		buy.m_obtenir = nil
		buy:MRPTooltip(nil)
		buy:SetIcon(gold and "gold" or "wallet")

		if owned then
			buy:SetLabel("Déjà dans votre garage")
			buy:SetEnabled(false)
		 
		elseif garageFull(gold) then
			buy:SetLabel("Garage plein (" .. C.Limit.n .. "/" .. C.Limit.max .. ")")
			buy:SetEnabled(false)
			buy:MRPTooltip("Vendez un véhicule au garage pour en acheter un autre.")
		 
		elseif C.Cat and C.Cat.allowed == false then
			buy:SetLabel("Réservé : " .. tostring(C.Cat.jobs or "un métier"))
			buy:SetEnabled(false)
		 
		elseif gold and not goldPrice then
			buy:SetLabel("Hors vente")
			buy:SetEnabled(false)
		 
		elseif level and (v.level or 0) > level and not (gold and MRP.HasUltraAccess(LocalPlayer())) then
			buy:SetLabel("Niveau " .. v.level .. " requis")
			buy:SetEnabled(false)
		elseif gold then
			local enough = goldEnough(goldPrice)

			 
			local obtenir = enough == false and MRP_Gold.PeutObtenir and MRP_Gold.PeutObtenir()

			buy.m_obtenir = obtenir and goldPrice or nil
			buy:SetLabel(obtenir and "Obtenir du Gold" or (enough == false and "Gold insuffisant" or "Acheter en Gold"))
			buy:SetEnabled(obtenir or enough ~= false)
		elseif money() + math.max(0, istable(MRP_Bank) and tonumber(MRP_Bank.MyBalance) or 0) < total then    
			buy:SetLabel("Fonds insuffisants")
			buy:SetEnabled(false)
		else
			buy:SetLabel("Acheter")
			buy:SetEnabled(true)
		end
	end

	






	local function refill()
		local all = catalog()

		local q = string.lower(string.Trim(state.query or ""))
		local items = {}

		for _, v in ipairs(all) do
			local okCat = not state.category or v.category == state.category
			local okQ = q == "" or string.find(string.lower(v.name), q, 1, true)
				or string.find(string.lower(v.category or ""), q, 1, true)

			if okCat and okQ then items[#items + 1] = v end
		end

		table.sort(items, SORTS[state.sort].fn)

		 
		 
		local keep

		for _, v in ipairs(items) do
			if state.selected and v.class == state.selected.class then keep = v end
		end

		keep = keep or items[1]

		rowsFor(list, items, keep, function(row, v)
			if focus and v == keep then
				 
				focus = nil
				timer.Simple(0, function()
					if IsValid(row) and IsValid(list.Scroll) then list.Scroll:ScrollToChild(row) end
				end)
			end

			row:SetLabel(v.name)
			row:SetMeta(priceText(v))

			if ownedClass(v.class) then
				row:SetMetaColor(MRP.Color.Success)
			elseif isGold(v) then
				row:SetMetaColor(MRP.Color.Accent)
			end

			row.DoClick = function()
				surface.PlaySound("ui/buttonclick.wav")
				showVehicle(v)
			end
		end)

		count:SetText(#items == #all and (#all .. (#all > 1 and " véhicules en vente" or " véhicule en vente"))
			or (#items .. " sur " .. #all .. " véhicules"))

		local has = keep ~= nil

		empty:SetVisible(not has)
		head:SetVisible(has)
		center.Stage:SetVisible(has)
		paintRow:SetVisible(has)
		side:SetVisible(has)

		if has then showVehicle(keep) end
	end

	local function refresh()
		local all = catalog()

		 
		if not customAllowed() and C.IsCustomPaint(state.paint) then
			state.paint = 1
			swatches.m_selected = C.PaintSlot(1)
			picker:SetVisible(false)
		end

		swatches:SetCustom(customAllowed(), swatches.m_customCol)
		state.ranges = ranges(all)

		 
		local cats, seen = {}, {}
		for _, v in ipairs(all) do
			if v.category and not seen[v.category] then
				seen[v.category] = true
				cats[#cats + 1] = v.category
			end
		end
		table.sort(cats)

		 
		if state.category and not seen[state.category] then state.category = nil end

		catBox:Clear()
		catBox:AddChoice("Toutes catégories", false, not state.category)
		for _, c in ipairs(cats) do catBox:AddChoice(c, c, c == state.category) end

		refill()
	end

	search.OnSearch = function(_, text)
		state.query = text or ""
		refill()
	end

	catBox.OnSelect = function(_, _, data)
		state.category = data or nil
		refill()
	end

	sortBox.OnSelect = function(_, _, data)
		state.sort = data or 1
		refill()
	end

	swatches.OnPick = function(_, i, custom)
		if custom then
			 
			picker:SetVisible(not picker:IsVisible() or not C.IsCustomPaint(state.paint))
			paintRow:InvalidateLayout()

			local col = picker:GetColor()
			state.paint = C.CustomPaint(col.r, col.g, col.b)
			swatches:SetCustom(true, col)
		else
			picker:SetVisible(false)
			paintRow:InvalidateLayout()
			state.paint = C.Paints[i] and C.Paints[i].index or 1
		end

		showPaint()
	end

	buy.DoClick = function()
		local v = state.selected
		if not v then return end

		if buy.m_obtenir then
			return MRP_Gold.Obtenir("concession", MRP_Gold.ManqueLocal(buy.m_obtenir))
		end

		local paint = C.Paint(state.paint) or C.Paint(1)
		local gold = isGold(v)
		local goldPrice = gold and goldOf(v) or nil
		 
		if gold and not goldPrice then return end

		local total = gold and MRP_Gold.Format(goldPrice) or MRP.Money(v.price + (paint.custom and surcharge() or 0))

		MRP.Confirm("Acheter " .. v.name,
			("%s, couleur %s, pour %s%s. Il ira dans votre garage."):format(v.name,
				paint.custom and ("personnalisée " .. paint.hex) or string.lower(paint.name), total,
				gold and " (coffre d'abord, sinon poche)" or ""),
			function()
				net.Start("mrp_concession.Buy")
					MRP.Net.WriteString(v.class, 64)
					 
					net.WriteUInt(state.paint, 32)
				net.SendToServer()
			end)
	end

	page.Refresh = refresh

	refresh()
end

 
 
 

local function statusOf(row)
	if not row.known then return "Indisponible", MRP.Color.TextMuted end
	if row.out then return "Dehors", MRP.Color.Info end
	if (row.wait or 0) > 0 then return "Réparation", MRP.Color.Warning end
	if (row.held or 0) > 0 then return "Immobilisé", MRP.Color.Warning end

	return "Au garage", MRP.Color.Success
end

local function buildGarage(page, frame, goCatalog)
	local list, center, side = columns(page)

	list.Scroll = vgui.Create("MRPScrollPanel", list)
	list.Scroll:Dock(FILL)

	local empty = vgui.Create("MRPEmptyState", page)
	empty:Dock(FILL)
	empty:SetIcon("key")
	empty:SetTitle("Votre garage est vide")

	 
	if goCatalog then
		empty:SetDescription("Les véhicules achetés ici sont rangés dans votre garage. "
			.. "Vous les sortez, les rangez et les revendez auprès du concessionnaire.")
		empty:SetAction("Voir le catalogue", goCatalog, "search")
	else
		empty:SetDescription("Les véhicules achetés chez le concessionnaire sont rangés ici. "
			.. "Vous les sortez, les rangez et les revendez auprès du garage.")
	end

	local head = titleBlock(center)

	local viewer = stage(center, frame)

	local sideTitle = vgui.Create("MRPSectionTitle", side)
	sideTitle:Dock(TOP)
	sideTitle:SetText("Votre véhicule")

	local facts = {}

	for _, key in ipairs({ "status", "paint", "price", "bought" }) do
		local f = vgui.Create("MRPConcessionFact", side)
		f:Dock(TOP)
		f:DockMargin(0, S(MRP.Space.XS), 0, 0)
		facts[key] = f
	end

	 
	 
	local sell = vgui.Create("MRPButton", side)
	sell:Dock(BOTTOM)
	sell:DockMargin(0, S(MRP.Space.SM), 0, 0)
	sell:SetVariant("ghost")
	sell:SetIcon("money")
	sell:SetLabel("Vendre")

	local action = vgui.Create("MRPButton", side)
	action:Dock(BOTTOM)
	action:SetButtonSize("lg")

	local hint = vgui.Create("MRPLabel", side)
	hint:Dock(BOTTOM)
	hint:SetRole("Caption")
	hint:SetWrap(true)
	hint:SetAutoHeight(true)
	hint:SetColor(MRP.Color.TextMuted)
	hint:DockMargin(0, 0, 0, S(MRP.Space.SM))

	local state = { selected = nil }

	local function show(row)
		state.selected = row

		for _, r in ipairs(list.Scroll:GetCanvas():GetChildren()) do
			if r.SetSelected then r:SetSelected(r.m_item == row) end
		end

		local v

		for _, item in ipairs(allVehicles()) do
			if item.class == row.class then v = item end
		end

		head.m_kicker = v and v.category or ""
		head.m_title = row.name

		 
		 
		viewer:SetVehicle(v and v.view or nil, row.class)

		local paint = C.Paint(row.paint) or C.Paint(1)
		viewer:SetPaint(paint.col)

		local status = statusOf(row)

		facts.status:Set("État", status .. ((row.wait or 0) > 0 and not row.out and (" (" .. row.wait .. " s)")
			or ((row.held or 0) > 0 and not row.out and (" (" .. math.ceil(row.held / 60) .. " min)") or "")))
		facts.paint:Set("Couleur", paint.name)

		 
		local gift = C.MyGifts and C.MyGifts[row.id]

		if gift then
			facts.price:Set("Origine", "Offert par l'équipe")
			facts.bought:Set("Offert le", os.date("%d/%m/%Y", row.bought))
		else
			facts.price:Set("Payé", (row.gold or 0) > 0 and MRP_Gold and MRP_Gold.Format(row.gold) or MRP.Money(row.price))
			facts.bought:Set("Acheté le", os.date("%d/%m/%Y", row.bought))
		end

		if row.out then
			action:SetVariant("secondary")
			action:SetIcon("box")
			action:SetLabel("Ranger le véhicule")
			action:SetEnabled(true)
			hint:SetText(row.broken and "En panne : il se range d'ici, où qu'il soit. Il ressortira toujours en panne."
				or row.tow and "En panne : un dépanneur est en ville, appelez-le depuis votre téléphone (Urgences)."
				or "Ramenez-le devant le garage pour le ranger.")
		else
			action:SetVariant("primary")
			action:SetIcon("key")
			action:SetLabel("Sortir le véhicule")
			action:SetEnabled(row.known and (row.wait or 0) <= 0 and (row.held or 0) <= 0)
			hint:SetText(not row.known and "Ce modèle n'existe plus sur le serveur."
				or (row.held or 0) > 0 and "Retrouvé chez un receleur : il reste immobilisé au garage quelque temps."
				or "Il vous attendra à la sortie du garage, fermé à clé.")
		end

		 
		 
		 
		local pct = tonumber(MRP.Settings.Get("mrp_concession", "resale_percent"))
		sell:SetVisible(pct == nil or pct > 0)
		side:InvalidateLayout()
		 
		local giftKept = gift and MRP.Settings.Get("mrp_concession", "gift_resale") ~= true

		sell:SetLabel(row.resale and not giftKept and ("Vendre pour " .. MRP.Money(row.resale)) or "Vendre")
		sell:SetEnabled(row.resale ~= nil and not row.out and not giftKept)
		sell:MRPTooltip(giftKept and "Un véhicule offert ne se revend pas."
			or row.out and "Rangez-le d'abord pour le vendre." or row.noResale)
	end

	sell.DoClick = function()
		local row = state.selected
		if not (row and row.resale) or row.out then return end

		MRP.Confirm("Vendre le véhicule",
			("Le concessionnaire reprend %s pour %s. Les pièces de tuning montées partent avec lui.")
				:format(row.name, MRP.Money(row.resale)),
			function()
				net.Start("mrp_concession.Sell")
					net.WriteUInt(row.id, 32)
				net.SendToServer()
			end, { confirmLabel = "Vendre", variant = "danger" })
	end

	action.DoClick = function()
		local row = state.selected
		if not row then return end

		net.Start(row.out and "mrp_concession.Store" or "mrp_concession.Out")
			net.WriteUInt(row.id, 32)
		net.SendToServer()
	end

	local function refresh()
		local rows = C.Garage
		local keep

		for _, row in ipairs(rows) do
			if state.selected and row.id == state.selected.id then keep = row end
		end

		keep = keep or rows[1]

		rowsFor(list, rows, keep, function(item, row)
			local label, col = statusOf(row)

			item:SetLabel(row.name)
			item:SetMeta(label)
			item:SetMetaColor(col)

			item.DoClick = function()
				surface.PlaySound("ui/buttonclick.wav")
				show(row)
			end
		end)

		local has = keep ~= nil

		empty:SetVisible(not has)
		list:SetVisible(has)
		center:SetVisible(has)
		side:SetVisible(has)

		if has then show(keep) end
	end

	page.Refresh = refresh

	refresh()
end

 
 
 

 
local function subtitleOf(kind)
	if kind == "garage" then
		local limit = limitText()

		return limit and ("Votre garage : " .. limit) or "Sortir, ranger et revendre vos véhicules"
	end

	if C.Cat and C.Cat.jobs then return "Achat réservé : " .. C.Cat.jobs end

	return (C.Cat and C.Cat.garage == false) and "Catalogue et fiches techniques"
		or "Catalogue, fiches techniques et garage"
end

function C.OpenWindow()
	if IsValid(C.Window) then C.Window:Remove() end

	 
	 
	 
	local kind = (C.Cat and C.Cat.kind == "garage") and "garage" or "vente"
	local ids = kind == "garage" and { "garage" }
		or ((C.Cat and C.Cat.garage == false) and { "catalog" } or { "catalog", "garage" })

	local f = vgui.Create("MRPFrame")
	f:SetTitle(C.Cat and C.Cat.title or (kind == "garage" and "Garage" or "Concession automobile"))
	f:SetSubtitle(subtitleOf(kind))
	f.m_kind = kind
	f:SetShowLogo(true)
	 
	 
	 
	f:SetSize(ScrW(), ScrH())
	f:SetRadius(0)
	f:SetDraggable(false)
	f.m_noWorld = true
	f.m_stages = {}

	C.Window = f

	 
	local tabs

	if #ids > 1 then
		tabs = vgui.Create("MRPTabs", f.Body)
		tabs:Dock(TOP)
		tabs:SetTall(S(50))
		tabs:DockMargin(0, 0, 0, S(MRP.Space.LG))
		tabs:AddTab("catalog", "Catalogue", "search")
		tabs:AddTab("garage", "Mon garage", "key")
	end

	local pages = {}

	for _, id in ipairs(ids) do
		local p = vgui.Create("Panel", f.Body)
		p:Dock(FILL)
		p:SetVisible(false)
		pages[id] = p
	end

	local function go(id)
		if not pages[id] then id = ids[1] end

		for key, p in pairs(pages) do p:SetVisible(key == id) end
		if tabs then tabs:SetActiveTab(id, true) end
	end

	if tabs then tabs.OnTabChanged = function(_, id) go(id) end end

	if pages.catalog then buildCatalog(pages.catalog, f) end
	if pages.garage then buildGarage(pages.garage, f, pages.catalog and function() go("catalog") end or nil) end

	 
	 
	if kind == "vente" and MRP.HasAccess(LocalPlayer(), C.PRIV_MANAGE) then
		local manage = vgui.Create("MRPButton", f.Header)
		manage:SetVariant("ghost")
		manage:SetButtonSize("sm")
		manage:SetIcon("edit")
		manage:SetLabel("Gérer le catalogue")
		manage:SizeToLabel()
		manage.PerformLayout = function(self)
			local parent = self:GetParent()
			self:SetPos(parent:GetWide() - self:GetWide() - S(84), (parent:GetTall() - self:GetTall()) * 0.5)
		end
		manage.DoClick = function()
			if C.Cat and C.Cat.id then C.Admin("cat_open", { id = C.Cat.id }) else C.Admin("editor") end
		end
	end

	f.Pages = pages
	f:Open()

	go((#C.Garage > 0 and C.LastTab == "garage" and not (C.Cat and C.Cat.focus)) and "garage" or "catalog")

	f.OnClose = function()
		if tabs then C.LastTab = tabs:GetActiveTab() end
	end
end

 
function C.RefreshWindow()
	local f = C.Window
	if not IsValid(f) or not f.Pages then return end

	if f.m_kind then f:SetSubtitle(subtitleOf(f.m_kind)) end

	for _, p in pairs(f.Pages) do
		if p.Refresh then p:Refresh() end
	end
end









local NO_WORLD = CreateClientConVar("mrp_concession_noworld", "1", true, false,
	"Concession : ne pas dessiner le monde derrière la fenêtre (0 : le dessiner).", 0, 1)

hook.Add("RenderScene", "mrp_concession.Window", function()
	local f = C.Window
	if not (IsValid(f) and f.m_noWorld) or f.m_closing or not NO_WORLD:GetBool() then return end

	local c = MRP.Color.Base
	render.Clear(c.r, c.g, c.b, 255, true, true)

	return true
end)

local function readGarage()
	local data = MRP.Net.ReadTable(65000)
	if not istable(data) then return end

	C.Garage = istable(data.garage) and data.garage or {}
	C.License = data.license
	C.Limit = istable(data.limit) and data.limit or { n = 0, max = 0, gold = true }

	 
	 
	if istable(data.cat) then C.Cat = data.cat end
end

net.Receive("mrp_concession.Open", function()
	readGarage()
	C.OpenWindow()
end)

net.Receive("mrp_concession.Garage", function()
	readGarage()
	C.RefreshWindow()
end)

 
hook.Add("InitPostEntity", "mrp_concession.Catalog", function()
	MRP.Sync.OnChange("mrp_concession.catalog", "mrp_concession", C.RefreshWindow)
end)

if MRP.Sync and MRP.Sync.OnChange then
	MRP.Sync.OnChange("mrp_concession.catalog", "mrp_concession", C.RefreshWindow)
end

 
 
hook.Add("InitPostEntity", "mrp_concession.ShopPrices", function()
	MRP.Sync.OnChange("mrp_shop.prices", "mrp_concession", C.RefreshWindow)
end)

if MRP.Sync and MRP.Sync.OnChange then
	MRP.Sync.OnChange("mrp_shop.prices", "mrp_concession", C.RefreshWindow)
end

