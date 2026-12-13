-- oink.industries
-- lua source: addons/mrp_pause/lua/mrp_pause/cl_item.lua














local P = MRP.Pause

 
 
 
 
 
 
 

local SOUNDS = {
	click = { path = "modernlyrp/pause/click_01.ogg", fallback = "Click" },
	open  = { path = "modernlyrp/pause/open_01.ogg",  fallback = "Open" },
	close = { path = "modernlyrp/pause/close_01.ogg", fallback = "Close" },
}

local present = {}

function MRP_Pause.Sound(kind)
	local def = SOUNDS[kind]
	if not def then return end

	if present[kind] == nil then
		present[kind] = file.Exists("sound/" .. def.path, "GAME")
	end

	MRP.Play(present[kind] and def.path or def.fallback)
end

 
function MRP_Pause.SoundRefresh()
	present = {}
end

 
 
 

local RIPPLE = 0.45    

 
local function paintRipples(panel, w, h, r, col, oy)
	local list = panel.m_ripples
	if not list or #list == 0 then return end

	local now = RealTime()
	local reach = math.sqrt(w * w + h * h)

	oy = oy or 0

	MRP.Draw.Clip(0, oy, w, h, r, function()
		for i = #list, 1, -1 do
			local rp = list[i]
			local t = (now - rp.t) / RIPPLE

			if t >= 1 then
				table.remove(list, i)
			else
				local e = MRP.Ease.OutCubic(t)

				MRP.Draw.Circle(rp.x, rp.y, reach * e, MRP.Fade(col, (1 - t) * 0.9))
			end
		end
	end)
end

local function addRipple(panel)
	local x, y = panel:CursorPos()

	panel.m_ripples = panel.m_ripples or {}
	table.insert(panel.m_ripples, { x = x, y = y, t = RealTime() })
end

 
local function shakeOffset(panel)
	local t0 = panel.m_shake
	if not t0 then return 0 end

	local e = RealTime() - t0

	if e >= 0.32 then
		panel.m_shake = nil
		return 0
	end

	return math.sin(e * 55) * MRP.S(5) * (1 - e / 0.32)
end

 
 
 

local ITEM = {}

local SIZES = {
	lg   = { tall = "ItemLg",   font = "H2",         icon = "Icon",   base = "TextSoft" },
	card = { tall = "ItemCard", font = "H3",         icon = "Icon",   base = "TextSoft" },
	sm   = { tall = "ItemSm",   font = "BodyStrong", icon = "IconSm", base = "TextMuted" },
}

function ITEM:Init()
	 
	 
	self:SetText("")
	self:SetCursor("hand")

	self.m_def = nil
	self.m_size = "lg"
	self.m_active = false
	self.m_focus = false
	self.m_enter = 1
	self.m_ripples = {}
end

function ITEM:Setup(def, size, menu)
	self.m_def = def
	self.m_size = SIZES[size] and size or "lg"
	self.m_menu = menu

	self:SetTall(MRP.S(P[SIZES[self.m_size].tall]))

	return self
end

function ITEM:GetDef() return self.m_def end

function ITEM:IsUsable()
	return self.m_def ~= nil and MRP_Pause.IsEnabled(self.m_def)
end

function ITEM:SetActive(on) self.m_active = on and true or false end
function ITEM:SetFocused(on) self.m_focus = on and true or false end

function ITEM:OnCursorEntered()
	if not self:IsUsable() then return end

	MRP.Play("Hover")

	 
	 
	if IsValid(self.m_menu) then self.m_menu:FocusItem(self, true) end
end

 
 
 
function ITEM:Trigger(fromKeyboard)
	if not self:IsUsable() then
		self.m_shake = RealTime()
		MRP.Play("ToggleOff")
		return
	end

	if fromKeyboard then
		self.m_ripples = self.m_ripples or {}
		table.insert(self.m_ripples, { x = self:GetWide() * 0.2, y = self:GetTall() / 2, t = RealTime() })
	else
		addRipple(self)
	end

	MRP_Pause.Sound("click")

	if IsValid(self.m_menu) then self.m_menu:Activate(self.m_def, self) end
end

function ITEM:DoClick()
	self:Trigger(false)
end

function ITEM:Paint(w, h)
	local def = self.m_def
	if not def then return end

	local size = SIZES[self.m_size]
	local usable = self:IsUsable()
	local danger = def.tone == "danger"

	local lit = usable and (self:IsHovered() or self.m_focus)
	local hov = MRP.Motion(self, "hover", lit and 1 or 0, P.Hover)
	local press = MRP.Motion(self, "press", (usable and self:IsDown()) and 1 or 0, MRP.Speed.Snap)
	local act = MRP.Motion(self, "active", self.m_active and 1 or 0, P.Hover)
	local glow = math.max(hov, act)

	local r = MRP.S(MRP.Radius.MD)
	local enter = self.m_enter or 1
	local dx = -MRP.S(P.Slide) * (1 - enter) + shakeOffset(self)

	 
	local wash = math.max(hov, act * 0.65)

	if wash > 0.01 then
		MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Fade(MRP.Color.HoverWash, wash))
	end

	paintRipples(self, w, h, r, danger and MRP.Color.DangerSoft or MRP.Color.PrimarySoft)

	 
	local x = MRP.S(P.Indent) + MRP.S(P.Shift) * hov + MRP.S(3) * press + dx
	local cy = h / 2

	local hot = danger and MRP.Color.Danger or MRP.Color.Text
	local textCol = usable and MRP.Mix(MRP.Color[size.base], hot, glow) or MRP.Color.TextDisabled
	local iconCol = usable
		and MRP.Mix(MRP.Color.TextMuted, danger and MRP.Color.Danger or MRP.Color.Accent, glow)
		or MRP.Color.TextDisabled

	if def.icon then
		local is = MRP.S(P[size.icon])

		MRP.Icon(def.icon, x, cy - is / 2, is, iconCol)
		x = x + is + MRP.S(MRP.Space.MD)
	end

	 
	local right = w - MRP.S(MRP.Space.MD)
	local badge = MRP_Pause.BadgeOf(def)

	if badge and badge ~= "" then
		local font = MRP.Font.Micro
		local bw = MRP.TextWidth(badge, font) + MRP.S(MRP.Space.SM) * 2
		local bh = MRP.S(24)

		right = right - bw
		MRP.Draw.RoundedBox(right, cy - bh / 2, bw, bh, bh / 2, MRP.Color.PrimarySoft)
		MRP.Draw.Text(badge, font, right + bw / 2, cy, MRP.Color.Accent,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		right = right - MRP.S(MRP.Space.SM)
	elseif def.external then
		local is = MRP.S(16)

		right = right - is
		MRP.Icon("external", right, cy - is / 2, is,
			MRP.Mix(MRP.Color.TextDisabled, MRP.Color.TextMuted, hov))
		right = right - MRP.S(MRP.Space.SM)
	elseif def.page then
		local is = MRP.S(18)
		local a = math.max(hov, act)

		if a > 0.01 then
			MRP.Icon("chevronright", right - is - MRP.S(10) * (1 - hov), cy - is / 2, is,
				MRP.Fade(iconCol, a))
		end

		right = right - is - MRP.S(MRP.Space.SM)
	end

	local font = MRP.Font[size.font]

	MRP.Draw.Text(MRP.Truncate(def.label, font, math.max(0, right - x)), font, x, cy,
		textCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

vgui.Register("MRPPauseItem", ITEM, "DButton")

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

local CARD = {}






local function cardRise()
	return MRP.S(2)
end

function CARD:Init()
	self:SetText("")
	self:SetCursor("hand")

	self.m_opt = {}
	self.m_ripples = {}
	self.m_lines = {}
	self.m_linesFor = nil
end

function CARD:Setup(opt)
	self.m_opt = opt or {}
	self.m_linesFor = nil
	self:InvalidateLayout()

	return self
end

 
function CARD:Metrics()
	local o = self.m_opt
	local pad = MRP.S(MRP.Space.MD)
	local hasPreview = o.preview ~= nil
	local icon = (not hasPreview and o.icon) and MRP.S(40) or 0

	return pad, icon, hasPreview
end

function CARD:PerformLayout(w)
	local o = self.m_opt
	local pad, icon, hasPreview = self:Metrics()

	if hasPreview then
		 
		local pw = w - pad * 2
		local tall = pad + math.floor(pw * 9 / 16) + MRP.S(MRP.Space.SM)
			+ MRP.LineHeight("BodyStrong") + pad + cardRise()

		if self:GetTall() ~= tall then self:SetTall(tall) end

		return
	end

	local textX = pad + (icon > 0 and icon + MRP.S(MRP.Space.MD) or 0)
	local textW = w - textX - pad - ((o.external or o.badge) and MRP.S(40) or 0)

	if o.hold then textW = textW - self:HoldPillWidth() - MRP.S(MRP.Space.SM) end

	if self.m_linesFor ~= textW then
		self.m_linesFor = textW
		self.m_lines = (o.text and o.text ~= "") and MRP.WrapText(o.text, MRP.Font.Small, textW) or {}
	end

	local lineH = MRP.LineHeight("Small")
	local body = MRP.LineHeight("BodyStrong") + #self.m_lines * lineH
	local tall = math.max(icon, body) + pad * 2 + cardRise()

	if self:GetTall() ~= tall then self:SetTall(tall) end
end

function CARD:OnCursorEntered()
	if self.m_opt.disabled then return end
	MRP.Play("Hover")
end

 
function CARD:OnDepressed()
	if self.m_opt.disabled then return end

	addRipple(self)

	if self.m_opt.hold then
		self.m_holdStart = RealTime()
		self.m_holdTick = 0
		MRP.Play("Select", true)
	end
end

function CARD:OnReleased()
	self:CancelHold()
end

 
 
 

local function holdLabel(o, remaining)
	if remaining then return ("%d s"):format(math.max(1, math.ceil(remaining))) end

	return ("Maintenir %d s"):format(o.hold)
end

function CARD:HoldPillWidth()
	local o = self.m_opt
	if not o.hold then return 0 end

	return MRP.TextWidth(holdLabel(o), MRP.Font.Micro) + MRP.S(MRP.Space.SM) * 2
end

function CARD:IsHolding()
	return self.m_holdStart ~= nil
end

 
function CARD:CancelHold()
	if not self.m_holdStart then return end

	self.m_holdStart = nil
	MRP.Play("ToggleOff")
end

function CARD:Think()
	local start = self.m_holdStart
	if not start then return end

	 
	if not self:IsDown() or not self:IsHovered() then
		self:CancelHold()
		return
	end

	local hold = self.m_opt.hold
	local elapsed = RealTime() - start

	 
	local tick = math.floor(elapsed)

	if tick > (self.m_holdTick or 0) and elapsed < hold then
		self.m_holdTick = tick
		MRP.Play("Select", true)
	end

	if elapsed >= hold then
		self.m_holdStart = nil
		MRP_Pause.Sound("click")
		self:OnHoldComplete()
	end
end

 
function CARD:OnHoldComplete() end

function CARD:Paint(w, h)
	local o = self.m_opt
	local pad, icon, hasPreview = self:Metrics()
	local r = MRP.S(MRP.Radius.LG)

	local enabled = not o.disabled
	local selected = o.selected and MRP_Pause.Safe(o.selected, false) or false
	local hov = MRP.Motion(self, "hover", (enabled and self:IsHovered()) and 1 or 0, P.Hover)
	local sel = MRP.Motion(self, "sel", selected and 1 or 0, P.Hover)
	local danger = o.tone == "danger"
	local accent = danger and MRP.Color.Danger or MRP.Color.Accent

	 
	 
	 
	local rise = cardRise()
	local lift = rise * (1 - hov)

	h = h - rise

	MRP.Draw.RoundedBox(0, lift, w, h, r, MRP.Mix(MRP.Color.ControlBg, MRP.Color.ControlBgHover, hov))

	 
	 
	local holdP

	if o.hold then
		local target = self.m_holdStart
			and math.Clamp((RealTime() - self.m_holdStart) / o.hold, 0, 1) or 0

		 
		holdP = self.m_holdStart and target or MRP.Motion(self, "holdfall", 0, MRP.Speed.Fast)
		if self.m_holdStart then MRP.MotionSet(self, "holdfall", target) end

		if holdP > 0.002 then
			local fill = danger and MRP.Color.DangerSoft or MRP.Color.PrimarySoft
			local bar = danger and MRP.Color.Danger or MRP.Color.Primary
			local bh = MRP.S(3)

			MRP.Draw.Clip(0, lift, w, h, r, function()
				MRP.Draw.Box(0, lift, w * holdP, h, fill)
				MRP.Draw.Box(0, lift + h - bh, w * holdP, bh, bar)
			end)
		end
	end

	paintRipples(self, w, h, r, danger and MRP.Color.DangerSoft or MRP.Color.PrimarySoft, lift)

	 
	local edge = MRP.Mix(MRP.Color.Border, accent, math.max(hov * 0.8, sel))
	local thick = MRP.S(1) + math.floor(MRP.S(1) * sel + 0.5)

	MRP.Draw.Outline(0, lift, w, h, r, thick, edge)

	local titleCol = enabled and MRP.Mix(MRP.Color.Text, danger and MRP.Color.Danger or MRP.Color.Text, hov)
		or MRP.Color.TextDisabled

	if hasPreview then
		local pw = w - pad * 2
		local ph = math.floor(pw * 9 / 16)

		MRP.Draw.Clip(pad, pad + lift, pw, ph, MRP.S(MRP.Radius.MD), o.preview, pad, pad + lift, pw, ph)

		local ty = pad + ph + MRP.S(MRP.Space.SM) + lift + MRP.LineHeight("BodyStrong") / 2

		MRP.Draw.Text(o.title or "", MRP.Font.BodyStrong, pad, ty, titleCol,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		if sel > 0.01 then
			local is = MRP.S(20)
			MRP.Icon("check", w - pad - is, ty - is / 2, is, MRP.Fade(MRP.Color.Accent, sel))
		end

		return
	end

	local x = pad + MRP.S(MRP.Space.XS) * hov

	if icon > 0 then
		local box = icon
		local by = (h - box) / 2 + lift

		MRP.Draw.RoundedBox(x, by, box, box, MRP.S(MRP.Radius.MD),
			MRP.Mix(MRP.Color.Surface, danger and MRP.Color.DangerSoft or MRP.Color.PrimarySoft, hov))

		local is = MRP.S(22)
		MRP.Icon(o.icon, x + (box - is) / 2, by + (box - is) / 2, is,
			enabled and MRP.Mix(MRP.Color.TextSoft, accent, math.max(hov, sel)) or MRP.Color.TextDisabled)

		x = x + box + MRP.S(MRP.Space.MD)
	end

	local lineH = MRP.LineHeight("Small")
	local block = MRP.LineHeight("BodyStrong") + #self.m_lines * lineH
	local y = (h - block) / 2 + lift

	MRP.Draw.Text(o.title or "", MRP.Font.BodyStrong, x, y, titleCol)
	y = y + MRP.LineHeight("BodyStrong")

	for _, line in ipairs(self.m_lines) do
		MRP.Draw.Text(line, MRP.Font.Small, x, y, MRP.Color.TextMuted)
		y = y + lineH
	end

	if o.external then
		local is = MRP.S(16)
		MRP.Icon("external", w - pad - is, (h - is) / 2 + lift, is,
			MRP.Mix(MRP.Color.TextDisabled, MRP.Color.TextMuted, hov))
	end

	 
	local badge = o.badge
	if isfunction(badge) then badge = badge() end
	if isstring(badge) and badge ~= "" then
		local font = MRP.Font.Micro
		local bw = MRP.TextWidth(badge, font) + MRP.S(MRP.Space.SM) * 2
		local bh = MRP.S(24)
		local bx, by = w - pad - bw, (h - bh) / 2 + lift
		MRP.Draw.RoundedBox(bx, by, bw, bh, bh / 2, MRP.Color.PrimarySoft)
		MRP.Draw.Text(badge, font, bx + bw / 2, by + bh / 2, MRP.Color.Accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	 
	if o.hold then
		local remaining = self.m_holdStart and (o.hold - (RealTime() - self.m_holdStart)) or nil
		local text = holdLabel(o, remaining)
		local font = MRP.Font.Micro
		local bw = math.max(self:HoldPillWidth(), MRP.TextWidth(text, font) + MRP.S(MRP.Space.SM) * 2)
		local bh = MRP.S(26)
		local bx, by = w - pad - bw, (h - bh) / 2 + lift
		local on = remaining and 1 or 0

		MRP.Draw.RoundedBox(bx, by, bw, bh, bh / 2,
			MRP.Mix(MRP.Color.Surface, danger and MRP.Color.DangerSoft or MRP.Color.PrimarySoft, math.max(on, hov)))
		MRP.Draw.Text(text, font, bx + bw / 2, by + bh / 2,
			remaining and (danger and MRP.Color.Danger or MRP.Color.Accent) or MRP.Color.TextMuted,
			TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

function CARD:DoClick() end

vgui.Register("MRPPauseCard", CARD, "DButton")

 
 
 

local SECTION = {}

function SECTION:Init()
	self.m_label = ""
	self:SetMouseInputEnabled(false)
	self:SetTall(MRP.S(P.Section))
end

function SECTION:SetLabel(text)
	self.m_label = MRP.Upper(text or "")
	return self
end

function SECTION:Paint(w, h)
	MRP.Draw.Text(self.m_label, MRP.Font.Label, self.m_indent or 0, h - MRP.S(MRP.Space.SM),
		MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
end

vgui.Register("MRPPauseSection", SECTION, "Panel")

