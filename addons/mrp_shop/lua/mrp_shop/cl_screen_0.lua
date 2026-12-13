-- oink.industries
-- lua source: addons/mrp_shop/lua/mrp_shop/cl_screen.lua

























local Shop = MRP_Shop
local S = function(v) return MRP.S(v) end

local MARGIN = 48
local CARD_MIN = 200

 
local RAIL_W = 232
local INFO_W, INFO_RICH_W = 520, 600
local CART_W = 520

 
 
local DETAIL_W, DETAIL_RICH_W = 0.32, 0.44





local function vif(name, ...)
	local V = MRP.Vif
	local f = V and V[name]
	if f then return f(...) end
end

local function gold()
	return MRP.Color.Rarity and MRP.Color.Rarity[5] or MRP.Color.Accent
end

 
 
 

local function label(parent, text, role, color)
	local l = vgui.Create("MRPLabel", parent)
	l:Dock(TOP)
	l:SetRole(role or "Body")
	l:SetColor(color or MRP.Color.Text)
	l:SetWrap(true)
	l:SetAutoHeight(true)
	l:SetText(text or "")

	return l
end

local function goldText(x, y, amount, font, col, alignY)
	local is = MRP.S(font == MRP.Font.Money and 26 or 18)
	local text = MRP_Gold.Format(amount)

	MRP.Icon("gold", x, y - is / 2, is, MRP.Color.Accent)
	local tw = MRP.Draw.Text(text, font, x + is + MRP.S(MRP.Space.XS), y, col or MRP.Color.Text, TEXT_ALIGN_LEFT, alignY or TEXT_ALIGN_CENTER)

	 
	return is + MRP.S(MRP.Space.XS) + (tonumber(tw) or 0)
end

local function chip(x, y, text, fg, bg)
	local font = MRP.Font.Micro
	surface.SetFont(font)

	local tw, th = surface.GetTextSize(text)
	local w, h = tw + MRP.S(MRP.Space.SM) * 2, th + MRP.S(MRP.Space.XXS) * 2

	MRP.Draw.RoundedBox(x, y, w, h, MRP.S(MRP.Radius.Pill), bg)
	MRP.Draw.Text(text, font, x + w / 2, y + h / 2, fg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	return w, h
end









local function surfaceBox(w, h, tone, edge, radius)
	local r = S(radius or MRP.Radius.XL)

	MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.Surface)
	MRP.Draw.Outline(0, 0, w, h, r, S(MRP.Stroke.Hair), MRP.Color.Border)

	if tone then MRP.Draw.EdgeBar(0, 0, w, h, r, S(MRP.Stroke.Thick), tone, edge or "left") end
end

Shop.SurfaceBox = surfaceBox






local function sectionBar(list, title, count, top, onMore)
	local head = list:Add("Panel")
	head:SetTall(S(top and 44 or 60))

	if onMore then
		local more = vgui.Create("MRPButton", head)
		more:Dock(RIGHT)
		more:SetVariant("ghost")
		more:SetButtonSize("sm")
		more:SetLabel("Tout voir")
		more:SizeToLabel(MRP.Space.MD)
		more:DockMargin(0, S(top and 4 or 20), 0, S(2))
		more.DoClick = function() MRP.Play("Click") onMore() end
	else
		head:SetMouseInputEnabled(false)
	end

	head.Paint = function(_, w, h)
		local by = h - S(MRP.Space.XS)

		surface.SetFont(MRP.Font.H2)
		local tw = surface.GetTextSize(title)
		MRP.Draw.Text(title, MRP.Font.H2, 0, by, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)

		if count then
			local n = tonumber(count)
			local text = n and (n > 1 and ("%d articles"):format(n) or ("%d article"):format(n)) or tostring(count)

			MRP.Draw.Text(text, MRP.Font.Small, tw + S(MRP.Space.MD), by - S(3), MRP.Color.TextMuted,
				TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		end
	end

	return head
end





local FLOW = {}

function FLOW:Init()
	self.m_gap = S(MRP.Space.SM)
end

function FLOW:Add(class)
	local c = vgui.Create(class, self)
	self:InvalidateLayout()
	return c
end

function FLOW:PerformLayout(w)
	local x, y, line = 0, 0, 0

	 
	for _, c in ipairs(self:GetChildren()) do
		if c:IsVisible() and c.m_full then
			c:SetPos(0, y)
			c:SetWide(w)
			y = y + c:GetTall() + self.m_gap
		end
	end

	




	local row = {}

	local function closeRow()
		local grow
		for _, c in ipairs(row) do if c.m_grow then grow = c break end end

		if grow and x > 0 then
			local extra = w - (x - self.m_gap)
			grow:SetWide(grow.m_natW + extra)

			local past = false
			for _, c in ipairs(row) do
				if past then c:SetPos(c:GetX() + extra, c:GetY()) end
				if c == grow then past = true end
			end
		end

		row = {}
	end

	local order = {}
	for _, c in ipairs(self:GetChildren()) do
		if c:IsVisible() and not c.m_full and c.m_grow then order[#order + 1] = c end
	end
	for _, c in ipairs(self:GetChildren()) do
		if c:IsVisible() and not c.m_full and not c.m_grow then order[#order + 1] = c end
	end

	for _, c in ipairs(order) do
		if c.m_grow then
			c.m_natW = c.m_natW or c:GetWide()
			c:SetWide(c.m_natW)
		end

		local cw, ch = c:GetSize()

		if x > 0 and x + cw > w then
			closeRow()
			x = 0
			y = y + line + self.m_gap
			line = 0
		end

		c:SetPos(x, y)
		row[#row + 1] = c
		x = x + cw + self.m_gap
		line = math.max(line, ch)
	end

	closeRow()

	local tall = y + line
	if self:GetTall() ~= tall then
		self:SetTall(tall)
		self:InvalidateParent()
	end
end

vgui.Register("MRPShopFlow", FLOW, "Panel")

 
 
 

local CARD = {}

function CARD:Init()
	self:SetText("")
	self:SetCursor("hand")
end

function CARD:SetItem(item)
	self.m_item = item

	if IsValid(self.m_view) then self.m_view:Remove() end
	self.m_view = Shop.MakeVisual(self, item, false, self)

	self:InvalidateLayout()
end

function CARD:Metrics(w)
	local pad = MRP.S(MRP.Space.SM)
	local vw = w - pad * 2

	return pad, vw, math.floor(vw * 0.66)
end

function CARD:PerformLayout(w)
	local pad, vw, vh = self:Metrics(w)
	local tall = pad + vh + MRP.S(MRP.Space.MD) + MRP.LineHeight("BodyStrong") + MRP.LineHeight("Small")
		+ MRP.S(MRP.Space.SM) + MRP.S(28) + pad

	if self:GetTall() ~= tall then self:SetTall(tall) end

	if IsValid(self.m_view) then
		self.m_view:SetPos(pad, pad)
		self.m_view:SetSize(vw, vh)
	end
end

function CARD:OnCursorEntered() MRP.Play("Hover") end

function CARD:DoClick()
	MRP.Play("Click")

	 
	if Shop.PickTarget and Shop.PickTarget(self.m_item) then return end

	local screen = IsValid(self.m_screen) and self.m_screen or Shop.Screen
	if IsValid(screen) then screen:ShowItem(self.m_item.k) end
end

function CARD:Selected()
	local screen = IsValid(self.m_screen) and self.m_screen or Shop.Screen
	local it = self.m_item
	if not it then return false end
	if Shop.PickHas and Shop.PickHas(it) then return true end

	return IsValid(screen) and screen.m_detailKey == it.k
end

function CARD:Paint(w, h)
	local it = self.m_item
	if not it then return end

	local pad, vw, vh = self:Metrics(w)
	local hov = MRP.Motion(self, "hover", self:IsHovered() and 1 or 0)
	local r = MRP.S(MRP.Radius.XL)

	 
	 
	local card = vif("CardBegin", self, w, h, { selected = self:Selected(), radius = MRP.Radius.XL })

	if not card then
		MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Mix(MRP.Color.ControlBg, MRP.Color.ControlBgHover, hov))
		MRP.Draw.Outline(0, 0, w, h, r, MRP.S(1), MRP.Mix(MRP.Color.Border, MRP.Color.Accent, hov * 0.8))
	end

	 
	MRP.Draw.RoundedBox(pad, pad, vw, vh, MRP.S(MRP.Radius.LG), MRP.Mix(MRP.Color.Sunken, MRP.Color.Base, hov))

	self:PaintBody(w, h, pad, vw, vh, hov)

	vif("CardEnd", self, card)
end

function CARD:PaintBody(w, h, pad, vw, vh, hov)
	local it = self.m_item
	local x, tw = pad + MRP.S(MRP.Space.XXS), w - pad * 2 - MRP.S(MRP.Space.XXS) * 2
	local y = pad + vh + MRP.S(MRP.Space.MD)

	MRP.Draw.Text(MRP.Truncate(it.n or "", MRP.Font.BodyStrong, tw), MRP.Font.BodyStrong, x, y, MRP.Color.Text)
	y = y + MRP.LineHeight("BodyStrong")
	MRP.Draw.Text(MRP.Truncate(it.u or "", MRP.Font.Small, tw), MRP.Font.Small, x, y, MRP.Color.TextMuted)

	local fy = h - pad - MRP.S(14)
	x = pad + MRP.S(MRP.Space.XXS)
	local why = Shop.LocalWhy(it)
	local x2 = it.x or {}

	if x2.info then
		MRP.Draw.Text(MRP.Truncate(it.w or "", MRP.Font.Small, tw), MRP.Font.Small, x, fy, MRP.Color.Warning,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		return
	elseif x2.from then
		MRP.Draw.Text("dès", MRP.Font.Small, x, fy, MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		surface.SetFont(MRP.Font.Small)
		goldText(x + surface.GetTextSize("dès ") + MRP.S(4), fy, it.p, MRP.Font.BodyStrong, MRP.Color.Text)
	else
		local pw = goldText(x, fy, it.p, MRP.Font.BodyStrong, (why and not it.o) and MRP.Color.TextMuted or MRP.Color.Text)

		 
		local struck = (x2.kind == "pack" and x2.full) or it.pr

		if struck and struck > it.p and not it.o then
			local txt = MRP_Gold.Format(struck)
			local sx = x + (tonumber(pw) or MRP.S(90)) + MRP.S(MRP.Space.SM)
			surface.SetFont(MRP.Font.Small)
			local sw = surface.GetTextSize(txt)

			MRP.Draw.Text(txt, MRP.Font.Small, sx, fy, MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			MRP.Draw.Box(sx, fy, sw, MRP.S(1), MRP.Color.TextMuted)
		end
	end

	 
	local tag, fg, bg

	if it.o and (not (it.x and it.x.opts) or it.x.kind == "car") then
		tag, fg, bg = it.ol or "Possédé", MRP.Color.Success, MRP.Color.SuccessSoft
	elseif it.o then
		tag, fg, bg = "À vous", MRP.Color.Success, MRP.Color.SuccessSoft
	elseif Shop.CartLine(it.k) then
		tag, fg, bg = "Au panier", MRP.Color.Text, MRP.Color.PrimarySoft
	elseif it.w then
		tag, fg, bg = "Réservé", MRP.Color.Warning, MRP.Color.WarningSoft
	end

	if tag then
		local font = MRP.Font.Micro
		surface.SetFont(font)
		local cw = surface.GetTextSize(MRP.Upper(tag)) + MRP.S(MRP.Space.SM) * 2

		chip(w - pad - cw, fy - MRP.S(11), MRP.Upper(tag), fg, bg)
	else
		 
		local is = MRP.S(18)
		MRP.Icon("chevronright", w - pad - is + hov * MRP.S(3), fy - is / 2, is, MRP.Mix(MRP.Color.TextDisabled, MRP.Color.Accent, hov))
	end
end

 
local NEW_SECTIONS = { skins = true, competition = true, packs = false }

 
 
function Shop.Badges(it)
	local out = {}
	local x = it.x or {}
	local gold = MRP.Color.Rarity and MRP.Color.Rarity[5] or MRP.Color.Accent

	if x.kind == "pack" and x.off and x.off > 0 then out[#out + 1] = { ("-%d %%"):format(x.off), MRP.Color.Ink, MRP.Color.Accent } end
	if x.kind == "pack" and x.tag then out[#out + 1] = { x.tag, MRP.Color.Text, MRP.Color.PrimarySoft } end

	 
	if it.tg then out[#out + 1] = { it.tg, MRP.Color.Ink, MRP.Color.Accent } end

	 
	 
	if x.premium then
		if x.kind == "premium" then out[#out + 1] = { "Premium", MRP.Color.Ink, MRP.Color.Accent } end
		if x.ultra and not it.o then out[#out + 1] = { "Ultra", MRP.Color.Ink, gold } end
		if x.provisoire then out[#out + 1] = { "Provisoire", MRP.Color.Warning, MRP.Color.WarningSoft } end
	elseif it.w and string.find(it.w, "Ultra", 1, true) and not it.o then
		out[#out + 1] = { "Exclusif Ultra", MRP.Color.Ink, gold }
	end
	if NEW_SECTIONS[it.s] and not it.o then out[#out + 1] = { "Nouveau", MRP.Color.Text, MRP.Color.SuccessSoft } end
	if Shop.VoucherFor and Shop.VoucherFor(it) then out[#out + 1] = { "Avec un bon", MRP.Color.Ink, MRP.Color.Accent } end

	 
	if it.pr and it.p and it.pr > it.p and not it.o then
		out[#out + 1] = { ("Promo -%d %%"):format(math.floor((1 - it.p / it.pr) * 100 + 0.5)), MRP.Color.Ink, MRP.Color.Accent }
	end

	if Shop.AdminBadges then Shop.AdminBadges(it, out) end

	return out
end

function CARD:PaintOver(w, h)
	local it = self.m_item
	if not it then return end

	local pad = MRP.S(MRP.Space.SM)
	local x, y = pad + MRP.S(MRP.Space.SM), pad + MRP.S(MRP.Space.SM)

	for _, b in ipairs(Shop.Badges(it)) do
		local bw = chip(x, y, MRP.Upper(b[1]), b[2], b[3])
		x = x + bw + MRP.S(MRP.Space.XS)
	end
end

vgui.Register("MRPShopCard", CARD, "DButton")

 
 
 

local OPT = {}

function OPT:Init()
	self:SetText("")
	self:SetCursor("hand")
	self:SetTall(MRP.S(48))
end

 
function OPT:Setup(opt, selected, onClick, note)
	self.m_opt, self.m_sel, self.m_click, self.m_note = opt, selected, onClick, note
end

function OPT:Think()
	if self.m_tile then return end

	local note = self.m_note and self.m_note(self.m_opt)
	local tall = MRP.S(note and 66 or 48)

	self.m_noteText = note
	if self:GetTall() ~= tall then self:SetTall(tall) end
end

function OPT:DoClick()
	if self.m_opt.o or self.m_opt.w then
		MRP.Play("Warning")
		return
	end

	MRP.Play("Select")
	self.m_click(self.m_opt)
end

function OPT:Paint(w, h)
	local o = self.m_opt
	if not o then return end

	local chosen = self.m_sel(o.a)
	local sel = MRP.Motion(self, "sel", chosen and 1 or 0)
	local hov = MRP.Motion(self, "hov", (self:IsHovered() and not o.o) and 1 or 0)
	local r = MRP.S(MRP.Radius.MD)
	local pad = MRP.S(MRP.Space.MD)

	 
	if self.m_tile then
		MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Mix(MRP.Color.ControlBg, MRP.Color.SurfaceHover, math.max(sel, hov)))

		if sel > 0.01 then
			MRP.Draw.Outline(0, 0, w, h, r, MRP.S(2), MRP.Fade(MRP.Color.Text, sel))
		else
			MRP.Draw.Outline(0, 0, w, h, r, MRP.S(1), MRP.Mix(MRP.Color.Border, MRP.Color.BorderStrong, hov))
		end

		return self:PaintBody(w, h, o, sel, pad)
	end

	 
	local card = vif("CardBegin", self, w, h, { selected = chosen, radius = MRP.Radius.MD, spark = false, muted = o.w ~= nil })

	if not card then
		MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Mix(MRP.Color.ControlBg, MRP.Color.ControlBgHover, hov))
		if sel > 0.01 then MRP.Draw.Outline(0, 0, w, h, r, MRP.S(2), MRP.Fade(MRP.Color.Accent, sel)) end
	end

	self:PaintBody(w, h, o, sel, pad)

	vif("CardEnd", self, card)
end

function OPT:PaintBody(w, h, o, sel, pad)
	 
	if self.m_tile then
		local tx = pad
		MRP.Draw.Text(MRP.Truncate(o.n or o.a, MRP.Font.BodyStrong, w - pad * 2), MRP.Font.BodyStrong, tx, h / 2 - MRP.S(10),
			o.w and MRP.Color.TextMuted or MRP.Mix(MRP.Color.TextSoft, MRP.Color.Text, sel), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		local text, col
		if o.origine then text, col = "Compris", MRP.Color.TextMuted
		elseif o.o then text, col = o.ol or "À vous", MRP.Color.Success
		elseif o.s then text, col = ("En stock (%d)"):format(o.s), MRP.Color.Success
		elseif o.w then text, col = "Réservé", MRP.Color.Warning
		else text, col = "+ " .. MRP_Gold.Format(o.p), gold() end

		MRP.Draw.Text(MRP.Truncate(text, MRP.Font.Small, w - pad * 2), MRP.Font.Small, tx, h / 2 + MRP.S(12), col,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		return
	end

	 
	local box = MRP.S(20)
	local bx, by = pad, (h - box) / 2

	if o.o then
		MRP.Icon("check", bx, by, box, MRP.Color.Success)
	else
		MRP.Draw.RoundedBox(bx, by, box, box, MRP.S(MRP.Radius.SM), MRP.Mix(MRP.Color.Surface, MRP.Color.Primary, sel))
		MRP.Draw.Outline(bx, by, box, box, MRP.S(MRP.Radius.SM), MRP.S(1), MRP.Color.BorderStrong)
	end

	local tx = bx + box + MRP.S(MRP.Space.SM)

	local note = self.m_noteText
	local ty = note and (h / 2 - MRP.S(9)) or h / 2

	MRP.Draw.Text(MRP.Truncate(o.n or o.a, MRP.Font.BodyStrong, w - tx - MRP.S(170)), MRP.Font.BodyStrong, tx, ty,
		o.w and MRP.Color.TextMuted or MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	if note then
		MRP.Draw.Text(MRP.Truncate(note, MRP.Font.Small, w - tx - pad), MRP.Font.Small, tx, h / 2 + MRP.S(13),
			MRP.Color.Warning, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	local right = w - pad

	if o.o then
		MRP.Draw.Text(o.ol or "À vous", MRP.Font.SmallStrong, right, ty, MRP.Color.Success, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	elseif o.s then
		MRP.Draw.Text(("En stock (%d), gratuit"):format(o.s), MRP.Font.SmallStrong, right, ty, MRP.Color.Success,
			TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	elseif o.w then
		MRP.Draw.Text("Réservé", MRP.Font.SmallStrong, right, ty, MRP.Color.Warning, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	else
		local text = "+ " .. MRP_Gold.Format(o.p)
		MRP.Draw.Text(text, MRP.Font.SmallStrong, right, ty, MRP.Color.Text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
end

vgui.Register("MRPShopOption", OPT, "DButton")

 
 
 
 
 
 
 
 
 

local RAIL = {}

function RAIL:Init()
	self.m_tabs = {}

	local list = vgui.Create("MRPScrollPanel", self)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.XXS)
	self.List = list

	local foot = vgui.Create("Panel", self)
	foot:Dock(BOTTOM)
	foot:DockPadding(0, S(MRP.Space.SM), 0, 0)
	foot.Paint = function(_, w) MRP.Draw.Box(0, 0, w, S(1), MRP.Color.Border) end
	self.Foot = foot
end

function RAIL:AddTab(id, label, icon)
	local tab = { id = id, label = label, icon = icon }
	self.m_tabs[#self.m_tabs + 1] = tab

	if not self.m_active then self.m_active = id end

	return tab
end

function RAIL:Clear()
	self.m_tabs = {}
	self.m_active = nil
end

function RAIL:GetActiveTab()
	return self.m_active
end

function RAIL:SetActiveTab(id, silent)
	for _, tab in ipairs(self.m_tabs) do
		if tab.id == id then
			local changed = id ~= self.m_active
			self.m_active = id

			if self.m_memory then MRP.Recall.Set("tab." .. self.m_memory, id) end

			self:Rebuild()

			if changed and not silent then self:OnTabChanged(id, tab) end

			return
		end
	end
end

function RAIL:SetMemory(key)
	self.m_memory = key

	local saved = MRP.Recall.Get("tab." .. tostring(key))
	if saved then self:SetActiveTab(saved, true) end

	return self
end

function RAIL:OnTabChanged(id, tab) end

 
function RAIL:OnRayon(id) end

 
function RAIL:AddFoot(def)
	local b = vgui.Create("DButton", self.Foot)
	b:Dock(TOP)
	b:SetTall(S(40))
	b:SetText("")
	b:SetCursor("hand")
	b.DoClick = function() MRP.Play("Click") def.onClick() end
	b.Paint = function(s, w, h)
		local hov = MRP.Motion(s, "hov", s:IsHovered() and 1 or 0)
		local is = S(20)

		if hov > 0.01 then MRP.Draw.RoundedBox(0, 0, w, h, S(MRP.Radius.MD), MRP.Fade(MRP.Color.HoverWash, hov)) end
		MRP.Icon(def.icon, S(12), (h - is) / 2, is, MRP.Mix(MRP.Color.TextMuted, MRP.Color.Text, hov))
		MRP.Draw.Text(def.label, MRP.Font.BodyStrong, S(12) + is + S(12), h / 2, MRP.Mix(MRP.Color.TextMuted, MRP.Color.Text, hov),
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	self.Foot:SetTall(S(MRP.Space.SM) + #self.Foot:GetChildren() * S(40))
end

 
function RAIL:Rebuild()
	local list = self.List
	if not IsValid(list) then return end

	list:Clear()

	local screen = self.m_screen
	local goldCol = gold()

	for _, tab in ipairs(self.m_tabs) do
		local on = tab.id == self.m_active
		local subs = on and IsValid(screen) and screen:RailRayons(tab.id) or {}
		local open = #subs > 1

		local row = list:Add("DButton")
		row:SetTall(S(40))
		row:SetText("")
		row:SetCursor("hand")
		row.DoClick = function()
			MRP.Play("Click")

			if on then
				 
				self:OnRayon(nil)
			else
				self:SetActiveTab(tab.id)
			end
		end
		row.Paint = function(s, w, h)
			local hov = MRP.Motion(s, "hov", (s:IsHovered() and not on) and 1 or 0)
			local is = S(20)
			local fg = tab.id == "vip" and goldCol or MRP.Mix(MRP.Color.TextSoft, MRP.Color.Text, hov)

			if on then
				MRP.Draw.RoundedBox(0, 0, w, h, S(MRP.Radius.MD), MRP.Color.Text)
				fg = MRP.Color.TextInverse
			elseif hov > 0.01 then
				MRP.Draw.RoundedBox(0, 0, w, h, S(MRP.Radius.MD), MRP.Fade(MRP.Color.HoverWash, hov))
			end

			if tab.icon then MRP.Icon(tab.icon, S(12), (h - is) / 2, is, fg) end

			local tx = S(12) + is + S(12)
			MRP.Draw.Text(MRP.Truncate(tab.label or "", MRP.Font.BodyStrong, w - tx - S(36)), MRP.Font.BodyStrong, tx, h / 2, fg,
				TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

			if open then
				local cs = S(16)
				MRP.Icon("chevrondown", w - S(12) - cs, (h - cs) / 2, cs, fg)
			end
		end

		if open then
			for _, sub in ipairs(subs) do
				local cur = screen:RayonKey() == sub.id

				local r = list:Add("DButton")
				r:SetTall(S(34))
				r:SetText("")
				r:SetCursor("hand")
				r.DoClick = function() MRP.Play("Click") self:OnRayon(sub.id) end
				r.Paint = function(s, w, h)
					local hov = MRP.Motion(s, "hov", s:IsHovered() and 1 or 0)
					local x0 = S(34)

					MRP.Draw.Box(S(22), 0, S(1), h, MRP.Color.BorderStrong)

					if cur or hov > 0.01 then
						MRP.Draw.RoundedBox(x0, 0, w - x0, h, S(MRP.Radius.MD), cur and MRP.Color.HoverWash or MRP.Fade(MRP.Color.HoverWash, hov))
					end

					MRP.Draw.Text(MRP.Truncate(sub.label or "", MRP.Font.Body, w - x0 - S(24)), MRP.Font.Body, x0 + S(12), h / 2,
						(cur or hov > 0.5) and MRP.Color.Text or MRP.Color.TextSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				end
			end
		end
	end
end

vgui.Register("MRPShopRail", RAIL, "Panel")

 
 
 

local SCREEN = {}

function SCREEN:Init()
	self:SetSize(ScrW(), ScrH())
	self:SetPos(0, 0)
	self:MakePopup()
	self:SetKeyboardInputEnabled(true)
	self:DockPadding(S(MARGIN), S(MARGIN * 0.55), S(MARGIN), S(MARGIN * 0.55))

	self.m_view = "grid"
	self.m_open = RealTime()

	if MRP.Overlay then MRP.Overlay.Enter("mrp_shop") end
	MRP.Play("Open")

	self:BuildHeader()

	local body = vgui.Create("Panel", self)
	body:Dock(FILL)
	body:DockMargin(0, S(MRP.Space.LG), 0, 0)
	self.Body = body

	 
	local rail = vgui.Create("MRPShopRail", body)
	rail:Dock(LEFT)
	rail:SetWide(S(RAIL_W))
	rail:DockMargin(0, 0, S(MRP.Space.LG), 0)
	rail.m_screen = self
	rail.OnTabChanged = function()
		self.m_search:SetValue("")
		self.m_rayon, self.m_sub = nil, nil
		self:ShowGrid()
	end
	rail.OnRayon = function(_, id) self:ShowRayon(id) end
	rail:AddFoot({ label = "Mes achats", icon = "clock", onClick = function() self:ShowMine() end })

	if MRP_Classement and MRP_Classement.BuildPanel then
		rail:AddFoot({ label = "Classement", icon = "star", onClick = function() self:ShowRank() end })
	end

	self.Tabs = rail
	self.Rail = rail

	





	local detail = vgui.Create("Panel", body)
	detail:Dock(RIGHT)
	detail:SetWide(0)
	detail:SetVisible(false)
	detail.Paint = function(d, w, h) if not d.m_full then surfaceBox(w, h) end end
	self.DetailView = detail

	local main = vgui.Create("Panel", body)
	main:Dock(FILL)
	self.Main = main

	self:BuildResultBar(main)

	 
	local grid = vgui.Create("Panel", main)
	grid:Dock(FILL)
	self.GridView = grid

	self.m_sort = 1

	local tools = vgui.Create("Panel", grid)
	tools:Dock(TOP)
	tools:SetTall(S(52))
	tools:DockMargin(0, 0, 0, S(MRP.Space.MD))
	self.Tools = tools

	local list = vgui.Create("MRPScrollPanel", grid)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.XS)
	self.List = list

	local mine = vgui.Create("Panel", main)
	mine:Dock(FILL)
	mine:SetVisible(false)
	self.MineView = mine

	local rank = vgui.Create("Panel", main)
	rank:Dock(FILL)
	rank:SetVisible(false)
	self.RankView = rank

	 
	local cart = vgui.Create("Panel", self)
	cart:SetVisible(false)
	cart:DockPadding(S(MRP.Space.LG), S(MRP.Space.LG), S(MRP.Space.LG), S(MRP.Space.LG))
	cart.Paint = function(_, w, h)
		local r = S(MRP.Radius.XL)
		MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.Elevated)
		MRP.Draw.Outline(0, 0, w, h, r, S(1), MRP.Color.BorderStrong)
	end
	 
	cart.PaintOver = function()
		DisableClipping(true)
			MRP.Draw.Spark(0, 0)
		DisableClipping(false)
	end
	self.CartView = cart

	hook.Add("MRP_Shop.Catalog", self, function() self:OnCatalog() end)
	hook.Add("MRP_Shop.CartChanged", self, function() self:OnCartChanged() end)
	hook.Add("MRP_Shop.Result", self, function() if self:CartOpen() then self:ShowCart() end end)
	hook.Add("MRP_Weapons.SkinsChanged", self, function() if self.m_detailKey then self:RefreshDetailFoot() end end)
	hook.Add("MRP_Shop.Vouchers", self, function()
		if self.m_detailKey then self:RefreshDetailFoot() end
		if self.m_view == "grid" then self:FillGrid() end
	end)

	if MRP.Sync and MRP.Sync.OnChange then
		MRP.Sync.OnChange(Shop.SyncKey, "mrp_shop.screen", function()
			if IsValid(self) then self:OnCatalog() end
		end)
	end

	self:FillTabs()
	self:FillGrid()
end

 
 
 
 
 
function SCREEN:OpenDetail(rich, full)
	if self.m_view ~= "grid" then self:SetView("grid") end
	self:CloseCart()

	local d = self.DetailView
	local was = d:IsVisible()

	 
	if self.m_editorOpen then
		self.m_editorOpen = nil
		if Shop.PickStop then Shop.PickStop() end
	end

	d:Clear()
	d.m_full = full == true
	d:SetVisible(true)

	local root = d

	if full then
		self.Rail:SetVisible(false)
		self.Main:SetVisible(false)

		 
		 
		 
		d:Dock(FILL)
		d:DockMargin(0, 0, 0, 0)
		d:DockPadding(0, 0, 0, 0)

		local info = vgui.Create("Panel", d)
		info:Dock(RIGHT)
		info:SetWide(S(rich and INFO_RICH_W or INFO_W))
		info:DockMargin(S(MRP.Space.LG), 0, 0, 0)
		info:DockPadding(S(MRP.Space.XL), S(MRP.Space.XL), S(MRP.Space.XL), S(MRP.Space.XL))
		info.Paint = function(_, w, h)
			MRP.Draw.Box(0, 0, w, h, MRP.Color.Surface)
			MRP.Draw.Box(0, 0, S(1), h, MRP.Color.Border)
		end

		 
		local stage = vgui.Create("Panel", d)
		stage:Dock(FILL)
		info.m_stageHost = stage

		root = info
	else
		self.Rail:SetVisible(true)
		self.Main:SetVisible(true)

		d:Dock(RIGHT)
		d:SetWide(math.floor(self:GetWide() * (rich and DETAIL_RICH_W or DETAIL_W)))
		d:DockMargin(S(MRP.Space.LG), 0, 0, 0)
		d:DockPadding(S(MRP.Space.LG), S(MRP.Space.MD), S(MRP.Space.LG), S(MRP.Space.LG))
	end

	self.Body:InvalidateLayout(true)

	 
	 
	if not was then vif("Enter", d, { dy = 18 }) end

	return root
end

function SCREEN:CloseDetail()
	local d = self.DetailView
	self.m_detailKey, self.m_perk = nil, nil

	if self.m_editorOpen then
		self.m_editorOpen = nil
		if Shop.PickStop then Shop.PickStop() end
	end

	self.m_crumb = nil

	if not (IsValid(d) and d:IsVisible()) then return end

	d:Clear()
	d:SetVisible(false)
	d.m_full = nil
	d:Dock(RIGHT)
	d:SetWide(0)
	d:DockMargin(0, 0, 0, 0)

	self.Rail:SetVisible(true)
	self.Main:SetVisible(true)
	self.Body:InvalidateLayout(true)
end

function SCREEN:DetailOpen()
	return IsValid(self.DetailView) and self.DetailView:IsVisible()
end

function SCREEN:OnRemove()
	if MRP.Sync and MRP.Sync.StopListening then MRP.Sync.StopListening(Shop.SyncKey, "mrp_shop.screen") end
	if MRP.Overlay then MRP.Overlay.Leave("mrp_shop") end
	if Shop.Screen == self then Shop.Screen = nil end
end

function SCREEN:Close()
	if self.m_closing then return end
	self.m_closing = true

	MRP.Play("Close")
	self:SetMouseInputEnabled(false)
	self:SetKeyboardInputEnabled(false)

	local back = self.m_fromPause

	self:AlphaTo(0, MRP.Duration.Fast, 0, function()
		if IsValid(self) then self:Remove() end
		if back and MRP_Pause and MRP_Pause.Open then MRP_Pause.Open() end
	end)
end

 
function SCREEN:Back()
	if Shop.PickTarget and Shop.PickStop and Shop.PickStop() then return end
	if self:CartOpen() then return self:CloseCart() end
	if self:DetailOpen() then return self:CloseDetail() end
	if self.m_view ~= "grid" then return self:ShowGrid() end

	self:Close()
end

function SCREEN:OnKeyCodePressed(key)
	if key == KEY_ESCAPE then Shop.Escape() end
end

function SCREEN:Paint(w, h)
	local a = math.Clamp((RealTime() - self.m_open) / MRP.Duration.Base, 0, 1)

	MRP.Draw.Ambient(0, 0, w, h)

	 
	if a < 1 then self:SetAlpha(255 * MRP.Ease.OutCubic(a)) end
end

 
function SCREEN:PaintOver(w)
	if Shop.PaintNotices then Shop.PaintNotices(w) end
end

function SCREEN:Think()
	 
	if gui.IsGameUIVisible() and not self.m_closing then
		self.m_fromPause = false
		self:Close()
	end
end

 

function SCREEN:BuildHeader()
	local head = vgui.Create("Panel", self)
	head:Dock(TOP)
	head:SetTall(S(64))

	local back = vgui.Create("MRPButton", head)
	back:Dock(LEFT)
	back:SetVariant("ghost")
	back:SetIcon("chevronleft")
	back:SetLabel("Retour")
	back:SizeToLabel(MRP.Space.MD)
	back:DockMargin(0, S(10), S(MRP.Space.LG), S(10))
	back.DoClick = function() self:Back() end

	 
	back.Think = function(b)
		local want = self.m_crumb and self.m_crumb[1] ~= "" and self.m_crumb[1] or "Retour"
		if b:GetLabel() == want then return end

		b:SetLabel(want)
		b:SetVariant(self.m_crumb and "secondary" or "ghost")
		b:SizeToLabel(MRP.Space.MD)
		head:InvalidateLayout()
	end

	 
	local title = vgui.Create("Panel", head)
	title:Dock(LEFT)
	title:SetWide(S(300))
	title:SetMouseInputEnabled(false)
	title.Paint = function(t, w, h)
		if self.m_crumb then
			local text = self.m_crumb[2] or ""
			MRP.Draw.Text(text, MRP.Font.Body, 0, h / 2, MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

			surface.SetFont(MRP.Font.Body)
			local need = surface.GetTextSize(text) + S(MRP.Space.SM)
			if need ~= w then t:SetWide(need) head:InvalidateLayout() end
			return
		end

		local size = S(MRP.LogoSize and MRP.LogoSize.Menu or 64)
		local mw = MRP.Logo and MRP.Logo.DrawMark and MRP.Logo.DrawMark(0, (h - size) / 2, size) or 0
		local tx = mw > 0 and mw + S(MRP.Space.MD) or 0

		MRP.Draw.Text("Boutique", MRP.Font.H1, tx, h / 2, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		 
		surface.SetFont(MRP.Font.H1)
		local need = tx + surface.GetTextSize("Boutique") + S(MRP.Space.SM)
		if need ~= w then t:SetWide(need) head:InvalidateLayout() end
	end

	local close = vgui.Create("MRPIconButton", head)
	close:Dock(RIGHT)
	close:SetWide(S(48))
	close:DockMargin(S(MRP.Space.XS), S(8), 0, S(8))
	close:SetIcon("close")
	close.DoClick = function()
		self.m_fromPause = false
		self:Close()
	end

	 
	local more = vgui.Create("MRPIconButton", head)
	more:Dock(RIGHT)
	more:SetWide(S(48))
	more:DockMargin(S(MRP.Space.SM), S(8), 0, S(8))
	more:SetIcon("menu")
	more:MRPTooltip("Outils de la boutique")
	more:SetVisible(false)
	more.DoClick = function(b)
		local x, y = b:LocalToScreen(0, b:GetTall() + S(MRP.Space.XS))
		MRP.Menu(self:MenuItems(), x - S(180), y)
	end

	local cart = vgui.Create("MRPButton", head)
	cart:Dock(RIGHT)
	cart:SetVariant("secondary")
	cart:SetIcon("bag")
	cart:SetLabel("Panier")
	cart:SizeToLabel(MRP.Space.LG)
	cart:DockMargin(S(MRP.Space.MD), S(8), 0, S(8))
	cart.DoClick = function()
		if self:CartOpen() then self:CloseCart() else self:ShowCart() end
	end

	 
	 
	cart.PaintOver = function(b, w)
		local n = #Shop.Cart
		if n == 0 then return end

		if b.m_n ~= n then b.m_n, b.m_at = n, RealTime() end

		local t = math.Clamp((RealTime() - (b.m_at or 0)) / 0.3, 0, 1)
		local pop = 1 + 0.35 * math.sin(t * math.pi) * (1 - t)
		local d = S(22) * pop
		local cx, cy = w - S(6), S(6)

		DisableClipping(true)
			MRP.Draw.Circle(cx, cy, d / 2, MRP.Color.Primary)
			MRP.Draw.Text(tostring(n), MRP.Font.Micro, cx, cy, MRP.Color.TextOnBrand, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		DisableClipping(false)
	end
	self.CartButton = cart

	




	local admin = vgui.Create("MRPButton", head)
	admin:Dock(RIGHT)
	admin:DockMargin(S(MRP.Space.MD), S(10), 0, S(10))
	admin:SetVariant("outline")
	admin:SetButtonSize("sm")
	admin:SetIcon("edit")
	admin:SetLabel("Mode admin")
	admin:SizeToLabel(MRP.Space.MD)
	admin:SetVisible(false)
	admin:MRPTooltip("Cliquer pour revenir à la boutique des joueurs")
	admin.DoClick = function()
		Shop.AdminMode = false
		MRP.Play("Click")
		self:OnCatalog()
	end

	head.Think = function()
		local staff = Shop.IsAdmin and Shop.IsAdmin() or false
		local on = Shop.AdminMode == true and staff

		if admin:IsVisible() ~= on or more:IsVisible() ~= staff then
			admin:SetVisible(on)
			more:SetVisible(staff)
			head:InvalidateLayout()
		end
	end

	 
	if MRP_Gold.BoutonPlus then
		local slot = vgui.Create("Panel", head)
		slot:Dock(RIGHT)
		slot:SetWide(S(44))
		slot.Paint = function() end

		local plus = MRP_Gold.BoutonPlus(slot, "solde_boutique", 36)

		if plus then
			slot.PerformLayout = function(_, w, h) plus:SetPos(w - plus:GetWide(), (h - plus:GetTall()) / 2) end
		else
			slot:Remove()
		end
	end

	 
	local wallet = vgui.Create("Panel", head)
	wallet:Dock(RIGHT)
	wallet:SetWide(S(300))
	wallet:SetMouseInputEnabled(false)
	wallet.Paint = function(_, w, h)
		local coffre, poche = Shop.Balance()

		if not coffre then
			return MRP.Draw.Text("Solde indisponible", MRP.Font.Small, w, h / 2, MRP.Color.TextMuted,
				TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end

		local parts = { { "Coffre", coffre }, { "Poche", poche } }
		local pad = S(MRP.Space.MD)
		local widths, total = {}, pad * 2 + S(1) + pad * 2

		for i, part in ipairs(parts) do
			surface.SetFont(MRP.Font.BodyStrong)
			local vw = surface.GetTextSize(MRP_Gold.Format(part[2])) + S(26)
			surface.SetFont(MRP.Font.Label)
			widths[i] = math.max(vw, surface.GetTextSize(MRP.Upper(part[1])))
			total = total + widths[i]
		end

		 
		if total ~= w then wallet:SetWide(total) head:InvalidateLayout() end

		local bh = h - S(12)
		local x = w - total

		MRP.Draw.RoundedBox(x, S(6), total, bh, S(MRP.Radius.LG), MRP.Color.Surface)
		MRP.Draw.Outline(x, S(6), total, bh, S(MRP.Radius.LG), S(1), MRP.Color.Border)

		x = x + pad

		for i, part in ipairs(parts) do
			MRP.Draw.Text(MRP.Upper(part[1]), MRP.Font.Label, x, S(14), MRP.Color.TextMuted)
			goldText(x, h - S(22), part[2], MRP.Font.BodyStrong, MRP.Color.Text)
			x = x + widths[i] + pad

			if i == 1 then
				MRP.Draw.Box(x, S(16), S(1), h - S(32), MRP.Color.Border)
				x = x + S(1) + pad
			end
		end
	end

	 
	local mid = vgui.Create("Panel", head)
	mid:Dock(FILL)

	local search = vgui.Create("MRPSearch", mid)
	search:SetPlaceholder("Chercher un article")
	search.OnSearch = function() self:FillGrid() end
	self.m_search = search

	mid.PerformLayout = function(_, w, h)
		local sw = math.min(S(520), w - S(MRP.Space.MD) * 2)
		local sh = math.min(S(44), h)
		search:SetSize(math.max(sw, 0), sh)
		search:SetPos(math.floor((w - search:GetWide()) / 2), math.floor((h - sh) / 2))
	end

	self:OnCartChanged()
end

 
function SCREEN:MenuItems()
	local items = {}

	if Shop.IsAdmin and Shop.IsAdmin() then
		items[#items + 1] = {
			label = Shop.AdminMode and "Quitter le mode admin" or "Mode admin", icon = "edit",
			onClick = function()
				Shop.AdminMode = not Shop.AdminMode
				self:OnCatalog()
			end,
		}
		items[#items + 1] = { label = "Journal des prix", icon = "clock",
			onClick = function() if Shop.OpenPriceLog then Shop.OpenPriceLog() end end }

		if Shop.AdminMenu then Shop.AdminMenu(self, items) end
	end

	return items
end

function SCREEN:OnCartChanged()
	if self.m_detailKey then self:RefreshDetailFoot() end
	if self:CartOpen() then self:ShowCart() end
end

 

function SCREEN:BuildResultBar(parent)
	local bar = vgui.Create("Panel", parent)
	bar:Dock(TOP)
	bar:SetTall(0)
	bar:SetMouseInputEnabled(false)

	bar.Think = function(b)
		local res = Shop.Result
		local on = res and RealTime() - res.t < 7
		local want = on and (MRP.LineHeight("BodyStrong") + S(MRP.Space.SM) * 2) or 0

		b:DockMargin(0, 0, 0, on and S(MRP.Space.MD) or 0)
		if b:GetTall() ~= want then b:SetTall(want) end
	end

	bar.Paint = function(_, w, h)
		local res = Shop.Result
		if not res or h <= 0 then return end

		local good = #res.ko == 0
		local text

		if good then
			text = res.ok == 1 and (res.list[1] and res.list[1].m or "Achat réussi.")
				or ("%d achats réussis. Tout est à vous."):format(res.ok)
		elseif res.ok > 0 then
			text = ("%d achat(s) réussi(s). %s"):format(res.ok, res.ko[1].m or "")
		else
			text = res.ko[1].m or "Achat refusé."
		end

		local pad, is = S(MRP.Space.MD), S(20)

		MRP.Draw.RoundedBox(0, 0, w, h, S(MRP.Radius.MD), good and MRP.Color.SuccessSoft or MRP.Color.DangerSoft)
		MRP.Icon(good and "success" or "warning", pad, (h - is) / 2, is, good and MRP.Color.Success or MRP.Color.Danger)
		MRP.Draw.Text(MRP.Truncate(text, MRP.Font.BodyStrong, w - pad * 3 - is), MRP.Font.BodyStrong,
			pad * 2 + is, h / 2, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

 

function SCREEN:SetView(name)
	if name ~= "grid" then
		self:CloseDetail()
		self:CloseCart()
	end

	self.m_view = name
	self.GridView:SetVisible(name == "grid")
	if IsValid(self.MineView) then self.MineView:SetVisible(name == "mine") end
	if IsValid(self.RankView) then self.RankView:SetVisible(name == "rank") end
	self.Main:InvalidateLayout()
end

function SCREEN:FillTabs()
	local keep = self.Tabs:GetActiveTab()
	local cats = Shop.VisibleCats()

	self.Tabs:Clear()

	for _, c in ipairs(cats) do self.Tabs:AddTab(c.id, c.label, c.icon) end

	if not self.m_memory then
		self.m_memory = true
		self.Tabs:SetMemory("mrp_shop.cat")
	elseif keep then
		for _, c in ipairs(cats) do
			if c.id == keep then self.Tabs:SetActiveTab(keep, true) end
		end
	end

	self.Tabs:Rebuild()
end

 
 
function SCREEN:RailRayons(cat)
	if cat == "vip" or cat == Shop.STAR then return {} end

	local out = {}
	for _, g in ipairs(Shop.Groups(cat, "")) do
		local sec = Shop.SectionById[g.section.id]

		if sec and sec.themes then
			 
			 
			local seen, list = {}, {}

			for _, it in ipairs(g.items) do
				local x = it.x or {}
				if x.group and not seen[x.group] then
					seen[x.group] = true
					list[#list + 1] = { id = g.section.id .. ":" .. x.group, label = x.brand or g.section.label, o = x.border or 99 }
				end
			end

			table.sort(list, function(a, b) return a.o < b.o end)
			for _, e in ipairs(list) do out[#out + 1] = e end
		else
			out[#out + 1] = { id = g.section.id, label = g.section.label }
		end
	end

	return out
end

 
 
function SCREEN:RayonKey()
	if not self.m_rayon then return nil end

	local sec = Shop.SectionById[self.m_rayon]
	if sec and sec.themes and self.m_sub then return self.m_rayon .. ":" .. self.m_sub end

	return self.m_rayon
end

 
 
function SCREEN:ShowRayon(id)
	local rayon, sub = nil, nil
	if id then rayon, sub = id:match("^([%w_]+):(.+)$") end

	self.m_rayon, self.m_sub = rayon or id, sub
	self.m_search:SetValue("")
	self:ShowGrid()
end

 
function SCREEN:Cols()
	local w = IsValid(self.List) and self.List:GetWide() or 0

	 
	if w < S(CARD_MIN) then
		w = self:GetWide() - S(MARGIN) * 2 - S(RAIL_W) - S(MRP.Space.LG) - S(12)
	end

	return (MRP.Columns(w, CARD_MIN, MRP.Space.LG))
end

local function empty(parent, icon, title, text)
	local e = parent:Add("MRPEmptyState")
	e:SetIcon(icon)
	e:SetTitle(title)
	e:SetDescription(text)
	e:SetTall(S(320))

	return e
end

 
 
function SCREEN:ShowCat(cat)
	if not IsValid(self.Tabs) then return false end

	for _, tab in ipairs(self.Tabs.m_tabs or {}) do
		if tab.id == cat then
			if self.Tabs:GetActiveTab() == cat then
				self.Tabs:SetActiveTab(cat, true)
				self.m_search:SetValue("")
				self.m_rayon, self.m_sub = nil, nil
				self:ShowGrid()
			else
				self.Tabs:SetActiveTab(cat)
			end

			return true
		end
	end

	return false
end

 
 
function SCREEN:FilterGroups(groups)
	local out = {}

	for _, g in ipairs(groups) do
		if self.m_rayon and g.section.id ~= self.m_rayon then
			 
		elseif g.section.id == "vip" then
			out[#out + 1] = g
		else
			 
			local sec = Shop.SectionById[g.section.id]
			local theme = sec and sec.themes and self.m_rayon == g.section.id and self.m_sub or nil

			local items = {}
			for _, it in ipairs(g.items) do
				if not theme or (it.x and it.x.group) == theme then items[#items + 1] = it end
			end

			local mode = self.m_sort or 1
			if mode == 2 then
				table.sort(items, function(a, b) return (a.p or 0) < (b.p or 0) end)
			elseif mode == 3 then
				table.sort(items, function(a, b) return (a.p or 0) > (b.p or 0) end)
			elseif mode == 4 then
				table.sort(items, function(a, b) return MRP.Fold(a.n or "") < MRP.Fold(b.n or "") end)
			end

			if #items > 0 then out[#out + 1] = { section = g.section, items = items } end
		end
	end

	return out
end

local function isVIP()
	return MRP.HasUltraAccess(LocalPlayer())
end

 
function SCREEN:VoucherStrip(list)
	local v = Shop.Vouchers or {}
	local parts = {}

	if (v.skin or 0) > 0 then parts[#parts + 1] = (v.skin > 1 and ("%d skins d'armes au choix"):format(v.skin) or "un skin d'arme au choix") end
	if (v.half or 0) > 0 then parts[#parts + 1] = (v.half > 1 and ("%d articles à 0,5 G au choix"):format(v.half) or "un article à 0,5 G au choix") end
	if #parts == 0 then return end

	local strip = list:Add("Panel")
	strip:SetTall(S(70))
	strip:SetMouseInputEnabled(false)
	strip:DockMargin(0, 0, 0, S(MRP.Space.MD))
	strip.Paint = function(_, w, h)
		local pad = S(MRP.Space.LG)

		surfaceBox(w, h, MRP.Color.Primary)
		local is = S(28)
		MRP.Icon("star", pad, (h - is) / 2, is, MRP.Color.Accent)
		MRP.Draw.Text("Offert : " .. table.concat(parts, " et "), MRP.Font.BodyStrong, pad + is + S(MRP.Space.MD), h / 2 - S(10),
			MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		MRP.Draw.Text("Ouvrez l'article de votre choix (pastille « Avec un bon ») et prenez-le avec votre bon.", MRP.Font.Small,
			pad + is + S(MRP.Space.MD), h / 2 + S(12), MRP.Color.TextSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

 
function SCREEN:GoUltra()
	if self.m_view ~= "grid" then self:SetView("grid") end
	self.m_search:SetValue("")
	self.m_rayon, self.m_sub = nil, nil
	self.Tabs:SetActiveTab("vip", true)
	self:ShowGrid()
end

 
local ULTRA_HERE = {
	armes = "un skin d'arme au choix offert, à vous pour toujours.",
	vehicules = "-20 % sur les pièces Compétition, -25 % au montage, et la nitro qui vous est réservée.",
	immobilier = "8 duplex de prestige, réservés aux Ultra, et un coffre de 100 G chez vous.",
	style = "+25 % d'expérience et la piste Ultra du passe, toute la saison.",
	expression = "+25 % d'expérience et la piste Ultra du passe, toute la saison.",
	braquage = "+20 % de production pour vos imprimantes et un coffre de 100 G à l'abri des braquages.",
	panier = "un skin au choix offert, -20 % sur la Compétition, des duplex réservés et +25 % d'XP.",
}

 
function SCREEN:UltraStrip(list, cat)
	if isVIP() then return end

	local ultra = Shop.ItemByKey("vip:season")
	if not ultra or ultra.o then return end

	local text = ULTRA_HERE[cat] or "le meilleur de ModernlyRP, toute la saison."

	local strip = list:Add("DButton")
	strip:SetText("")
	strip:SetTall(S(84))
	strip:SetCursor("hand")
	strip:DockMargin(0, 0, 0, S(MRP.Space.MD))
	strip.DoClick = function() MRP.Play("Click") self:GoUltra() end
	strip.Paint = function(pnl, w, h)
		local gold = MRP.Color.Rarity and MRP.Color.Rarity[5] or MRP.Color.Accent
		local hov = MRP.Motion(pnl, "hov", pnl:IsHovered() and 1 or 0)
		local pad = S(MRP.Space.LG)

		local card = vif("CardBegin", pnl, w, h, { radius = MRP.Radius.XL })
		if not card then
			MRP.Draw.RoundedBox(0, 0, w, h, S(MRP.Radius.LG), MRP.Mix(MRP.Color.ControlBg, MRP.Color.ControlBgHover, hov))
		end
		MRP.Draw.EdgeBar(0, 0, w, h, S(MRP.Radius.XL), S(MRP.Stroke.Thick), gold, "left")

		local is = S(34)
		MRP.Icon("vip", pad, (h - is) / 2, is, gold)

		local tx = pad + is + S(MRP.Space.MD)
		 
		local wide = w > S(760)
		local tw = w - tx - pad - (wide and S(220) or 0)

		MRP.Draw.Text(MRP.Truncate("Avec l'Ultra : " .. text, MRP.Font.BodyStrong, tw), MRP.Font.BodyStrong, tx, h / 2 - S(11),
			MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		MRP.Draw.Text(MRP.Truncate(("%s la saison, et bien plus : découvrez tout ce qu'il donne"):format(MRP_Gold.Format(ultra.p)),
			MRP.Font.Small, tw), MRP.Font.Small, tx, h / 2 + S(13), MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		if wide then
			MRP.Draw.Text("Découvrir l'Ultra", MRP.Font.BodyStrong, w - pad - S(26), h / 2, MRP.Mix(gold, MRP.Color.Text, hov),
				TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			local cs = S(18)
			MRP.Icon("chevronright", w - pad - cs + hov * S(4), (h - cs) / 2, cs, gold)
		end

		vif("CardEnd", pnl, card)
	end
end






function SCREEN:PromoBanner(list)
	local slides = {}
	local data = Shop.Data
	if not data then return end

	 
	for _, b in ipairs(data.vitrine and data.vitrine.banners or {}) do
		local link = b.link or {}
		local item, go, cta

		if link.t == "item" then
			item = Shop.ItemByKey(link.v)
			if item then
				local k = item.k
				go, cta = function() self:ShowItem(k) end, "Voir"
			end
		elseif link.t == "cat" then
			go, cta = function() self:ShowCat(link.v) end, "Découvrir"
		elseif link.t == "ultra" then
			go, cta = function() self:GoUltra() end, "Découvrir l'Ultra"
		end

		slides[#slides + 1] = {
			kicker = MRP.Upper(b.kicker or "À la une"), title = b.title, text = b.text or "",
			price = item and not item.o and item.p or nil, cta = cta, go = go or function() end,
			item = b.img and { l = { "photo", b.img }, s = "packs" } or item or { l = { "icon", "sparkle" }, s = "packs" },
		}
	end

	local ultra = Shop.ItemByKey("vip:season")
	if ultra and not ultra.o and not isVIP() then
		slides[#slides + 1] = {
			kicker = "ULTRA DE SAISON", title = "Le meilleur de ModernlyRP",
			text = "Un skin d'arme au choix offert, duplex de prestige, Compétition à prix réduit, nitro, +25 % d'XP…",
			price = ultra.p, cta = "Découvrir l'Ultra", gold = true,
			item = { l = { "ultra" }, s = "vip" }, go = function() self:GoUltra() end,
		}
	end

	local best
	for _, it in ipairs(data.items) do
		if it.s == "packs" and not it.o and it.x and it.x.saved and (not best or it.x.saved > best.x.saved) then best = it end
	end
	if best then
		slides[#slides + 1] = {
			kicker = "MEILLEURE AFFAIRE", title = best.n,
			text = ("Économisez %s : %s"):format(MRP_Gold.Format(best.x.saved), best.d or ""),
			price = best.p, cta = "Voir le lot", item = best, go = function() self:ShowItem(best.k) end,
		}
	end

	local newest
	for _, it in ipairs(data.items) do
		if it.s == "skins" and not it.o then newest = it break end
	end
	if newest then
		local n = 0
		for _, it in ipairs(data.items) do if it.s == "skins" then n = n + 1 end end
		slides[#slides + 1] = {
			kicker = "NOUVEAU", title = ("%d skins d'armes"):format(n),
			text = "Habillez vos armes, à vie, sur tout le modèle. L'Ultra vous en offre un au choix.",
			price = newest.p, from = true, cta = "Voir les skins", item = newest,
			go = function() self:ShowItem(newest.k) end,
		}
	end

	if #slides == 0 then return end

	local banner = list:Add("DButton")
	banner:SetText("")
	banner:SetTall(S(280))
	banner:SetCursor("hand")
	banner:DockMargin(0, 0, 0, S(MRP.Space.LG))
	banner.m_i = 1
	banner.m_t = RealTime()

	local views = {}
	for i, sl in ipairs(slides) do
		local v = Shop.MakeVisual(banner, sl.item, false, banner)
		v:SetMouseInputEnabled(false)
		v:SetVisible(i == 1)
		views[i] = v
	end

	banner.PerformLayout = function(pnl, w, h)
		local pad = S(MRP.Space.LG)
		local vw = math.floor(w * 0.38)
		for _, v in ipairs(views) do
			v:SetPos(w - pad - vw, pad)
			v:SetSize(vw, h - pad * 2)
		end
	end

	banner.Think = function(pnl)
		if #slides > 1 and RealTime() - pnl.m_t > 6 and not pnl:IsHovered() then
			pnl.m_i = pnl.m_i % #slides + 1
			pnl.m_t = RealTime()
			for i, v in ipairs(views) do v:SetVisible(i == pnl.m_i) end
		end
	end

	banner.DoClick = function(pnl)
		 
		local mx, my = pnl:CursorPos()
		local w, h = pnl:GetSize()
		local dot = S(10)
		local gap = S(8)
		local x0 = S(MRP.Space.XXL)

		if my > h - S(40) then
			for i = 1, #slides do
				local dx = x0 + (i - 1) * (dot * 2.4 + gap)
				if mx >= dx - gap / 2 and mx <= dx + dot * 2.4 + gap / 2 then
					pnl.m_i, pnl.m_t = i, RealTime()
					for j, v in ipairs(views) do v:SetVisible(j == i) end
					return
				end
			end
		end

		MRP.Play("Click")
		slides[pnl.m_i].go()
	end

	banner.Paint = function(pnl, w, h)
		local sl = slides[pnl.m_i]
		local r = S(MRP.Radius.XL)
		local pad = S(MRP.Space.XXL)
		local ink = sl.gold and MRP.Color.Ink or MRP.Color.Text
		local soft = sl.gold and MRP.Color.Ink or MRP.Color.TextSoft

		 
		local card = vif("CardBegin", pnl, w, h, { radius = MRP.Radius.XL, noBackground = sl.gold })

		if sl.gold then
			MRP.Draw.GradientRounded(0, 0, w, h, r, MRP.Grad.Rarity[5], 45)
		elseif not card then
			MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.Surface)
			MRP.Draw.Outline(0, 0, w, h, r, S(1), MRP.Color.Border)
		end

		 
		local v = views[pnl.m_i]
		if IsValid(v) and not sl.gold then
			local vx, vy = v:GetPos()
			local vw, vh = v:GetSize()
			MRP.Draw.RoundedBox(vx, vy, vw, vh, S(MRP.Radius.LG), MRP.Color.Sunken)
		end

		local tw = w * 0.56
		local y = pad - S(6)

		MRP.Draw.Text(sl.kicker, MRP.Font.Label, pad, y, sl.gold and MRP.Color.Ink or MRP.Color.Accent)
		y = y + MRP.LineHeight("Label") + S(MRP.Space.XS)
		MRP.Draw.Text(MRP.Truncate(sl.title, MRP.Font.Display, tw), MRP.Font.Display, pad, y, ink)
		y = y + MRP.LineHeight("Display", 1.15)

		for _, line in ipairs(MRP.WrapText(sl.text, MRP.Font.BodyLarge, tw)) do
			MRP.Draw.Text(line, MRP.Font.BodyLarge, pad, y, soft)
			y = y + MRP.LineHeight("BodyLarge")
			if y > h - S(110) then break end
		end

		 
		local by = h - pad - S(18)
		local px = pad

		if sl.from then
			MRP.Draw.Text("dès", MRP.Font.BodyStrong, px, by, soft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			surface.SetFont(MRP.Font.BodyStrong)
			px = px + surface.GetTextSize("dès ") + S(4)
		end

		 
		local pw = sl.price and goldText(px, by, sl.price, MRP.Font.MoneyMedium, ink) or -S(MRP.Space.XL)
		local cx = px + pw + S(MRP.Space.XL)

		if sl.cta then
			MRP.Draw.Text(sl.cta, MRP.Font.BodyStrong, cx, by, sl.gold and MRP.Color.Ink or MRP.Color.Accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			surface.SetFont(MRP.Font.BodyStrong)
			local cs = S(18)
			MRP.Icon("chevronright", cx + surface.GetTextSize(sl.cta) + S(6), by - cs / 2, cs, sl.gold and MRP.Color.Ink or MRP.Color.Accent)
		end

		 
		if #slides > 1 then
			local dot, gap = S(10), S(8)
			for i = 1, #slides do
				local dx = pad + (i - 1) * (dot * 2.4 + gap)
				local on = i == pnl.m_i
				MRP.Draw.RoundedBox(dx, h - S(22), on and dot * 2.4 or dot, dot / 2, dot / 4,
					MRP.Alpha(ink, on and 230 or 90))
			end
		end

		vif("CardEnd", pnl, card)
	end
end









local PM_RANK = { premium = 1, ens = 2, brand = 3 }

local function pmRank(it)
	local x = it.x or {}
	return PM_RANK[x.kind == "pack" and x.lot or "premium"] or 4
end

local function brandGroups(items, sorted)
	local launch, byBrand, order = nil, {}, {}

	for _, it in ipairs(items) do
		local x = it.x or {}

		if x.lot == "launch" then
			launch = launch or it
		else
			local key = x.group or "_"
			local b = byBrand[key]

			if not b then
				b = { key = key, name = x.brand or key, order = tonumber(x.border) or 99, items = {} }
				byBrand[key] = b
				order[#order + 1] = b
			end

			b.items[#b.items + 1] = it
		end
	end

	table.sort(order, function(a, b)
		if a.order ~= b.order then return a.order < b.order end
		return a.key < b.key
	end)

	 
	if not sorted then
		for _, b in ipairs(order) do
			table.sort(b.items, function(a, c)
				local ra, rc = pmRank(a), pmRank(c)
				if ra ~= rc then return ra < rc end

				local oa, oc = tonumber((a.x or {}).order) or 0, tonumber((c.x or {}).order) or 0
				if oa ~= oc then return oa < oc end

				return (a.k or "") < (c.k or "")
			end)
		end
	end

	return order, launch
end

 
local function timeLeft(stop)
	local left = math.max(0, math.floor((tonumber(stop) or 0) - os.time()))
	local d, h, m = math.floor(left / 86400), math.floor(left % 86400 / 3600), math.floor(left % 3600 / 60)

	if d > 0 then return ("%d j %d h"):format(d, h) end
	if h > 0 then return ("%d h %d min"):format(h, m) end

	return ("%d min"):format(math.max(m, 1))
end

local function parisDate(t)
	local C = MRP_Char
	if C and C.PremiumFormatDate then return C.PremiumFormatDate(t) end

	return os.date("%d/%m/%Y %H:%M", tonumber(t) or 0)
end







function SCREEN:LaunchBanner(list, it)
	local x = it.x or {}

	local banner = list:Add("DButton")
	banner:SetText("")
	banner:SetTall(S(220))
	banner:SetCursor("hand")
	banner:DockMargin(0, 0, 0, S(MRP.Space.LG))
	banner.DoClick = function() MRP.Play("Click") self:ShowItem(it.k) end

	local view = Shop.MakeVisual(banner, it, false, banner)
	view:SetMouseInputEnabled(false)

	banner.PerformLayout = function(_, w, h)
		local pad = S(MRP.Space.LG)
		local vw = math.floor(w * 0.34)
		view:SetPos(w - pad - vw, pad)
		view:SetSize(vw, h - pad * 2)
	end

	banner.Paint = function(pnl, w, h)
		local r = S(MRP.Radius.XL)
		local pad = S(MRP.Space.XXL)
		local hov = MRP.Motion(pnl, "hov", pnl:IsHovered() and 1 or 0)

		 
		local card = vif("CardBegin", pnl, w, h, { radius = MRP.Radius.XL })
		if not card then
			MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Mix(MRP.Color.Surface, MRP.Color.SurfaceHover, hov))
			MRP.Draw.Outline(0, 0, w, h, r, S(1), MRP.Mix(MRP.Color.Border, MRP.Color.Accent, hov))
		end

		local tw = w * 0.58
		local y = pad - S(8)

		MRP.Draw.Text(MRP.Upper(("Lancement, -%d %%"):format(tonumber(x.off) or 0)), MRP.Font.Label, pad, y, MRP.Color.Accent)
		y = y + MRP.LineHeight("Label") + S(MRP.Space.XS)
		MRP.Draw.Text(MRP.Truncate(it.n or "", MRP.Font.H2, tw), MRP.Font.H2, pad, y, MRP.Color.Text)
		y = y + MRP.LineHeight("H2") + S(MRP.Space.XS)

		local when = x.ends and ("Plus que %s, jusqu'au %s (heure de Paris)"):format(timeLeft(x.ends), parisDate(x.ends)) or ""
		MRP.Draw.Text(MRP.Truncate(when, MRP.Font.Body, tw), MRP.Font.Body, pad, y, MRP.Color.TextSoft)

		local by = h - pad
		if it.o then
			chip(pad, by - S(12), MRP.Upper(it.ol or "Possédé"), MRP.Color.Success, MRP.Color.SuccessSoft)
			vif("CardEnd", pnl, card)
			return
		end

		local pw = goldText(pad, by, it.p, MRP.Font.MoneyMedium, MRP.Color.Text)
		local cx = pad + pw + S(MRP.Space.MD)

		if x.full and x.full > (it.p or 0) then
			local txt = MRP_Gold.Format(x.full)
			surface.SetFont(MRP.Font.Body)
			local sw = surface.GetTextSize(txt)

			MRP.Draw.Text(txt, MRP.Font.Body, cx, by, MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			MRP.Draw.Box(cx, by, sw, S(1), MRP.Color.TextMuted)
			cx = cx + sw + S(MRP.Space.XL)
		end

		MRP.Draw.Text("Voir le pack", MRP.Font.BodyStrong, cx, by, MRP.Color.Accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		surface.SetFont(MRP.Font.BodyStrong)
		local cs = S(18)
		MRP.Icon("chevronright", cx + surface.GetTextSize("Voir le pack") + S(6) + hov * S(4), by - cs / 2, cs, MRP.Color.Accent)
		vif("CardEnd", pnl, card)
	end

	return banner
end

 
local function cardGrid(screen, list, items)
	local grid = list:Add("MRPGrid")
	grid:SetMinColumn(CARD_MIN)
	grid:SetGap(MRP.Space.LG)

	for _, it in ipairs(items) do
		local card = vgui.Create("MRPShopCard", grid)
		card.m_screen = screen
		card:SetItem(it)
	end

	return grid
end

 
function SCREEN:CatLabel(cat)
	for _, tab in ipairs(self.Tabs.m_tabs or {}) do
		if tab.id == cat then return tab.label end
	end

	return ""
end








 
 
 
function SCREEN:SubFilter(list, groups)
	local sec = self.m_rayon and Shop.SectionById[self.m_rayon]
	if not (sec and sec.subLabel) then return end

	local subs, seen = {}, {}

	for _, g in ipairs(groups) do
		if g.section.id == sec.id then
			for _, it in ipairs(g.items) do
				if it.u and it.u ~= "" and not seen[it.u] then
					seen[it.u] = true
					subs[#subs + 1] = it.u
				end
			end
		end
	end

	if #subs < 2 then return end
	table.sort(subs)

	local row = list:Add("Panel")
	row:SetTall(S(48))
	row:DockMargin(0, 0, 0, S(MRP.Space.SM))

	local b = vgui.Create("MRPButton", row)
	b:Dock(LEFT)
	b:SetVariant("secondary")
	b:SetIcon("chevrondown")
	b:SetLabel(("%s : %s"):format(sec.subLabel, self.m_sub or "Tout"))
	b:SizeToLabel(MRP.Space.LG)
	b.DoClick = function(btn)
		local function pick(v)
			return function()
				if not IsValid(self) then return end
				self.m_sub = v
				self:FillGrid()
			end
		end

		local items = { { label = "Tout", icon = self.m_sub == nil and "check" or nil, onClick = pick(nil) } }
		for _, v in ipairs(subs) do
			items[#items + 1] = { label = v, icon = self.m_sub == v and "check" or nil, onClick = pick(v) }
		end

		local x, y = btn:LocalToScreen(0, btn:GetTall() + S(MRP.Space.XS))
		MRP.Menu(items, x, y)
	end
end

function SCREEN:FillTools(cat, groups, text)
	local tools = self.Tools

	 
	 
	for _, c in ipairs(tools:GetChildren()) do c.m_gone = true end
	tools:Clear()
	tools.PerformLayout = nil

	if text == "" and (cat == Shop.STAR or cat == "vip") then
		tools:SetVisible(false)
		return
	end

	tools:SetVisible(true)

	local title = text ~= "" and ("Résultats pour « %s »"):format(text) or self:CatLabel(cat)

	local head = vgui.Create("Panel", tools)
	head:Dock(LEFT)
	head:SetMouseInputEnabled(false)
	surface.SetFont(MRP.Font.H1)
	head:SetWide(math.min(surface.GetTextSize(title), S(640)) + S(MRP.Space.XL))
	head.Paint = function(_, w, h)
		MRP.Draw.Text(MRP.Truncate(title, MRP.Font.H1, w - S(MRP.Space.XL)), MRP.Font.H1, 0, h / 2, MRP.Color.Text,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	 
	local SORTS = { "Pertinence", "Prix croissant", "Prix décroissant", "Nom" }

	local sortB = vgui.Create("MRPButton", tools)
	sortB:Dock(RIGHT)
	sortB:SetVariant(self.m_sort ~= 1 and "secondary" or "ghost")
	sortB:SetButtonSize("sm")
	sortB:SetIcon("filter")
	sortB:SetLabel("Trier : " .. SORTS[self.m_sort or 1])
	sortB:SizeToLabel(MRP.Space.MD)
	sortB:DockMargin(S(MRP.Space.SM), S(5), 0, S(5))
	sortB.DoClick = function()
		MRP.Play("Click")
		self.m_sort = (self.m_sort or 1) % #SORTS + 1
		self:FillGrid()
	end

	 
	 
	local rayons = text == "" and self:RailRayons(cat) or {}

	if #rayons > 1 then
		local tabs = vgui.Create("MRPTabs", tools)
		tabs:Dock(LEFT)
		tabs:DockMargin(0, S(2), 0, S(2))

		local labels = { { "_all", "Tout" } }
		for _, r in ipairs(rayons) do labels[#labels + 1] = { r.id, r.label } end

		surface.SetFont(MRP.Font.BodyStrong)
		local w = S(8)

		for _, l in ipairs(labels) do
			tabs:AddTab(l[1], l[2])
			w = w + surface.GetTextSize(l[2]) + S(MRP.Space.LG) * 2
		end

		tabs:SetWide(w)
		tabs:SetActiveTab(self:RayonKey() or "_all", true)
		tabs.OnTabChanged = function(_, id)
			MRP.Play("Click")
			self:ShowRayon(id ~= "_all" and id or nil)
		end

		 
		tools.PerformLayout = function(t, tw)
			local used = head:GetWide()
			for _, c in ipairs(t:GetChildren()) do
				if c ~= head and c ~= tabs and not c.m_gone and c:IsVisible() then
					local l, _, r = c:GetDockMargin()
					used = used + c:GetWide() + l + r
				end
			end

			local room = math.max(tw - used - S(MRP.Space.MD), S(120))
			if tabs:GetWide() ~= math.min(w, room) then tabs:SetWide(math.min(w, room)) end
		end
	end
end

 
local function groupHead(list, name, count)
	local head = list:Add("Panel")
	head:SetTall(S(46))
	head:SetMouseInputEnabled(false)
	head.Paint = function(_, w, h)
		surface.SetFont(MRP.Font.H3)
		local tw = surface.GetTextSize(name)

		MRP.Draw.Text(name, MRP.Font.H3, 0, h - S(MRP.Space.XS), MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		MRP.Draw.Text(tostring(count), MRP.Font.Small, tw + S(MRP.Space.SM), h - S(MRP.Space.XS) - S(2), MRP.Color.TextMuted,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	end

	return head
end






function SCREEN:HomeRows(list, cols)
	for _, c in ipairs(Shop.VisibleCats()) do
		if c.id ~= Shop.STAR and c.id ~= "vip" then
			local items, total = {}, 0

			for _, g in ipairs(Shop.Groups(c.id, "")) do
				for _, it in ipairs(g.items) do
					total = total + 1
					if #items < cols then items[#items + 1] = it end
				end
			end

			if #items > 0 then
				local id = c.id
				sectionBar(list, c.label, total, false, function() self:ShowCat(id) end)
				cardGrid(self, list, items)
			end
		end
	end
end

function SCREEN:FillGrid()
	local list = self.List
	list:Clear()

	local data = Shop.Data

	if not data then
		self.Tools:SetVisible(false)
		return empty(list, "refresh", "Ouverture de la boutique…", "Les rayons arrivent.")
	end

	if not data.open then
		self.Tools:SetVisible(false)
		return empty(list, "lock", "La boutique est fermée", "Elle rouvre bientôt. Les vendeurs de la ville restent ouverts.")
	end

	local text = self.m_search:GetValue() or ""
	local cat = self.Tabs:GetActiveTab()
	local all = Shop.Groups(cat, text)

	 
	if self.m_rayon then
		local here = false
		for _, g in ipairs(all) do if g.section.id == self.m_rayon then here = true end end

		if not here then self.m_rayon, self.m_sub = nil, nil end
	end

	local groups = self:FilterGroups(all)
	local home = cat == Shop.STAR and text == ""

	self:FillTools(cat, all, text)
	self.Tabs:Rebuild()

	 
	if text == "" and Shop.AdminMode and Shop.AdminPackBar then Shop.AdminPackBar(self, list) end

	 
	if text == "" then self:VoucherStrip(list) end
	if home then self:PromoBanner(list) end
	if text == "" and not home and cat ~= "promo" and cat ~= "vip" then self:UltraStrip(list, cat) end

	if #groups == 0 and not home then
		if text ~= "" then
			return empty(list, "search", "Rien ne correspond", "Essayez un autre mot : un nom, un rayon, « Ultra »…")
		end

		return empty(list, "bag", "Rien à vendre ici", "Cette catégorie n'a pas d'article pour le moment.")
	end

	 
	if text == "" then
		for i, g in ipairs(groups) do
			if g.section.id == "vip" and g.items[1] then
				self:UltraPage(list, g.items[1])
				table.remove(groups, i)
				break
			end
		end
	end

	if text == "" then self:SubFilter(list, groups) end

	local cols = self:Cols()

	 
	local overview = text == "" and not home and not self.m_rayon and #groups > 1

	for gi, g in ipairs(groups) do
		local sec = Shop.SectionById[g.section.id] or g.section
		local first = gi == 1 and #list:GetCanvas():GetChildren() == 0
		local items, more = g.items, nil

		if overview and #items > cols then
			items = {}
			for i = 1, cols do items[i] = g.items[i] end

			local id = g.section.id
			more = function() self:ShowRayon(id) end
		end

		sectionBar(list, g.section.label, #g.items, first, more)

		 
		 
		 
		local grouped = not more and #items > 0
		for _, it in ipairs(items) do if not (it.x and it.x.group) then grouped = false break end end

		if not more and self.m_rayon == sec.id and sec.subLabel then
			 
			 
			local byU, order = {}, {}

			for _, it in ipairs(items) do
				local u = it.u or ""
				if not self.m_sub or self.m_sub == u then
					if not byU[u] then byU[u] = {} order[#order + 1] = u end
					table.insert(byU[u], it)
				end
			end

			for _, u in ipairs(order) do
				groupHead(list, u ~= "" and (sec.subTitle or "%s"):format(u) or g.section.label, #byU[u])
				cardGrid(self, list, byU[u])
			end
		elseif grouped then
			 
			local brands, launch = brandGroups(items, (self.m_sort or 1) ~= 1)

			if launch then self:LaunchBanner(list, launch) end

			for _, b in ipairs(brands) do
				groupHead(list, b.name, #b.items)
				cardGrid(self, list, b.items)
			end
		else
			cardGrid(self, list, items)
		end
	end

	if home then self:HomeRows(list, cols) end
end

function SCREEN:ShowGrid()
	 
	if not self.m_editorOpen then self:CloseDetail() end
	self:SetView("grid")
	self:FillGrid()
end

function SCREEN:OnCatalog()
	local bar = self.List.GetVBar and self.List:GetVBar() or self.List.VBar
	local scroll = bar and bar.GetScroll and bar:GetScroll() or 0

	self:FillTabs()

	local cat = Shop.PendingCat
	Shop.PendingCat = nil

	if cat and self:ShowCat(cat) then return end

	 
	local pending = Shop.PendingKey
	Shop.PendingKey = nil

	if pending and Shop.ItemByKey(pending) then return self:ShowItem(pending) end

	if self.m_view == "grid" then
		self:FillGrid()

		timer.Simple(0, function()
			if IsValid(self) and bar and bar.SetScroll then bar:SetScroll(scroll) end
		end)
	end

	if self:CartOpen() then self:ShowCart() end

	 
	if self.m_perk then
		self:ShowPerk(self.m_perk)
	elseif self.m_detailKey then
		if Shop.ItemByKey(self.m_detailKey) then self:ShowItem(self.m_detailKey, true) else self:CloseDetail() end
	end
end

 

 
 
 
local function perkCard(parent, perk, onClick)
	local c = vgui.Create("Panel", parent)
	c.m_lines = {}

	local more = onClick ~= nil and perk.x ~= nil

	if more then
		c:SetCursor("hand")
		c.OnCursorEntered = function() MRP.Play("Hover") end
		c.OnMousePressed = function(_, code)
			if code ~= MOUSE_LEFT then return end
			MRP.Play("Click")
			onClick()
		end
	end

	local pad = S(MRP.Space.LG)

	local view = Shop.MakeVisual(c, { l = perk.l or { "icon", perk.i or "star" }, s = "vip" }, false, c)
	view:SetMouseInputEnabled(false)

	c.PerformLayout = function(self, w)
		local vh = math.floor((w - pad * 2) * 0.5)

		view:SetPos(pad, pad)
		view:SetSize(w - pad * 2, vh)

		self.m_vh = vh
		self.m_lines = MRP.WrapText(perk.d or "", MRP.Font.Body, w - pad * 2)

		local tall = pad + vh + S(MRP.Space.MD) + MRP.LineHeight("H3") + S(MRP.Space.XS)
			+ #self.m_lines * MRP.LineHeight("Body") + pad
			+ (more and (S(MRP.Space.SM) + MRP.LineHeight("BodyStrong")) or 0)

		if self:GetTall() ~= tall then self:SetTall(tall) end
	end

	c.Paint = function(self, w, h)
		local gold = MRP.Color.Rarity and MRP.Color.Rarity[5] or MRP.Color.Accent
		local hov = MRP.Motion(self, "hov", self:IsHovered() and 1 or 0)
		local vh = self.m_vh or 0

		 
		local screen = self.m_screen
		local open = IsValid(screen) and screen.m_perk ~= nil and screen.m_perk == self.m_index
		local card = vif("CardBegin", self, w, h, { selected = open, radius = MRP.Radius.XL })

		if not card then
			MRP.Draw.RoundedBox(0, 0, w, h, S(MRP.Radius.XL), MRP.Mix(MRP.Color.ControlBg, MRP.Color.ControlBgHover, hov))
			MRP.Draw.Outline(0, 0, w, h, S(MRP.Radius.XL), S(1), MRP.Mix(MRP.Color.Border, gold, hov * 0.8))
		end

		MRP.Draw.RoundedBox(pad, pad, w - pad * 2, vh, S(MRP.Radius.LG), MRP.Mix(MRP.Color.Sunken, MRP.Color.Base, hov))

		local y = pad + vh + S(MRP.Space.MD)
		local is = S(22)

		MRP.Icon(perk.i or "star", pad, y + (MRP.LineHeight("H3") - is) / 2, is, gold)
		MRP.Draw.Text(MRP.Truncate(perk.t or "", MRP.Font.H3, w - pad * 2 - is - S(MRP.Space.SM)), MRP.Font.H3,
			pad + is + S(MRP.Space.SM), y, MRP.Color.Text)
		y = y + MRP.LineHeight("H3") + S(MRP.Space.XS)

		for _, line in ipairs(self.m_lines) do
			MRP.Draw.Text(line, MRP.Font.Body, pad, y, MRP.Color.TextSoft)
			y = y + MRP.LineHeight("Body")
		end

		if more then
			local ty = h - pad - MRP.LineHeight("BodyStrong") / 2
			local col = MRP.Mix(MRP.Color.TextMuted, MRP.Color.Text, hov)
			local cs = S(18)
			local tw = MRP.Draw.Text("Voir le détail", MRP.Font.BodyStrong, pad, ty, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			MRP.Icon("chevronright", pad + (tw or S(120)) + S(MRP.Space.XS) + hov * S(4), ty - cs / 2, cs, col)
		end

		vif("CardEnd", self, card)
	end

	 
	if perk.soon then
		local tag = vgui.Create("Panel", c)
		tag:SetMouseInputEnabled(false)
		tag.PerformLayout = function(t) t:SetPos(pad + S(MRP.Space.SM), pad + S(MRP.Space.SM)) t:SetSize(S(120), S(30)) end
		tag.Paint = function()
			chip(0, 0, "BIENTÔT", MRP.Color.Ink, MRP.Color.Rarity and MRP.Color.Rarity[5] or MRP.Color.Accent)
		end
	end

	return c
end

function SCREEN:UltraPage(list, it)
	local x = it.x or {}
	self.m_ultraKey = it.k
	local weeks = x.weeks or 8
	local owned = it.o

	 
	 
	local hero = list:Add("Panel")
	hero:SetTall(S(340))
	hero:SetMouseInputEnabled(false)

	local shots = {}
	local wanted = { apt = true, dealer = true, skin = true }
	for _, perk in ipairs(x.perks or {}) do
		local kind = istable(perk.l) and perk.l[1]
		if kind and wanted[kind] then
			wanted[kind] = nil
			local look = perk.l
			if kind == "dealer" then look = { "car", perk.l[2] } end
			local v = Shop.MakeVisual(hero, { l = look, s = "vip" }, false, hero)
			v:SetMouseInputEnabled(false)
			shots[#shots + 1] = v
		end
	end

	hero.PerformLayout = function(_, w, h)
		local pad = S(MRP.Space.XL)
		local n = #shots
		if n == 0 then return end

		local area = math.floor(w * 0.42)
		local gap = S(MRP.Space.SM)
		local tw = math.floor((area - gap * (n - 1)) / n)

		for k, v in ipairs(shots) do
			v:SetPos(w - pad - area + (k - 1) * (tw + gap), pad)
			v:SetSize(tw, h - pad * 2)
		end
	end

	hero.Paint = function(_, w, h)
		local r = S(MRP.Radius.XL)
		local pad = S(MRP.Space.XXL)

		MRP.Draw.GradientRounded(0, 0, w, h, r, MRP.Grad.Rarity[5], 45)

		 
		local spad = S(MRP.Space.XL)
		for _, v in ipairs(shots) do
			local vx, vy = v:GetPos()
			local vw, vh = v:GetSize()
			MRP.Draw.RoundedBox(vx - S(4), vy - S(4), vw + S(8), vh + S(8), S(MRP.Radius.LG), MRP.Alpha(MRP.Color.Ink, 40))
		end

		local size = S(96)
		local mw = 0

		if MRP.Logo and MRP.Logo.DrawMark then
			mw = MRP.Logo.DrawMark(pad, pad, size, MRP.Color.Ink) or 0
		end

		local tx = pad + (mw > 0 and mw + S(MRP.Space.XL) or 0)

		MRP.Draw.Text("ULTRA", MRP.Font.Hero, tx, pad - S(10), MRP.Color.Ink)
		MRP.Draw.Text("Le meilleur de ModernlyRP, toute la saison.", MRP.Font.H3, tx,
			pad - S(10) + MRP.LineHeight("Hero", 1.15), MRP.Color.Ink)

		local n = #(x.perks or {})
		if n > 0 then
			MRP.Draw.Text(("%d avantages, dès l'achat"):format(n), MRP.Font.BodyStrong, tx,
				pad - S(10) + MRP.LineHeight("Hero", 1.15) + MRP.LineHeight("H3"), MRP.Color.Ink)
		end

		 
		local by = h - pad

		local seasonLine = owned and ("Vous êtes Ultra" .. (x.left and (", encore " .. x.left) or ""))
			or (x.extend and ("Prolongez dès maintenant : saison %d"):format(x.season or 0))
			or (("Saison %d"):format(x.season or 0) .. (x.left and (", se termine dans " .. x.left) or ""))

		MRP.Draw.Text(seasonLine, MRP.Font.BodyStrong, pad, by, MRP.Color.Ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		MRP.Draw.Text(MRP_Gold.Format(it.p), MRP.Font.MoneyLarge, pad, by - MRP.LineHeight("BodyStrong") - S(MRP.Space.XS),
			MRP.Color.Ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)

		surface.SetFont(MRP.Font.MoneyLarge)
		local pw = surface.GetTextSize(MRP_Gold.Format(it.p))
		MRP.Draw.Text(("par saison (%d semaines)"):format(weeks), MRP.Font.BodyStrong,
			pad + pw + S(MRP.Space.MD), by - MRP.LineHeight("BodyStrong") - S(MRP.Space.XS) - S(8), MRP.Color.Ink,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	end

	 
	local row = list:Add("MRPRow")
	row:SetTall(S(66))
	row:SetAlign("left")
	row:DockMargin(0, S(MRP.Space.MD), 0, S(MRP.Space.SM))

	local why = Shop.LocalWhy(it)
	local line = Shop.CartLine(it.k)

	 
	if Shop.AdminMode then
		local adm = row:Add("MRPButton")
		adm:SetButtonSize("lg")
		adm:SetIcon("edit")
		adm:SetLabel("Régler le prix de l'Ultra")
		adm:SizeToLabel(MRP.Space.XL)
		adm.DoClick = function() self:ShowItem(it.k) end
	end

	if owned then
		local b = row:Add("MRPButton")
		b:SetVariant("secondary")
		b:SetButtonSize("lg")
		b:SetIcon("check")
		b:SetLabel(it.ol or "Vous êtes Ultra")
		b:SizeToLabel(MRP.Space.XL)
		b:SetEnabled(false)
	elseif x.late and not line then
		 
		 
		 
		local now = row:Add("MRPButton")
		now:SetButtonSize("lg")
		now:SetIcon("vip")
		now:SetLabel(("Saison %d, encore %s"):format(x.season or 0, x.left or "quelques jours"))
		now:SizeToLabel(MRP.Space.XL)
		now:SetEnabled(not it.w)
		now.DoClick = function()
			if Shop.CartAdd(it.k, {}) then self:FillGrid() end
		end

		local nxt = row:Add("MRPButton")
		nxt:SetVariant("secondary")
		nxt:SetButtonSize("lg")
		nxt:SetIcon("calendar")
		nxt:SetLabel(("Saison %d, d'avance"):format(x.late.next or 0))
		nxt:SizeToLabel(MRP.Space.XL)
		nxt:SetEnabled(not it.w)
		nxt.DoClick = function()
			if Shop.CartAdd(it.k, { "next" }) then self:FillGrid() end
		end

		if #Shop.Cart > 0 then
			local go = row:Add("MRPButton")
			go:SetVariant("secondary")
			go:SetButtonSize("lg")
			go:SetIcon("bag")
			go:SetLabel(("Voir le panier (%d)"):format(#Shop.Cart))
			go:SizeToLabel(MRP.Space.LG)
			go.DoClick = function() self:ShowCart() end
		end
	else
		local add = row:Add("MRPButton")
		add:SetButtonSize("lg")
		add:SetIcon(line and "check" or "vip")
		local nextChosen = line and line.opts and line.opts[1] == "next" and x.late
		add:SetLabel(line and (nextChosen and ("Saison %d dans le panier"):format(x.late.next or 0) or "Dans le panier")
			or (x.extend and "Prolonger l'Ultra" or "Devenir Ultra"))
		add:SizeToLabel(MRP.Space.XL)
		add:SetEnabled(not line and not it.w)
		add.DoClick = function()
			if Shop.CartAdd(it.k, {}) then self:FillGrid() end
		end

		if line or #Shop.Cart > 0 then
			local go = row:Add("MRPButton")
			go:SetVariant("secondary")
			go:SetButtonSize("lg")
			go:SetIcon("bag")
			go:SetLabel(("Voir le panier (%d)"):format(#Shop.Cart))
			go:SizeToLabel(MRP.Space.LG)
			go.DoClick = function() self:ShowCart() end
		end
	end

	if (why or it.w) and not owned then
		local w = list:Add("MRPLabel")
		w:SetRole("BodyStrong")
		w:SetColor(MRP.Color.Warning)
		w:SetWrap(true)
		w:SetAutoHeight(true)
		w:SetText(it.w or why)
	elseif x.late and not owned then
		 
		local late = x.late
		local got = (late.tiers or 0) > 0
			and (("Payée maintenant, elle vous donne tout de suite %d récompense%s Ultra déjà atteinte%s%s."):format(
				late.tiers, late.tiers > 1 and "s" or "", late.tiers > 1 and "s" or "",
				(late.back or 0) > 0 and (", dont " .. MRP_Gold.Format(late.back) .. " rendus") or ""))
			or "Vous n'avez encore atteint aucune récompense Ultra cette saison."

		local w = list:Add("MRPLabel")
		w:SetRole("BodyStrong")
		w:SetColor(MRP.Color.Warning)
		w:SetWrap(true)
		w:SetAutoHeight(true)
		w:SetText(("La saison %d se termine dans %s : l'Ultra de cette saison s'arrête avec elle. %s "
			.. "Vous pouvez aussi payer la saison %d, qui commence juste après, au même prix."):format(
			x.season or 0, x.left or "quelques jours", got, late.next or 0))
	end

	 
	if (x.worthTotal or 0) > it.p then
		local box = list:Add("Panel")
		box:SetMouseInputEnabled(false)
		box:DockMargin(0, S(MRP.Space.LG), 0, 0)

		local pad = S(MRP.Space.LG)
		local lines = x.worth or {}

		box.PerformLayout = function(self)
			local tall = pad + MRP.LineHeight("H2") + S(MRP.Space.SM) + #lines * (MRP.LineHeight("BodyLarge") + S(MRP.Space.XS)) + pad
			if self:GetTall() ~= tall then self:SetTall(tall) end
		end

		box.Paint = function(_, w, h)
			local gold = MRP.Color.Rarity and MRP.Color.Rarity[5] or MRP.Color.Accent

			surfaceBox(w, h, gold)

			MRP.Draw.Text(("L'Ultra vous offre plus de %s, pour %s"):format(MRP_Gold.Format(x.worthTotal), MRP_Gold.Format(it.p)),
				MRP.Font.H2, pad, pad, MRP.Color.Text)

			local y = pad + MRP.LineHeight("H2") + S(MRP.Space.SM)

			for _, l in ipairs(lines) do
				MRP.Icon("check", pad, y + (MRP.LineHeight("BodyLarge") - S(20)) / 2, S(20), MRP.Color.Success)
				MRP.Draw.Text(l[1], MRP.Font.BodyLarge, pad + S(32), y, MRP.Color.TextSoft)
				goldText(w - pad - S(150), y + MRP.LineHeight("BodyLarge") / 2, l[2], MRP.Font.BodyStrong, gold)
				y = y + MRP.LineHeight("BodyLarge") + S(MRP.Space.XS)
			end
		end
	end

	 
	local perks = x.perks or {}

	if #perks > 0 then
		local head = list:Add("MRPLabel")
		head:SetRole("H2")
		head:SetAutoHeight(true)
		head:SetText("Ce que l'Ultra vous donne")
		head:DockMargin(0, S(MRP.Space.XL), 0, S(MRP.Space.SM))

		local grid = list:Add("MRPGrid")
		grid:SetMinColumn(380)
		grid:SetGap(MRP.Space.MD)

		for i, perk in ipairs(perks) do
			local pc = perkCard(grid, perk, function() self:ShowPerk(i) end)
			pc.m_screen, pc.m_index = self, i
		end
	end

	 
	 
	 
	if istable(x.compare) and #x.compare > 0 then
		local head = list:Add("MRPLabel")
		head:SetRole("H2")
		head:SetAutoHeight(true)
		head:SetText("Gratuit ou Ultra")
		head:DockMargin(0, S(MRP.Space.XL), 0, S(MRP.Space.SM))

		local GROUPS = {
			{ id = "season", title = "Offert tant que l'Ultra est actif", icon = "clock", tone = MRP.Color.Warning },
			{ id = "keep", title = "Payé avec des pièces : gardé pour toujours", icon = "check", tone = MRP.Color.Success },
		}

		 
		 
		local lines = {}

		for gi, g in ipairs(GROUPS) do
			local first = true

			for _, r in ipairs(x.compare) do
				if (r[4] or "season") == g.id then
					if first then lines[#lines + 1] = { group = g, top = gi == 1 } first = false end
					lines[#lines + 1] = { row = r }
				end
			end
		end

		local tbl = list:Add("Panel")
		tbl:SetMouseInputEnabled(false)

		local rowH, groupH = S(52), S(44)
		local tall = rowH

		for _, l in ipairs(lines) do tall = tall + (l.group and groupH or rowH) end

		tbl:SetTall(tall)

		tbl.Paint = function(_, w, h)
			local gold = MRP.Color.Rarity and MRP.Color.Rarity[5] or MRP.Color.Accent
			local pad = S(MRP.Space.LG)
			local c1, c2 = math.floor(w * 0.34), math.floor(w * 0.67)

			surfaceBox(w, h)
			 
			MRP.Draw.ClipEx(0, 0, w, h, S(MRP.Radius.XL), S(MRP.Radius.XL), S(MRP.Radius.XL), S(MRP.Radius.XL), function()
				MRP.Draw.Box(c2 - S(MRP.Space.SM), 0, w - c2 + S(MRP.Space.SM), h, MRP.Alpha(gold, 28))
			end)

			MRP.Draw.Text("GRATUIT", MRP.Font.Label, c1, rowH / 2, MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			MRP.Draw.Text("ULTRA", MRP.Font.Label, c2, rowH / 2, gold, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

			local y = rowH

			local is = S(18)

			for _, l in ipairs(lines) do
				MRP.Draw.Box(pad, y, w - pad * 2, S(1), MRP.Color.Border)

				if l.group then
					local g = l.group
					local cy = y + groupH / 2

					MRP.Icon(g.icon, pad, cy - is / 2, is, g.tone)
					MRP.Draw.Text(MRP.Upper(g.title), MRP.Font.Label, pad + is + S(8), cy, g.tone, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

					y = y + groupH
				else
					local r = l.row
					local cy = y + rowH / 2

					MRP.Draw.Text(MRP.Truncate(r[1] or "", MRP.Font.BodyStrong, c1 - pad * 2), MRP.Font.BodyStrong, pad, cy,
						MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					MRP.Draw.Text(MRP.Truncate(r[2] or "", MRP.Font.Body, c2 - c1 - pad), MRP.Font.Body, c1, cy,
						MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

					MRP.Icon("check", c2, cy - is / 2, is, gold)
					MRP.Draw.Text(MRP.Truncate(r[3] or "", MRP.Font.BodyStrong, w - c2 - pad - is - S(8)), MRP.Font.BodyStrong,
						c2 + is + S(8), cy, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

					y = y + rowH
				end
			end
		end
	end

	 
	if x.keep or x.lose then
		local head = list:Add("MRPLabel")
		head:SetRole("H2")
		head:SetAutoHeight(true)
		head:SetText("Après la saison : ce que vous gardez")
		head:DockMargin(0, S(MRP.Space.XL), 0, S(MRP.Space.XS))

		local sub = list:Add("MRPLabel")
		sub:SetRole("BodyLarge")
		sub:SetColor(MRP.Color.TextSoft)
		sub:SetWrap(true)
		sub:SetAutoHeight(true)
		sub:SetText("Ce que vous payez avec des pièces est à vous pour toujours, même acheté grâce à l'Ultra. "
			.. "Ce que l'Ultra vous offre sans paiement dure tant qu'il dure.")
		sub:DockMargin(0, 0, 0, S(MRP.Space.SM))

		local grid = list:Add("MRPGrid")
		grid:SetMinColumn(460)
		grid:SetGap(MRP.Space.MD)

		for _, col in ipairs({
			{ title = "Payé avec des pièces : gardé", icon = "check", tone = MRP.Color.Success, soft = MRP.Color.SuccessSoft, lines = x.keep or {} },
			{ title = "Offert par l'Ultra : tant qu'il dure", icon = "clock", tone = MRP.Color.Warning, soft = MRP.Color.WarningSoft, lines = x.lose or {} },
		}) do
			local c = vgui.Create("Panel", grid)
			c:SetMouseInputEnabled(false)
			c.m_wrapped = {}

			local pad = S(MRP.Space.LG)

			c.PerformLayout = function(self, w)
				local tall = pad + MRP.LineHeight("H3") + S(MRP.Space.SM)
				self.m_wrapped = {}

				for i, text in ipairs(col.lines) do
					local lines = MRP.WrapText(text, MRP.Font.Body, w - pad * 2 - S(30))
					self.m_wrapped[i] = lines
					tall = tall + #lines * MRP.LineHeight("Body") + S(MRP.Space.XS)
				end

				tall = tall + pad
				if self:GetTall() ~= tall then self:SetTall(tall) end
			end

			c.Paint = function(self, w, h)
				 
				surfaceBox(w, h, col.tone)

				local is = S(22)
				MRP.Icon(col.icon, pad, pad + (MRP.LineHeight("H3") - is) / 2, is, col.tone)
				MRP.Draw.Text(col.title, MRP.Font.H3, pad + is + S(MRP.Space.SM), pad, MRP.Color.Text)

				local y = pad + MRP.LineHeight("H3") + S(MRP.Space.SM)

				for _, lines in ipairs(self.m_wrapped) do
					MRP.Draw.Circle(pad + S(6), y + MRP.LineHeight("Body") / 2, S(3), col.tone)

					for _, line in ipairs(lines) do
						MRP.Draw.Text(line, MRP.Font.Body, pad + S(30), y, MRP.Color.TextSoft)
						y = y + MRP.LineHeight("Body")
					end

					y = y + S(MRP.Space.XS)
				end
			end
		end
	end

	 
	local how = list:Add("MRPLabel")
	how:SetRole("H2")
	how:SetAutoHeight(true)
	how:SetText("Comment ça marche")
	how:DockMargin(0, S(MRP.Space.XL), 0, S(MRP.Space.SM))

	for _, text in ipairs({
		("Une saison dure %d semaines, environ deux mois. Votre Ultra court jusqu'à sa dernière minute."):format(weeks),
		"Il se paie une fois, en Gold, depuis votre coffre. Pas d'abonnement : rien ne se renouvelle tout seul.",
		"Dans les sept derniers jours d'une saison, vous pouvez déjà payer la suivante : votre Ultra ne s'interrompt pas.",
		"La piste Ultra du passe vous rend du Gold au fil des paliers, jusqu'au prix payé.",
	}) do
		local l = list:Add("Panel")
		l:SetMouseInputEnabled(false)
		l.m_lines = {}
		l.PerformLayout = function(self, w)
			self.m_lines = MRP.WrapText(text, MRP.Font.BodyLarge, w - S(40))
			local tall = #self.m_lines * MRP.LineHeight("BodyLarge") + S(MRP.Space.XS)
			if self:GetTall() ~= tall then self:SetTall(tall) end
		end
		l.Paint = function(self)
			local is = S(20)
			MRP.Icon("check", 0, (MRP.LineHeight("BodyLarge") - is) / 2, is, MRP.Color.Success)

			local y = 0
			for _, line in ipairs(self.m_lines) do
				MRP.Draw.Text(line, MRP.Font.BodyLarge, S(40), y, MRP.Color.TextSoft)
				y = y + MRP.LineHeight("BodyLarge")
			end
		end
	end

	local spacer = list:Add("Panel")
	spacer:SetTall(S(MRP.Space.XL))
	spacer:SetMouseInputEnabled(false)
end

 

 
local function detailTop(screen, root, crumbText)
	local top = vgui.Create("Panel", root)
	top:Dock(TOP)
	top:SetTall(S(36))
	top:DockMargin(0, 0, 0, S(MRP.Space.SM))

	local close = vgui.Create("MRPIconButton", top)
	close:Dock(RIGHT)
	close:SetWide(S(36))
	close:SetIcon("close")
	close:MRPTooltip("Fermer la fiche")
	close.DoClick = function() screen:CloseDetail() end

	local crumb = vgui.Create("Panel", top)
	crumb:Dock(FILL)
	crumb:SetMouseInputEnabled(false)
	crumb.Paint = function(_, w, h)
		local text = isfunction(crumbText) and crumbText() or crumbText or ""
		MRP.Draw.Text(MRP.Truncate(MRP.Upper(text), MRP.Font.Label, w), MRP.Font.Label, 0, h / 2,
			MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	return top
end

 
 
 
local function detailStage(root, ratio, cap)
	if IsValid(root.m_stageHost) then
		root.m_stageHost:Clear()
		return root.m_stageHost
	end

	local stage = vgui.Create("Panel", root)
	stage:Dock(TOP)
	stage:DockMargin(0, 0, 0, S(MRP.Space.LG))
	stage.Paint = function(_, w, h)
		MRP.Draw.RoundedBox(0, 0, w, h, S(MRP.Radius.XL), MRP.Color.Sunken)
	end
	stage.PerformLayout = function(st)
		 
		local h = math.floor(math.min(root:GetWide() * ratio, root:GetTall() * (cap or 0.4)))
		if h > 0 and st:GetTall() ~= h then st:SetTall(h) end
	end

	return stage
end

 
 
local function textBlock(parent, text, role, color, icon, iconColor)
	local l = parent:Add("Panel")
	l:SetMouseInputEnabled(false)
	l.m_lines = {}

	local indent = icon and S(36) or 0

	l.PerformLayout = function(self, w)
		self.m_lines = MRP.WrapText(text, MRP.Font[role], w - indent)
		local tall = #self.m_lines * MRP.LineHeight(role) + S(MRP.Space.XS)
		if self:GetTall() ~= tall then self:SetTall(tall) end
	end

	l.Paint = function(self)
		if icon then
			local is = S(20)
			MRP.Icon(icon, 0, (MRP.LineHeight(role) - is) / 2, is, iconColor or MRP.Color.Success)
		end

		local y = 0
		for _, line in ipairs(self.m_lines) do
			MRP.Draw.Text(line, MRP.Font[role], indent, y, color)
			y = y + MRP.LineHeight(role)
		end
	end

	return l
end

local function sectionTitle(parent, text)
	local head = parent:Add("MRPLabel")
	head:SetRole("Label")
	head:SetColor(MRP.Color.TextMuted)
	head:SetText(MRP.Upper(text))
	head:SetAutoHeight(true)
	head:DockMargin(0, S(MRP.Space.LG), 0, S(MRP.Space.XS))

	return head
end

 
local function factsTable(parent, facts)
	local t = parent:Add("Panel")
	t:SetMouseInputEnabled(false)
	t.m_rows = {}

	local pad = S(MRP.Space.MD)

	t.PerformLayout = function(self, w)
		local labelW = math.floor((w - pad * 2) * 0.42)
		local valueW = w - pad * 2 - labelW - S(MRP.Space.MD)
		local tall = 0

		self.m_rows = {}
		self.m_labelW = labelW

		for i, f in ipairs(facts) do
			local lines = MRP.WrapText(tostring(f[2] or ""), MRP.Font.BodyStrong, valueW)
			local h = math.max(1, #lines) * MRP.LineHeight("BodyStrong") + S(MRP.Space.SM) * 2
			self.m_rows[i] = { label = tostring(f[1] or ""), lines = lines, y = tall, h = h }
			tall = tall + h
		end

		if self:GetTall() ~= tall then self:SetTall(tall) end
	end

	t.Paint = function(self, w, h)
		MRP.Draw.RoundedBox(0, 0, w, h, S(MRP.Radius.LG), MRP.Color.ControlBg)

		for i, r in ipairs(self.m_rows) do
			if i > 1 then MRP.Draw.Box(pad, r.y, w - pad * 2, S(1), MRP.Color.Border) end

			local y = r.y + S(MRP.Space.SM)
			MRP.Draw.Text(MRP.Truncate(r.label, MRP.Font.Body, self.m_labelW), MRP.Font.Body, pad, y, MRP.Color.TextMuted)

			for _, line in ipairs(r.lines) do
				MRP.Draw.Text(line, MRP.Font.BodyStrong, w - pad, y, MRP.Color.Text, TEXT_ALIGN_RIGHT)
				y = y + MRP.LineHeight("BodyStrong")
			end
		end
	end

	return t
end

 
 
local function listRow(parent, row, isSelected, onPick)
	local r = parent:Add("Panel")
	r.m_lines = {}

	local pad = S(MRP.Space.MD)
	local pick = row.l ~= nil and onPick ~= nil

	r:SetMouseInputEnabled(pick)

	if pick then
		r:SetCursor("hand")
		r.OnCursorEntered = function() MRP.Play("Hover") end
		r.OnMousePressed = function(_, code)
			if code ~= MOUSE_LEFT then return end
			MRP.Play("Select")
			onPick(row)
		end
	end

	 
	local tile = row.icon and S(40) or 0
	local indent = row.icon and (tile + S(MRP.Space.SM)) or 0

	r.PerformLayout = function(self, w)
		local room = w - pad * 2 - indent - (pick and S(28) or 0)
		self.m_lines = row.s and MRP.WrapText(row.s, MRP.Font.Small, room) or {}
		local tall = math.max(pad + MRP.LineHeight("BodyStrong") + #self.m_lines * MRP.LineHeight("Small") + pad,
			tile + pad * 2)
		if self:GetTall() ~= tall then self:SetTall(tall) end
	end

	r.Paint = function(self, w, h)
		local sel = isSelected(row)

		 
		local card = pick and vif("CardBegin", self, w, h, { selected = sel, radius = MRP.Radius.LG, spark = false })

		if not card then
			MRP.Draw.RoundedBox(0, 0, w, h, S(MRP.Radius.LG), sel and MRP.Color.ControlBgHover or MRP.Color.ControlBg)
			if sel then MRP.Draw.Outline(0, 0, w, h, S(MRP.Radius.LG), S(1), MRP.Color.Accent) end
		end

		if row.icon then MRP.Draw.IconTile(row.icon, pad, (h - tile) / 2, tile, false, row.tint) end

		local x = pad + indent
		local right = w - pad - (pick and S(28) or 0)
		local y = pad

		local pw = 0
		if row.price then
			surface.SetFont(MRP.Font.SmallStrong)
			pw = surface.GetTextSize(row.price) + S(MRP.Space.SM)
			MRP.Draw.Text(row.price, MRP.Font.SmallStrong, right, y + MRP.LineHeight("BodyStrong") / 2,
				row.owned and MRP.Color.Success or MRP.Color.Text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end

		MRP.Draw.Text(MRP.Truncate(row.n or "", MRP.Font.BodyStrong, right - x - pw), MRP.Font.BodyStrong, x, y,
			row.tint or MRP.Color.Text)
		y = y + MRP.LineHeight("BodyStrong")

		for _, line in ipairs(self.m_lines) do
			MRP.Draw.Text(line, MRP.Font.Small, x, y, MRP.Color.TextSoft)
			y = y + MRP.LineHeight("Small")
		end

		if pick then
			local is = S(18)
			MRP.Icon(sel and "eye" or "chevronright", w - pad - is, (h - is) / 2, is, sel and MRP.Color.Accent or MRP.Color.TextMuted)
		end

		vif("CardEnd", self, card)
	end

	return r
end

 
 
 
 
 
function SCREEN:ShowPerk(i)
	local it = Shop.ItemByKey(self.m_ultraKey or "")
	local perk = it and it.x and it.x.perks and it.x.perks[i]
	if not (perk and perk.x) then return self:ShowGrid() end

	local d = perk.x
	local root = self:OpenDetail(true)

	self.m_detailKey = nil
	self.m_perk = i

	detailTop(self, root, "Ultra, ce qu'il vous donne")

	local stage = detailStage(root, 0.5, 0.34)

	local current = perk.l

	local function showVisual(look)
		current = look
		stage:Clear()

		local view = Shop.MakeVisual(stage, { l = look or { "icon", perk.i or "star" }, s = "vip" }, true)
		view:Dock(FILL)
		view:DockMargin(S(MRP.Space.MD), S(MRP.Space.MD), S(MRP.Space.MD), S(MRP.Space.MD))
	end

	showVisual(perk.l)

	 
	local info = vgui.Create("Panel", root)
	info:Dock(FILL)

	local foot = vgui.Create("MRPRow", info)
	foot:Dock(BOTTOM)
	foot:SetTall(S(66))
	foot:SetAlign("left")
	foot:DockMargin(0, S(MRP.Space.MD), 0, 0)

	local scroll = vgui.Create("MRPScrollPanel", info)
	scroll:Dock(FILL)
	scroll:SetItemSpacing(MRP.Space.XS)

	local sub = scroll:Add("Panel")
	sub:SetTall(S(32))
	sub:SetMouseInputEnabled(false)
	sub.Paint = function(_, w, h)
		if perk.soon then
			chip(0, (h - S(24)) / 2, "BIENTÔT", MRP.Color.Ink, MRP.Color.Rarity and MRP.Color.Rarity[5] or MRP.Color.Accent)
			return
		end

		local gold = MRP.Color.Rarity and MRP.Color.Rarity[5] or MRP.Color.Accent
		local is = S(20)
		MRP.Icon(perk.i or "star", 0, (h - is) / 2, is, gold)
		MRP.Draw.Text(MRP.Upper("Avantage Ultra"), MRP.Font.Label, is + S(MRP.Space.SM), h / 2, MRP.Color.TextMuted,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	local name = scroll:Add("MRPLabel")
	name:SetRole("H1")
	name:SetWrap(true)
	name:SetAutoHeight(true)
	name:SetText(perk.t or "")

	local lead = scroll:Add("MRPLabel")
	lead:SetRole("BodyLarge")
	lead:SetColor(MRP.Color.TextSoft)
	lead:SetWrap(true)
	lead:SetAutoHeight(true)
	lead:SetText(d.lead or perk.d or "")
	lead:DockMargin(0, S(MRP.Space.SM), 0, 0)

	if istable(d.facts) and #d.facts > 0 then
		sectionTitle(scroll, "En chiffres")
		factsTable(scroll, d.facts)
	end

	if istable(d.list) and istable(d.list.rows) and #d.list.rows > 0 then
		local anyLook = false
		for _, row in ipairs(d.list.rows) do if row.l then anyLook = true break end end

		sectionTitle(scroll, (d.list.title or "Le détail") .. (anyLook and " - cliquez pour voir" or ""))

		local function isSelected(row) return row.l ~= nil and row.l == current end

		for _, row in ipairs(d.list.rows) do
			listRow(scroll, row, isSelected, function(r) showVisual(r.l) end)
		end
	end

	if istable(d.steps) and #d.steps > 0 then
		sectionTitle(scroll, "Comment en profiter")
		for _, text in ipairs(d.steps) do textBlock(scroll, text, "Body", MRP.Color.TextSoft, "check", MRP.Color.Success) end
	end

	if d.after then
		sectionTitle(scroll, "Après la saison")
		textBlock(scroll, d.after, "Body", MRP.Color.TextSoft, "clock", MRP.Color.Warning)
	end

	local spacer = scroll:Add("Panel")
	spacer:SetTall(S(MRP.Space.MD))
	spacer:SetMouseInputEnabled(false)

	 
	local line = Shop.CartLine(it.k)

	if it.o then
		local b = foot:Add("MRPButton")
		b:SetVariant("secondary")
		b:SetButtonSize("lg")
		b:SetIcon("check")
		b:SetLabel(it.ol or "Vous êtes Ultra")
		b:SizeToLabel(MRP.Space.XL)
		b:SetEnabled(false)
	else
		local add = foot:Add("MRPButton")
		add:SetButtonSize("lg")
		add:SetIcon(line and "check" or "vip")
		add:SetLabel(line and "Dans le panier" or ((it.x.extend and "Prolonger l'Ultra" or "Devenir Ultra") .. " - " .. MRP_Gold.Format(it.p)))
		add:SizeToLabel(MRP.Space.XL)
		add:SetEnabled(not line and not it.w)
		add.DoClick = function()
			 
			if it.x.late then return self:GoUltra() end
			if Shop.CartAdd(it.k, {}) then self:ShowPerk(i) end
		end

		if line or #Shop.Cart > 0 then
			local go = foot:Add("MRPButton")
			go:SetVariant("secondary")
			go:SetButtonSize("lg")
			go:SetIcon("bag")
			go:SetLabel(("Voir le panier (%d)"):format(#Shop.Cart))
			go:SizeToLabel(MRP.Space.LG)
			go.DoClick = function() self:ShowCart() end
		end
	end
end

 

local function slotGroups(class, opts)
	local groups, placed = {}, {}

	for _, slot in ipairs(MRP.Weapon and MRP.Weapon.Slots and MRP.Weapon.Slots(class) or {}) do
		local list = {}

		for _, o in ipairs(opts) do
			for _, att in ipairs(slot.atts) do
				if att == o.a and not placed[o.a] then
					placed[o.a] = slot.key
					list[#list + 1] = o
				end
			end
		end

		if #list > 0 then
			local name = MRP.Weapon.SlotLabel and MRP.Weapon.SlotLabel(class, slot) or tostring(slot.key)
			groups[#groups + 1] = { key = slot.key, label = name, opts = list }
		end
	end

	local rest = {}
	for _, o in ipairs(opts) do if not placed[o.a] then rest[#rest + 1] = o end end
	if #rest > 0 then groups[#groups + 1] = { key = "__autres", label = "Autres options", opts = rest } end

	return groups, placed
end

 
 
 
function SCREEN:ShowItem(key, keep)
	local it = Shop.ItemByKey(key)
	if not it then return self:ShowGrid() end

	 
	 
	if it.x and it.x.late and not Shop.AdminMode then return self:GoUltra() end

	local x0 = it.x or {}
	local rich = x0.kind == "pack" or x0.kind == "car" or (istable(x0.opts) and #x0.opts > 0)
		or (istable(it.l) and it.l[1] == "premium")

	local root = self:OpenDetail(rich, true)

	if self.m_detailKey ~= key and Shop.CountPackView then Shop.CountPackView(key) end

	self.m_detailKey = key
	self.m_perk = nil

	 
	if not keep or not self.m_sel then
		local line = Shop.CartLine(key)
		self.m_sel = {}
		for _, att in ipairs(line and line.opts or {}) do self.m_sel[att] = true end

		 
		self.m_skin = nil
		local class = it.x and it.x.opts and it.x.class
		if class then
			for _, sk in ipairs(Shop.SkinsFor(class)) do
				if Shop.CartLine(sk.k) then self.m_skin = sk.k end
			end
		end
	end

	local sec = Shop.SectionById[it.s] or {}

	 
	 
	local full = IsValid(root.m_stageHost)
	local catLabel = ""
	do
		local cat = Shop.CatOf(Shop.Layout(), it.s)
		for _, c in ipairs(Shop.Layout().cats) do if c.id == cat then catLabel = c.label end end
	end

	if full then
		self.m_crumb = { catLabel, sec.label or "" }
	else
		detailTop(self, root, catLabel .. ", " .. (sec.label or ""))
	end

	 
	 
	 
	local isPack = x0.kind == "pack"
	local stage = detailStage(root, isPack and 0.4 or (rich and 0.5 or 0.62), isPack and 0.24 or (rich and 0.32 or 0.4))

	




	local pmLook = istable(it.l) and it.l[1] == "premium"
	local shownLook = it.l
	local view

	if not keep then self.m_pmSex = nil end

	local function withSex(look)
		if not (istable(look) and look[1] == "premium") then return look end

		local c = table.Copy(look)
		c[5] = self.m_pmSex

		return c
	end

	local function setVisual(look)
		if IsValid(view) then view:Remove() end

		shownLook = look
		view = Shop.MakeVisual(stage, { l = withSex(look), s = it.s }, true)
		view:Dock(FILL)
		view:DockMargin(S(MRP.Space.MD), S(MRP.Space.MD), S(MRP.Space.MD), S(MRP.Space.MD))
		self.m_bigView = view
	end

	if pmLook then
		self.m_pmSex = self.m_pmSex or (Shop.PremiumSex and Shop.PremiumSex(it.l)) or "m"

		local sexTabs = vgui.Create("MRPTabs", stage)
		sexTabs:Dock(TOP)
		sexTabs:SetTall(S(42))
		sexTabs:DockMargin(S(MRP.Space.MD), S(MRP.Space.MD), S(MRP.Space.MD), 0)
		sexTabs:AddTab("m", "Homme", "user")
		sexTabs:AddTab("f", "Femme", "user")
		sexTabs:SetActiveTab(self.m_pmSex, true)
		sexTabs.OnTabChanged = function(_, sex)
			if sex ~= "m" and sex ~= "f" then return end
			self.m_pmSex = sex
			setVisual(shownLook)
		end
	end

	setVisual(it.l)

	 
	if full and IsValid(view) and view.SetInteractive then
		local HINT = "Glisser pour tourner - Molette pour zoomer"
		local hint = vgui.Create("Panel", stage)
		hint:SetMouseInputEnabled(false)
		hint.Paint = function(_, w, h)
			MRP.Draw.RoundedBox(0, 0, w, h, S(MRP.Radius.LG), MRP.Color.ControlBg)
			MRP.Draw.Text(HINT, MRP.Font.Small, w / 2, h / 2, MRP.Color.TextSoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end

		stage.PerformLayout = function(_, w, h)
			surface.SetFont(MRP.Font.Small)
			local hw = surface.GetTextSize(HINT) + S(MRP.Space.LG) * 2
			local hh = S(40)
			hint:SetSize(hw, hh)
			hint:SetPos(math.floor((w - hw) / 2), h - hh - S(MRP.Space.XL))
		end
	end

	 
	local info = vgui.Create("Panel", root)
	info:Dock(FILL)

	 
	 
	local foot = vgui.Create("Panel", info)
	foot:Dock(BOTTOM)
	foot:DockMargin(0, S(MRP.Space.MD), 0, 0)
	foot:DockPadding(0, S(MRP.Space.MD), 0, 0)
	foot.Paint = function(_, w) MRP.Draw.Box(0, 0, w, S(1), MRP.Color.Border) end
	foot.PerformLayout = function(f)
		local h = S(MRP.Space.MD)    

		for _, c in ipairs(f:GetChildren()) do
			if c:IsVisible() then
				local _, top, _, bottom = c:GetDockMargin()
				h = h + c:GetTall() + (top or 0) + (bottom or 0)
			end
		end

		if f:GetTall() ~= h then
			f:SetTall(h)
			f:InvalidateParent()
		end
	end
	foot.Think = foot.PerformLayout
	self.m_foot = foot

	




	local scroll
	local head = vgui.Create("Panel", info)
	head:Dock(TOP)
	head.PerformLayout = function(hd)
		local h = 0

		for _, c in ipairs(hd:GetChildren()) do
			if c:IsVisible() then
				local _, top, _, bottom = c:GetDockMargin()
				h = h + c:GetTall() + (top or 0) + (bottom or 0)
			end
		end

		if hd:GetTall() ~= h then
			hd:SetTall(h)
			hd:InvalidateParent()
		end

		 
		 
		 
		if not hd.m_scrolls and IsValid(scroll) and IsValid(foot) and info:GetTall() > 0 then
			local _, ftop = foot:GetDockMargin()
			local room = info:GetTall() - foot:GetTall() - (ftop or 0)

			if h > room then
				hd.m_scrolls = true
				hd:SetParent(scroll:GetCanvas())
				hd:Dock(TOP)
				hd:SetZPos(-100)
				hd:DockMargin(0, 0, 0, S(MRP.Space.XS))
				scroll:InvalidateLayout(true)
			end
		end
	end
	head.Think = head.PerformLayout

	if full then
		 
		 
		local badges = vgui.Create("Panel", head)
		badges:Dock(TOP)
		badges:SetTall(S(30))
		badges:DockMargin(0, 0, 0, S(MRP.Space.SM))

		local function badge(text, variant)
			if not text or text == "" then return end
			local b = vgui.Create("MRPBadge", badges)
			b:Dock(LEFT)
			b:DockMargin(0, 0, S(MRP.Space.XS), 0)
			b:SetVariant(variant)
			b:SetLabel(text)
		end

		badge(sec.label, "neutral")
		if it.u and it.u ~= sec.label then badge(it.u, "info") end
	else
		local sub = vgui.Create("MRPLabel", head)
		sub:Dock(TOP)
		sub:SetRole("Label")
		sub:SetColor(MRP.Color.TextMuted)
		sub:SetText(MRP.Upper(it.u or sec.label or ""))
		sub:SetAutoHeight(true)
	end

	local name = vgui.Create("MRPLabel", head)
	name:Dock(TOP)
	name:SetRole(full and "Display" or "H1")
	name:SetWrap(true)
	name:SetAutoHeight(true)
	name:SetText(it.n or "")

	if full and it.d and it.d ~= "" then
		local d = vgui.Create("MRPLabel", head)
		d:Dock(TOP)
		d:DockMargin(0, S(MRP.Space.SM), 0, S(MRP.Space.SM))
		d:SetRole("Body")
		d:SetColor(MRP.Color.TextSoft)
		d:SetWrap(true)
		d:SetAutoHeight(true)
		d:SetText(it.d)
	elseif it.d and it.d ~= "" then
		 
		local pad = S(MRP.Space.MD)

		local box = vgui.Create("Panel", head)
		box:Dock(TOP)
		box:DockMargin(0, S(MRP.Space.SM), 0, S(MRP.Space.SM))
		box:DockPadding(pad, pad - S(2), pad, pad - S(2))
		box:SetMouseInputEnabled(false)
		box.Paint = function(_, w, h)
			MRP.Draw.RoundedBox(0, 0, w, h, S(MRP.Radius.LG), MRP.Color.ControlBg)
		end

		local d = vgui.Create("MRPLabel", box)
		d:Dock(TOP)
		d:SetRole("Body")
		d:SetColor(MRP.Color.Text)
		d:SetWrap(true)
		d:SetAutoHeight(true)
		d:SetText(it.d)

		box.PerformLayout = function(b)
			local _, t, _, bt = b:GetDockPadding()
			local h = d:GetTall() + t + bt
			if b:GetTall() ~= h then
				b:SetTall(h)
				b:InvalidateParent()
			end
		end
		box.Think = box.PerformLayout
	end

	scroll = vgui.Create("MRPScrollPanel", info)
	scroll:Dock(FILL)
	scroll:SetItemSpacing(MRP.Space.XS)

	if pmLook then
		local h = scroll:Add("MRPLabel")
		h:SetRole("Small")
		h:SetColor(MRP.Color.TextMuted)
		h:SetWrap(true)
		h:SetAutoHeight(true)
		h:SetText("Homme ou Femme, au-dessus de l'image : la pièce se voit sur votre personnage. Un seul prix, les deux versions "
			.. "sont à vous ensemble.")
	end

	 
	if it.x and it.x.kind == "pack" then
		local current = nil

		local function show(look)
			setVisual(look)
			current = look
		end

		sectionTitle(scroll, ("Dans ce lot : %d articles - cliquez pour voir"):format(#(it.x.parts or {})))

		 
		 
		 
		local function compRow(part)
			local T = MRP_Tuning
			local l = part.l
			local slot = istable(l) and l[1] == "tune" and T and T.SlotByID and T.SlotByID[l[5]]

			if not (slot and T.PartName and T.DescribeOption and T.SlotIcon) then return false end

			local grade = T.GOLD_GRADE or 5
			local rar = T.Rarity and tonumber(T.Rarity(slot, grade)) or 5
			local tint = MRP.Color.Rarity and MRP.Color.Rarity[math.Clamp(rar, 1, 5)] or MRP.Color.Accent

			listRow(scroll, {
				n = T.PartName(slot, grade), s = T.DescribeOption(slot, grade), l = l,
				icon = T.SlotIcon(slot), tint = tint,
				price = part.o and "Déjà à vous" or MRP_Gold.Format(part.p or 0), owned = part.o,
			}, function(r) return r.l == current end, function(r) show(r.l) end)

			return true
		end

		 
		 
		local function premiumRow(part)
			local l = part.l
			if not (istable(l) and l[1] == "premium") then return false end

			local r = scroll:Add("Panel")
			r:SetTall(S(68))
			r:SetCursor("hand")
			r.OnCursorEntered = function() MRP.Play("Hover") end
			r.OnMousePressed = function(_, code)
				if code ~= MOUSE_LEFT then return end
				MRP.Play("Select")
				show(l)
			end

			local status, scol
			if part.o then
				status, scol = "Déjà à vous : déduite", MRP.Color.Success
			elseif part.x then
				status, scol = "Réservée Ultra : hors de votre lot", MRP.Color.Warning
			elseif part.pt and part.p and part.pt < part.p then
				status, scol = ("%s dans ce lot, au détail %s"):format(MRP_Gold.Format(part.pt), MRP_Gold.Format(part.p)), MRP.Color.TextSoft
			else
				status, scol = MRP_Gold.Format(part.pt or part.p or 0), MRP.Color.TextSoft
			end

			r.Paint = function(pnl, w, h)
				local pad = S(MRP.Space.MD)
				local sel = current == l
				local hov = MRP.Motion(pnl, "hov", pnl:IsHovered() and 1 or 0)
				local dim = part.x and not part.o

				local card = vif("CardBegin", pnl, w, h, { selected = sel, radius = MRP.Radius.LG, spark = false, muted = dim })

				if not card then
					MRP.Draw.RoundedBox(0, 0, w, h, S(MRP.Radius.MD), sel and MRP.Color.ControlBgHover
						or MRP.Mix(MRP.Color.ControlBg, MRP.Color.ControlBgHover, hov))
					if sel then MRP.Draw.Outline(0, 0, w, h, S(MRP.Radius.MD), S(1), MRP.Color.Accent) end
				end

				local is = S(18)
				local right = w - pad - is
				local y = pad - S(2)

				MRP.Draw.Text(MRP.Truncate(part.n or "", MRP.Font.BodyStrong, right - pad * 2), MRP.Font.BodyStrong, pad, y,
					dim and MRP.Color.TextMuted or MRP.Color.Text)
				y = y + MRP.LineHeight("BodyStrong")
				MRP.Draw.Text(MRP.Truncate((part.u or "") .. " - " .. status, MRP.Font.Small, right - pad * 2), MRP.Font.Small, pad, y,
					dim and MRP.Color.TextMuted or scol)

				MRP.Icon(part.o and "check" or (part.x and "lock") or (sel and "eye") or "chevronright", right, (h - is) / 2, is,
					part.o and MRP.Color.Success or (part.x and MRP.Color.TextMuted) or (sel and MRP.Color.Accent) or MRP.Color.TextMuted)

				vif("CardEnd", pnl, card)
			end

			return true
		end

		for _, part in ipairs(it.x.parts or {}) do
			local okRow, done = pcall(premiumRow, part)
			if okRow and not done then okRow, done = pcall(compRow, part) end
			if not okRow then ErrorNoHalt("[mrp_shop] ligne de lot : " .. tostring(done) .. "\n") end

			if not (okRow and done) then
				listRow(scroll, { n = part.n, s = part.u, l = part.l,
					price = part.o and "Déjà à vous" or MRP_Gold.Format(part.p or 0), owned = part.o },
					function(r) return r.l ~= nil and r.l == current end, function(r) show(r.l) end)
			end
		end
	end

	 
	local x = it.x

	if x and x.kind == "car" and #x.opts > 0 then
		 
		 
		local fams, order = {}, {}

		for _, o in ipairs(x.opts) do
			if not fams[o.g] then
				fams[o.g] = {}
				order[#order + 1] = o.g
			end

			table.insert(fams[o.g], o)
		end

		local fitted = x.fitted or {}

		local function note(o)
			if o.o or not o.r then return nil end

			local have = tonumber(fitted[o.r.a]) or 1
			if self.m_sel[o.r.a] then have = 5 end
			if have >= o.r.need then return nil end

			return ("Pleine puissance avec : %s (Compétition)"):format(o.r.n)
		end

		 
		 
		local function marks(focus)
			local view = self.m_bigView
			if not (IsValid(view) and view.SetMarkers) then return end

			local list = {}
			for _, o in ipairs(x.opts) do
				if self.m_sel[o.a] then list[#list + 1] = { slot = o.a, name = o.n, focus = o.a == focus or nil } end
			end

			view:SetMarkers(list)
		end

		local function pick(o)
			self.m_sel[o.a] = (not self.m_sel[o.a]) or nil
			self.m_hint = nil

			if IsValid(self.m_bigView) and self.m_bigView.SetView then self.m_bigView:SetView(o.v or "overview") end
			marks(self.m_sel[o.a] and o.a or nil)

			self:RefreshDetailFoot()
		end

		marks(nil)

		for _, g in ipairs(order) do
			local head = scroll:Add("MRPLabel")
			head:SetRole("Label")
			head:SetColor(MRP.Color.TextMuted)
			head:SetText(MRP.Upper(g))
			head:SetAutoHeight(true)
			head:DockMargin(0, S(MRP.Space.MD), 0, S(MRP.Space.XXS))

			for _, o in ipairs(fams[g]) do
				o.ol = "Montée"
				local row = scroll:Add("MRPShopOption")
				row:Setup(o, function(att) return self.m_sel[att] == true end, pick, note)
			end
		end
	elseif x and x.opts and #x.opts > 0 then
		local groups, slotOf = slotGroups(x.class, x.opts)

		local function mount()
			local m = {}
			for _, att in ipairs(x.base or {}) do m[#m + 1] = att end
			for att in pairs(self.m_sel) do m[#m + 1] = att end

			 
			local sk = self.m_skin and Shop.ItemByKey(self.m_skin)
			if sk and sk.x and sk.x.att then m[#m + 1] = sk.x.att end

			return m
		end

		local function pick(o)
			if self.m_sel[o.a] then
				self.m_sel[o.a] = nil
			else
				 
				local slot = slotOf[o.a]

				if slot then
					for att in pairs(self.m_sel) do
						if slotOf[att] == slot then self.m_sel[att] = nil end
					end
				end

				self.m_sel[o.a] = true

				if MRP.Weapon and MRP.Weapon.Validate and not MRP.Weapon.Validate(x.class, mount()) then
					self.m_sel[o.a] = nil
					MRP.Play("Warning")
					self.m_hint = "Cette option ne va pas avec celles déjà choisies."
				else
					self.m_hint = nil
				end
			end

			if IsValid(self.m_bigView) and self.m_bigView.ShowAttachments then
				self.m_bigView:ShowAttachments(mount())
			end

			self:RefreshDetailFoot()
		end

		if IsValid(view) and view.ShowAttachments then view:ShowAttachments(mount()) end

		local function isSel(att) return self.m_sel[att] == true end

		local function slotHead(text)
			local head = scroll:Add("MRPLabel")
			head:SetRole("Label")
			head:SetColor(MRP.Color.TextMuted)
			head:SetText(MRP.Upper(text))
			head:SetAutoHeight(true)
			head:DockMargin(0, S(MRP.Space.MD), 0, S(MRP.Space.XS))
		end

		 
		 
		local function tileGroup(entries)
			local grid = scroll:Add("Panel")
			local tiles = {}

			for _, e in ipairs(entries) do
				local t = vgui.Create("MRPShopOption", grid)
				t.m_tile = true
				t:Setup(e[1], e[2], e[3])
				tiles[#tiles + 1] = t
			end

			grid.PerformLayout = function(gp, w)
				local gap = S(MRP.Space.SM)
				local tw = math.floor((w - gap * 2) / 3)
				local th = S(64)

				for i, t in ipairs(tiles) do
					local col, rowI = (i - 1) % 3, math.floor((i - 1) / 3)
					t:SetSize(tw, th)
					t:SetPos(col * (tw + gap), rowI * (th + gap))
				end

				local rows = math.ceil(#tiles / 3)
				local h = rows * th + math.max(rows - 1, 0) * gap
				if gp:GetTall() ~= h then gp:SetTall(h) end
			end
		end

		local function refreshView()
			self.m_hint = nil
			if IsValid(self.m_bigView) and self.m_bigView.ShowAttachments then
				self.m_bigView:ShowAttachments(mount())
			end
			self:RefreshDetailFoot()
		end

		for _, g in ipairs(groups) do
			slotHead(g.label)

			if full then
				 
				local slot = g.opts[1] and slotOf[g.opts[1].a]
				local owned = false
				for _, o in ipairs(g.opts) do if o.o then owned = true end end

				local entries = {}

				if slot and not owned then
					entries[1] = { { a = "__origine", n = "Origine", origine = true }, function()
						for att in pairs(self.m_sel) do if slotOf[att] == slot then return false end end
						return true
					end, function()
						for att in pairs(self.m_sel) do if slotOf[att] == slot then self.m_sel[att] = nil end end
						refreshView()
					end }
				end

				for _, o in ipairs(g.opts) do entries[#entries + 1] = { o, isSel, pick } end

				tileGroup(entries)
			else
				for _, o in ipairs(g.opts) do
					local row = scroll:Add("MRPShopOption")
					row:Setup(o, isSel, pick)
				end
			end
		end

		 
		 
		local skins = full and Shop.SkinsFor(x.class) or {}

		if #skins > 0 then
			slotHead("Skin")

			local entries = { { { a = "__aucun", n = "Aucun", origine = true }, function() return self.m_skin == nil end,
				function() self.m_skin = nil refreshView() end } }

			for _, sk in ipairs(skins) do
				entries[#entries + 1] = { { a = sk.k, n = sk.n, p = sk.p, o = sk.o }, function() return self.m_skin == sk.k end,
					function() self.m_skin = sk.k refreshView() end }
			end

			tileGroup(entries)
		end
	end

	self:RefreshDetailFoot()
end

 
function SCREEN:RefreshDetailFoot()
	local foot = self.m_foot
	if not IsValid(foot) then return end

	foot:Clear()

	local it = Shop.ItemByKey(self.m_detailKey or "")
	if not it then return end

	 
	if Shop.AdminMode and Shop.AdminFoot then return Shop.AdminFoot(self, foot, it) end

	local opts = {}
	for att in pairs(self.m_sel or {}) do opts[#opts + 1] = att end
	table.sort(opts)

	local weapon = it.x and it.x.opts
	local car = it.x and it.x.kind == "car"
	local price = Shop.PriceOf(it, opts)

	 
	local skin = weapon and not car and self.m_skin and Shop.ItemByKey(self.m_skin) or nil
	if skin and skin.o then skin = nil end
	if skin then price = price + (skin.p or 0) end
	local nOpts = #opts + (skin and 1 or 0)
	local line = Shop.CartLine(it.k)
	local why = self.m_hint or Shop.LocalWhy(it, price)
	local done = it.o and (not weapon or car)

	if weapon and nOpts == 0 and not why and (it.o or car) then
		why = car and "Cochez les pièces à poser sur cette voiture." or "Choisissez les options à ajouter."
	end

	local priceRow = vgui.Create("Panel", foot)
	priceRow:Dock(TOP)
	priceRow:SetTall(S(self.m_crumb and 64 or 52))
	priceRow:SetMouseInputEnabled(false)
	priceRow.Paint = function(_, w, h)
		if done then
			chip(0, h / 2 - S(12), MRP.Upper(it.ol or "Possédé"), MRP.Color.Success, MRP.Color.SuccessSoft)
			return
		end

		 
		if self.m_crumb then
			local n = nOpts
			local what = weapon and not car and (n == 0 and "Arme seule"
				or ("Arme et %d %s"):format(n, n > 1 and "options" or "option")) or nil
			if weapon and it.o and not car then what = n > 1 and ("%d options"):format(n) or "Une option" end

			surface.SetFont(MRP.Font.MoneyLarge)
			local pw = surface.GetTextSize(MRP_Gold.Format(price)) + MRP.S(18) + MRP.S(MRP.Space.XS)
			goldText(w - pw, h / 2, price, MRP.Font.MoneyLarge, gold())

			if what then
				MRP.Draw.Text(what, MRP.Font.Body, 0, h / 2, MRP.Color.TextSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end

			return
		end

		goldText(0, h / 2, price, MRP.Font.MoneyMedium, MRP.Color.Text)

		local pack = it.x and it.x.kind == "pack" and it.x
		local hint = (it.pr and it.pr > price and not weapon and ("En promo : %s au lieu de %s"):format(
				MRP_Gold.Format(price), MRP_Gold.Format(it.pr)))
			or (car and "Montées dès le paiement, sur cette voiture.")
			or (weapon and it.o and "Arme déjà à vous : seules les options se paient.")
			or (pack and pack.saved and ("Au détail %s, vous économisez %s"):format(MRP_Gold.Format(pack.full or 0),
				MRP_Gold.Format(pack.saved)))
			or nil

		if hint then
			MRP.Draw.Text(hint, MRP.Font.Small, w, h / 2, MRP.Color.TextMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
	end

	if why and not done then
		local w = vgui.Create("MRPLabel", foot)
		w:Dock(TOP)
		w:SetRole("BodyStrong")
		w:SetColor(MRP.Color.Warning)
		w:SetWrap(true)
		w:SetAutoHeight(true)
		w:SetText(why)
		w:DockMargin(0, 0, 0, S(MRP.Space.SM))
	end

	local row = vgui.Create("MRPShopFlow", foot)
	row:Dock(TOP)

	 
	 
	local Skins = it.x and it.x.kind == "skin" and MRP_Weapons and MRP_Weapons.Skins

	if Skins and Skins.MyCanUse and Skins.MyCanUse(it.x.att) then
		local worn = Skins.MyChoice and Skins.MyChoice(it.x.class) == it.x.att
		local wear = row:Add("MRPButton")
		wear:SetVariant(done and "primary" or "secondary")
		wear:SetButtonSize("lg")
		wear:SetIcon(worn and "close" or "check")
		wear:SetLabel(worn and "Retirer ce skin" or (it.o and "Porter ce skin" or "Porter (offert par l'Ultra)"))
		wear:SizeToLabel(MRP.Space.LG)
		wear.DoClick = function()
			if Skins.RequestSelect then Skins.RequestSelect(it.x.class, (not worn) and it.x.att or nil) end
		end
	end

	 
	 
	hook.Run("MRP_Shop.FicheActions", self, row, it, done)

	if done then
		local b = row:Add("MRPButton")
		b:SetVariant("secondary")
		b:SetIcon("chevronleft")
		b:SetLabel("Continuer mes achats")
		b:SizeToLabel(MRP.Space.LG)
		b.DoClick = function() self:ShowGrid() end
		return
	end

	 
	local bon = Shop.VoucherFor and Shop.VoucherFor(it)

	if bon then
		local v = Shop.Vouchers or {}
		local left = bon == "skin" and v.skin or v.half
		local take = row:Add("MRPButton")
		take:SetButtonSize("lg")
		take:SetIcon("star")
		take:SetLabel(("Prendre avec un bon (%d)"):format(left or 1))
		take:SizeToLabel(MRP.Space.XL)
		take.m_full = true
		take.DoClick = function()
			take:SetEnabled(false)
			Shop.RequestRedeem(it.k, bon)
		end
	end

	 
	 
	local manque = not bon and not it.w and price > 0 and MRP_Gold.ManqueLocal
		and MRP_Gold.ManqueLocal(price, it.s == "vip") or 0

	if manque > 0 and MRP_Gold.PeutObtenir and MRP_Gold.PeutObtenir() then
		local get = row:Add("MRPButton")
		get:SetButtonSize("lg")
		get:SetIcon("gold")
		get:SetLabel("Obtenir du Gold")
		get:SizeToLabel(MRP.Space.XL)
		get.m_grow = true    
		get.DoClick = function() MRP_Gold.Obtenir(it.s == "vip" and "ultra" or "fiche", manque) end
	else
		manque = 0
	end

	local add = row:Add("MRPButton")
	add:SetButtonSize("lg")
	if bon or manque > 0 then add:SetVariant("secondary") end
	add:SetIcon(line and "check" or "plus")
	add:SetLabel(line and (weapon and "Mettre à jour le panier" or "Dans le panier") or "Ajouter au panier")
	add:SizeToLabel(MRP.Space.XL)
	add.m_full = not (bon or manque > 0)

	 
	local blocked = (it.w and not it.o) or (line and not weapon)
		or (weapon and nOpts == 0 and (it.o or car)) or (price <= 0 and not (car and #opts > 0))
	add:SetEnabled(not blocked)

	add.DoClick = function()
		if blocked then return end

		 
		 
		local ok, err = true, nil
		if not (it.o and #opts == 0 and skin) then ok, err = Shop.CartAdd(it.k, opts) end

		if ok and weapon and not car then
			for _, sk in ipairs(Shop.SkinsFor(it.x.class)) do
				if sk.k ~= (skin and skin.k) and Shop.CartLine(sk.k) then Shop.CartRemove(sk.k) end
			end

			if skin and not Shop.CartLine(skin.k) then ok, err = Shop.CartAdd(skin.k, {}) end
		end

		if not ok then
			self.m_hint = err
			return self:RefreshDetailFoot()
		end

		self.m_hint = nil
		self:RefreshDetailFoot()
	end

	if #Shop.Cart > 0 then
		local go = row:Add("MRPButton")
		go:SetVariant("secondary")
		go:SetButtonSize("lg")
		go:SetIcon("bag")
		go:SetLabel(("Voir le panier (%d)"):format(#Shop.Cart))
		go:SizeToLabel(MRP.Space.LG)
		go.DoClick = function() self:ShowCart() end
	end
end

 

function SCREEN:CartOpen()
	return IsValid(self.CartView) and self.CartView:IsVisible()
end

function SCREEN:CloseCart()
	local root = self.CartView
	if not (IsValid(root) and root:IsVisible()) then return end

	root:Clear()
	root:SetVisible(false)
end






function SCREEN:ShowCart()
	local root = self.CartView
	local was = root:IsVisible()

	root:Clear()

	 
	local top = self.Body:GetY()
	local w = math.min(S(CART_W), self:GetWide() - S(MARGIN) * 2)
	root:SetPos(self:GetWide() - S(MARGIN) - w, top)
	root:SetSize(w, self:GetTall() - top - S(MARGIN * 0.55))
	root:SetVisible(true)
	root:MoveToFront()

	if not was then vif("Enter", root, { dy = 18 }) end

	local head = vgui.Create("Panel", root)
	head:Dock(TOP)
	head:SetTall(S(44))
	head:DockMargin(0, 0, 0, S(MRP.Space.MD))

	local close = vgui.Create("MRPIconButton", head)
	close:Dock(RIGHT)
	close:SetWide(S(44))
	close:SetIcon("close")
	close:MRPTooltip("Fermer le panier")
	close.DoClick = function() MRP.Play("Click") self:CloseCart() end

	local title = vgui.Create("Panel", head)
	title:Dock(FILL)
	title:SetMouseInputEnabled(false)
	title.Paint = function(_, _, h)
		MRP.Draw.Text("Panier", MRP.Font.H1, 0, h / 2, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		local n = #Shop.Cart
		if n > 0 then
			surface.SetFont(MRP.Font.H1)
			chip(surface.GetTextSize("Panier") + S(MRP.Space.MD), h / 2 - S(11), n > 1 and ("%d articles"):format(n) or "1 article",
				MRP.Color.TextSoft, MRP.Color.ControlBg)
		end
	end

	if #Shop.Cart == 0 then
		local e = vgui.Create("MRPEmptyState", root)
		e:Dock(TOP)
		e:SetTall(S(320))
		e:SetIcon("bag")
		e:SetTitle("Votre panier est vide")
		e:SetDescription("Ouvrez un article et ajoutez-le : tout se paie ici, d'un seul geste.")
		return
	end

	 
	local refused = {}
	for _, r in ipairs(Shop.Result and Shop.Result.ko or {}) do refused[r.k] = r.m end

	local total = Shop.CartTotal()
	local coffre, poche = Shop.Balance()

	 
	local short = coffre and total > coffre + poche and (total - coffre - poche) or 0
	if not (short > 0 and MRP_Gold.PeutObtenir and MRP_Gold.PeutObtenir()) then short = 0 end

	local foot = vgui.Create("Panel", root)
	foot:Dock(BOTTOM)
	foot:DockMargin(0, S(MRP.Space.MD), 0, 0)
	foot:SetTall(S(64) + S(66) + S(MRP.Space.SM) + S(54))

	local list = vgui.Create("MRPScrollPanel", root)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.XS)

	 
	if not Shop.CartLine("vip:season") then self:UltraStrip(list, "panier") end

	for _, line in ipairs(Shop.Cart) do
		local it = Shop.ItemByKey(line.k)

		if it then
			local names = {}

			for _, att in ipairs(line.opts) do
				for _, o in ipairs(it.x and it.x.opts or {}) do
					if o.a == att then names[#names + 1] = o.n end
				end
			end

			local detail = #names > 0 and ("Options : " .. table.concat(names, ", ")) or (it.u or "")

			 
			if line.opts[1] == "next" and it.x and it.x.late then
				detail = ("Saison %d, payée d'avance"):format(it.x.late.next or 0)
			end
			local err = refused[line.k]

			local row = list:Add("DButton")
			row:SetText("")
			row:SetTall(S(err and 96 or 76))
			row:SetCursor("hand")
			row.DoClick = function() self:ShowItem(line.k) end

			local thumb = vgui.Create("Panel", row)
			thumb:SetMouseInputEnabled(false)
			thumb:SetPos(S(MRP.Space.SM), S(MRP.Space.SM))
			thumb:SetSize(S(80), S(60))

			local v = Shop.MakeVisual(thumb, it, false, row)
			v:Dock(FILL)

			local price = Shop.PriceOf(it, line.opts)

			row.Paint = function(s, w, h)
				local hov = MRP.Motion(s, "hov", s:IsHovered() and 1 or 0)
				local pad = S(MRP.Space.SM)
				local tx = pad * 2 + S(80)

				local card = vif("CardBegin", s, w, h, { radius = MRP.Radius.XL, spark = false })
				if not card then
					MRP.Draw.RoundedBox(0, 0, w, h, S(MRP.Radius.LG), MRP.Mix(MRP.Color.Surface, MRP.Color.SurfaceHover, hov))
				end
				MRP.Draw.RoundedBox(pad, pad, S(80), S(60), S(MRP.Radius.MD), MRP.Color.Sunken)
				s.m_card = card

				 
				surface.SetFont(MRP.Font.BodyStrong)
				local pw = surface.GetTextSize(MRP_Gold.Format(price)) + S(26)
				local px = w - S(44) - pad * 2 - pw
				local tw = px - tx - pad

				MRP.Draw.Text(MRP.Truncate(it.n or "", MRP.Font.BodyStrong, tw), MRP.Font.BodyStrong, tx, pad + S(4), MRP.Color.Text)
				MRP.Draw.Text(MRP.Truncate(detail, MRP.Font.Small, tw), MRP.Font.Small,
					tx, pad + S(4) + MRP.LineHeight("BodyStrong"), MRP.Color.TextMuted)

				if err then
					MRP.Draw.Text(MRP.Truncate(err, MRP.Font.SmallStrong, w - tx - pad), MRP.Font.SmallStrong,
						tx, h - pad - S(4), MRP.Color.Danger, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
				end

				goldText(px, S(38), price, MRP.Font.BodyStrong, MRP.Color.Text)

				vif("CardEnd", s, s.m_card)
			end

			local del = vgui.Create("MRPIconButton", row)
			del:SetIcon("trash")
			del:SetSize(S(44), S(44))
			del:MRPTooltip("Retirer du panier")
			del.PerformLayout = function(d)
				d:SetPos(row:GetWide() - S(44) - S(MRP.Space.SM), S(16))
			end
			del.DoClick = function()
				MRP.Play("Click")
				Shop.CartRemove(line.k)
			end
		end
	end

	 
	local sum = vgui.Create("Panel", foot)
	sum:Dock(TOP)
	sum:SetTall(S(64))
	sum:SetMouseInputEnabled(false)
	sum.Paint = function(_, w, h)
		MRP.Draw.Box(0, 0, w, S(1), MRP.Color.Border)
		MRP.Draw.Text("Total", MRP.Font.H3, 0, h / 2 - S(9), MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		local hint

		if coffre and total > coffre + poche then
			hint = { ("Il vous manque %s"):format(MRP_Gold.Format(total - coffre - poche)), MRP.Color.Warning }
		elseif coffre then
			hint = { ("Il vous restera %s"):format(MRP_Gold.Format(coffre + poche - total)), MRP.Color.TextMuted }
		end

		if hint then
			MRP.Draw.Text(hint[1], MRP.Font.Small, 0, h / 2 + S(14), hint[2], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end

		surface.SetFont(MRP.Font.MoneyMedium)
		local tw = surface.GetTextSize(MRP_Gold.Format(total)) + S(34)
		goldText(w - tw, h / 2, total, MRP.Font.MoneyMedium, MRP.Color.Text)
	end

	local pay = vgui.Create("MRPButton", foot)
	pay:Dock(TOP)
	pay:SetTall(S(66))
	pay:SetButtonSize("lg")
	if short > 0 then pay:SetVariant("secondary") end
	pay:SetIcon("gold")
	pay:SetLabel(Shop.Paying and "Paiement en cours…" or ("Payer " .. MRP_Gold.Format(total)))
	pay:SetEnabled(not Shop.Paying)
	pay.DoClick = function()
		if Shop.Paying then return end

		Shop.Pay()
		pay:SetLabel("Paiement en cours…")
		pay:SetEnabled(false)
	end

	local row = vgui.Create("MRPRow", foot)
	row:Dock(TOP)
	row:SetTall(S(54))
	row:DockMargin(0, S(MRP.Space.SM), 0, 0)
	row:SetAlign("right")

	if short > 0 then
		local get = row:Add("MRPButton")
		get:SetIcon("gold")
		get:SetLabel("Obtenir du Gold")
		get:SizeToLabel(MRP.Space.LG)
		get.DoClick = function() MRP_Gold.Obtenir("panier", short) end
	end

	local clear = row:Add("MRPButton")
	clear:SetVariant("ghost")
	clear:SetLabel("Vider le panier")
	clear:SizeToLabel(MRP.Space.LG)
	clear.DoClick = function()
		Shop.Cart = {}
		Shop.Result = nil
		hook.Run("MRP_Shop.CartChanged")
	end
end

 

 
local MINE_STATES = {
	paye = { "En cours de livraison", "Warning", "WarningSoft" },
	livre = { "Livré", "Success", "SuccessSoft" },
	rembourse = { "Remboursé", "Info", "InfoSoft" },
}

 
 
function SCREEN:ShowRank()
	self:SetView("rank")
	self.m_detailKey = nil

	local root = self.RankView
	if not IsValid(root) or root.m_built then return end

	root.m_built = true

	local top = vgui.Create("Panel", root)
	top:Dock(TOP)
	top:SetTall(S(44))
	top:DockMargin(0, 0, 0, S(MRP.Space.SM))

	local back = vgui.Create("MRPButton", top)
	back:Dock(LEFT)
	back:SetVariant("ghost")
	back:SetIcon("chevronleft")
	back:SetLabel("Continuer mes achats")
	back:SizeToLabel(MRP.Space.MD)
	back.DoClick = function() self:ShowGrid() end

	MRP_Classement.BuildPanel(root)
end

 
function SCREEN:ShowMine()
	self:SetView("mine")
	self.m_detailKey = nil
	self.m_mineAsked = true

	net.Start(MRP_Gold.Net.MesAchats)
	net.SendToServer()

	self:FillMine(true)
end

function SCREEN:FillMine(loading)
	local root = self.MineView
	if not IsValid(root) then return end

	root:Clear()

	local top = vgui.Create("Panel", root)
	top:Dock(TOP)
	top:SetTall(S(44))
	top:DockMargin(0, 0, 0, S(MRP.Space.SM))

	local back = vgui.Create("MRPButton", top)
	back:Dock(LEFT)
	back:SetVariant("ghost")
	back:SetIcon("chevronleft")
	back:SetLabel("Continuer mes achats")
	back:SizeToLabel(MRP.Space.MD)
	back.DoClick = function() self:ShowGrid() end

	local title = vgui.Create("Panel", top)
	title:Dock(FILL)
	title:SetMouseInputEnabled(false)
	title.Paint = function(_, w, h)
		MRP.Draw.Text("Mes achats", MRP.Font.H2, S(MRP.Space.MD), h / 2, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	local data = Shop.MyPurchases

	if loading and not data then
		local e = vgui.Create("MRPEmptyState", root)
		e:Dock(TOP)
		e:SetTall(S(320))
		e:SetIcon("refresh")
		e:SetTitle("Vos achats arrivent…")
		return
	end

	if not data or not data.ok then
		local e = vgui.Create("MRPEmptyState", root)
		e:Dock(TOP)
		e:SetTall(S(320))
		e:SetIcon("warning")
		e:SetTitle("Vos achats ne peuvent pas être lus")
		e:SetDescription("Le service Gold ne répond pas pour l'instant. Réessayez dans un moment.")
		return
	end

	local rows = data.lignes or {}

	if #rows == 0 then
		local e = vgui.Create("MRPEmptyState", root)
		e:Dock(TOP)
		e:SetTall(S(320))
		e:SetIcon("bag")
		e:SetTitle("Aucun achat pour l'instant")
		e:SetDescription("Ce que vous achetez en Gold, ici ou chez les vendeurs de la ville, s'affiche ici.")
		return
	end

	label(root, "Un achat pas encore livré est retenté à chaque connexion. S'il échoue trois fois, il vous est remboursé au coffre.",
		"Small", MRP.Color.TextMuted):DockMargin(0, 0, 0, S(MRP.Space.MD))

	local list = vgui.Create("MRPScrollPanel", root)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.XS)

	for _, r in ipairs(rows) do
		local st = MINE_STATES[r.etat] or MINE_STATES.livre
		local when = os.date("%d/%m/%Y à %H:%M", tonumber(r.achat_ts) or 0)

		if r.etat == "rembourse" and r.rendu_ts then
			when = when .. ", remboursé le " .. os.date("%d/%m/%Y", tonumber(r.rendu_ts) or 0)
		end

		local sub = ((r.vendeur and r.vendeur ~= "") and (r.vendeur .. " - ") or "") .. when

		local line = list:Add("Panel")
		line:SetTall(S(72))
		line.Paint = function(_, w, h)
			local pad = S(MRP.Space.MD)

			surfaceBox(w, h, MRP.Color[st[2]], "left", MRP.Radius.LG)

			local price = tonumber(r.prix) or 0
			surface.SetFont(MRP.Font.BodyStrong)
			local pw = surface.GetTextSize(MRP_Gold.Format(price)) + S(26)

			goldText(w - pad - pw, h / 2, price, MRP.Font.BodyStrong, r.etat == "rembourse" and MRP.Color.TextMuted or MRP.Color.Text)

			surface.SetFont(MRP.Font.Micro)
			local cw = surface.GetTextSize(st[1]) + S(MRP.Space.SM) * 2
			local cx = w - pad - pw - S(MRP.Space.LG) - cw

			chip(cx, h / 2 - S(11), st[1], MRP.Color[st[2]], MRP.Color[st[3]])

			local tw = cx - pad * 2

			MRP.Draw.Text(MRP.Truncate(r.libelle or r.vendeur or "Achat", MRP.Font.BodyStrong, tw), MRP.Font.BodyStrong,
				pad, h / 2 - S(10), MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			MRP.Draw.Text(MRP.Truncate(sub, MRP.Font.Small, tw), MRP.Font.Small, pad, h / 2 + S(12),
				MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end

	if #rows >= 50 then
		local note = list:Add("MRPLabel")
		note:SetRole("Small")
		note:SetColor(MRP.Color.TextMuted)
		note:SetAutoHeight(true)
		note:SetText("Vos 50 derniers achats.")
	end
end

net.Receive(MRP_Gold.Net.MesAchatsListe, function()
	local n = net.ReadUInt(16)
	local json = n > 0 and util.Decompress(net.ReadData(n)) or nil

	Shop.MyPurchases = json and util.JSONToTable(json) or { ok = false }

	local screen = Shop.Screen
	if IsValid(screen) and screen.m_view == "mine" then screen:FillMine() end
end)

vgui.Register("MRPShopScreen", SCREEN, "EditablePanel")

 
Shop.UI = {
	detailTop = detailTop, listRow = listRow, sectionTitle = sectionTitle, surfaceBox = surfaceBox,
	sectionBar = sectionBar, goldText = goldText,
}

hook.Add("OnScreenSizeChanged", "mrp_shop.screen", function()
	if IsValid(Shop.Screen) then
		local fromPause = Shop.Screen.m_fromPause
		Shop.Screen:Remove()
		Shop.Open({ fromPause = fromPause })
	end
end)

