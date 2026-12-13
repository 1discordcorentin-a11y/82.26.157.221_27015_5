-- oink.industries
-- lua source: addons/mrp_pause/lua/mrp_pause/cl_menu.lua


























local P = MRP.Pause

local styleVar = CreateClientConVar("mrp_pause_style", "", true, false,
	"Style du menu Echap : plein, colonne ou carte (vide : celui du serveur)")

local VALID = { plein = true, colonne = true, carte = true }

function MRP_Pause.StyleName()
	local own = styleVar:GetString()
	if VALID[own] then return own end

	local default = MRP_Pause.Setting("default_style", "plein")

	return VALID[default] and default or "plein"
end

 
function MRP_Pause.HomePage(style)
	if style == "colonne" then return nil end

	return MRP_Pause.Pages.home and "home" or nil
end

 
function MRP_Pause.PageOf(def)
	if not def then return nil end
	if isfunction(def.page) then return MRP_Pause.Safe(def.page, nil) end

	return def.page
end

local function inset(r, d)
	return { r[1] + d, r[2] + d, math.max(0, r[3] - d * 2), math.max(0, r[4] - d * 2) }
end

local MENU = {}

 
 
 

function MENU:Init()
	MRP_Pause.Menu = self

	self.m_style = MRP_Pause.StyleName()
	self.m_page = nil
	self.m_items = {}
	self.m_closing = false
	self.m_marker = { a = 0 }

	self:SetPos(0, 0)
	self:SetSize(ScrW(), ScrH())

	self.Nav = vgui.Create("Panel", self)

	self.NavHead = vgui.Create("Panel", self.Nav)
	self.NavHead:Dock(TOP)
	self.NavHead:SetMouseInputEnabled(false)
	self.NavHead.Paint = function(pnl, w, h) self:PaintHead(w, h) end

	self.NavFoot = vgui.Create("Panel", self.Nav)
	self.NavFoot:Dock(BOTTOM)

	self.NavList = vgui.Create("MRPScrollPanel", self.Nav)
	self.NavList:Dock(FILL)
	self.NavList:SetItemSpacing(2)

	self.PageHost = vgui.Create("Panel", self)

	self:Build()
	self:SetPage(MRP_Pause.HomePage(self.m_style), true)

	self:MakePopup()
	self:SetKeyboardInputEnabled(true)
	self:RequestFocus()

	 
	self:SetAlpha(0)

	MRP.Tween(P.In, MRP.Ease.OutCubic, function(v)
		if IsValid(self) and not self.m_closing then self:SetAlpha(255 * v) end
	end, nil, self)
end

function MENU:HeadLogo()
	return self.m_style == "plein" and MRP.LogoSize.Screen or MRP.LogoSize.Menu
end

function MENU:HeadTall()
	return MRP.S(self:HeadLogo()) + MRP.S(MRP.Space.XS) + MRP.LineHeight("Small")
		+ MRP.S(self.m_style == "plein" and MRP.Space.XXL or MRP.Space.XL)
end

function MENU:AddItem(parent, def, size)
	local item

	if parent == self.NavList then
		item = parent:Add("MRPPauseItem")
	else
		item = vgui.Create("MRPPauseItem", parent)
		item:Dock(TOP)
		item:DockMargin(0, 2, 0, 0)
	end

	item:Setup(def, size, self)
	self.m_items[#self.m_items + 1] = item

	return item
end

function MENU:Build()
	self.NavList:Clear()
	self.NavFoot:Clear()
	self.m_items = {}
	self.m_focusItem = nil

	local style = self.m_style
	local size = style == "carte" and "card" or "lg"

	self.NavHead:SetTall(self:HeadTall())

	for _, def in ipairs(MRP_Pause.EntriesOf("main")) do
		self:AddItem(self.NavList, def, size)
	end

	 
	if style == "colonne" then
		local links = MRP_Pause.EntriesOf("links")

		if #links > 0 then
			local sec = self.NavList:Add("MRPPauseSection")
			sec:SetLabel("Raccourcis")
			sec.m_indent = MRP.S(P.Indent)

			for _, def in ipairs(links) do self:AddItem(self.NavList, def, "sm") end
		end
	end

	 
	local footTall = MRP.S(MRP.Space.MD)

	for _, def in ipairs(MRP_Pause.EntriesOf("bottom")) do
		local item = self:AddItem(self.NavFoot, def, size)
		footTall = footTall + item:GetTall() + 2
	end

	footTall = footTall + self:BuildNetworks()

	local hint = vgui.Create("Panel", self.NavFoot)
	hint:Dock(TOP)
	hint:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	hint:SetTall(MRP.LineHeight("Micro"))
	hint:SetMouseInputEnabled(false)
	hint.Paint = function(_, w, h)
		MRP.Draw.Text(MRP.Truncate("Maj + Échap : menu de Garry's Mod", MRP.Font.Micro, w - MRP.S(P.Indent)),
			MRP.Font.Micro, MRP.S(P.Indent), h / 2, MRP.Color.TextDisabled,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	footTall = footTall + MRP.S(MRP.Space.SM) + hint:GetTall()
	self.NavFoot:SetTall(footTall)

	self:StaggerItems()
	self:RefreshActive()
end

 
 
 
 
 
function MENU:BuildNetworks()
	local list = MRP_Pause.Networks and MRP_Pause.Safe(MRP_Pause.Networks, {}) or {}
	if #list == 0 then return 0 end

	local size = MRP.S(40)
	local gap = MRP.S(MRP.Space.XS)
	local top = MRP.S(MRP.Space.SM)

	local row = vgui.Create("Panel", self.NavFoot)
	row:Dock(TOP)
	row:DockMargin(MRP.S(P.Indent) - MRP.S(MRP.Space.SM), top, 0, 0)
	row:SetTall(size)

	local buttons = {}

	for _, n in ipairs(list) do
		local b = vgui.Create("MRPButton", row)
		b:SetVariant("ghost")
		b:SetButtonSize("sm")
		b:SetIcon(n.icon)
		b:SetLabel("")
		b:SetSize(size, size)
		b:MRPTooltip(n.label)

		local url = n.url

		b.DoClick = function()
			MRP_Pause.Sound("click")
			gui.OpenURL(url)
		end

		buttons[#buttons + 1] = b
	end

	 
	 
	row.PerformLayout = function(pnl, w)
		local perLine = math.max(1, math.floor((w + gap) / (size + gap)))

		for i, b in ipairs(buttons) do
			local col, line = (i - 1) % perLine, math.floor((i - 1) / perLine)
			b:SetPos(col * (size + gap), line * (size + gap))
		end

		local lines = math.ceil(#buttons / perLine)
		local tall = lines * size + (lines - 1) * gap

		if pnl:GetTall() ~= tall and IsValid(self.NavFoot) then
			self.NavFoot:SetTall(self.NavFoot:GetTall() + tall - pnl:GetTall())
			pnl:SetTall(tall)
		end
	end

	return top + size
end

 
function MENU:StaggerItems()
	for i, item in ipairs(self.m_items) do
		item.m_enter = 0
		item:SetAlpha(0)

		MRP.Tween(P.In, MRP.Ease.OutCubic, function(v)
			if IsValid(item) then
				item.m_enter = v
				item:SetAlpha(255 * v)
			end
		end, nil, item, (i - 1) * P.Stagger)
	end
end

 
 
 
function MENU:Rebuild()
	self:SetSize(ScrW(), ScrH())
	self:Build()

	local page = self.m_page

	if page == nil then page = MRP_Pause.HomePage(self.m_style) end

	self.m_page = false    
	self:SetPage(page, true)
	self:InvalidateLayout(true)
end

function MENU:ApplyStyle(name)
	if not VALID[name] or name == self.m_style then return end

	RunConsoleCommand("mrp_pause_style", name)

	self.m_style = name
	self:Rebuild()
end

function MENU:GetStyle() return self.m_style end

 
 
 

function MENU:RefreshActive()
	for _, it in ipairs(self.m_items) do
		if IsValid(it) then
			it:SetActive(self.m_page and MRP_Pause.PageOf(it:GetDef()) == self.m_page)
		end
	end
end

function MENU:GetPage() return self.m_page or nil end

function MENU:SetPage(id, instant)
	if id ~= nil and not MRP_Pause.Pages[id] then id = nil end
	if self.m_page == id and (id == nil or IsValid(self.m_pagePanel)) then return end

	local old = self.m_pagePanel

	if IsValid(old) then
		old:SetMouseInputEnabled(false)

		if instant then old:Remove() else old:MRPFadeOut(MRP.Duration.Instant) end
	end

	self.m_page = id
	self.m_pagePanel = nil
	self:RefreshActive()

	if not id then return end

	local def = MRP_Pause.Pages[id]

	local pnl = vgui.Create("Panel", self.PageHost)
	pnl:Dock(FILL)
	self.m_pagePanel = pnl

	local head = vgui.Create("Panel", pnl)
	head:Dock(TOP)
	head:DockMargin(0, 0, 0, MRP.S(MRP.Space.LG))
	head:SetTall(MRP.LineHeight("H1") + MRP.S(MRP.Space.XXS) + MRP.LineHeight("Body"))
	head:SetMouseInputEnabled(false)
	head.Paint = function(_, w)
		MRP.Draw.Text(MRP.Truncate(def.title or "", MRP.Font.H1, w), MRP.Font.H1, 0, 0, MRP.Color.Text)

		local sub = isfunction(def.subtitle) and MRP_Pause.Safe(def.subtitle, nil) or def.subtitle

		if sub and sub ~= "" then
			MRP.Draw.Text(MRP.Truncate(sub, MRP.Font.Body, w), MRP.Font.Body, 0,
				MRP.LineHeight("H1") + MRP.S(MRP.Space.XXS), MRP.Color.TextMuted)
		end
	end

	 
	 
	local body = vgui.Create(def.bare and "Panel" or "MRPScrollPanel", pnl)
	body:Dock(FILL)
	if not def.bare then body:SetItemSpacing(MRP.Space.SM) end

	local ok, err = pcall(def.build, body, self)

	if not ok then
		ErrorNoHalt("[mrp_pause] page " .. id .. " : " .. tostring(err) .. "\n")

		local empty = vgui.Create("MRPEmptyState", body)
		empty:Dock(TOP)
		empty:SetIcon("warning")
		empty:SetTitle("Cette page n'a pas pu s'afficher")
		empty:SetDescription("Le reste du menu fonctionne. Signalez-le au staff.")
	end

	if instant then return end

	 
	pnl:SetAlpha(0)

	local slide = MRP.S(18)

	MRP.Tween(P.PageIn, MRP.Ease.OutCubic, function(v)
		if not IsValid(pnl) then return end

		pnl:SetAlpha(255 * v)
		pnl:DockMargin(math.floor(slide * (1 - v)), 0, 0, 0)
		pnl:InvalidateParent()
	end, nil, pnl)
end

 
 
 

function MENU:Activate(def)
	if not def or self.m_closing then return end

	local page = MRP_Pause.PageOf(def)

	if page then
		 
		if self.m_page == page then
			if self.m_style == "colonne" then self:SetPage(nil) end
			return
		end

		self:SetPage(page)
		return
	end

	if not isfunction(def.run) then return end

	if def.keepOpen then
		local ok, err = pcall(def.run, self)
		if not ok then ErrorNoHalt("[mrp_pause] " .. tostring(err) .. "\n") end
		return
	end

	 
	self:Close(true)

	local ok, err = pcall(def.run)
	if not ok then ErrorNoHalt("[mrp_pause] " .. tostring(err) .. "\n") end
end

 
function MENU:Back()
	local home = MRP_Pause.HomePage(self.m_style)

	if self.m_page ~= home then
		MRP.Play("Tab")
		self:SetPage(home)
		return
	end

	self:Close()
end

function MENU:Close(silent)
	if self.m_closing then return end
	self.m_closing = true

	if not silent then MRP_Pause.Sound("close") end
	if MRP.CloseMenu then MRP.CloseMenu() end

	self:SetMouseInputEnabled(false)
	self:SetKeyboardInputEnabled(false)

	 
	if MRP.Overlay then MRP.Overlay.Leave("mrp_pause") end

	local from = self:GetAlpha()

	MRP.Tween(P.Out, MRP.Ease.OutQuad, function(v)
		if IsValid(self) then self:SetAlpha(from * (1 - v)) end
	end, function()
		if IsValid(self) then self:Remove() end
	end, self)
end

function MENU:IsClosing() return self.m_closing end

function MENU:OnRemove()
	if MRP.Overlay then MRP.Overlay.Leave("mrp_pause") end
	if MRP_Pause.Menu == self then MRP_Pause.Menu = nil end
end

 
 
 

function MENU:FocusItem(item)
	self.m_focusItem = item

	for _, it in ipairs(self.m_items) do
		if IsValid(it) then it:SetFocused(it == item) end
	end
end

function MENU:Usable()
	local out = {}

	for _, it in ipairs(self.m_items) do
		if IsValid(it) and it:IsVisible() and it:IsUsable() then out[#out + 1] = it end
	end

	return out
end

function MENU:MoveFocus(dir)
	local list = self:Usable()
	if #list == 0 then return end

	local idx

	for i, it in ipairs(list) do
		if it == self.m_focusItem then idx = i break end
	end

	if idx then
		idx = (idx - 1 + dir) % #list + 1
	else
		idx = dir > 0 and 1 or #list
	end

	local item = list[idx]

	self:FocusItem(item)
	MRP.Play("Hover")

	if item:GetParent() == self.NavList:GetCanvas() then self.NavList:ScrollToChild(item) end
end

 
 
local function capturing()
	return MRP.Keys ~= nil and MRP.Keys.IsCapturing ~= nil and MRP.Keys.IsCapturing()
end

function MENU:OnKeyCodePressed(code)
	if capturing() then return true end

	if code == KEY_ESCAPE then
		MRP_Pause.Escape()
		return true
	end

	if code == KEY_UP or code == KEY_W then self:MoveFocus(-1) return true end
	if code == KEY_DOWN or code == KEY_S then self:MoveFocus(1) return true end

	if code == KEY_ENTER or code == KEY_PAD_ENTER or code == KEY_SPACE then
		local it = self.m_focusItem
		if IsValid(it) then it:Trigger(true) end
		return true
	end

	if code == KEY_BACKSPACE then
		self:Back()
		return true
	end
end

 
 
 

function MENU:PerformLayout(w, h)
	local S = MRP.S
	local st = self.m_style
	local m = S(P.Margin)
	local pad = S(P.Pad)
	local R = {}

	if st == "plein" then
		local navW = math.min(S(P.Nav), math.floor(w * 0.34))

		R.nav = { m, m, navW, h - m * 2 }
		R.navInner = R.nav

		local left = m + navW + S(P.Gap)
		local pw = math.min(w - left - m, math.floor(S(P.Page) * 1.4))

		R.page = { w - m - pw, m, pw, h - m * 2 }
		R.pageInner = inset(R.page, pad)
	elseif st == "colonne" then
		local navW = math.min(S(P.Nav), math.floor(w * 0.4))

		R.nav = { 0, 0, navW, h }
		R.navInner = inset(R.nav, pad)

		local left = navW + S(P.Gap)
		local pw = math.min(S(P.Page), w - left - m)
		local ph = math.min(h - m * 2, S(860))

		R.page = { left, math.floor((h - ph) / 2), pw, ph }
		R.pageInner = inset(R.page, pad)
	else
		local cw = math.min(S(P.CardW), w - S(48))
		local ch = math.min(S(P.CardH), h - S(48))
		local cx, cy = math.floor((w - cw) / 2), math.floor((h - ch) / 2)

		R.card = { cx, cy, cw, ch }

		local navW = math.min(S(P.NavCard), math.floor(cw * 0.36))

		R.nav = { cx, cy, navW, ch }
		R.navInner = inset(R.nav, pad)
		R.page = { cx + navW, cy, cw - navW, ch }
		R.pageInner = inset(R.page, pad)
	end

	self.m_rects = R

	local n, p = R.navInner, R.pageInner

	self.Nav:SetPos(n[1], n[2])
	self.Nav:SetSize(n[3], n[4])
	self.PageHost:SetPos(p[1], p[2])
	self.PageHost:SetSize(p[3], p[4])
end

function MENU:PaintHead(w, h)
	local size = MRP.S(self:HeadLogo())
	local x = MRP.S(P.Indent)

	local drawn = MRP.Logo.DrawWord(x - size * 0.08, 0, size)

	if drawn == 0 then
		MRP.Draw.Text("ModernlyRP", MRP.Font.H1, x, size / 2, MRP.Color.Text,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	 
	MRP.Draw.Text(MRP.Truncate("Le serveur continue de tourner autour de vous.", MRP.Font.Small, w - x),
		MRP.Font.Small, x, size + MRP.S(MRP.Space.XS), MRP.Color.TextMuted)
end

function MENU:Paint(w, h)
	local R = self.m_rects
	if not R then return end

	local st = self.m_style
	local pageA = MRP.Motion(self, "page", self.m_page and 1 or 0, P.Hover)

	if st == "plein" then
		MRP.Draw.Ambient(0, 0, w, h)
	elseif P.Blur > 0 then
		 
		MRP.Draw.Blur(self, P.Blur, P.BlurPass)
	end

	local edge = math.max(1, math.floor(MRP.S(1)))

	if st == "colonne" then
		local n = R.nav

		MRP.Draw.Box(n[1], n[2], n[3], n[4], MRP.Color.Base)
		MRP.Draw.Box(n[1] + n[3] - edge, 0, edge, h, MRP.Color.Border)
	elseif st == "carte" then
		local c, r = R.card, MRP.S(MRP.Radius.XL)
		local pad = MRP.S(P.Pad)

		MRP.Draw.RoundedBox(c[1], c[2], c[3], c[4], r, MRP.Color.Base)
		MRP.Draw.Outline(c[1], c[2], c[3], c[4], r, edge, MRP.Color.Border)
		MRP.Draw.Box(R.nav[1] + R.nav[3], c[2] + pad, edge, c[4] - pad * 2, MRP.Color.BorderSoft)
	end

	 
	if st ~= "carte" and pageA > 0.01 then
		local p, r = R.page, MRP.S(MRP.Radius.XL)
		local slide = MRP.S(16) * (1 - pageA)

		MRP.Draw.RoundedBox(p[1] + slide, p[2], p[3], p[4], r, MRP.Fade(MRP.Color.Surface, pageA))
		MRP.Draw.Outline(p[1] + slide, p[2], p[3], p[4], r, edge, MRP.Fade(MRP.Color.Border, pageA))
	end
end

 
function MENU:MarkerTarget()
	local focus = self.m_focusItem

	if IsValid(focus) and focus:IsVisible() and focus:IsUsable() then return focus end

	for _, it in ipairs(self.m_items) do
		if IsValid(it) and it.m_active then return it end
	end
end

function MENU:PaintMarker()
	local mk = self.m_marker
	local it = self:MarkerTarget()
	local ox, oy = self:LocalToScreen(0, 0)

	if IsValid(it) then
		local x, y = it:LocalToScreen(0, 0)
		local th = it:GetTall()
		local mh = th * 0.56
		local ty = y - oy + (th - mh) / 2

		if mk.a < 0.02 or not mk.y then
			mk.y, mk.h = ty, mh
		end

		mk.x = x - ox
		mk.y = MRP.Approach(mk.y, ty, P.Marquee)
		mk.h = MRP.Approach(mk.h, mh, P.Marquee)
		mk.a = MRP.Approach(mk.a, (it.m_enter or 1) >= 0.99 and 1 or 0, P.Marquee)
	else
		mk.a = MRP.Approach(mk.a, 0, P.Marquee)
	end

	if mk.a < 0.01 or not mk.x then return end

	 
	 
	local nx, ny = self.Nav:LocalToScreen(0, 0)
	ny = ny - oy

	local top = math.max(mk.y, ny)
	local bottom = math.min(mk.y + mk.h, ny + self.Nav:GetTall())
	local span = (bottom - top) * mk.a

	if span < 2 then return end

	local mw = MRP.S(P.Marker)

	MRP.Draw.GradientRounded(mk.x + MRP.S(4), top + (bottom - top - span) / 2, mw, span, mw / 2,
		MRP.Grad.Brand, 90)
end

function MENU:PaintOver(w, h)
	local R = self.m_rects
	if not R then return end

	 
	if self.m_style == "carte" then
		MRP.Draw.Spark(R.card[1], R.card[2])
	elseif self.m_style == "colonne" and self.m_page and IsValid(self.m_pagePanel) then
		MRP.Draw.Spark(R.page[1], R.page[2])
	end

	self:PaintMarker()
end

function MENU:Think()
	 
	if gui.IsGameUIVisible() and not self.m_closing then self:Close(true) end
end

vgui.Register("MRPPauseMenu", MENU, "EditablePanel")

 
 
 

function MRP_Pause.IsOpen()
	local m = MRP_Pause.Menu
	return IsValid(m) and not m:IsClosing()
end

function MRP_Pause.Open(page)
	local m = MRP_Pause.Menu

	if IsValid(m) and not m:IsClosing() then
		if page then m:SetPage(page) end
		return m
	end

	if IsValid(m) then m:Remove() end
	if MRP.CloseMenu then MRP.CloseMenu() end

	m = vgui.Create("MRPPauseMenu")

	if page then m:SetPage(page, true) end
	if MRP.Overlay then MRP.Overlay.Enter("mrp_pause") end

	MRP_Pause.Sound("open")

	return m
end

function MRP_Pause.Close(silent)
	local m = MRP_Pause.Menu
	if IsValid(m) then m:Close(silent) end
end

function MRP_Pause.Toggle()
	if MRP_Pause.IsOpen() then MRP_Pause.Close() else MRP_Pause.Open() end
end

concommand.Add("mrp_pause", function() MRP_Pause.Toggle() end, nil,
	"Ouvre ou ferme le menu Echap de ModernlyRP")

 
 
 

local nativeUntil = 0

 
 
 
function MRP_Pause.OpenNative(command)
	nativeUntil = RealTime() + 1

	MRP_Pause.Close(true)
	gui.ActivateGameUI()

	if command then
		timer.Simple(0, function() RunConsoleCommand("gamemenucommand", command) end)
	end
end

 
 
 

 
 
local function frameOwnsEscape()
	for _, p in ipairs(vgui.GetWorldPanel():GetChildren()) do
		if IsValid(p) and p ~= MRP_Pause.Menu and p:IsVisible()
			and p.m_closable == true and isfunction(p.HeaderHeight) then
			return true
		end
	end

	return false
end









local foreignFocus = 0

local function isOurs(panel)
	local m = MRP_Pause.Menu
	return IsValid(m) and (panel == m or panel:HasParent(m))
end

 
 
local function topOf(panel)
	local world = vgui.GetWorldPanel()
	local top = panel

	while IsValid(top) do
		local parent = top:GetParent()
		if not IsValid(parent) or parent == world then break end
		top = parent
	end

	return top
end

hook.Add("Think", "MRP_Pause.Focus", function()
	local f = vgui.GetKeyboardFocus()
	if not IsValid(f) or isOurs(f) then return end

	local top = topOf(f)

	if IsValid(top) and top:IsVisible() and f:IsVisible() and top:IsKeyboardInputEnabled() then
		foreignFocus = RealTime()
	end
end)

local lastEscape = 0

 
 
 
 
 
 
function MRP_Pause.Escape()
	if RealTime() < nativeUntil then return nil end
	if MRP_Pause.Setting("enabled", true) == false then return nil end

	local now = RealTime()
	if now - lastEscape < 0.15 then return false end
	lastEscape = now

	local m = MRP_Pause.Menu

	if IsValid(m) then
		 
		if capturing() then return false end
		if not m:IsClosing() then m:Back() end
		return false
	end

	if frameOwnsEscape() then return false end
	if now - foreignFocus < 0.2 then return false end
	if not IsValid(LocalPlayer()) then return nil end

	MRP_Pause.Open()

	return false
end








local function install()
	local gm = GAMEMODE
	if not gm then return end

	if gm.MRPPauseBase == nil then gm.MRPPauseBase = gm.OnPauseMenuShow or false end

	function gm:OnPauseMenuShow()
		local res = MRP_Pause.Escape()
		if res ~= nil then return res end

		local base = self.MRPPauseBase
		if base then return base(self) end

		return true
	end
end

 
 
hook.Add("Initialize", "MRP_Pause.Install", function() install() end)

if GAMEMODE then install() end

hook.Add("OnScreenSizeChanged", "MRP_Pause.Resize", function()
	local m = MRP_Pause.Menu
	if IsValid(m) and not m:IsClosing() then m:Rebuild() end
end)

