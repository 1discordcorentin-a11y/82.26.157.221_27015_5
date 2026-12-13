-- oink.industries
-- lua source: addons/mrp_phone/lua/mrp_phone/cl_notif.lua














local P = MRP_Phone
local Draw = MRP.Draw
local T = MRP.Phone
local N = P.NET

P.Notifs = P.Notifs or {}

local SEEN_KEY = "mrp_phone.seen"

local function seenAt() return MRP.Recall.GetNumber(SEEN_KEY, 0) end

 
 
local function seenOf(app)
	return math.max(seenAt(), app and MRP.Recall.GetNumber(SEEN_KEY .. "." .. app, 0) or 0)
end

local function markSeen(app, at)
	if not app or not at or at <= seenOf(app) then return end
	MRP.Recall.Set(SEEN_KEY .. "." .. app, at)
end

 
 
 





P.Badges = P.Badges or {}

function P.UnreadOf(app)
	local n = P.Badges[app] or 0
	for _, it in ipairs(P.Notifs) do
		if not it.read and it.app == app then n = n + 1 end
	end
	return n
end

function P.Unread()
	local n = 0
	for _, it in ipairs(P.Notifs) do
		if not it.read then n = n + 1 end
	end
	return n
end

 
function P.MarkRead(app)
	local last = seenAt()

	for _, it in ipairs(P.Notifs) do
		if not app or it.app == app then
			it.read = true
			last = math.max(last, it.at or 0)
		end
	end

	if app then
		markSeen(app, last)
	else
		MRP.Recall.Set(SEEN_KEY, math.max(last, os.time()))
	end
end

function P.Dismiss(id)
	for i, it in ipairs(P.Notifs) do
		if it.id == id then table.remove(P.Notifs, i) break end
	end

	net.Start(N.Dismiss)
		net.WriteBool(false)
		net.WriteUInt(id or 0, 32)
	net.SendToServer()
end

function P.DismissAll()
	P.Notifs = {}

	net.Start(N.Dismiss)
		net.WriteBool(true)
	net.SendToServer()
end

 
function P.Ago(at)
	local d = math.max(0, os.time() - (at or 0))

	if d < 60 then return "à l'instant" end
	if d < 3600 then return ("il y a %d min"):format(math.floor(d / 60)) end
	if d < 86400 then return ("il y a %d h"):format(math.floor(d / 3600)) end
	if d < 172800 then return "hier" end

	return ("il y a %d j"):format(math.floor(d / 86400))
end

 
 
 

net.Receive(N.History, function()
	local list = MRP.Net.ReadTable() or {}
	for _, it in ipairs(list) do
		it.read = (it.at or 0) <= seenOf(it.app)
	end

	P.Notifs = list
end)

net.Receive(N.Notif, function()
	local it = MRP.Net.ReadTable()
	if not istable(it) then return end

	table.insert(P.Notifs, 1, it)
	while #P.Notifs > P.Limits.History do table.remove(P.Notifs) end

	local app = P.Apps[it.app]

	 
	 
	if hook.Run("MRP_Phone.ShouldNotify", it) == false then
		it.read = true
		markSeen(it.app, it.at)
		return
	end

	if P.OS and P.OS.IsVisible() then
		P.OS.Banner(it)
	else
		 
		MRP.Notify({
			title = app and app.name or "Téléphone",
			text = it.title ~= "" and (it.title .. " : " .. it.text) or it.text,
			kind = it.kind,
			icon = app and app.icon or "message",
			silent = true,
		})
	end

	 
	 
	if it.sound == "sos" then
		P.Sfx("sos")
	elseif it.sound and P.Sounds[it.sound] then
		if not P.Prefs.silent then P.Sfx(it.sound) end
	else
		P.Ring()
	end
	hook.Run("MRP_Phone.Notified", it)
end)

 
 
 

function P.NotifHeight(w)
	return P.S(64)
end

 
 
function P.DrawNotif(it, x, y, w, h, glass, alpha)
	alpha = alpha or 1
	local r = P.S(T.Card)
	local app = P.Apps[it.app]

	surface.SetAlphaMultiplier(alpha)

	if glass then
		Draw.RoundedBox(x, y, w, h, r, T.Glass)
		Draw.Outline(x, y, w, h, r, MRP.S(1), T.GlassEdge)
	else
		Draw.RoundedBox(x, y, w, h, r, MRP.Color.Elevated)
		Draw.Outline(x, y, w, h, r, MRP.S(1), MRP.Color.BorderSoft)
	end

	local pad = P.S(12)
	local s = P.S(30)
	local tc = glass and T.OnWall or MRP.Color.Text
	local mc = glass and T.OnWallSoft or MRP.Color.TextMuted

	 
	if app then
		P.UI.AppIcon(x + pad, y + (h - s) / 2, s, app.icon, P.AccentOf(app.accent))
	else
		P.UI.AppIcon(x + pad, y + (h - s) / 2, s, "message")
	end

	local tx = x + pad + s + MRP.S(MRP.Space.SM)
	local avail = x + w - pad - tx
	local ago = P.Ago(it.at)
	local aw = MRP.TextWidth(ago, P.F("caption"))

	local fh = draw.GetFontHeight(P.F("title"))
	local top = y + (h - fh - draw.GetFontHeight(P.F("sub"))) / 2

	Draw.Text(MRP.Truncate(it.title or "", P.F("title"), avail - aw - MRP.S(6)), P.F("title"), tx, top, tc)
	Draw.Text(ago, P.F("caption"), x + w - pad, top + MRP.S(2), mc, TEXT_ALIGN_RIGHT)
	Draw.Text(MRP.Truncate(it.text or "", P.F("sub"), avail), P.F("sub"), tx, top + fh, mc)

	 
	 
	if it.kind == "danger" or it.kind == "warning" then
		P.UI.Edge(x, y, w, h, r, MRP.S(3), it.kind == "danger" and MRP.Color.Danger or MRP.Color.Warning)
	end

	surface.SetAlphaMultiplier(1)
end

 
 
 

local SHADE = {}

function SHADE:Init()
	self.t = P.SpringAt(0)
	self.open = false
	self.offset = 0
	self:SetVisible(false)
end

function SHADE:Open()
	self.open = true
	self.offset = 0
	self:SetVisible(true)
	self:MoveToFront()
	MRP.Play("Open")
end

function SHADE:Close()
	if not self.open then return end
	self.open = false
	P.MarkRead()
	MRP.Play("Close")
end

function SHADE:Think()
	local t = P.Spring(self.t, self.open and 1 or 0, T.Spring)
	if not self.open and t < 0.01 then self:SetVisible(false) end
end

function SHADE:OnMouseWheeled(delta)
	self.offset = math.max(0, self.offset - delta * P.S(40))
	return true
end

function SHADE:Layout(w)
	local pad = P.S(T.Pad) * 0.8
	local top = P.S(T.StatusBar) + P.S(58)
	local h = P.NotifHeight(w)
	local gap = MRP.S(MRP.Space.XS)

	return pad, top, h, gap
end

function SHADE:Paint(w, h)
	local t = self.t.x
	local y0 = -h * (1 - t)

	 
	Draw.Box(0, y0, w, h, MRP.Alpha(MRP.Color.Base, 245 * math.min(1, t * 1.4)))

	local pad, top, nh, gap = self:Layout(w)
	top = top + y0

	Draw.Text("Notifications", P.F("head"), pad, top - P.S(34), MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	self.rects = {}

	if #P.Notifs == 0 then
		 
		local sw, sp = w - pad * 2, P.S(MRP.Space.SM)
		local s = math.min(P.S(38), nh - sp * 2)
		local tx = pad + sp + s + sp
		local room = pad + sw - sp - tx

		Draw.Dashed(pad, top, sw, nh, P.S(MRP.Radius.MD))
		Draw.IconTile("bell", pad + sp, top + (nh - s) / 2, s, true)
		Draw.Text(MRP.Truncate(MRP.Upper("Rien de neuf"), P.F("caption"), room), P.F("caption"),
			tx, top + nh / 2 - P.S(10), MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		Draw.Text(MRP.Truncate("Vos notifications s'afficheront ici", P.F("sub"), room), P.F("sub"),
			tx, top + nh / 2 + P.S(11), MRP.Color.TextDisabled, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		self.clearRect = nil
		return
	end

	local label = "Tout effacer"
	local lw = MRP.TextWidth(label, P.F("sub"))
	self.clearRect = { x = w - pad - lw, y = top - P.S(46), w = lw, h = P.S(24) }
	Draw.Text(label, P.F("sub"), w - pad, top - P.S(34), P.Accent().col, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

	local maxOffset = math.max(0, #P.Notifs * (nh + gap) - (h - top - P.S(T.HomeBar)))
	self.offset = math.min(self.offset, maxOffset)

	local y = top - self.offset

	for _, it in ipairs(P.Notifs) do
		if y + nh > top - P.S(10) and y < h then
			P.DrawNotif(it, pad, y, w - pad * 2, nh, false, math.Clamp((y - top + P.S(10)) / P.S(20) + 1, 0, 1) * t)
			self.rects[#self.rects + 1] = { x = pad, y = y, w = w - pad * 2, h = nh, it = it }
		end

		y = y + nh + gap
	end
end

function SHADE:OnMousePressed(code)
	if code ~= MOUSE_LEFT then return end

	local mx, my = self:CursorPos()

	if self.clearRect and mx >= self.clearRect.x and my >= self.clearRect.y and my <= self.clearRect.y + self.clearRect.h then
		P.DismissAll()
		MRP.Play("ToggleOff")
		return
	end

	for _, r in ipairs(self.rects or {}) do
		if mx >= r.x and mx <= r.x + r.w and my >= r.y and my <= r.y + r.h then
			 
			if mx > r.x + r.w * 0.8 then
				P.Dismiss(r.it.id)
				MRP.Play("ToggleOff")
			elseif P.Apps[r.it.app] then
				self:Close()
				P.OS.OpenApp(r.it.app, nil, r.it.ref)
			end
			return
		end
	end

	 
	self:Close()
end

vgui.Register("MRPPhoneShade", SHADE, "Panel")

 
 
 

local BANNER = {}

function BANNER:Init()
	self.t = P.SpringAt(0)
	self.queue = {}
	self:SetVisible(false)
	self:SetCursor("hand")
end

function BANNER:Push(it)
	self.queue[#self.queue + 1] = it
	if not self.current then self:Next() end
end

function BANNER:Next()
	self.current = table.remove(self.queue, 1)

	if self.current then
		self.until_ = RealTime() + T.Banner
		self:SetVisible(true)
		self:MoveToFront()
	end
end

function BANNER:Think()
	local shown = self.current and RealTime() < self.until_ and not self:IsHovered()
	if self.current and self:IsHovered() then self.until_ = math.max(self.until_, RealTime() + 1) end

	local t = P.Spring(self.t, shown and 1 or 0, T.Spring)

	if not shown and t < 0.02 and self.current then
		self.current = nil
		self:Next()
		if not self.current then self:SetVisible(false) end
	end
end

function BANNER:Paint(w, h)
	if not self.current then return end

	local t = self.t.x
	local pad = P.S(8)
	local nh = P.NotifHeight(w)
	local y = P.S(T.StatusBar) + P.S(4) - (nh + P.S(40)) * (1 - t)

	P.DrawNotif(self.current, pad, y, w - pad * 2, nh, false, math.Clamp(t * 1.5, 0, 1))
end

function BANNER:OnMousePressed(code)
	if code ~= MOUSE_LEFT or not self.current then return end

	local it = self.current
	self.until_ = 0

	if P.Apps[it.app] then P.OS.OpenApp(it.app, nil, it.ref) end
end

vgui.Register("MRPPhoneBanner", BANNER, "Panel")

