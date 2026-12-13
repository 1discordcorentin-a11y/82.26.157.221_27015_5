-- oink.industries
-- lua source: addons/mrp_phone/lua/mrp_phone/apps/profile.lua









local P = MRP_Phone

local app = P.RegisterApp("profile", {
	name = "Moi",
	icon = "user",
	accent = "azur",
	order = 10,
	desc = "Métier, argent, niveau et temps de jeu du joueur.",
	system = true,
})

P.RegisterWidget("wallet", {
	name = "Portefeuille",
	app = "profile",
	order = 30,
	interval = 10,
	sizes = { { 2, 2 }, { 4, 2 } },
})

P.RegisterWidget("level", {
	name = "Niveau",
	app = "profile",
	order = 31,
	interval = 20,
	sizes = { { 2, 2 } },
})

 
 
 

if SERVER then
	 
	include("mrp_phone/apps_sv/profile.lua")
	return
end

 
 
 

local Draw = MRP.Draw
local T = MRP.Phone
local UI = P.UI

function app.build(page, A)
	local data

	 
	 
	local card = page:Add("MRPPanel")
	card:SetTall(P.S(150))
	card.Paint = function(_, w, h)
		Draw.RoundedBox(0, 0, w, h, P.S(T.Card), MRP.Color.Surface)

		local pad = P.S(T.Pad)
		local ply = LocalPlayer()

		if not data then
			UI.Spinner(w / 2, h / 2, P.S(14), MRP.Color.TextMuted)
			return
		end

		Draw.Text(MRP.Truncate(data.name or "", P.F("head"), w - pad * 2), P.F("head"), pad, pad, MRP.Color.Text)
		 
		local jc = data.jobColor and Color(data.jobColor.r, data.jobColor.g, data.jobColor.b) or MRP.Color.TextMuted
		local jy = pad + draw.GetFontHeight(P.F("head")) + P.S(2)
		Draw.Circle(pad + P.S(5), jy + draw.GetFontHeight(P.F("sub")) / 2, P.S(5), jc)
		Draw.Text(data.job or "", P.F("sub"), pad + P.S(16), jy, MRP.Color.TextMuted)

		if data.level then
			local by = h - pad - P.S(8)
			Draw.Text("Niveau " .. data.level.level, P.F("title"), pad, by - P.S(6), MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
			Draw.Text(data.level.tier or "", P.F("sub"), w - pad, by - P.S(6), MRP.Color.TextMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
			UI.Bar(pad, by, w - pad * 2, P.S(8), data.level.frac)
		end

		if not IsValid(ply) then return end
	end

	page:Section("Argent")
	local money = page:Group()
	local rWallet = money:Row({ icon = "wallet", accent = "menthe", title = "Sur moi", value = "…" })
	local rBank = money:Row({ icon = "bank", accent = "azur", title = "En banque", value = "…" })
	 
	 
	local obtenir = MRP_Gold and MRP_Gold.PeutObtenir and MRP_Gold.PeutObtenir()
	local rGold = money:Row({ icon = "gold", accent = "soleil", title = "Gold", value = "…",
		sub = obtenir and "Obtenir du Gold" or nil, chevron = obtenir or nil,
		onClick = obtenir and function() MRP_Gold.Obtenir("solde_tel") end or nil })
	local rSalary = money:Row({ icon = "money", accent = "lagon", title = "Salaire", value = "…" })

	page:Section("Progression")
	local prog = page:Group()
	local rXP = prog:Row({ icon = "gauge", accent = "lilas", title = "Expérience", value = "…" })
	local rTime = prog:Row({ icon = "clock", accent = "indigo", title = "Temps de jeu", value = "…" })

	local function fill(d)
		data = d
		rWallet:SetValue(MRP.Money(d.wallet or 0))
		rBank:SetValue(d.bank and MRP.Money(d.bank) or "-")
		rGold:SetValue(d.gold or "-")
		rSalary:SetValue(MRP.Money(d.salary or 0))

		if d.level then
			rXP:SetValue(d.level.need > 0 and (MRP.Number(d.level.into) .. " / " .. MRP.Number(d.level.need)) or "Maximum")
		else
			rXP:SetValue("-")
		end

		rTime:SetValue(d.hours and (MRP.Number(d.hours) .. " h") or "-")
	end

	local function refresh()
		A:Request("fetch", nil, function(ok, _, d) if ok then fill(d) end end)
	end

	refresh()
	A:Every(10, refresh)
end

 
 
 

P.Widgets.wallet.draw = function(x, y, w, h, data, it)
	local pad = P.S(16)
	UI.AppIcon(x + pad, y + pad, P.S(26), "wallet", P.AccentOf("menthe"))

	if not data then return UI.Spinner(x + w / 2, y + h / 2 + P.S(8), P.S(10), T.OnWall) end

	local fh = draw.GetFontHeight(P.F("caption"))

	if (it.w or 2) >= 4 then
		local col = w / 2
		Draw.TextShadow("Sur moi", P.F("caption"), x + pad, y + h - pad - draw.GetFontHeight(P.F("title")), T.OnWallSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		Draw.TextShadow(MRP.Money(data.wallet or 0), P.F("title"), x + pad, y + h - pad, T.OnWall, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		Draw.TextShadow("En banque", P.F("caption"), x + col, y + h - pad - draw.GetFontHeight(P.F("title")), T.OnWallSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		Draw.TextShadow(data.bank and MRP.Money(data.bank) or "-", P.F("title"), x + col, y + h - pad, T.OnWall, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	else
		Draw.TextShadow(MRP.Money(data.wallet or 0), P.F("title"), x + pad, y + h - pad - fh, T.OnWall, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		Draw.TextShadow(data.bank and ("Banque " .. MRP.Compact(data.bank)) or "Sur moi", P.F("caption"), x + pad, y + h - pad, T.OnWallSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	end
end

P.Widgets.level.draw = function(x, y, w, h, data)
	local cx, cy = x + w / 2, y + h * 0.46
	local r = math.min(w, h) * 0.3

	if not data or not data.level then return UI.Spinner(cx, cy, P.S(10), T.OnWall) end

	local frac = data.level.frac or 0
	Draw.Arc(cx, cy, r, P.S(6), 0, 360, MRP.Alpha(T.OnWall, 50))
	if frac > 0 then Draw.Arc(cx, cy, r, P.S(6), 90, 90 + 360 * frac, P.Accent().col) end

	Draw.TextShadow(tostring(data.level.level), P.F("big"), cx, cy, T.OnWall, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	Draw.TextShadow("Niveau " .. (data.level.tier or ""), P.F("caption"), cx, y + h - P.S(14), T.OnWallSoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
end

