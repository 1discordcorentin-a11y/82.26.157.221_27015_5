-- oink.industries
-- lua source: addons/mrp_phone/lua/mrp_phone/apps/gps.lua

















local P = MRP_Phone

local app = P.RegisterApp("gps", {
	name = "GPS",
	icon = "pin",
	accent = "azur",
	order = 14,
	desc = "La carte de la ville : quartiers, rues et lieux utiles.",
	available = function() return MRP_GPS ~= nil end,
	rates = { fetch = 1 },
})

if SERVER then
	 
	include("mrp_phone/apps_sv/gps.lua")
	return
end

local Draw = MRP.Draw
local T = MRP.Phone
local UI = P.UI

local UNIT_M = 0.01905    

 
 
 

local function legend(pg)
	local counts = {}

	for _, p in ipairs(MRP_GPS.POIs()) do counts[p.ptype] = (counts[p.ptype] or 0) + 1 end

	pg:Section("Calques")

	local layers = pg:Group()
	local types

	for _, row in ipairs(MRP_GPS.LegendRows()) do
		if row.poi and not types then
			pg:Section("Lieux")
			types = pg:Group()
		end

		local n = row.poi and (counts[row.poi] or 0) or nil

		 
		if not row.poi or n > 0 then
			local g = row.poi and types or layers

			g:Row({
				icon = row.icon,
				accent = row.accent,
				title = row.label,
				sub = n and (n == 1 and "1 lieu" or (n .. " lieux")) or nil,
				toggle = not MRP_GPS.IsHidden(row.key),
				onToggle = function(_, on) MRP_GPS.SetHidden(row.key, not on) end,
			})
		end
	end

	if not types then
		pg:Add("MRPPhoneState"):Setup("empty", "Aucun lieu signalé sur cette carte pour l'instant.", "pin")
	end
end

 
 
 

local HOLD = {}

function HOLD:PerformLayout(w, h)
	local pad = P.S(T.Pad)

	if IsValid(self.Map) then self.Map:SetSize(w, h) end

	if IsValid(self.Here) then
		self.Here:SetPos(pad, pad)
		self.Here:SetSize(w - pad * 2, P.S(34))
	end

	if IsValid(self.Tools) then
		local th = P.S(42)

		self.Tools:SetPos(pad, h - th - pad)
		self.Tools:SetSize(w - pad * 2, th)
	end

	if IsValid(self.Card) then
		local ch = self.Card:WantedHeight()
		local th = IsValid(self.Tools) and self.Tools:GetTall() or 0

		self.Card:SetPos(pad, h - th - pad - ch - P.S(8))
		self.Card:SetSize(w - pad * 2, ch)
	end
end

vgui.Register("MRPPhoneGPS", HOLD, "Panel")

 
local function hereBar(parent)
	local bar = vgui.Create("Panel", parent)
	bar:SetMouseInputEnabled(false)

	function bar:Paint(w, h)
		local me = LocalPlayer()
		local text = IsValid(me) and MRP_GPS.Describe(me:GetPos()) or nil

		Draw.RoundedBox(0, 0, w, h, P.S(10), MRP.Color.Surface)
		Draw.Outline(0, 0, w, h, P.S(10), 1, MRP.Color.Border)

		local s = P.S(14)
		MRP.Icon("pin", P.S(10), (h - s) / 2, s, MRP.Color.TextSoft)

		Draw.Text(MRP.Truncate(text or "Hors des rues tracées", P.F("sub"), w - P.S(36)), P.F("sub"),
			P.S(30), h / 2, text and MRP.Color.Text or MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	return bar
end

 
local function poiCard(hold, poi)
	if IsValid(hold.Card) then hold.Card:Remove() end
	if not poi then return hold:InvalidateLayout() end

	local card = vgui.Create("Panel", hold)
	hold.Card = card

	local t = MRP_GPS.POITypes[poi.ptype]

	function card:Paint(w, h)
		Draw.RoundedBox(0, 0, w, h, P.S(T.Card), MRP.Color.Surface)
		Draw.Outline(0, 0, w, h, P.S(T.Card), 1, MRP.Color.Border)

		local pad = P.S(T.Pad)
		local s = P.S(26)
		local a = t and MRP.AccentById[t.accent]

		MRP.Icon(t and t.icon or poi.icon or "pin", pad, pad, s, a and a.col or poi.col or MRP.Color.Text)

		local x = pad + s + P.S(10)
		Draw.Text(MRP.Truncate(poi.name or poi.label or "", P.F("title"), w - x - pad), P.F("title"), x, pad - P.S(2), MRP.Color.Text)

		local me = LocalPlayer()
		local dist = IsValid(me) and poi.pos and math.floor(me:GetPos():Distance(poi.pos) * UNIT_M) or nil
		local where = poi.pos and MRP_GPS.Describe(poi.pos)
		local kind = t and t.label or poi.ptypeLabel or "Suivi"
		local tracker = poi.tracker

		 
		if tracker and tracker.battery then
			kind = kind .. (", batterie %d %%"):format(math.floor(tracker.battery * 100))
		end

		local sub = kind .. (dist and (", à " .. dist .. " m") or "")

		Draw.Text(sub, P.F("sub"), x, pad + draw.GetFontHeight(P.F("title")), MRP.Color.TextSoft)

		if where then
			Draw.Text(MRP.Truncate(where, P.F("caption"), w - x - pad), P.F("caption"), x,
				pad + draw.GetFontHeight(P.F("title")) + draw.GetFontHeight(P.F("sub")), MRP.Color.TextMuted)
		end
	end

	 
	 
	local function baliseOn()
		local G = MRP_GPS
		if G and G.BaliseOn then return G.BaliseOn(poi.pos) end
		local wp = P.Waypoint
		return wp and isvector(wp.pos) and isvector(poi.pos) and wp.pos:DistToSqr(poi.pos) < 96 * 96 or false
	end

	local go = UI.Button(card, baliseOn() and "Retirer le point GPS" or "Y aller", "pin", function(b)
		if not (P.SetWaypoint and poi.pos) then return end

		if baliseOn() then
			P.SetWaypoint(nil)
			P.OS.Toast("Point GPS retiré.", "info")
		else
			P.SetWaypoint(poi.pos, poi.name or poi.label)
			P.OS.Toast("Balise posée sur " .. (poi.name or poi.label or "le lieu") .. ".", "success")
		end

		b:SetLabel(baliseOn() and "Retirer le point GPS" or "Y aller")
		b:SizeToLabel()
		card:InvalidateLayout()
	end, "primary")

	go:SizeToLabel()

	 
	 
	function card:WantedHeight()
		local pad = P.S(T.Pad)
		local text = draw.GetFontHeight(P.F("title")) + draw.GetFontHeight(P.F("sub"))
			+ draw.GetFontHeight(P.F("caption"))

		return pad + text + P.S(10) + go:GetTall() + pad
	end

	function card:PerformLayout(w, h)
		local pad = P.S(T.Pad)

		go:SetWide(w - pad * 2)
		go:SetPos(pad, h - go:GetTall() - pad)
	end

	hold:InvalidateLayout()
end

function app.build(page, A)
	if IsValid(page.Scroll) then page.Scroll:SetVisible(false) end

	local hold = vgui.Create("MRPPhoneGPS", page)
	hold:Dock(FILL)

	local map = vgui.Create("MRPGPSMap", hold)
	map:SetScaler(P.S)
	map:SetFonts({ label = P.F("caption"), name = P.F("sub") })
	hold.Map = map

	map.OnPickPOI = function(_, poi) poiCard(hold, poi) end
	map.OnPickNothing = function() poiCard(hold, nil) end

	hold.Here = hereBar(hold)

	 
	local tools = vgui.Create("Panel", hold)
	hold.Tools = tools

	local me = UI.Button(tools, "Moi", "pin", function() map:Recenter() end, "secondary")
	local all = UI.Button(tools, "Ville", "layers", function() map:ShowAll() end, "secondary")
	local leg = UI.Button(tools, "Légende", "eye", function() A:Push("Légende", legend) end, "secondary")

	function tools:PerformLayout(w, h)
		local gap = P.S(6)
		local bw = (w - gap * 2) / 3

		for i, b in ipairs({ me, all, leg }) do
			b:SetSize(bw, h)
			b:SetPos((i - 1) * (bw + gap), 0)
		end
	end

	 
	 
	 
	 
	local function track()
		A:Request("fetch", nil, function(ok, _, d)
			if ok and istable(d) and MRP_GPS.SetTracked then MRP_GPS.SetTracked(d.list) end
		end)
	end

	track()
	A:Every(2, track)

	A:Every(1, function()
		if IsValid(hold.Card) and map.Selected and map.Selected.ptype
			and MRP_GPS.IsHidden("poi:" .. map.Selected.ptype) then
			map.Selected = nil
			poiCard(hold, nil)
		end
	end)
end

