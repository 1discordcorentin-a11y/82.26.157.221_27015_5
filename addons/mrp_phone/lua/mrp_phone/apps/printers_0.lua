-- oink.industries
-- lua source: addons/mrp_phone/lua/mrp_phone/apps/printers.lua













local P = MRP_Phone

local STATUS = {
	running = { "En marche", "success" },
	off     = { "Éteinte", "muted" },
	empty   = { "Batterie vide", "warning" },
	full    = { "Réserve pleine", "warning" },
	damaged = { "Endommagée", "warning" },
	steal   = { "Piratage en cours", "danger" },
	seize   = { "Saisie en cours", "danger" },
}

local app = P.RegisterApp("printers", {
	name = "Imprimantes",
	icon = "printer",
	accent = "citron",
	order = 20,
	folder = "patrimoine",
	desc = "Consulter ses imprimantes à billets et les allumer ou les éteindre à distance.",
	 
	available = function() return MRP_Printer ~= nil and (CLIENT or MRP_Printer.Owned ~= nil) end,
	rates = { toggle = 0.5 },
})

P.RegisterWidget("printers", {
	name = "Imprimantes",
	app = "printers",
	order = 20,
	interval = 6,
	sizes = { { 2, 2 }, { 4, 2 } },
})

 
 
 

if SERVER then
	 
	include("mrp_phone/apps_sv/printers.lua")
	return
end

 
 
 

local Draw = MRP.Draw
local T = MRP.Phone
local UI = P.UI

local function toneColor(tone)
	if tone == "success" then return MRP.Color.Success end
	if tone == "warning" then return MRP.Color.Warning end
	if tone == "danger" then return MRP.Color.Danger end
	return MRP.Color.TextMuted
end

local function snapColor(s)
	local c = s.color or {}
	return Color(c.r or 255, c.g or 255, c.b or 255)
end






local CARD = {}

function CARD:Init()
	self:SetText("")
	self:SetCursor("hand")
	self:SetTall(P.S(142))
	self.sw = P.SpringAt(0)
end

function CARD:SetSnap(s, remote)
	self.s = s
	self.remote = remote
	if self.sw.x == 0 and s.on then self.sw = P.SpringAt(1) end
end

function CARD:SwitchRect(w)
	local sw, sh = P.S(44), P.S(26)
	return w - P.S(T.Pad) - sw, P.S(14), sw, sh
end

function CARD:OnMousePressed(code)
	if code ~= MOUSE_LEFT or not self.s then return end

	local mx, my = self:CursorPos()
	local x, y, w, h = self:SwitchRect(self:GetWide())

	if self.remote and mx >= x - P.S(6) and mx <= x + w + P.S(6) and my <= y + h + P.S(8) then
		MRP.Play(self.s.on and "ToggleOff" or "ToggleOn")
		if self.OnToggle then self:OnToggle(self.s) end
		return
	end

	MRP.Play("Click")
	if self.OnOpen then self:OnOpen(self.s) end
end

function CARD:Paint(w, h)
	local s = self.s
	if not s then return end

	local r = P.S(T.Card)
	local hover = MRP.Motion(self, "hover", self:IsHovered() and 1 or 0, MRP.Speed.Fast)

	Draw.RoundedBox(0, 0, w, h, r, MRP.Color.Surface)
	if hover > 0.01 then Draw.RoundedBox(0, 0, w, h, r, MRP.Alpha(MRP.Color.HoverWash, MRP.Color.HoverWash.a * hover)) end

	local pad = P.S(T.Pad)
	local col = snapColor(s)
	local st = STATUS[s.status] or STATUS.running

	 
	Draw.Circle(pad + P.S(6), P.S(27), P.S(6), col)
	local nameX = pad + P.S(18)
	local sx = self:SwitchRect(w)
	Draw.Text(MRP.Truncate(s.name or "", P.F("title"), sx - nameX - P.S(8)), P.F("title"), nameX, P.S(27), MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	Draw.Text(st[1], P.F("sub"), nameX, P.S(27), toneColor(st[2]), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	if self.remote then
		local x, y, ww, hh = self:SwitchRect(w)
		local t = P.Spring(self.sw, s.on and 1 or 0, T.Spring)
		UI.Switch(x, y, ww, hh, t)
	end

	 
	local by = P.S(66)
	local frac = (s.capacity or 0) > 0 and s.money / s.capacity or 0
	 
	local barCol = frac >= 1 and MRP.Color.Warning or MRP.Color.Money
	Draw.Text(MRP.Money(s.money or 0), P.F("title"), pad, by - P.S(4), MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	Draw.Text("/ " .. MRP.Money(s.capacity or 0), P.F("sub"), w - pad, by - P.S(4), MRP.Color.TextMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
	UI.Bar(pad, by, w - pad * 2, P.S(8), frac, barCol)

	 
	local y = by + P.S(22)
	local cw = (w - pad * 2) / 3
	local hp = (s.maxHP or 0) > 0 and math.floor(s.hp / s.maxHP * 100) or 0
	local cells = {
		{ "bolt", "Batterie", (s.battery or 0) .. " %", (s.battery or 0) <= 15 and MRP.Color.Warning },
		{ "shield", "Santé", hp .. " %", hp < 35 and MRP.Color.Danger },
		{ "pin", "Distance", (s.dist or 0) .. " m" },
	}

	for i, c in ipairs(cells) do
		local x = pad + (i - 1) * cw
		Draw.Text(c[2], P.F("caption"), x, y, MRP.Color.TextMuted)
		Draw.Text(c[3], P.F("title"), x, y + draw.GetFontHeight(P.F("caption")), c[4] or MRP.Color.Text)
	end
end

vgui.Register("MRPPhonePrinterCard", CARD, "DButton")

 
local function detail(page, A, s)
	local g = page:Group()
	local st = STATUS[s.status] or STATUS.running

	g:Row({ title = "État", value = st[1] })
	g:Row({ title = "Réserve", value = MRP.Money(s.money or 0) .. " / " .. MRP.Money(s.capacity or 0) })
	g:Row({ title = "Rendement", value = MRP.Money(s.rate or 0) .. " / " .. math.floor(s.cycle or 0) .. " s" })
	g:Row({ title = "Imprimé depuis la pose", value = MRP.Money(s.printed or 0) })
	g:Row({ title = "Batterie", value = (s.battery or 0) .. " %" })
	g:Row({ title = "Santé", value = (s.hp or 0) .. " / " .. (s.maxHP or 0) })
	g:Row({ title = "Distance", value = (s.dist or 0) .. " m" })

	if MRP_Printer.Upgrades then
		page:Section("Améliorations")
		local ug = page:Group()

		for _, def in ipairs(MRP_Printer.Upgrades) do
			local lvl = s.upgrades and s.upgrades[def.key] or 0
			ug:Row({
				icon = def.icon, accent = lvl > 0 and "menthe" or "graphite",
				title = def.label, sub = def.help,
				value = lvl .. " / " .. def.max,
			})
		end
	end

	local note = page:Add("MRPPanel")
	note:SetMouseInputEnabled(false)
	note:SetTall(P.S(60))
	note.Paint = function(_, w, h)
		local lines = MRP.WrapText("Encaisser, recharger et réparer se font devant la machine.", P.F("caption"), w - P.S(12))
		for i, l in ipairs(lines) do
			Draw.Text(l, P.F("caption"), P.S(6), (i - 1) * draw.GetFontHeight(P.F("caption")), MRP.Color.TextMuted)
		end
	end
end

function app.build(page, A)
	local state = page:Add("MRPPhoneState")
	state:Setup("loading")

	local cards = {}
	local summary
	local lastData

	local function render(data)
		lastData = data
		local list = data.list or {}
		local remote = data.remote and data.actions and data.actions.toggle

		if #list == 0 then
			state:SetVisible(true)
			state:Setup("empty", ("Aucune imprimante posée. Elles s'achètent au menu %s."):format(MRP.Keys.Bind("gm_showspare2")), "printer")
			for _, c in pairs(cards) do c:Remove() end
			cards = {}
			if IsValid(summary) then summary:SetVisible(false) end
			page:InvalidateLayout(true)
			return
		end

		state:SetVisible(false)

		 
		 
		if not IsValid(summary) then
			summary = page:Add("MRPPanel")
			summary:SetTall(P.S(84))
			summary.Paint = function(_, w, h)
				local d = lastData and lastData.list or {}
				local total, running = 0, 0
				for _, s in ipairs(d) do
					total = total + (s.money or 0)
					if s.status == "running" then running = running + 1 end
				end

				Draw.RoundedBox(0, 0, w, h, P.S(T.Card), MRP.Color.Surface)
				Draw.Text("En réserve", P.F("sub"), P.S(T.Pad), P.S(14), MRP.Color.TextMuted)
				Draw.Text(MRP.Money(total), P.F("num"), P.S(T.Pad), h - P.S(12), MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
				Draw.Text(running .. " / " .. #d, P.F("big"), w - P.S(T.Pad), P.S(14), MRP.Color.Text, TEXT_ALIGN_RIGHT)
				Draw.Text("en marche", P.F("sub"), w - P.S(T.Pad), h - P.S(12), MRP.Color.TextMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
			end
		end
		summary:SetVisible(true)

		local seen = {}

		for _, s in ipairs(list) do
			seen[s.index] = true
			local card = cards[s.index]

			if not IsValid(card) then
				card = page:Add("MRPPhonePrinterCard", MRP.Space.SM)
				cards[s.index] = card

				card.OnToggle = function(_, snap)
					A:Request("toggle", { index = snap.index }, function(ok, msg, res)
						if msg then P.OS.Toast(msg, ok and "success" or "warning") end
						if ok and res.snap and IsValid(card) then card:SetSnap(res.snap, card.remote) end
					end)
				end

				card.OnOpen = function(_, snap)
					A:Push(snap.name, function(pg) detail(pg, A, snap) end)
				end
			end

			card:SetSnap(s, remote)
		end

		for idx, c in pairs(cards) do
			if not seen[idx] then c:Remove() cards[idx] = nil end
		end

		page:InvalidateLayout(true)
	end

	local function refresh()
		A:Request("fetch", nil, function(ok, msg, data)
			if ok then
				render(data)
			elseif not lastData then
				state:Setup("error", msg or "Pas de réseau.")
			end
		end)
	end

	refresh()
	A:Every(2, refresh)
end

 
 
 

P.Widgets.printers.draw = function(x, y, w, h, data, it)
	local pad = P.S(16)
	local list = data and data.list

	UI.AppIcon(x + pad, y + pad, P.S(26), "printer", P.AccentOf("citron"))

	if not list then
		UI.Spinner(x + w / 2, y + h / 2 + P.S(8), P.S(10), T.OnWall)
		return
	end

	local total, running, alert = 0, 0, 0
	for _, s in ipairs(list) do
		total = total + (s.money or 0)
		if s.status == "running" then running = running + 1 end
		local st = STATUS[s.status]
		if st and (st[2] == "danger" or st[2] == "warning") then alert = alert + 1 end
	end

	Draw.TextShadow(MRP.Money(total), P.F("title"), x + pad, y + h - pad - draw.GetFontHeight(P.F("caption")), T.OnWall, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	Draw.TextShadow(running .. " / " .. #list .. " en marche", P.F("caption"), x + pad, y + h - pad, T.OnWallSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)

	if alert > 0 then
		Draw.Circle(x + w - pad - P.S(6), y + pad + P.S(13), P.S(6), MRP.Color.Warning)
	end

	 
	if (it.w or 2) >= 4 then
		local lx = x + w * 0.5
		local ly = y + pad
		local lh = draw.GetFontHeight(P.F("caption")) + P.S(6)

		for i = 1, math.min(3, #list) do
			local s = list[i]
			local st = STATUS[s.status] or STATUS.running
			Draw.Circle(lx + P.S(4), ly + lh / 2, P.S(4), snapColor(s))
			Draw.TextShadow(MRP.Truncate(s.name or "", P.F("caption"), w * 0.5 - pad - P.S(14)), P.F("caption"), lx + P.S(14), ly + lh / 2, T.OnWall, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			Draw.TextShadow(st[1], P.F("caption"), lx + P.S(14), ly + lh / 2 + lh * 0.8, T.OnWallSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			ly = ly + lh * 1.8
		end
	end
end

