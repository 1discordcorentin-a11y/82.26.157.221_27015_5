-- oink.industries
-- lua source: addons/mrp_phone/lua/mrp_phone/apps/properties.lua












local P = MRP_Phone

local app = P.RegisterApp("properties", {
	name = "Propriétés",
	icon = "home",
	accent = "soleil",
	order = 19,
	folder = "patrimoine",
	desc = "Ses biens, leur alarme et leurs taxes ; sonnette et effractions en alerte.",
	available = function() return MRP_Property ~= nil and (CLIENT or MRP_Property.Mine ~= nil) end,
	rates = { fetch = 0.5 },
})

local ROLES = { owner = "Propriétaire", coowner = "Copropriétaire", manager = "Gérant", member = "Membre" }

 
 
 

if SERVER then
	 
	include("mrp_phone/apps_sv/properties.lua")
	return
end

 
 
 

local Draw = MRP.Draw
local T = MRP.Phone
local UI = P.UI

local function hours(sec)
	if not sec then return "-" end
	if sec < 3600 then return math.max(1, math.floor(sec / 60)) .. " min" end
	return math.floor(sec / 3600) .. " h " .. math.floor((sec % 3600) / 60) .. " min"
end

local CARD = {}

function CARD:Init()
	self:SetText("")
	self:SetCursor("hand")
	self:SetTall(P.S(104))
end

function CARD:DoClick()
	MRP.Play("Click")
	if self.OnOpen then self:OnOpen(self.p) end
end

function CARD:Paint(w, h)
	local p = self.p
	if not p then return end

	local hover = MRP.Motion(self, "h", self:IsHovered() and 1 or 0, MRP.Speed.Fast)
	local lift = hover * P.S(2)
	local r = P.S(T.Card)

	Draw.RoundedBox(0, -lift, w, h, r, MRP.Color.Surface)
	if hover > 0.01 then Draw.RoundedBox(0, -lift, w, h, r, MRP.Alpha(MRP.Color.HoverWash, MRP.Color.HoverWash.a * hover)) end

	 
	if p.ringing then
		local k = 0.5 + 0.5 * math.sin(RealTime() * 8)
		surface.SetAlphaMultiplier(0.5 + 0.5 * k)
		UI.Edge(0, -lift, w, h, r, MRP.S(4), MRP.Color.Danger)
		surface.SetAlphaMultiplier(1)
	end

	local pad = P.S(T.Pad)
	local s = P.S(40)
	UI.IconChip(pad, P.S(14) - lift, s, p.org and "users" or "home", P.AccentOf("soleil"))

	local x = pad + s + P.S(12)
	local fh = draw.GetFontHeight(P.F("title"))

	Draw.Text(MRP.Truncate(p.name, P.F("title"), w - x - pad), P.F("title"), x, P.S(14) - lift, MRP.Color.Text)
	Draw.Text((ROLES[p.role] or p.role) .. (p.category and p.category ~= "" and (", " .. p.category) or ""), P.F("sub"), x, P.S(14) + fh - lift, MRP.Color.TextMuted)

	 
	local chips = {}
	if p.ringing then chips[#chips + 1] = { "Alarme !", MRP.Color.Danger }
	elseif p.alarm then chips[#chips + 1] = { "Alarme", MRP.Color.Success } end
	if p.misses > 0 then chips[#chips + 1] = { p.misses .. " taxe(s) en retard", MRP.Color.Warning } end
	if p.taxIn then chips[#chips + 1] = { "Taxe dans " .. hours(p.taxIn), MRP.Color.TextMuted } end

	local cx = pad
	local cy = h - P.S(14) - P.S(22) - lift
	for _, c in ipairs(chips) do
		local tw = MRP.TextWidth(c[1], P.F("caption")) + P.S(16)
		if cx + tw > w - pad then break end
		Draw.RoundedBox(cx, cy, tw, P.S(22), P.S(11), MRP.Alpha(c[2], 30))
		Draw.Text(c[1], P.F("caption"), cx + tw / 2, cy + P.S(11), c[2], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		cx = cx + tw + P.S(6)
	end
end

vgui.Register("MRPPhonePropertyCard", CARD, "DButton")

local function detail(page, A, p)
	local g = page:Group()
	g:Row({ icon = p.org and "users" or "home", accent = "soleil", title = p.name, sub = ROLES[p.role] or p.role })
	g:Row({ title = "Portes", value = tostring(p.doors) })
	if not p.org then g:Row({ title = "Copropriétaires", value = tostring(p.coowners) }) end
	g:Row({ title = "Occupé depuis", value = hours(p.since) })

	page:Section("Sécurité")
	local s = page:Group()
	s:Row({ icon = "shield", accent = p.alarm and "menthe" or "graphite", title = "Alarme",
		value = p.ringing and "En cours !" or p.alarm and "Installée" or "Aucune" })
	s:Row({ icon = "bell", accent = "corail", title = "Sonnette", value = p.bell and "Active" or "Coupée" })

	page:Section("Taxe foncière")
	local t = page:Group()
	t:Row({ icon = "money", accent = "citron", title = "Par heure", value = MRP.Money(p.taxHour or 0) })
	t:Row({ icon = "clock", accent = "indigo", title = "Prochain prélèvement", value = hours(p.taxIn) })
	if p.misses > 0 then t:Row({ icon = "warning", danger = true, title = "Prélèvements manqués", value = tostring(p.misses) }) end

	local note = page:Add("MRPPanel")
	note:SetTall(P.S(44))
	note.Paint = function(_, w)
		for i, l in ipairs(MRP.WrapText("Verrouiller, revendre, poser l'alarme ou inviter se font au panneau de la propriété.", P.F("caption"), w - P.S(12))) do
			Draw.Text(l, P.F("caption"), P.S(6), (i - 1) * draw.GetFontHeight(P.F("caption")), MRP.Color.TextMuted)
		end
	end
end

 
 
 
 
 
 
 

local function natural(name)
	return (string.gsub(MRP.Fold(name or ""), "%d+", function(d) return ("%08d"):format(tonumber(d)) end))
end

local function offer(page, A, e)
	local MP = MRP_Property
	local g = page:Group()
	g:Row({ icon = "home", accent = e.o and "graphite" or "menthe", title = e.n, sub = MP.CategoryLabel(e.c) })
	g:Row({ title = "Quartier", value = e.z or MP.NoZone })
	if e.gr then g:Row({ title = "Groupe", value = e.gr }) end
	g:Row({ title = e.o and "État" or "Prix", value = e.o and "Occupé" or MRP.Money(e.p or 0) })
	g:Row({ title = "Portes", value = tostring(#(e.d or {})) })

	if e.x and P.SetWaypoint then
		 
		local at = Vector(e.x[1], e.x[2], e.x[3])
		local function baliseOn()
			local wp = P.Waypoint
			return wp and isvector(wp.pos) and wp.pos:DistToSqr(at) < 96 * 96 or false
		end

		local go = UI.Button(page, baliseOn() and "Retirer le point GPS" or "Y aller", "pin", function(b)
			if baliseOn() then
				P.SetWaypoint(nil)
				MRP.Notify({ title = e.n, text = "Point GPS retiré.", kind = "info", icon = "pin" })
			else
				P.SetWaypoint(at, e.n)
				MRP.Notify({ title = e.n, text = "Balise posée devant le panneau.", kind = "info", icon = "pin" })
			end
			b:SetLabel(baliseOn() and "Retirer le point GPS" or "Y aller")
		end)
		page:Add(go)
		go:SetTall(P.S(44))
	end

	local note = page:Add("MRPPanel")
	note:SetTall(P.S(44))
	note.Paint = function(_, w)
		for i, l in ipairs(MRP.WrapText("Les biens s'achètent sur place, au panneau devant leur porte.", P.F("caption"), w - P.S(12))) do
			Draw.Text(l, P.F("caption"), P.S(6), (i - 1) * draw.GetFontHeight(P.F("caption")), MRP.Color.TextMuted)
		end
	end
end

local function market(page, A)
	local MP = MRP_Property

	 
	 
	local last

	local function signature()
		local parts = {}

		for id, e in SortedPairs(MP.Public or {}) do
			parts[#parts + 1] = table.concat({ id, e.n, e.c, e.p, e.o and 1 or 0, e.z or "", e.gr or "" }, "|")
		end

		return table.concat(parts, ";")
	end

	local function build()
		local sig = signature()

		if sig == last then return end

		last = sig
		page:Clear()

		local zones = {}

		for _, e in pairs(MP.Public or {}) do
			local z = e.z or MP.NoZone

			zones[z] = zones[z] or { list = {}, free = 0 }
			table.insert(zones[z].list, e)

			if not e.o then zones[z].free = zones[z].free + 1 end
		end

		local names = table.GetKeys(zones)

		if #names == 0 then
			local state = page:Add("MRPPhoneState")
			state:Setup("empty", "Aucun bien sur cette carte.", "home")
			return
		end

		 
		table.sort(names, function(a, b)
			if (a == MP.NoZone) ~= (b == MP.NoZone) then return b == MP.NoZone end
			if (zones[a].free > 0) ~= (zones[b].free > 0) then return zones[a].free > 0 end

			return MRP.Fold(a) < MRP.Fold(b)
		end)

		for _, z in ipairs(names) do
			local list = zones[z].list

			table.sort(list, function(a, b)
				if a.o ~= b.o then return not a.o end

				return natural(a.n) < natural(b.n)
			end)

			page:Section(("%s - %d à vendre"):format(z, zones[z].free))

			local g = page:Group()

			for _, e in ipairs(list) do
				g:Row({
					icon = "home",
					accent = e.o and "graphite" or "menthe",
					title = e.n,
					sub = MP.CategoryLabel(e.c) .. (e.gr and (", " .. e.gr) or ""),
					value = e.o and "Occupé" or MRP.Money(e.p or 0),
					chevron = true,
					onClick = function() A:Push(e.n, function(pg) offer(pg, A, e) end) end,
				})
			end
		end
	end

	build()
	A:Every(5, function() if IsValid(page) then build() end end)
end

function app.build(page, A)
	local city = page:Group()
	city:Row({ icon = "pin", accent = "soleil", title = "Biens de la ville", sub = "À vendre et occupés, par quartier",
		chevron = true, onClick = function() A:Push("Biens de la ville", function(pg) market(pg, A) end) end })

	local state = page:Add("MRPPhoneState")
	state:Setup("loading")

	local cards = {}

	local function refresh()
		A:Request("fetch", nil, function(ok, msg, d)
			if not IsValid(page) then return end
			if not ok then return state:Setup("error", msg or "Pas de réseau.") end

			for _, c in ipairs(cards) do c:Remove() end
			cards = {}

			if #d.list == 0 then
				state:SetVisible(true)
				state:Setup("empty", "Aucune propriété. Elles s'achètent au panneau devant leur porte.", "home")
				return
			end

			state:SetVisible(false)

			for _, p in ipairs(d.list) do
				local c = page:Add("MRPPhonePropertyCard", MRP.Space.SM)
				c.p = p
				c.OnOpen = function(_, prop) A:Push(prop.name, function(pg) detail(pg, A, prop) end) end
				cards[#cards + 1] = c
			end

			page:InvalidateLayout(true)
		end)
	end

	refresh()
	A:Every(5, refresh)
end

