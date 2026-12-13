-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/cl_notify.lua


































 
 
 

local TYPES = {
	info = {
		icon = "info", color = "Info", grad = "Action",
		title = "Information", sound = "Info",
	},
	success = {
		icon = "success", color = "Success", grad = "Success",
		title = "Succès", sound = "Success",
	},
	warning = {
		icon = "warning", color = "Warning", grad = "Warning",
		title = "Attention", sound = "Warning",
	},
	danger = {
		icon = "error", color = "Danger", grad = "Danger",
		title = "Erreur", sound = "Danger",
	},
	brand = {
		icon = "sparkle", color = "Primary", grad = "Brand",
		title = "ModernlyRP", sound = "Brand",
	},
}

MRP.NotifyTypes = TYPES

 
local M = {
	Width    = 320,            
	PadX     = MRP.Space.MD,
	PadY     = MRP.Space.SM,
	Tile     = 30,             
	Icon     = 16,
	Gap      = MRP.Space.SM,   
	LifeBar  = 3,              
	MaxLines = 3,
	Stagger  = 0.04,           
}

 
local function opt(key, fallback)
	if not MRP.Settings then return fallback end

	local v = MRP.Settings.Get("mrp_core", key)

	if v == nil then return fallback end

	return v
end

 
 
 

local PANEL = {}

function PANEL:Init()
	self.m_born = SysTime()
	self.m_life = 5
	self.m_in = 0
	self.m_out = 0
	self.m_count = 1
	self.m_pop = 0
	self.m_delay = 0

	 
	self:SetMouseInputEnabled(false)
	self:SetCursor("hand")
end

 
 
 
function PANEL:Setup(data)
	local kind = TYPES[data.kind] and data.kind or "info"
	local def = TYPES[kind]

	self.m_kind = kind
	self.m_text = tostring(data.text or "")
	self.m_icon = data.icon or def.icon
	self.m_id = data.id
	self.m_progress = data.progress
	self.m_life = data.life or opt("notify_life", 5)

	 
	if data.title == false then
		self.m_title = nil
	else
		self.m_title = data.title or def.title
	end

	self.m_born = SysTime()

	local width = MRP.S(M.Width)
	local textW = width - MRP.S(M.PadX) * 2 - MRP.S(M.Tile) - MRP.S(M.Gap)

	self.m_lines = MRP.WrapText(self.m_text, MRP.Font.NotifyBody, textW)

	 
	 
	while #self.m_lines > M.MaxLines do table.remove(self.m_lines) end

	if #self.m_lines == M.MaxLines then
		local last = self.m_lines[M.MaxLines]

		if last ~= self.m_text then
			self.m_lines[M.MaxLines] = MRP.Truncate(last .. "...", MRP.Font.NotifyBody, textW)
		end
	end

	local lineH = MRP.LineHeight("NotifyBody", 1.35)
	local titleH = self.m_title and MRP.LineHeight("NotifyTitle", 1.3) or 0
	local barH = self.m_progress and MRP.S(M.LifeBar + 4) or 0

	local inner = titleH + #self.m_lines * lineH + barH
	local tile = MRP.S(M.Tile)

	self.m_fullH = math.max(tile + MRP.S(M.PadY) * 2, inner + MRP.S(M.PadY) * 2)
	self.m_lineH = lineH
	self.m_titleH = titleH

	self:SetSize(width, self.m_fullH)

	return self
end

 
function PANEL:Bump()
	self.m_count = self.m_count + 1
	self.m_born = SysTime()
	self.m_pop = 1

	return self
end

 
function PANEL:SetProgress(frac)
	self.m_progress = math.Clamp(frac or 0, 0, 1)
	self.m_born = SysTime()

	return self
end





function PANEL:Dismiss()
	if self.m_dismissing then return end

	self.m_dismissing = true

	MRP.Tween(MRP.Duration.Base, MRP.Ease.InOutQuad, function(v)
		if not IsValid(self) then return end

		self.m_out = v
		self:SetTall(self.m_fullH * (1 - v))

		local parent = self:GetParent()
		if IsValid(parent) then parent:InvalidateLayout() end
	end, function()
		if IsValid(self) then self:Remove() end
	end, self)
end

function PANEL:OnMousePressed()
	self:Dismiss()
end

function PANEL:Think()
	



	local cursor = vgui.CursorVisible()

	if cursor ~= self.m_cursor then
		self.m_cursor = cursor
		self:SetMouseInputEnabled(cursor)
	end

	if self.m_dismissing then return end

	 
	 
	 
	 
	if cursor and self.m_hover then
		self.m_born = self.m_born + FrameTime()
		return
	end

	 
	if self.m_progress then return end

	if SysTime() - self.m_born > self.m_life then self:Dismiss() end
end










function PANEL:Paint(w, h)
	local def = TYPES[self.m_kind]

	 
	 
	if self.m_delay > 0 then
		self.m_delay = self.m_delay - FrameTime()
		return
	end

	self.m_in = MRP.Approach(self.m_in, 1, MRP.Speed.Base)
	self.m_pop = MRP.Approach(self.m_pop, 0, MRP.Speed.Snap)

	





	local V = MRP.Vif
	local now = SysTime()

	if V and not self.m_shownAt then self.m_shownAt = now end

	local t = V and (now - self.m_shownAt) or 0
	local appear = V and MRP.Ease.OutExpo(math.Clamp(t / 0.32, 0, 1)) or MRP.Ease.OutCubic(self.m_in)
	local alpha = appear * (1 - self.m_out) ^ 1.6

	if alpha < 0.01 then return end

	 
	local x

	if V then
		local o = self.m_out
		local back = 2.7 * o * o * o - 1.7 * o * o    
		x = (1 - appear) * w * 0.35 + math.max(-MRP.S(6), back * w * 0.5)
	else
		x = (1 - appear) * w * 0.3 + self.m_out * w * 0.45
	end

	local bw = w - x

	local r = MRP.S(MRP.Radius.MD)
	local col = MRP.Color[def.color]
	local grad = MRP.Grad[def.grad]

	 
	MRP.Draw.Shadow(x, 0, bw, h, r, MRP.Elevation.World)

	




	 
	 

	








	MRP.Draw.RoundedBox(x, 0, bw, h, r, MRP.Alpha(MRP.Color.OverlayGlass, 212 * alpha))
	MRP.Draw.Outline(x, 0, bw, h, r, MRP.S(MRP.Stroke.Hair),
		MRP.Fade(MRP.Color.OverlayBorder, alpha))

	local accent = self.m_kind == "brand" and MRP.Color.Primary or col

	if V then
		 
		 
		 
		local thick = MRP.S(1.5)    
		self.m_vifPath = MRP.Draw.ContourPath(bw, h, r, thick / 2, self.m_vifPath)
		local path = self.m_vifPath
		local edge = MRP.Alpha(accent, 255 * alpha)
		local k = MRP.Ease.OutCubic(math.Clamp((t - 0.05) / 0.3, 0, 1))
		local mid, halfLen = (path.top + path.bottom) / 2, (path.bottom - path.top) / 2 * k

		if halfLen > 0.5 then
			MRP.Draw.Stroke(x + path.x0, mid - halfLen, x + path.x0, mid + halfLen, thick, edge, true)
		end

		if not self.m_progress then
			local left = 1 - math.Clamp((SysTime() - self.m_born) / self.m_life, 0, 1)

			if left > 0 and k >= 1 then
				MRP.Draw.ContourStroke(path, x, 0, path.total * (1 - left), thick, edge)
			end
		end

		 
		surface.SetAlphaMultiplier(alpha * 0.55)
		V.GlintAt(x, 0, bw, h, r, (t - 0.12) / 0.6)
		surface.SetAlphaMultiplier(1)
	end

	 
	 
	if self.m_kind == "brand" then
		surface.SetAlphaMultiplier(alpha)
		if V and V.WithPanel then V.WithPanel(self, MRP.Draw.Spark, x, 0, MRP.Spark.Tiny)
		else MRP.Draw.Spark(x, 0, MRP.Spark.Tiny) end
		surface.SetAlphaMultiplier(1)
	end

	 
	local padX = MRP.S(M.PadX)
	local padY = MRP.S(M.PadY)
	local tile = MRP.S(M.Tile)
	local iconS = MRP.S(M.Icon)

	local tx = x + padX
	local ty = (h - tile) / 2

	 
	 
	 
	 
	 
	local iconPushed = false

	if V and h >= tile then
		local k = math.Clamp((t - 0.06) / 0.45, 0, 1)
		local scale = V.Ease.pop(k) * (1 + 0.25 * self.m_pop)
		local ang = 14 * math.sin(k * 3 * math.pi) * (1 - k) + 10 * self.m_pop * math.sin(now * 40)

		iconPushed = V.Scale(self, tx + tile / 2, ty + tile / 2, math.max(scale, 0.01), ang)
	end

	if h >= tile then
		if self.m_kind == "brand" then
			surface.SetAlphaMultiplier(alpha)
			MRP.Draw.GradientRounded(tx, ty, tile, tile, tile / 2, grad)
			surface.SetAlphaMultiplier(1)
			MRP.Icon(self.m_icon, tx + (tile - iconS) / 2, ty + (tile - iconS) / 2, iconS,
				MRP.Alpha(MRP.Color.OverlayInk, 255 * alpha))
		else
			MRP.Draw.Circle(tx + tile / 2, ty + tile / 2, tile / 2, MRP.Alpha(col, 40 * alpha))
			MRP.Icon(self.m_icon, tx + (tile - iconS) / 2, ty + (tile - iconS) / 2, iconS,
				MRP.Alpha(col, 255 * alpha))
		end
	end

	if iconPushed then V.EndPress(true) end

	 
	local textX = tx + tile + MRP.S(M.Gap)
	local textW = x + bw - textX - padX
	local ty2 = padY

	if self.m_title then
		MRP.Draw.Text(self.m_title, MRP.Font.NotifyTitle, textX, ty2,
			MRP.Alpha(MRP.Color.OverlayText, 255 * alpha))

		 
		if self.m_count > 1 then
			 
			local cw = MRP.TextWidth("×" .. self.m_count, MRP.Font.WorldStrong)
			local pushed = V and self.m_pop > 0.01 and V.Scale(self, x + bw - padX - cw / 2, ty2 + MRP.S(8), 1 + 0.5 * self.m_pop)

			MRP.Draw.Text("×" .. self.m_count, MRP.Font.WorldStrong, x + bw - padX, ty2,
				MRP.Alpha(V and accent or MRP.Color.OverlayMuted, 255 * alpha), TEXT_ALIGN_RIGHT)

			if pushed then V.EndPress(true) end
		end

		ty2 = ty2 + self.m_titleH
	end

	for i, line in ipairs(self.m_lines or {}) do
		MRP.Draw.Text(line, MRP.Font.NotifyBody, textX, ty2 + (i - 1) * self.m_lineH,
			MRP.Alpha(MRP.Color.OverlaySoft, 255 * alpha))
	end

	 
	local barH = MRP.S(M.LifeBar)

	if self.m_progress then
		local by = h - padY - barH
		local bwFull = textW

		MRP.Draw.RoundedBox(textX, by, bwFull, barH, barH / 2,
			MRP.Fade(MRP.Color.OverlayTrack, alpha))

		local filled = bwFull * self.m_progress

		 
		if filled > 1 then
			MRP.Draw.RoundedBox(textX, by, filled, barH, barH / 2, MRP.Alpha(MRP.Color.OverlayText, 255 * alpha))
		end

		return
	end

	




	local left = 1 - math.Clamp((SysTime() - self.m_born) / self.m_life, 0, 1)

	 
	if V then return end

	if left > 0 and h > r then
		local inset = r * 0.7
		local lw = (bw - inset * 2) * left

		 
		MRP.Draw.RoundedBox(x + inset, h - barH - MRP.S(2), lw, barH, barH / 2,
			MRP.Fade(MRP.Color.OverlayTrack, alpha))
	end
end

vgui.Register("MRPNotification", PANEL, "Panel")

 
 
 

local stack = nil
local lastSound = 0







local STACK_NAME = "MRPNotifyStack"

for _, p in ipairs(vgui.GetWorldPanel():GetChildren()) do
	if IsValid(p) and p:GetName() == STACK_NAME then p:Remove() end
end














local function applyOverlay()
	if not IsValid(stack) then return end

	 
	 
	local visible = not (MRP.Overlay and MRP.Overlay.Active())
		and not gui.IsGameUIVisible()

	if stack:IsVisible() ~= visible then stack:SetVisible(visible) end
end

hook.Add("MRP.OverlayChanged", "MRP.Notify.Overlay", applyOverlay)

 
 
hook.Add("Think", "MRP.Notify.GameUI", applyOverlay)

local function ensureStack()
	if IsValid(stack) then return stack end

	local width = MRP.S(M.Width)

	stack = vgui.Create("Panel")
	stack:SetName(STACK_NAME)
	stack:SetSize(width, ScrH())
	stack:SetPos(ScrW() - width - MRP.S(MRP.Space.LG), MRP.S(MRP.Space.LG))
	stack:SetZPos(32000)
	stack.Paint = function() end

	












	stack:SetDrawOnTop(true)

	









	stack:SetMouseInputEnabled(false)
	stack:SetKeyboardInputEnabled(false)

	stack.m_mouse = false

	










	stack.Think = function(self)
		




		 
		 
		if self:ChildCount() == 0 then
			if self.m_mouse then
				self.m_mouse = false
				self:SetMouseInputEnabled(false)
			end

			return
		end

		local top = hook.Run("MRP.NotifyTop") or MRP.S(MRP.Space.LG)
		local px, py = self:GetPos()
		if py ~= top then self:SetPos(px, top) end

		local want = false
		local cards = self:GetChildren()

		for _, card in ipairs(cards) do card.m_hover = false end

		if self:IsVisible() and vgui.CursorVisible() then
			local mx, my = input.GetCursorPos()

			for _, card in ipairs(cards) do
				if IsValid(card) and card:IsVisible() and not card.m_dismissing then
					local x, y = card:LocalToScreen(0, 0)
					local w, h = card:GetSize()

					if mx >= x and mx <= x + w and my >= y and my <= y + h then
						card.m_hover = true
						want = true
						break
					end
				end
			end
		end

		if want ~= self.m_mouse then
			self.m_mouse = want
			self:SetMouseInputEnabled(want)
		end
	end

	applyOverlay()

	return stack
end

 
local function living()
	local out = {}

	for _, p in ipairs(IsValid(stack) and stack:GetChildren() or {}) do
		if IsValid(p) and not p.m_dismissing then out[#out + 1] = p end
	end

	return out
end

local function play(def, silent)
	if silent or not opt("notify_sound", true) then return end

	 
	if SysTime() - lastSound < 0.12 then return end

	lastSound = SysTime()

	 
	 
	 
	MRP.Play(def.sound, true)
end

 
 
 
 
 
 
function MRP.Notify(data, kind, life)
	if not istable(data) then
		data = { text = data, kind = kind, life = life }
	end

	 
	if MRP.Keys and MRP.Keys.Fill then
		data.text = MRP.Keys.Fill(data.text)
		data.title = MRP.Keys.Fill(data.title)
	end

	








	if not data.id and MRP.Overlay and MRP.Overlay.Active()
		and hook.Run("MRP.NotifyOverlay", data) == true then
		return
	end

	local parent = ensureStack()
	local current = living()

	




	if not data.id then
		for _, p in ipairs(current) do
			if p.m_text == tostring(data.text or "")
				and p.m_kind == (TYPES[data.kind] and data.kind or "info")
				and not p.m_progress then

				play(TYPES[p.m_kind], data.silent)

				return p:Bump()
			end
		end
	end

	 
	if data.id then
		for _, p in ipairs(current) do
			if p.m_id == data.id then
				p:Setup(data)
				return p
			end
		end
	end

	local max = math.Clamp(math.floor(opt("notify_max", 5)), 1, 10)

	for i = 1, #current - max + 1 do
		if IsValid(current[i]) then current[i]:Dismiss() end
	end

	local notif = vgui.Create("MRPNotification", parent)

	notif:Setup(data)
	notif:Dock(TOP)
	notif:DockMargin(0, 0, 0, MRP.S(MRP.Space.SM))

	 
	notif.m_delay = math.min(#current, 4) * M.Stagger

	play(TYPES[notif.m_kind], data.silent)

	return notif
end

 
 
 
function MRP.NotifyProgress(id, text, frac, data)
	data = data or {}

	data.id = tostring(id)
	data.text = text
	data.progress = math.Clamp(frac or 0, 0, 1)
	data.kind = data.kind or "info"
	data.title = data.title or "En cours"

	return MRP.Notify(data)
end

 
function MRP.NotifyKill(id)
	for _, p in ipairs(living()) do
		if p.m_id == tostring(id) then p:Dismiss() end
	end
end

hook.Add("MRP.ScreenChanged", "MRP.Notify", function()
	if IsValid(stack) then stack:Remove() end

	stack = nil
end)

 
 
 
 
 
 
 









local LEGACY = {
	[0] = "info",
	[1] = "danger",
	[2] = "info",
	[3] = "brand",
	[4] = "warning",
}

local LEGACY_ICON = {
	[2] = "refresh",
	[3] = "info",
	[4] = "trash",
}





if notification then
	local original = {
		AddLegacy = notification.AddLegacy,
		AddProgress = notification.AddProgress,
		Kill = notification.Kill,
	}

	local function takeover()
		if not opt("notify_takeover", true) then
			notification.AddLegacy = original.AddLegacy
			notification.AddProgress = original.AddProgress
			notification.Kill = original.Kill

			return
		end

		




		notification.AddLegacy = function(text, kind, length)
			return MRP.Notify({
				text = text,
				kind = LEGACY[kind] or "info",
				icon = LEGACY_ICON[kind],
				life = tonumber(length),

				






				silent = true,
			})
		end

		notification.AddProgress = function(id, text, frac)
			return MRP.NotifyProgress(id, text, frac or 0)
		end

		notification.Kill = function(id)
			MRP.NotifyKill(id)
		end
	end

	takeover()

	MRP.NotifyTakeover = takeover
end

hook.Add("MRP.SettingChanged", "MRP.NotifyTakeover", function(addon, key)
	if addon == "mrp_core" and key == "notify_takeover" and MRP.NotifyTakeover then
		MRP.NotifyTakeover()
	end
end)

 
 
 

net.Receive("MRP.Notify", function()
	local text = net.ReadString()
	local kind = net.ReadString()
	local life = net.ReadUInt(8)

	MRP.Notify(text, kind, life > 0 and life or nil)
end)

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

MRP.Moment = MRP.Moment or {}

local Moment = MRP.Moment

local MO = {
	Top      = 28,     
	Gap      = 8,      
	Rise     = 14,     
	Shown    = 3,      
	Waiting  = 12,     
	Enter    = 0.35,
	Leave    = 0.5,
	Collapse = 0.3,    
	Space    = 0.3,    
}

Moment.Shown = Moment.Shown or {}
Moment.Waiting = Moment.Waiting or {}

local shown, waiting = Moment.Shown, Moment.Waiting
local lastShow = -1000

local function holding(c)
	return not c.born or (RealTime() - c.born) < c.hold
end

 
 
 
function Moment.Push(card)
	card.hold = card.hold or 4

	if card.key then
		local function merge(c)
			for k, v in pairs(card) do c[k] = v end

			 
			 
			if c.born then
				c.born = RealTime() - MO.Enter
				c.pop = 1

				if c.show then pcall(c.show, c) end
			end

			return c
		end

		for _, c in ipairs(shown) do
			if c.key == card.key and holding(c) then return merge(c) end
		end

		for _, c in ipairs(waiting) do
			if c.key == card.key then return merge(c) end
		end
	end

	if #waiting >= MO.Waiting then table.remove(waiting, 1) end

	waiting[#waiting + 1] = card

	return card
end

 
function Moment.Count()
	return #shown + #waiting
end

local function paintMoments()
	if #shown == 0 and #waiting == 0 then return end

	local now = RealTime()

	 
	 
	if MRP.Overlay and MRP.Overlay.Active() then
		local dt = RealFrameTime()

		for _, c in ipairs(shown) do c.born = c.born + dt end
		lastShow = lastShow + dt

		return
	end

	local live = 0

	for _, c in ipairs(shown) do
		if holding(c) then live = live + 1 end
	end

	if #waiting > 0 and live < MO.Shown and now - lastShow >= MO.Space then
		local c = table.remove(waiting, 1)

		c.born = now
		c.fold = 1
		c.pop = 0
		lastShow = now

		shown[#shown + 1] = c

		if c.show then
			local ok, err = pcall(c.show, c)
			if not ok then ErrorNoHalt("[mrp_core] moment : " .. tostring(err) .. "\n") end
		end
	end

	local y = MRP.SH(MO.Top)
	local gap = MRP.SH(MO.Gap)
	local i = 1

	while shown[i] do
		local c = shown[i]
		local age = now - c.born
		local keep = true

		local ok, w, h = pcall(c.size, c)

		if not ok or not w then
			if not ok then ErrorNoHalt("[mrp_core] moment : " .. tostring(w) .. "\n") end
			keep = false
		else
			if age >= c.hold then
				c.fold = 1 - math.Clamp((age - c.hold) / MO.Collapse, 0, 1)
			end

			keep = c.fold > 0
		end

		if keep then
			c.y = c.y and MRP.Approach(c.y, y, MRP.Speed.Base) or y

			if age < c.hold then
				local appear = math.Clamp(age / MO.Enter, 0, 1)
				local alpha = math.min(appear, math.Clamp((c.hold - age) / MO.Leave, 0, 1))

				c.age = age
				c.appear = appear
				c.pop = MRP.Approach(c.pop or 0, 0, MRP.Speed.Slow)

				local rise = (1 - MRP.Ease.OutExpo(appear)) * MRP.SH(MO.Rise)
				local okPaint, err = pcall(c.paint, c, (ScrW() - w) * 0.5, c.y + rise, w, h, alpha)

				surface.SetAlphaMultiplier(1)

				if not okPaint then
					ErrorNoHalt("[mrp_core] moment : " .. tostring(err) .. "\n")
					keep = false
				end
			end
		end

		if keep then
			y = y + (h + gap) * c.fold
			i = i + 1
		else
			table.remove(shown, i)
		end
	end
end

 
hook.Add("HUDPaint", "MRP.Moment", function() MRP.Draw.Screen(paintMoments) end)

