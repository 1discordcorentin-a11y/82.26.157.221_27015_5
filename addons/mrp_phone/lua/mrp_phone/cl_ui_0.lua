-- oink.industries
-- lua source: addons/mrp_phone/lua/mrp_phone/cl_ui.lua



















local P = MRP_Phone
local Draw = MRP.Draw
local T = MRP.Phone

P.UI = P.UI or {}
local UI = P.UI

 
 
 







function UI.IconChip(x, y, size, icon, accent, radius)
	accent = accent or P.Accent()
	radius = radius or P.S(MRP.Radius.MD)

	Draw.RoundedBox(x, y, size, size, radius, MRP.Alpha(accent.col, 40))
	MRP.Icon(icon, x + size * 0.2, y + size * 0.2, size * 0.6, accent.col)
end






function UI.AppIcon(x, y, size, icon, accent, radius)
	accent = accent or P.Accent()
	radius = radius or size * 0.28

	Draw.GradientRounded(x, y, size, size, radius, accent.grad)
	MRP.Icon(icon, x + size * 0.2, y + size * 0.2, size * 0.6, accent.ink)
end

 
function UI.Edge(x, y, w, h, r, thickness, col)
	Draw.Clip(x, y, w, h, r, Draw.Box, x, y, thickness, h, col)
end

 
function UI.Switch(x, y, w, h, t, accent, enabled)
	accent = accent or P.Accent()

	local alpha = enabled == false and MRP.Opacity.Disabled or 1

	Draw.RoundedBox(x, y, w, h, h / 2, MRP.Alpha(MRP.Color.ControlBg, 255 * alpha))
	Draw.Outline(x, y, w, h, h / 2, MRP.S(1), MRP.Color.BorderSoft)

	 
	 
	if t > 0.01 then
		Draw.RoundedBox(x, y, w, h, h / 2, MRP.Alpha(accent.col, 255 * t * alpha))
	end

	local pad = MRP.S(3)
	local d = h - pad * 2
	local kx = x + pad + (w - pad * 2 - d) * t
	local knob = MRP.Mix(MRP.Color.TextSoft, accent.ink, t)

	Draw.Circle(kx + d / 2, y + h / 2, d / 2, MRP.Alpha(knob, 255 * alpha))
end

 
 
 
function UI.Bar(x, y, w, h, frac, col)
	frac = math.Clamp(frac or 0, 0, 1)

	Draw.RoundedBox(x, y, w, h, h / 2, MRP.Color.ControlBg)

	if frac > 0 then
		Draw.RoundedBox(x, y, math.max(h, w * frac), h, h / 2, col or MRP.Color.Text)
	end
end

 
function UI.Spinner(cx, cy, r, col)
	local a = (RealTime() * 300) % 360
	Draw.Arc(cx, cy, r, MRP.S(3), a, a + 250, col or P.Accent().col)
end

 
 
 

local PAGE = {}

function PAGE:Init()
	self.Scroll = vgui.Create("MRPScrollPanel", self)
	self.Scroll:Dock(FILL)

	local pad = P.S(T.Pad)
	self.Scroll:GetCanvas():DockPadding(pad, MRP.S(4), pad, pad * 2)
end

 
function PAGE:Add(class, gap)
	local panel = isstring(class) and vgui.Create(class) or class

	panel:SetParent(self.Scroll:GetCanvas())
	panel:Dock(TOP)
	panel:DockMargin(0, 0, 0, MRP.S(gap or MRP.Space.MD))

	return panel
end

 
function PAGE:Section(text)
	 
	local lbl = self:Add("MRPPanel", MRP.Space.XS)
	lbl:SetMouseInputEnabled(false)
	lbl:SetTall(draw.GetFontHeight(P.F("caption")) + MRP.S(2))
	lbl.Paint = function(_, w, h)
		Draw.Text(MRP.Upper(text), P.F("caption"), MRP.S(6), h / 2, MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	return lbl
end

function PAGE:Group()
	return self:Add("MRPPhoneGroup")
end

 
function PAGE:Clear()
	self.Scroll:GetCanvas():Clear()
end

function PAGE:Paint(w, h)
	Draw.Box(0, 0, w, h, MRP.Color.Base)
end

 
function PAGE:ScrollFraction()
	local bar = IsValid(self.Scroll) and self.Scroll:GetVBar()
	local range = bar and tonumber(bar.CanvasSize) or 0

	return range > 1 and math.Clamp(bar:GetScroll() / range, 0, 1) or 0
end

 
 
 
 
function PAGE:RestoreScroll(frac)
	if not frac or frac <= 0 then return end

	self.m_restore = { frac = frac, untilT = RealTime() + 0.3 }
end

function PAGE:Think()
	local r = self.m_restore
	if not r then return end

	local bar = IsValid(self.Scroll) and self.Scroll:GetVBar()
	if bar then bar:SetScroll(r.frac * (tonumber(bar.CanvasSize) or 0)) end

	if RealTime() > r.untilT then self.m_restore = nil end
end

vgui.Register("MRPPhonePage", PAGE, "Panel")

 
 
 

local GROUP = {}

function GROUP:Init()
	self:SetTall(0)
end

function GROUP:Row(opts)
	local row = vgui.Create("MRPPhoneRow", self)
	row:Dock(TOP)
	row:Setup(opts or {})
	self:InvalidateLayout()

	return row
end

function GROUP:PerformLayout()
	local total = 0

	for _, c in ipairs(self:GetChildren()) do
		if c:IsVisible() then total = total + c:GetTall() end
	end

	if math.abs(total - self:GetTall()) > 0.5 then
		self:SetTall(total)

		local parent = self:GetParent()
		if IsValid(parent) then parent:InvalidateLayout() end
	end
end

function GROUP:Paint(w, h)
	Draw.RoundedBox(0, 0, w, h, P.S(T.Card), MRP.Color.Surface)
end

 
function GROUP:PaintOver(w, h)
	local children = self:GetChildren()
	local inset = P.S(T.Pad)

	for i = 1, #children - 1 do
		local c = children[i]

		if c:IsVisible() then
			local y = c:GetY() + c:GetTall()
			local x = inset + (c.m_icon and (P.S(30) + MRP.S(MRP.Space.SM)) or 0)
			Draw.Box(x, y, w - x, MRP.S(1), MRP.Color.BorderSoft)
		end
	end
end

vgui.Register("MRPPhoneGroup", GROUP, "Panel")

 
 
 

local ROW = {}

function ROW:Init()
	self:SetText("")
	self:SetCursor("hand")
	self.m_title = ""
	self.m_switch = P.SpringAt(0)
end

 
 
 
function ROW:Setup(opts)
	self.m_icon = opts.icon
	self.m_accent = opts.accent and P.AccentOf(opts.accent) or nil
	self.m_title = opts.title or ""
	self.m_sub = opts.sub
	self.m_value = opts.value
	self.m_chevron = opts.chevron
	self.m_toggle = opts.toggle
	self.m_danger = opts.danger
	self.m_locked = opts.locked
	self.m_check = opts.check
	self.OnClickRow = opts.onClick
	self.OnToggle = opts.onToggle

	if opts.toggle ~= nil then self.m_switch = P.SpringAt(opts.toggle and 1 or 0) end

	local h = P.S(T.Row)
	if self.m_sub then h = h + draw.GetFontHeight(P.F("sub")) * 0.6 end

	self:SetTall(math.floor(h))

	return self
end

function ROW:SetValue(v) self.m_value = v end
function ROW:SetSub(v) self.m_sub = v end
function ROW:SetTitle(v) self.m_title = v end
function ROW:SetToggle(v) self.m_toggle = v and true or false end
function ROW:SetCheck(v) self.m_check = v and true or false end

function ROW:DoClick()
	if self.m_locked then
		MRP.Play("Warning")
		return P.OS and P.OS.Toast("Réservé aux rangs VIP.", "warning")
	end

	if self.m_toggle ~= nil then
		self.m_toggle = not self.m_toggle
		MRP.Play(self.m_toggle and "ToggleOn" or "ToggleOff")
		if self.OnToggle then self:OnToggle(self.m_toggle) end
		return
	end

	MRP.Play("Click")
	if self.OnClickRow then self:OnClickRow() end
end

function ROW:Paint(w, h)
	local hover = MRP.Motion(self, "hover", (self:IsHovered() or self:IsDown()) and 1 or 0, MRP.Speed.Fast)
	if hover > 0.01 then
		Draw.RoundedBox(MRP.S(3), MRP.S(2), w - MRP.S(6), h - MRP.S(4), P.S(T.Card) - MRP.S(3),
			MRP.Alpha(MRP.Color.HoverWash, MRP.Color.HoverWash.a * hover))
	end

	local pad = P.S(T.Pad)
	local x = pad

	if self.m_icon then
		local s = P.S(30)
		local g = s * (1 + 0.1 * hover)
		UI.IconChip(x - (g - s) / 2, (h - g) / 2, g, self.m_icon, self.m_accent or (self.m_danger and { col = MRP.Color.Danger }) or nil)
		x = x + s + MRP.S(MRP.Space.SM)
	end

	 
	local right = w - pad

	if self.m_toggle ~= nil then
		local sw, sh = P.S(44), P.S(26)
		local t = P.Spring(self.m_switch, self.m_toggle and 1 or 0, T.Spring)
		UI.Switch(right - sw, (h - sh) / 2, sw, sh, t, nil, not self.m_locked)
		right = right - sw - MRP.S(MRP.Space.SM)
	end

	if self.m_locked then
		local s = P.S(16)
		MRP.Icon("lock", right - s, (h - s) / 2, s, MRP.Color.TextMuted)
		right = right - s - MRP.S(MRP.Space.XS)
	end

	if self.m_check then
		local s = P.S(18)
		MRP.Icon("check", right - s, (h - s) / 2, s, P.Accent().col)
		right = right - s - MRP.S(MRP.Space.XS)
	end

	if self.m_chevron then
		local s = P.S(16)
		MRP.Icon("chevronright", right - s, (h - s) / 2, s, MRP.Color.TextMuted)
		right = right - s - MRP.S(MRP.Space.XS)
	end

	if self.m_value and self.m_value ~= "" then
		local txt = MRP.Truncate(tostring(self.m_value), P.F("body"), (right - x) * 0.5)
		local tw = Draw.Text(txt, P.F("body"), right, h / 2, MRP.Color.TextMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		right = right - tw - MRP.S(MRP.Space.SM)
	end

	local col = self.m_danger and MRP.Color.Danger or MRP.Color.Text
	local avail = right - x

	if self.m_sub then
		local fh = draw.GetFontHeight(P.F("title"))
		local sh = draw.GetFontHeight(P.F("sub"))
		local top = (h - fh - sh) / 2

		Draw.Text(MRP.Truncate(self.m_title, P.F("title"), avail), P.F("title"), x, top, col)
		Draw.Text(MRP.Truncate(tostring(self.m_sub), P.F("sub"), avail), P.F("sub"), x, top + fh, MRP.Color.TextMuted)
	else
		Draw.Text(MRP.Truncate(self.m_title, P.F("title"), avail), P.F("title"), x, h / 2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

vgui.Register("MRPPhoneRow", ROW, "DButton")

 
 
 

local SEG = {}

function SEG:Init()
	self.m_options = {}
	self.m_value = nil
	self.m_pos = P.SpringAt(0)
	self:SetTall(P.S(40))
	self:SetCursor("hand")
end

 
function SEG:Setup(options, value, onChange)
	self.m_options = options
	self.m_value = value
	self.OnChangeValue = onChange

	for i, o in ipairs(options) do
		if o.id == value then self.m_pos = P.SpringAt(i - 1) end
	end

	return self
end

function SEG:OnMousePressed(code)
	if code ~= MOUSE_LEFT then return end

	local n = #self.m_options
	if n == 0 then return end

	local mx = self:CursorPos()
	local i = math.Clamp(math.floor(mx / (self:GetWide() / n)) + 1, 1, n)
	local o = self.m_options[i]

	if o.locked then
		MRP.Play("Warning")
		return P.OS and P.OS.Toast("Réservé aux rangs VIP.", "warning")
	end

	if o.id == self.m_value then return end

	self.m_value = o.id
	MRP.Play("Select")
	if self.OnChangeValue then self.OnChangeValue(o.id) end
end

function SEG:Paint(w, h)
	local n = #self.m_options
	if n == 0 then return end

	 
	Draw.RoundedBox(0, 0, w, h, P.S(MRP.Radius.MD), MRP.Color.ControlBg)

	local idx = 0
	for i, o in ipairs(self.m_options) do
		if o.id == self.m_value then idx = i - 1 end
	end

	local cw = w / n
	local pos = P.Spring(self.m_pos, idx, T.Spring)
	local pad = MRP.S(3)

	 
	 
	local sx, sy, sw, sh = pos * cw + pad, pad, cw - pad * 2, h - pad * 2
	Draw.RoundedBox(sx, sy, sw, sh, P.S(MRP.Radius.SM), MRP.Color.SurfaceHover)
	Draw.Outline(sx, sy, sw, sh, P.S(MRP.Radius.SM), MRP.S(MRP.Stroke.Thin), MRP.Color.Text)

	for i, o in ipairs(self.m_options) do
		local on = 1 - math.Clamp(math.abs(pos - (i - 1)), 0, 1)
		local col = MRP.Mix(o.locked and MRP.Color.TextDisabled or MRP.Color.TextSoft, MRP.Color.Text, on)
		local cx = (i - 0.5) * cw

		Draw.Text(o.name, P.F("sub"), cx, h / 2, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

vgui.Register("MRPPhoneSegmented", SEG, "Panel")

 
 
 

local TILES = {}

function TILES:Init()
	self.m_items = {}
	self.m_cols = 3
	self.m_ratio = 1
	self.m_label = true
	self.m_hover = nil
	self:SetCursor("hand")
end

 
 
 
function TILES:Setup(items, value, cols, ratio, paint, onPick, label)
	self.m_items = items
	self.m_value = value
	self.m_cols = cols or 3
	self.m_ratio = ratio or 1
	self.m_paintTile = paint
	self.OnPick = onPick
	self.m_label = label ~= false
	self:InvalidateLayout(true)

	return self
end

function TILES:Metrics(w)
	local gap = MRP.S(MRP.Space.SM)
	local tw = (w - gap * (self.m_cols - 1)) / self.m_cols
	local th = tw / self.m_ratio
	local lh = self.m_label and (draw.GetFontHeight(P.F("caption")) + MRP.S(4)) or 0

	return gap, tw, th, lh
end

function TILES:PerformLayout(w)
	local gap, _, th, lh = self:Metrics(w)
	local rows = math.ceil(#self.m_items / self.m_cols)
	local h = rows * (th + lh) + math.max(0, rows - 1) * gap

	if math.abs(h - self:GetTall()) > 0.5 then
		self:SetTall(h)
		local parent = self:GetParent()
		if IsValid(parent) then parent:InvalidateLayout() end
	end
end

function TILES:HitIndex()
	local mx, my = self:CursorPos()
	local gap, tw, th, lh = self:Metrics(self:GetWide())
	local col = math.floor(mx / (tw + gap))
	local row = math.floor(my / (th + lh + gap))

	if mx - col * (tw + gap) > tw or my - row * (th + lh + gap) > th + lh then return nil end

	local i = row * self.m_cols + col + 1
	return self.m_items[i] and i or nil
end

function TILES:OnMousePressed(code)
	if code ~= MOUSE_LEFT then return end

	local i = self:HitIndex()
	if not i then return end

	local it = self.m_items[i]

	if it.locked then
		MRP.Play("Warning")
		return P.OS and P.OS.Toast("Réservé aux rangs VIP.", "warning")
	end

	self.m_value = it.id
	MRP.Play("Select")
	if self.OnPick then self.OnPick(it.id) end
end

function TILES:Paint(w)
	local gap, tw, th, lh = self:Metrics(w)
	local hot = self:IsHovered() and self:HitIndex()
	local r = P.S(MRP.Radius.XL)

	for i, it in ipairs(self.m_items) do
		local c = (i - 1) % self.m_cols
		local rr = math.floor((i - 1) / self.m_cols)
		local x = c * (tw + gap)
		local y = rr * (th + lh + gap)

		local sel = MRP.Motion(self, "sel" .. i, it.id == self.m_value and 1 or 0, MRP.Speed.Fast)
		local hov = MRP.Motion(self, "hov" .. i, hot == i and 1 or 0, MRP.Speed.Fast)

		 
		 
		 
		local inset = MRP.S(4) * sel - MRP.S(1.5) * hov
		self.m_paintTile(it, x + inset, y + inset, tw - inset * 2, th - inset * 2, r - inset)

		if sel > 0.01 then
			surface.SetAlphaMultiplier(sel)
			Draw.Outline(x, y, tw, th, r, MRP.S(MRP.Stroke.Thin), MRP.Color.Text)
			surface.SetAlphaMultiplier(1)
		end

		 
		 
		if it.locked then
			local s = P.S(22)
			Draw.RoundedBox(x + tw - s - MRP.S(6), y + MRP.S(6), s, s, s / 2, MRP.Color.OverlayBg)
			MRP.Icon("lock", x + tw - s - MRP.S(6) + s * 0.2, y + MRP.S(6) + s * 0.2, s * 0.6, MRP.Color.OverlayText)
		end

		if self.m_label then
			Draw.Text(MRP.Truncate(it.name, P.F("caption"), tw), P.F("caption"), x + tw / 2, y + th + MRP.S(3),
				it.id == self.m_value and MRP.Color.Text or MRP.Color.TextMuted, TEXT_ALIGN_CENTER)
		end
	end
end

vgui.Register("MRPPhoneTiles", TILES, "Panel")

 
 
 

local STATE = {}

function STATE:Init()
	self:SetTall(P.S(180))
	self.m_kind = "loading"
end

function STATE:Setup(kind, text, icon)
	self.m_kind = kind
	self.m_text = text
	self.m_icon = icon
	return self
end

function STATE:Paint(w, h)
	local cy = h * 0.4

	if self.m_kind == "loading" then
		UI.Spinner(w / 2, cy, P.S(16))
	else
		local s = P.S(40)
		MRP.Icon(self.m_icon or (self.m_kind == "error" and "warning" or "info"), (w - s) / 2, cy - s / 2, s,
			self.m_kind == "error" and MRP.Color.Danger or MRP.Color.TextMuted)
	end

	if self.m_text then
		local lines = MRP.WrapText(self.m_text, P.F("sub"), w - P.S(40))
		local lh = draw.GetFontHeight(P.F("sub"))

		for i, line in ipairs(lines) do
			Draw.Text(line, P.F("sub"), w / 2, cy + P.S(30) + (i - 1) * lh, MRP.Color.TextMuted, TEXT_ALIGN_CENTER)
		end
	end
end

vgui.Register("MRPPhoneState", STATE, "Panel")

 
 
 
 
 
 

 
local function inkOf(grad)
	for _, a in ipairs(MRP.Accent) do
		if a.grad == grad then return a.ink end
	end
end







local function resolveInk(self, hover, press)
	local grad, bg, border, col = self.MRPResolve(self, hover, press)
	if grad and self.m_variant == "primary" then col = inkOf(grad) or col end

	return grad, bg, border, col
end

function UI.Button(parent, label, icon, onClick, variant)
	local b = vgui.Create("MRPButton", parent)
	b:SetLabel(label)
	if icon then b:SetIcon(icon) end
	b:SetVariant(variant or "primary")
	if (variant or "primary") == "primary" then b:SetGradient(P.Accent().grad) end
	b.MRPResolve = b.Resolve
	b.Resolve = resolveInk
	b.DoClick = function() if onClick then onClick(b) end end

	return b
end

 
 
 
 
 
 
 
 

local APP = {}

function APP:Init()
	self.m_stack = {}
	self.m_timers = {}

	self.Header = vgui.Create("Panel", self)
	self.Header:Dock(TOP)
	self.Header:SetTall(P.S(T.Header) + P.S(T.StatusBar))
	self.Header.Paint = function(_, w, h) self:PaintHeader(w, h) end
	self.Header.OnMousePressed = function(_, code)
		if code ~= MOUSE_LEFT then return end

		local mx = self.Header:CursorPos()
		if mx < P.S(56) and #self.m_stack > 1 then self:Pop() end
	end

	self.Body = vgui.Create("Panel", self)
	self.Body:Dock(FILL)
	self.Body.PerformLayout = function(_, w, h)
		for i, pg in ipairs(self.m_stack) do
			pg.panel:SetSize(w, h)
		end
	end
end

function APP:Setup(app)
	self.App = app
	self.Id = app.id

	self:Push(app.name, function(page) app.build(page, self) end, true)

	return self
end

 
function APP:Request(action, args, cb)
	P.Request(self.Id, action, args, function(ok, msg, data)
		if not IsValid(self) then return end
		if cb then cb(ok, msg, data) end
	end)
end

 
function APP:Every(every, fn)
	self.m_timers[#self.m_timers + 1] = { every = every, fn = fn, next = RealTime() + every }
end

function APP:Think()
	local now = RealTime()

	 
	local want = self:HeaderTall()
	if self.Header:GetTall() ~= want then
		self.Header:SetTall(want)
		self:InvalidateLayout(true)
	end

	for _, t in ipairs(self.m_timers) do
		if now >= t.next then
			t.next = now + t.every
			t.fn()
		end
	end

	for i, pg in ipairs(self.m_stack) do
		local x = P.Spring(pg.x, pg.target, T.Spring)
		pg.panel:SetX(math.floor(x * self.Body:GetWide()))

		if pg.closing and math.abs(x - pg.target) < 0.01 then
			pg.panel:Remove()
			table.remove(self.m_stack, i)
			break
		end
	end
end

 
 
 
function APP:HeaderTall(depth)
	if self.App and self.App.immersive and (depth or self:Depth()) <= 1 then return 0 end

	return P.S(T.Header) + P.S(T.StatusBar)
end

 
 
 
function APP:Push(title, build, instant)
	local page = vgui.Create("MRPPhonePage", self.Body)
	page:SetSize(self.Body:GetWide(), self.Body:GetTall())

	 
	local entry = { panel = page, title = title, build = build, x = P.SpringAt(instant and 0 or 1), target = 0 }

	local prev = self.m_stack[#self.m_stack]
	if prev then prev.target = -0.3 end

	self.m_stack[#self.m_stack + 1] = entry
	build(page, self)

	if not instant then MRP.Play("Tab") end

	return page
end

 
 
 
 
 
 
 
function APP:Refit()
	local live = {}

	for _, pg in ipairs(self.m_stack) do
		if pg.closing then
			if IsValid(pg.panel) then pg.panel:Remove() end
		else
			live[#live + 1] = pg
		end
	end

	 
	 
	self.Ref, self.pendingRef = nil, nil

	 
	self.m_stack, self.m_timers = {}, {}

	self.Header:SetTall(self:HeaderTall(#live))
	self:InvalidateLayout(true)

	for i, pg in ipairs(live) do
		local frac = IsValid(pg.panel) and pg.panel.ScrollFraction and pg.panel:ScrollFraction() or 0
		if IsValid(pg.panel) then pg.panel:Remove() end

		local page = vgui.Create("MRPPhonePage", self.Body)
		page:SetSize(self.Body:GetWide(), self.Body:GetTall())

		local at = i == #live and 0 or -0.3
		self.m_stack[#self.m_stack + 1] = { panel = page, title = pg.title, build = pg.build, x = P.SpringAt(at), target = at }

		if pg.build then pg.build(page, self) end
		page:RestoreScroll(frac)
	end
end

function APP:Pop()
	local n = #self.m_stack
	if n <= 1 then return false end

	local top = self.m_stack[n]
	if top.closing then return false end

	top.target = 1
	top.closing = true
	self.m_stack[n - 1].target = 0

	MRP.Play("Tab")

	return true
end

 
function APP:SetTitle(page, title)
	for _, pg in ipairs(self.m_stack) do
		if pg.panel == page then pg.title = title end
	end
end

function APP:Depth()
	local n = 0
	for _, pg in ipairs(self.m_stack) do
		if not pg.closing then n = n + 1 end
	end
	return n
end

 
function APP:Top()
	for i = #self.m_stack, 1, -1 do
		if not self.m_stack[i].closing then return self.m_stack[i].panel end
	end
end

function APP:PaintHeader(w, h)
	Draw.Box(0, 0, w, h, MRP.Color.Base)

	local top = P.S(T.StatusBar)
	local cy = top + (h - top) / 2
	local x = P.S(T.Pad)

	local depth = self:Depth()
	local entry = self.m_stack[#self.m_stack]
	for i = #self.m_stack, 1, -1 do
		if not self.m_stack[i].closing then entry = self.m_stack[i] break end
	end

	if depth > 1 then
		local s = P.S(22)
		local hover = MRP.Motion(self, "back", self.Header:IsHovered() and select(1, self.Header:CursorPos()) < P.S(56) and 1 or 0, MRP.Speed.Fast)
		MRP.Icon("chevronleft", x - MRP.S(4), cy - s / 2, s, MRP.Mix(P.Accent().col, MRP.Color.Text, hover * 0.3))
		x = x + s + MRP.S(2)
	end

	Draw.Text(MRP.Truncate(entry and entry.title or "", P.F("head"), w - x - P.S(T.Pad)), P.F("head"), x, cy,
		MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

function APP:Paint(w, h)
	Draw.Box(0, 0, w, h, MRP.Color.Base)
end

vgui.Register("MRPPhoneApp", APP, "Panel")

