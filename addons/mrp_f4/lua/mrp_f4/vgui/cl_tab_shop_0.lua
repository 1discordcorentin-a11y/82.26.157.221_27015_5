-- oink.industries
-- lua source: addons/mrp_f4/lua/mrp_f4/vgui/cl_tab_shop.lua






















local L = MRP_F4.L

local ALL, FAVS = "__all", "__favs"







MRP_F4.ShopMemory = MRP_F4.ShopMemory or { sections = {}, search = "", scroll = 0 }

local memory = MRP_F4.ShopMemory

 
local M = {
	Head      = 58,
	Search    = 320,
	Detail    = 0.34,
	DetailMin = 380,
	DetailMax = 520,
	Portrait  = 380,   
	PortraitMin = 220,  
	Chip      = 32,
	Footer    = 56,
	DescLines = 8,
}

 
local function priceOf(price)
	local ok = MRP_F4.Wallet() >= price

	return MRP_F4.Money(price), ok and MRP.Color.Money or MRP.Color.Danger, ok
end

 
 
 

local PREVIEW = {}

 
local DEFAULT_YAW = 30
local DRAG_SPEED = 0.6

 
local CAM_DIR = Vector(1, 0.35, 0.45):GetNormalized()
local CAM_FOV = 36

function PREVIEW:Init()
	self.m_entry = nil

	





	self.Model = self:Add("DModelPanel")
	self.Model:SetCursor("sizewe")
	self.Model.m_yaw = DEFAULT_YAW

	self.Model.OnMousePressed = function(panel, code)
		if code ~= MOUSE_LEFT then return end

		panel.m_dragX = gui.MouseX()
		panel:MouseCapture(true)
	end

	self.Model.OnMouseReleased = function(panel, code)
		if code ~= MOUSE_LEFT then return end

		panel.m_dragX = nil
		panel:MouseCapture(false)
	end

	self.Model.LayoutEntity = function(panel, ent)
		if panel.m_dragX then
			 
			if not input.IsMouseDown(MOUSE_LEFT) then
				panel.m_dragX = nil
				panel:MouseCapture(false)
			else
				local x = gui.MouseX()

				panel.m_yaw = (panel.m_yaw + (x - panel.m_dragX) * DRAG_SPEED) % 360
				panel.m_dragX = x
			end
		end

		local ang = Angle(0, panel.m_yaw, 0)
		local offset = Vector(panel.m_center or vector_origin)

		offset:Rotate(ang)

		ent:SetAngles(ang)
		ent:SetPos(-offset)
	end

	 
	self.Weapon = self:Add("MRPWeaponView")
	self.Weapon:SetMouseInputEnabled(true)
	self.Weapon:SetCursor("sizewe")
	self.Weapon.OnMousePressed = self.Model.OnMousePressed
	self.Weapon.OnMouseReleased = self.Model.OnMouseReleased
	self.Weapon.Think = function(panel)
		if not panel.m_dragX then return end

		if not input.IsMouseDown(MOUSE_LEFT) then
			panel.m_dragX = nil
			panel:MouseCapture(false)

			return
		end

		local x = gui.MouseX()

		panel.m_yaw = (panel.m_yaw + (x - panel.m_dragX) * DRAG_SPEED) % 360
		panel.m_dragX = x
	end

	self.Favorite = self:Add("MRPIconButton")
	self.Favorite:SetIcon("star")
	self.Favorite:SetButtonSize(M.Footer)
	self.Favorite:SetFilled(true)
	self.Favorite:SetRadius(MRP.Radius.MD)
	self.Favorite:SetIconHoverColor(MRP.Color.Warning)
	self.Favorite:MRPTooltip(L.Favorites)
	self.Favorite.Refresh = function(panel)
		local id = self.m_entry and MRP_F4.ObjectID(self.m_entry.item)

		panel:SetIconColor(MRP_F4.IsFavorite(id) and MRP.Color.Warning or MRP.Color.TextMuted)
	end
	self.Favorite.DoClick = function(panel)
		if not self.m_entry then return end

		MRP_F4.ToggleFavorite(MRP_F4.ObjectID(self.m_entry.item))
		panel:Refresh()
		self:OnFavoriteChanged()
	end

	self.Buy = self:Add("MRPButton")
	self.Buy:SetVariant("primary")
	self.Buy:SetTall(MRP.S(M.Footer))
	self.Buy.DoClick = function()
		local e = self.m_entry
		if not e then return end

		if e.reason then return MRP.Notify(e.reason, "warning") end
		if MRP_F4.Wallet() < (e.price or 0) then return MRP.Notify(L.CannotAfford, "danger") end

		self.m_section.buy(e.item)
	end

	self:Clear()
end

 
function PREVIEW:OnFavoriteChanged() end

function PREVIEW:Clear()
	self.m_entry = nil
	self.Model:SetVisible(false)
	if IsValid(self.Weapon) then self.Weapon:SetVisible(false) end
	self.Favorite:SetVisible(false)
	self.Buy:SetVisible(false)
end

function PREVIEW:Setup(section, entry, category)
	local item = entry.item

	self.m_section = section
	self.m_entry = entry
	self.m_category = category

	 
	self.Buy.MRPGuide = "f4.buy:" .. tostring(section.id) .. ":"
		.. tostring(item.cmd or item.entity or item.id or item.name)

	 
	 
	 
	local desc = item.description

	if not (isstring(desc) and desc ~= "") and MRP.Boutique and MRP.Boutique.Description then
		desc = MRP.Boutique.Description(item)
	end

	desc = tostring(desc or ""):Trim()
	self.m_desc = desc

	 
	local stats = { MRP_F4.Money(entry.price or 0) }

	if (item.max or 0) > 0 then stats[#stats + 1] = MRP_F4.T("MaxOwned", { max = item.max }) end
	if item.level then stats[#stats + 1] = MRP_F4.T("LevelRequired", { level = string.Comma(item.level) }) end
	if item.amountGiven then stats[#stats + 1] = MRP_F4.T("AmmoGiven", { amount = item.amountGiven }) end
	if item.energy then stats[#stats + 1] = MRP_F4.T("Energy", { energy = item.energy }) end

	self.m_stats = stats

	local weapon = IsValid(self.Weapon) and MRP_F4.WeaponClass and MRP_F4.WeaponClass(item)

	self.Model:SetVisible(not weapon)

	if IsValid(self.Weapon) then self.Weapon:SetVisible(weapon and true or false) end

	if weapon then
		self.Weapon:SetWeapon(weapon)
		self.Weapon.m_yaw = DEFAULT_YAW
	end

	self.Model:SetModel(weapon and "" or MRP_F4.FirstModel(item) or "")

	local ent = self.Model.Entity

	if IsValid(ent) then
		 
		 
		local mins, maxs = ent:GetRenderBounds()
		local radius = (maxs - mins):Length() / 2
		local dist = radius / math.sin(math.rad(CAM_FOV / 2)) * 1.05

		self.Model.m_center = (mins + maxs) / 2
		self.Model.m_yaw = DEFAULT_YAW
		self.Model:SetFOV(CAM_FOV)
		self.Model:SetLookAt(vector_origin)
		self.Model:SetCamPos(CAM_DIR * dist)
	end

	 
	self.Favorite:SetVisible(section.id ~= "food")
	self.Favorite:Refresh()
	self.Buy:SetVisible(true)

	self:InvalidateLayout(true)
end

 
function PREVIEW:Think()
	local e = self.m_entry
	if not e then return end

	if (self.m_next or 0) > CurTime() then return end
	self.m_next = CurTime() + 0.25

	if e.reason then
		self.Buy:SetLabel(e.reason)
		self.Buy:SetEnabled(false)
		return
	end

	local text, _, ok = priceOf(e.price or 0)

	self.Buy:SetLabel(ok and MRP_F4.T("BuyFor", { price = text }) or L.CannotAfford)
	self.Buy:SetEnabled(ok)
end

 
 
function PREVIEW:PerformLayout(w, h)
	local pad = MRP.S(MRP.Space.LG)
	local inner = w - pad * 2
	local fh = MRP.S(M.Footer)
	local fav = self.Favorite:IsVisible()

	self.Favorite:SetPos(pad, h - pad - fh)

	local bx = fav and (pad + fh + MRP.S(MRP.Space.SM)) or pad

	self.Buy:SetPos(bx, h - pad - fh)
	self.Buy:SetSize(w - pad - bx, fh)

	if not self.m_entry then return end

	local limit = h - pad - fh - MRP.S(MRP.Space.LG)
	local chipH = MRP.S(M.Chip)
	local all = self.m_desc ~= "" and MRP.WrapText(self.m_desc, MRP.Font.Body, inner) or {}
	local chips, ch = MRP_F4.Flow(self.m_stats or {}, inner, MRP.Font.Caption, chipH, MRP.S(MRP.Space.XS))
	local textH = MRP.LineHeight("SmallStrong", 1.3) + MRP.LineHeight("H2", 1.2) + MRP.S(MRP.Space.XS)
	local lineH = MRP.LineHeight("Body", 1.45)

	local function total(d, n)
		return pad + d + MRP.S(MRP.Space.SM) + textH + n * lineH + MRP.S(MRP.Space.MD) + ch
	end

	local d = math.min(MRP.S(M.Portrait), inner * 0.85)
	local n = math.min(#all, M.DescLines)

	 
	 
	 
	while d > MRP.S(M.PortraitMin) and total(d, n) > limit do d = d - MRP.S(10) end
	while n > 1 and total(d, n) > limit do n = n - 1 end
	while d > MRP.S(110) and total(d, n) > limit do d = d - MRP.S(10) end
	while n > 0 and total(d, n) > limit do n = n - 1 end

	local y = pad

	 
	self.m_portrait = { x = pad, y = y, w = inner, h = d }
	self.Model:SetPos(pad, y)
	self.Model:SetSize(inner, d)
	if IsValid(self.Weapon) then
		self.Weapon:SetPos(pad, y)
		self.Weapon:SetSize(inner, d)
	end
	y = y + d + MRP.S(MRP.Space.SM)

	self.m_catY = y
	y = y + MRP.LineHeight("SmallStrong", 1.3)
	self.m_nameY = y
	y = y + MRP.LineHeight("H2", 1.2)

	local lines = { unpack(all, 1, n) }

	if n > 0 and n < #all then
		lines[n] = MRP.Truncate(lines[n] .. " ...", MRP.Font.Body, inner)
	end

	self.m_descLines = lines
	self.m_descY = y + MRP.S(MRP.Space.XS)
	y = self.m_descY + n * lineH + MRP.S(MRP.Space.MD)

	local kept = {}

	for _, c in ipairs(chips) do
		if y + c.y + chipH <= limit then kept[#kept + 1] = c end
	end

	self.m_chips = kept
	self.m_chipY = y
end

function PREVIEW:Paint(w, h)
	local r = MRP.S(MRP.Radius.LG)

	MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.Surface)
	MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Hair), MRP.Color.Border)

	local e = self.m_entry

	if not e then
		 
		local pad = MRP.S(MRP.Space.LG)
		local gap = MRP.S(MRP.Space.SM)
		local s = MRP.S(38)
		local cw, ch = w - pad * 2, h - pad * 2

		MRP.Draw.Dashed(pad, pad, cw, ch, MRP.S(MRP.Radius.MD))

		local title = MRP.Upper("Aucun article choisi")
		local text = string.TrimRight(L.PickItem, ".")

		surface.SetFont(MRP.Font.Micro)
		local tw = surface.GetTextSize(title)
		surface.SetFont(MRP.Font.Small)
		tw = math.max(tw, (surface.GetTextSize(text)))

		local room = cw - s - gap * 3
		local gx = pad + math.max(gap, (cw - s - gap - math.min(tw, room)) / 2)
		local tx = gx + s + gap

		MRP.Draw.IconTile("bag", gx, h / 2 - s / 2, s, true)
		MRP.Draw.Text(MRP.Truncate(title, MRP.Font.Micro, room), MRP.Font.Micro, tx, h / 2 - MRP.S(10),
			MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		MRP.Draw.Text(MRP.Truncate(text, MRP.Font.Small, room), MRP.Font.Small, tx, h / 2 + MRP.S(11),
			MRP.Color.TextDisabled, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		return
	end

	local pad = MRP.S(MRP.Space.LG)
	local p = self.m_portrait

	 
	if p then
		MRP.Draw.RoundedBox(p.x, p.y, p.w, p.h, MRP.S(MRP.Radius.MD), MRP.Color.SurfaceHover)
	end

	MRP.Draw.Text(self.m_category or "", MRP.Font.SmallStrong, w / 2, self.m_catY or 0, MRP.Color.Accent,
		TEXT_ALIGN_CENTER)
	MRP.Draw.Text(MRP.Truncate(e.item.name or "", MRP.Font.H2, w - pad * 2), MRP.Font.H2,
		w / 2, self.m_nameY or 0, MRP.Color.Text, TEXT_ALIGN_CENTER)

	local lh = MRP.LineHeight("Body", 1.45)

	for i, line in ipairs(self.m_descLines or {}) do
		MRP.Draw.Text(line, MRP.Font.Body, w / 2, self.m_descY + (i - 1) * lh,
			MRP.Color.TextSoft, TEXT_ALIGN_CENTER)
	end

	MRP_F4.DrawChips(self.m_chips, pad, self.m_chipY or 0, MRP.S(M.Chip), "fill")
end

vgui.Register("MRPF4ItemPreview", PREVIEW, "Panel")

 
 
 

local PANEL = {}

function PANEL:Init()
	self.m_section = nil
	self.m_filter = ALL
	self.m_cards = {}

	 
	self.Detail = self:Add("MRPF4ItemPreview")
	self.Detail:Dock(RIGHT)
	self.Detail:DockMargin(MRP.S(MRP.Space.LG), 0, 0, 0)
	self.Detail.OnFavoriteChanged = function() self:Reload() end

	 
	self.Head = self:Add("Panel")
	self.Head:Dock(TOP)
	self.Head:SetTall(MRP.S(M.Head))

	self.Sections = self.Head:Add("MRPTabs")
	self.Sections:SetTall(MRP.S(48))
	self.Sections.MRPGuide = "f4.sections"
	self.Sections.MRPGuideTabs = "f4.section"    
	self.Sections.OnTabChanged = function(_, id) self:ShowSection(id) end

	self.Search = self.Head:Add("MRPSearch")
	self.Search:SetPlaceholder(L.SearchItem)
	self.Search.OnSearch = function(_, text)
		memory.search = text
		self:Filter(text)
	end

	self.Head.PerformLayout = function(panel, w, h)
		local sw = math.min(MRP.S(M.Search), w * 0.4)

		self.Search:SetSize(sw, MRP.S(48))
		self.Search:SetPos(w - sw, (h - self.Search:GetTall()) / 2)

		self.Sections:SetPos(0, (h - self.Sections:GetTall()) / 2)

		





		local room = math.max(0, w - sw - MRP.S(MRP.Space.LG))

		self.Sections:SetWide(room)

		local n = #self.Sections:VisibleTabs()
		local tx, _, tw = self.Sections:TabGeometry(math.max(n, 1))

		self.Sections:SetWide(n > 0 and math.min(room, tx + tw) or 0)
	end

	 
	self.Chips = self:Add("Panel")
	self.Chips:Dock(TOP)
	self.Chips:SetTall(MRP.S(MRP_F4.ChipHeight))
	self.Chips:DockMargin(0, MRP.S(MRP.Space.SM), 0, MRP.S(MRP.Space.LG))
	self.Chips.PerformLayout = MRP_F4.LayoutChips

	 
	 
	self.List = self:Add("MRPScrollPanel")
	self.List:Dock(FILL)

	self.m_groups = {}
	self.m_cols = 0

	self.Empty = self:Add("MRPEmptyState")
	self.Empty:SetIcon("search")
	self.Empty:SetTitle(L.NoItem)
	self.Empty:SetDescription(L.NoItemDesc)
	self.Empty:SetVisible(false)

	self:BuildSections()
end





function PANEL:BuildSections()
	local first, last

	for _, section in ipairs(MRP_F4.Shop) do
		if #MRP_F4.ItemCategories(section.id) > 0 then
			self.Sections:AddTab(section.id, section.label, section.icon)
			first = first or section.id
			if section.id == memory.section then last = section.id end
		end
	end

	 
	local start = last or first

	if start then
		self.Sections:SetActiveTab(start, true)
		self:ShowSection(start, start == last)
	end
end

 
 
 
function PANEL:ShowSection(id, restore)
	local mem = memory.sections[id] or {}

	self.m_section = id
	self.m_filter = mem.filter or ALL
	self.m_selectedID = mem.selected
	memory.section = id

	self.Search:SetValue(restore and memory.search or "")
	self:Reload()

	if restore then MRP_F4.RestoreScroll(self.List, memory.scroll) end
end

 
function PANEL:Remember()
	if not self.m_section then return end

	memory.sections[self.m_section] = { filter = self.m_filter, selected = self.m_selectedID }
end

function PANEL:Think()
	MRP_F4.StepScroll(self.List)
end

function PANEL:OnRemove()
	memory.scroll = MRP_F4.ScrollOf(self.List)
end

function PANEL:PerformLayout(w, h)
	local dw = math.Clamp(math.floor(w * M.Detail), MRP.S(M.DetailMin), MRP.S(M.DetailMax))

	self.Detail:SetWide(dw)

	local listW = w - dw - MRP.S(MRP.Space.LG)

	self.m_cols = MRP_F4.SectionColumns(self.m_groups, listW, self.m_cols)

	local top = self.Head:GetTall() + self.Chips:GetTall() + MRP.S(MRP.Space.SM + MRP.Space.LG)

	self.Empty:SetPos(0, top)
	self.Empty:SetSize(math.max(0, listW), math.max(0, h - top))
end

 
 
 

 
function PANEL:Groups()
	local section = MRP_F4.ShopSection(self.m_section)
	if not section then return {} end

	if self.m_filter == FAVS then
		local favs = MRP_F4.FavoriteItems(section.id)
		return #favs > 0 and { { name = L.Favorites, members = favs } } or {}
	end

	local out = {}

	for _, cat in ipairs(self.m_categories or {}) do
		if self.m_filter == ALL or self.m_filter == cat.name then
			out[#out + 1] = cat
		end
	end

	return out
end

function PANEL:BuildChips(section)
	self.Chips:Clear()

	local function add(id, label)
		local chip = self.Chips:Add("MRPF4Chip")

		chip:Setup(label, self.m_filter == id)
		chip.DoClick = function()
			if self.m_filter == id then return end

			MRP.Play("Tab")
			self.m_filter = id
			self:Remember()
			self:Reload()
		end
	end

	add(ALL, L.All)

	 
	if #self.m_categories > 1 then
		for _, cat in ipairs(self.m_categories) do add(cat.name, cat.name) end
	end

	if section.id ~= "food" then add(FAVS, L.Favorites) end
end

 
function PANEL:AddCard(grid, entry, category)
	local item = entry.item
	local price = entry.price or 0

	local card = grid:Add("MRPF4Card")

	card:SetCompact(true)
	local weapon = MRP_F4.WeaponClass and MRP_F4.WeaponClass(item)

	if weapon and card.SetWeapon then card:SetWeapon(weapon) else card:SetModel(MRP_F4.FirstModel(item)) end

	card.m_entry, card.m_category = entry, category
	card.m_title = item.name or ""
	card.m_muted = entry.reason ~= nil
	card.m_search = string.lower(item.name or "")

	 
	card.MRPGuide = "f4.item:" .. tostring(self.m_section) .. ":"
		.. tostring(item.cmd or item.entity or item.id or item.name)

	




	card.m_next = 0
	card.Think = function(panel)
		if panel.m_next > CurTime() then return end
		panel.m_next = CurTime() + 0.25

		local text, col = priceOf(price)
		panel.m_line, panel.m_lineColor = text, col
	end
	card:Think()

	card.Badge = function()
		 
		 
		 
		if item.ultra then return L.Ultra, MRP.Brand.Peach end
		if entry.reason then return entry.reason, MRP.Color.Danger end
		if (item.max or 0) > 0 then return MRP_F4.T("MaxOwned", { max = item.max }) end
		return category
	end

	card.DoClick = function() self:Select(card) end

	self.m_cards[#self.m_cards + 1] = card

	return card
end

function PANEL:Reload()
	local section = MRP_F4.ShopSection(self.m_section)
	if not section then return end

	self.m_categories = MRP_F4.ItemCategories(section.id)

	if not MRP_F4.KnownFilter(self.m_filter, self.m_categories, ALL, FAVS) then
		self.m_filter = ALL
	end

	self:BuildChips(section)

	self.List:Clear()
	self.m_cards = {}
	self.m_groups = {}

	for gi, cat in ipairs(self:Groups()) do
		local category = cat.name

		local group = MRP_F4.AddSection(self.List, category, gi == 1, self.m_cols)
		self.m_groups[#self.m_groups + 1] = group

		for _, entry in ipairs(cat.members) do
			group.cards[#group.cards + 1] = self:AddCard(group.grid, entry, category)
		end
	end

	self:Filter(self.Search:GetValue())

	 
	local keep, first

	for _, card in ipairs(self.m_cards) do
		if self.m_selectedID and MRP_F4.ObjectID(card.m_entry.item) == self.m_selectedID then keep = card end
		if not first and card:IsVisible() then first = card end
	end

	local pick = keep or first

	if pick then self:Select(pick) else self.Detail:Clear() end
end

function PANEL:Select(card)
	self.m_selectedID = MRP_F4.ObjectID(card.m_entry.item)
	self:Remember()

	for _, c in ipairs(self.m_cards) do c:SetSelected(c == card) end

	self.Detail:Setup(MRP_F4.ShopSection(self.m_section), card.m_entry, card.m_category)
end

 
 
 

function PANEL:Filter(text)
	local shown = MRP_F4.FilterSections(self.m_groups, text)

	self.List:InvalidateLayout()

	self.Empty:SetVisible(shown == 0)
	self.List:SetVisible(shown > 0)
end

vgui.Register("MRPF4Shop", PANEL, "Panel")

