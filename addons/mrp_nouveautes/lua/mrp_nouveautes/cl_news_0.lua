-- oink.industries
-- lua source: addons/mrp_nouveautes/lua/mrp_nouveautes/cl_news.lua




















MRP_News = MRP_News or {}

local NET = MRP_News.Net

 
 
 

 
 
 
function MRP_News.Entries(all)
	if all then return MRP_News.StaffList or {} end

	local data = MRP.Sync.Get(MRP_News.SyncKey)

	return istable(data) and istable(data.e) and data.e or {}
end

 
function MRP_News.TeamEntries()
	local out = {}
	for _, e in ipairs(MRP_News.StaffList or {}) do
		if e.st == "equipe" then out[#out + 1] = e end
	end
	return out
end

 
function MRP_News.PendingEntries()
	local out = {}
	for _, e in ipairs(MRP_News.StaffList or {}) do
		if e.st == "attente" then out[#out + 1] = e end
	end
	return out
end

 
function MRP_News.UnreadCount()
	if not MRP_News.Seen then return 0 end

	local n = 0

	for _, e in ipairs(MRP_News.Entries()) do
		if e.t > MRP_News.Seen then n = n + 1 end
	end

	return n
end

local function gold(ug)
	if MRP_Gold and MRP_Gold.Format then return MRP_Gold.Format(ug) end
	return ("%.2f G"):format((tonumber(ug) or 0) / 1000000)
end

 
 
 
local function priceKind(e)
	if e.c ~= "prix" or not e.b then return nil end

	if e.f then return "Promotion", "jusqu'au " .. MRP_News.ShortDate(e.f) end
	if not e.a then return "Nouvel article" end
	if e.b < e.a then return "Baisse de prix" end

	return "Hausse de prix"
end

 
local TONES = {
	brand   = { "Accent",  "PrimarySoft" },
	info    = { "Info",    "InfoSoft" },
	warning = { "Warning", "WarningSoft" },
	success = { "Success", "SuccessSoft" },
}

local function tone(cat)
	local t = TONES[MRP_News.Category(cat).badge] or TONES.brand
	return MRP.Color[t[1]], MRP.Color[t[2]]
end

local function shopReady(e)
	return e.k ~= nil and MRP_Shop ~= nil and MRP_Shop.Open ~= nil
		and (not MRP_Shop.Enabled or MRP_Shop.Enabled())
end

 
 
 

function MRP_News.ViewImage(url, caption)
	if not url then return end

	local f = vgui.Create("MRPFrame")
	f:SetTitle(caption and MRP.Cut(caption, 60) or "Illustration")
	f:SetVeil(false)
	f:SetResponsiveSize(0.7, 0.82, 640, 420, 1600, 1000)
	f:Open()

	local img = vgui.Create("MRPImage", f.Body)
	img:Dock(FILL)
	img:SetFit("contain")
	img:SetIcon("image")
	img:SetURL(url)

	return f
end

 
 
 

 
local PRICE = {}

function PRICE:Init()
	self:SetTall(MRP.LineHeight("BodyStrong"))
	self:SetMouseInputEnabled(false)
end

function PRICE:Setup(e)
	self.m_e = e
	self.m_kind, self.m_note = priceKind(e)
end

function PRICE:Paint(w, h)
	local e = self.m_e
	if not e or not e.b then return end

	local x, cy = 0, h / 2
	local soft, strong = MRP.Font.Body, MRP.Font.BodyStrong

	if e.a then
		local old = gold(e.a)

		surface.SetFont(soft)
		local tw = surface.GetTextSize(old)

		draw.SimpleText(old, soft, x, cy, MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		surface.SetDrawColor(MRP.Color.TextMuted)
		surface.DrawRect(x, math.floor(cy), tw, math.max(1, MRP.S(2)))

		x = x + tw + MRP.S(MRP.Space.SM)

		local arrow = MRP.S(18)
		MRP.Icon("arrowright", x, cy - arrow / 2, arrow, MRP.Color.TextMuted)
		x = x + arrow + MRP.S(MRP.Space.SM)
	end

	local new = gold(e.b)

	surface.SetFont(strong)
	local nw = surface.GetTextSize(new)

	draw.SimpleText(new, strong, x, cy, MRP.Color.Accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	x = x + nw + MRP.S(MRP.Space.SM)

	if self.m_note then
		draw.SimpleText(self.m_note, soft, x, cy, MRP.Color.TextSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

vgui.Register("MRPNewsPrice", PRICE, "Panel")

 
 
local ROW = {}

local ICON_BOX = 40
local THUMB_W, THUMB_H = 128, 72

function ROW:Init()
	self.m_unread = false
	self:DockPadding(MRP.S(ICON_BOX + MRP.Space.MD), MRP.S(MRP.Space.SM), 0, MRP.S(MRP.Space.SM))
end

function ROW:Setup(e, unread, onShop)
	self.m_e = e
	self.m_unread = unread

	local cat = MRP_News.Category(e.c)
	local kind = priceKind(e)

	 
	if e.i or (onShop and shopReady(e)) then
		local side = vgui.Create("Panel", self)
		side:Dock(RIGHT)
		side:DockMargin(MRP.S(MRP.Space.MD), 0, 0, 0)
		side:SetWide(MRP.S(THUMB_W))
		side.Paint = nil

		if e.i then
			local img = vgui.Create("MRPImage", side)
			img:Dock(TOP)
			img:SetTall(MRP.S(THUMB_H))
			img:SetFit("cover")
			img:SetRadius(MRP.Radius.MD)
			img:SetIcon(cat.icon)
			img:SetURL(e.i)
			img:SetMouseInputEnabled(true)
			img:SetCursor("hand")
			img.OnMousePressed = function() MRP_News.ViewImage(e.i, e.x) end
		end

		if onShop and shopReady(e) then
			local b = vgui.Create("MRPButton", side)
			b:Dock(TOP)
			b:DockMargin(0, e.i and MRP.S(MRP.Space.XS) or 0, 0, 0)
			b:SetVariant("secondary")
			b:SetButtonSize("sm")
			b:SetLabel("Voir")
			b:SetIcon("bag")
			b.DoClick = function() onShop(e) end
		end

		self.m_side = side
	end

	local col = vgui.Create("MRPColumn", self)
	col:Dock(TOP)
	col:SetGap(MRP.Space.XXS)
	self.m_col = col

	local caption = col:Add("MRPLabel")
	caption:SetRole("Caption")
	caption:SetColor((tone(e.c)))
	caption:SetText(kind or cat.label)

	local text = col:Add("MRPLabel")
	text:SetRole("Body")
	text:SetWrap(true)
	text:SetAutoHeight(true)
	text:SetText(e.x)

	if kind then
		local price = col:Add("MRPNewsPrice")
		price:Setup(e)
	end
end

function ROW:PerformLayout(w, h)
	local col = self.m_col
	if not IsValid(col) then return end

	local _, top, _, bottom = self:GetDockPadding()
	local side = IsValid(self.m_side) and self.m_side or nil
	local sideTall = 0

	if side then
		for _, c in ipairs(side:GetChildren()) do
			local _, mt = c:GetDockMargin()
			sideTall = sideTall + c:GetTall() + mt
		end
		side:SetTall(sideTall)
	end

	local wanted = math.max(col:GetTall(), sideTall, MRP.S(ICON_BOX)) + top + bottom

	if math.abs(wanted - h) > 0.5 then
		self:SetTall(wanted)
		local parent = self:GetParent()
		if IsValid(parent) then parent:InvalidateLayout() end
	end
end

function ROW:Paint(w, h)
	local e = self.m_e
	if not e then return end

	local fg, bg = tone(e.c)
	local size = MRP.S(ICON_BOX)
	local _, top = self:GetDockPadding()

	MRP.Draw.RoundedBox(0, top, size, size, MRP.S(MRP.Radius.MD), bg)

	local icon = MRP.S(22)
	MRP.Icon(MRP_News.Category(e.c).icon, (size - icon) / 2, top + (size - icon) / 2, icon, fg)

	 
	if self.m_unread then
		local dot = MRP.S(10)
		MRP.Draw.RoundedBox(size - dot * 0.7, top - dot * 0.3, dot, dot, dot / 2, MRP.Color.Accent)
	end
end

vgui.Register("MRPNewsRow", ROW, "Panel")

 
 
 

local function pickUne(entries, seen)
	for _, e in ipairs(entries) do
		if e.u then return e end
	end

	for _, e in ipairs(entries) do
		if e.i and e.t > seen then return e end
	end

	for _, e in ipairs(entries) do
		if e.c == "nouveaute" and e.t > seen then return e end
	end

	for _, e in ipairs(entries) do
		if e.i then return e end
	end
end

 
local LOGO = {}

function LOGO:Paint(w, h)
	MRP.Draw.RoundedBox(0, 0, w, h, MRP.S(MRP.Radius.LG), MRP.Color.Sunken or MRP.Color.ControlBg)

	local lh = math.min(h * 0.42, MRP.S(96))
	local lw = MRP.Logo.WordWidth(lh)

	MRP.Logo.DrawWord((w - lw) / 2, (h - lh) / 2, lh)
end

vgui.Register("MRPNewsLogo", LOGO, "Panel")

local function buildUne(parent, e, seen, onShop)
	local card = parent:Add("MRPPanel")
	card:SetVariant("elevated")
	card:SetPadding(MRP.Space.LG)

	local col = vgui.Create("MRPColumn", card)
	col:Dock(TOP)
	col:SetGap(MRP.Space.SM)

	if e.i then
		local img = col:Add("MRPImage")
		img:SetRatio(21 / 9)
		img:SetFit("cover")
		img:SetIcon(MRP_News.Category(e.c).icon)
		img:SetURL(e.i)
		img:SetMouseInputEnabled(true)
		img:SetCursor("hand")
		img.OnMousePressed = function() MRP_News.ViewImage(e.i, e.x) end
	else
		local logo = col:Add("MRPNewsLogo")
		logo:SetTall(MRP.S(150))
	end

	local meta = col:Add("MRPRow")
	meta:SetGap(MRP.Space.SM)

	local badge = meta:Add("MRPBadge")
	badge:SetVariant(MRP_News.Category(e.c).badge)
	badge:SetIcon(MRP_News.Category(e.c).icon)
	badge:SetLabel(priceKind(e) or MRP_News.Category(e.c).label)

	if e.t > seen then
		local fresh = meta:Add("MRPBadge")
		fresh:SetVariant("neutral")
		fresh:SetLabel("Nouveau")
	end

	local when = meta:Add("MRPLabel")
	when:SetRole("Caption")
	when:SetColor(MRP.Color.TextMuted)
	when:SetText(MRP_News.DayLabel(e.t))
	when:SizeToContentsX()

	local text = col:Add("MRPLabel")
	text:SetRole("H3")
	text:SetWrap(true)
	text:SetAutoHeight(true)
	text:SetText(e.x)

	if priceKind(e) then
		local price = col:Add("MRPNewsPrice")
		price:Setup(e)

		if onShop and shopReady(e) then
			local row = col:Add("MRPRow")
			local b = row:Add("MRPButton")
			b:SetVariant("secondary")
			b:SetLabel("Voir dans la boutique")
			b:SetIcon("bag")
			b:SizeToLabel()
			b.DoClick = function() onShop(e) end
		end
	end

	 
	card.PerformLayout = function(self)
		local l, t, r, b = self:GetDockPadding()
		local wanted = col:GetTall() + t + b
		if math.abs(wanted - self:GetTall()) > 0.5 then self:SetTall(wanted) end
	end

	return card
end

 
 
 

local function catOrder(e) return MRP_News.Category(e.c).order end

local function buildDay(parent, day, seen, onShop)
	local card = parent:Add("MRPPanel")
	card:SetVariant("elevated")
	card:SetPadding(MRP.Space.LG)

	local col = vgui.Create("MRPColumn", card)
	col:Dock(TOP)
	col:SetGap(MRP.Space.XS)

	local head = col:Add("MRPRow")
	head:SetGap(MRP.Space.SM)

	local title = head:Add("MRPLabel")
	title:SetRole("Title")
	title:SetText(MRP_News.DayLabel(day.t))
	title:SizeToContentsX()

	local unread = 0
	for _, e in ipairs(day.entries) do if e.t > seen then unread = unread + 1 end end

	if unread > 0 then
		local b = head:Add("MRPBadge")
		b:SetVariant("brand")
		b:SetLabel(unread == 1 and "1 nouveau" or (unread .. " nouveaux"))
	end

	table.sort(day.entries, function(a, b)
		local oa, ob = catOrder(a), catOrder(b)
		if oa ~= ob then return oa < ob end
		return a.t > b.t
	end)

	for i, e in ipairs(day.entries) do
		if i > 1 then col:Add("MRPDivider") end

		local row = col:Add("MRPNewsRow")
		row:Setup(e, e.t > seen, onShop)
	end

	card.PerformLayout = function(self)
		local _, t, _, b = self:GetDockPadding()
		local wanted = col:GetTall() + t + b
		if math.abs(wanted - self:GetTall()) > 0.5 then self:SetTall(wanted) end
	end

	return card
end

 
 
 

local function markRead()
	local newest = 0
	for _, e in ipairs(MRP_News.Entries()) do newest = math.max(newest, e.t) end

	MRP_News.Seen = math.max(MRP_News.Seen or 0, newest)

	net.Start(NET.Seen)
	net.SendToServer()
end

 
 
 
function MRP_News.BuildDays(scroll, entries, seen, onShop, skip)
	local days, byDay = {}, {}

	for _, e in ipairs(entries) do
		if e ~= skip then
			local key = MRP_News.Day(e.t)
			local d = byDay[key]

			if not d then
				d = { t = e.t, entries = {} }
				byDay[key] = d
				days[#days + 1] = d
			end

			d.entries[#d.entries + 1] = e
		end
	end

	for _, d in ipairs(days) do buildDay(scroll, d, seen, onShop) end
end

 
 
 
function MRP_News.OpenTeam()
	if IsValid(MRP_News.TeamFrame) then MRP_News.TeamFrame:Remove() end

	local entries = MRP_News.TeamEntries()

	local frame = vgui.Create("MRPFrame")
	frame:SetTitle("Équipe")
	frame:SetSubtitle("Ce qui a changé pour le staff - jamais montré aux joueurs")
	frame:SetVeil(false)
	frame:SetResponsiveSize(0.46, 0.74, 620, 480, 980, 900)
	frame:Open()

	MRP_News.TeamFrame = frame

	local scroll = vgui.Create("MRPScrollPanel", frame.Body)
	scroll:Dock(FILL)
	scroll:SetItemSpacing(MRP.Space.MD)

	if #entries == 0 then
		local empty = scroll:Add("MRPEmptyState")
		empty:SetIcon("users")
		empty:SetTitle("Aucune note d'équipe")
		empty:SetDescription("Les changements réservés au staff s'afficheront ici.")
		empty:SetTall(MRP.S(300))
	else
		MRP_News.BuildDays(scroll, entries, math.huge, nil)
	end

	return frame
end

 
 
 
function MRP_News.Open(opts)
	opts = opts or {}

	if IsValid(MRP_News.Frame) then MRP_News.Frame:Remove() end

	local entries = MRP_News.Entries()
	local seen = opts.preview and 0 or (MRP_News.Seen or os.time())
	local unread = 0

	for _, e in ipairs(entries) do if e.t > seen then unread = unread + 1 end end

	local frame = vgui.Create("MRPFrame")
	frame:SetTitle("Nouveautés")
	frame:SetSubtitle(unread > 0
		and (unread == 1 and "1 changement depuis votre dernière visite"
			or (unread .. " changements depuis votre dernière visite"))
		or ("Les %d derniers jours sur le serveur"):format(MRP_News.Days()))
	frame:SetShowLogo(true)
	frame:SetVeil(false)
	if opts.auto then frame:SetSound(false) end
	frame:SetResponsiveSize(0.5, 0.8, 640, 540, 1040, 960)
	frame:Open()

	MRP_News.Frame = frame

	local function onShop(e)
		frame:Close()
		MRP_Shop.Open({ key = e.k })
	end

	 
	local foot = vgui.Create("MRPRow", frame.Body)
	foot:Dock(BOTTOM)
	foot:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)
	foot:SetAlign("right")
	foot:SetGap(MRP.Space.SM)

	 
	local team = #MRP_News.TeamEntries()

	if team > 0 then
		local tb = foot:Add("MRPButton")
		tb:SetVariant("secondary")
		tb:SetLabel(("Équipe (%d)"):format(team))
		tb:SetIcon("users")
		tb:SizeToLabel()
		tb.DoClick = function() MRP_News.OpenTeam() end
	end

	local ok = foot:Add("MRPButton")
	ok:SetLabel(unread > 0 and "C'est noté" or "Fermer")
	ok:SetIcon("check")
	ok:SizeToLabel()
	ok.DoClick = function() frame:Close() end

	local scroll = vgui.Create("MRPScrollPanel", frame.Body)
	scroll:Dock(FILL)
	scroll:SetItemSpacing(MRP.Space.MD)

	if #entries == 0 then
		local empty = scroll:Add("MRPEmptyState")
		empty:SetIcon("bell")
		empty:SetTitle("Rien de neuf pour l'instant")
		empty:SetDescription("Les changements du serveur s'afficheront ici, jour après jour.")
		empty:SetTall(MRP.S(320))
	else
		local une = pickUne(entries, seen)

		if une then buildUne(scroll, une, seen, onShop) end

		MRP_News.BuildDays(scroll, entries, seen, onShop, une)
	end

	if not opts.preview and unread > 0 then
		frame.OnClose = function() markRead() end
	end

	return frame
end

 
 
 

net.Receive(NET.Seen, function()
	MRP_News.Seen = net.ReadUInt(32)
	MRP_News.First = net.ReadBool()
end)

 
net.Receive(NET.Staff, function()
	local ask = net.ReadBool()
	local list = MRP.Net.ReadTable(1024 * 1024)

	MRP_News.StaffList = istable(list) and list or {}
	if ask then MRP_News.AskApproval = true end

	hook.Run("MRP_News.StaffChanged")
end)

 
local function free()
	local ply = LocalPlayer()

	if not IsValid(ply) or not ply:Alive() then return false end
	if IsValid(ACC2Container) then return false end
	if MRP_Intro and MRP_Intro.Playing and MRP_Intro.Playing() then return false end
	 
	 
	if MRP_Tuto and MRP_Tuto.Busy and MRP_Tuto.Busy() then return false end
	if gui.IsGameUIVisible() or gui.IsConsoleVisible() then return false end
	if vgui.CursorVisible() then return false end    
	if MRP_Shop and MRP_Shop.IsOpen and MRP_Shop.IsOpen() then return false end

	return true
end

 
 
local File = MRP.Arrivee and MRP.Arrivee.Register and MRP.Arrivee

MRP_News.Free = File and File.Free or free

if File then
	File.Register("nouveautes", {
		label = "Nouveautés", order = 20,
		delay = function() return math.max(1, MRP_News.OpenDelay()) end,
		wanted = function() return MRP_News.Enabled() and MRP_News.UnreadCount() > 0 end,
		open = function() return MRP_News.Open({ auto = true }) end,
	})
end

local STEP = 0.5
local GIVE_UP = 20 * 60    

local calm, waited = 0, 0

timer.Create("mrp_nouveautes.Auto", STEP, 0, function()
	waited = waited + STEP

	if waited > GIVE_UP then return timer.Remove("mrp_nouveautes.Auto") end
	if not MRP_News.Seen or not MRP.Sync.Get(MRP_News.SyncKey) then return end

	 
	if MRP_News.First or not MRP_News.Enabled() or MRP_News.UnreadCount() == 0 then
		return timer.Remove("mrp_nouveautes.Auto")
	end

	 
	if File then
		timer.Remove("mrp_nouveautes.Auto")
		return File.Request("nouveautes")
	end

	if not free() then
		calm = 0
		return
	end

	calm = calm + STEP

	if calm >= math.max(1, MRP_News.OpenDelay()) then
		timer.Remove("mrp_nouveautes.Auto")
		MRP_News.Open({ auto = true })
	end
end)

 
 
 

local function register()
	if not MRP_Pause or not MRP_Pause.AddEntry then return end

	MRP_Pause.AddEntry({
		 
		id = "nouveautes", group = "links", order = 5,
		label = "Nouveautés", icon = "bell", hint = "Ce qui a changé en ville depuis votre dernière visite.",
		badge = function()
			local n = MRP_News.UnreadCount()
			if n > 0 then return tostring(n) end
		end,
		run = function() MRP_News.Open() end,
	})
end

 
register()
hook.Add("Initialize", "mrp_nouveautes.pause", function() register() end)

concommand.Add("mrp_nouveautes", function() MRP_News.Open() end, nil, "Ouvre le journal des nouveautes")

