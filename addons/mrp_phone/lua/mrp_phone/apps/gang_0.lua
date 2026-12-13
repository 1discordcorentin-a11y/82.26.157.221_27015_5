-- oink.industries
-- lua source: addons/mrp_phone/lua/mrp_phone/apps/gang.lua










local P = MRP_Phone

local app = P.RegisterApp("gang", {
	name = "Organisation",
	icon = "shield",
	accent = "indigo",
	order = 21,
	desc = "Son organisation : membres, coffre, journal ; ses nouvelles en alerte.",
	available = function() return MRP_Gang ~= nil end,
})

 
 
 

if SERVER then
	 
	include("mrp_phone/apps_sv/gang.lua")
	return
end

 
 
 

local Draw = MRP.Draw
local T = MRP.Phone
local UI = P.UI

local function gangColor(state)
	return MRP_Gang.Color and MRP_Gang.Color(state.color) or P.AccentOf("indigo").col
end

local function note(page, text)
	local lbl = page:Add("MRPPanel")
	lbl:SetTall(P.S(44))
	lbl.Paint = function(_, w)
		for i, l in ipairs(MRP.WrapText(text, P.F("caption"), w - P.S(12))) do
			Draw.Text(l, P.F("caption"), P.S(6), (i - 1) * draw.GetFontHeight(P.F("caption")), MRP.Color.TextMuted)
		end
	end
end

local function membersPage(page, state)
	local list = table.Copy(state.members or {})
	table.sort(list, function(a, b)
		if a.online ~= b.online then return a.online end
		return string.lower(a.nick or "") < string.lower(b.nick or "")
	end)

	local g = page:Group()
	for _, m in ipairs(list) do
		local rank = MRP_Gang.Rank(m.rank)
		g:Row({
			icon = "user", accent = m.online and "menthe" or "graphite",
			title = m.nick or "?",
			sub = (rank and rank.name or "") .. (m.asleep and ", en uniforme" or m.online and ", en ligne" or ""),
		})
	end
end

local function vaultPage(page, state)
	local head = page:Add("MRPPanel")
	head:SetTall(P.S(86))
	head.Paint = function(_, w, h)
		local c = gangColor(state)
		Draw.RoundedBox(0, 0, w, h, P.S(T.Card), MRP.Color.Surface)
		UI.Edge(0, 0, w, h, P.S(T.Card), MRP.S(4), c)
		Draw.Text("Coffre", P.F("sub"), P.S(T.Pad), P.S(14), MRP.Color.TextMuted)
		 
		Draw.Text(MRP.Money(state.vault or 0), P.F("num"), P.S(T.Pad), h - P.S(12), MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	end

	page:Section("Derniers mouvements")

	if #(state.vaultLog or {}) == 0 then
		page:Add("MRPPhoneState"):Setup("empty", "Aucun mouvement.", "bank")
	else
		local g = page:Group()
		for _, m in ipairs(state.vaultLog) do
			local credit = (m.amount or 0) > 0
			g:Row({
				icon = credit and "arrowdown" or "arrowup", accent = credit and "menthe" or "graphite",
				title = m.nick or "?", sub = P.Ago(m.at),
				value = (credit and "+" or "") .. MRP.Money(m.amount or 0),
			})
		end
	end

	note(page, "Déposer et retirer : depuis la gestion de l'organisation, avec les plafonds de votre rang.")
end

local function logPage(page, state)
	if #(state.log or {}) == 0 then
		return page:Add("MRPPhoneState"):Setup("empty", "Journal vide.", "clock")
	end

	local g = page:Group()
	for i = 1, math.min(#state.log, 40) do
		local e = state.log[i]
		g:Row({
			icon = (MRP_Gang.LogIcon and MRP_Gang.LogIcon[e.action]) or "info", accent = "indigo",
			title = MRP_Gang.LogText and MRP_Gang.LogText(e) or (e.actorName .. " : " .. e.action),
			sub = P.Ago(e.at),
		})
	end
end

function app.build(page, A)
	local built

	local function render()
		page:Clear()

		local state = MRP_Gang.State

		if not state then
			page:Add("MRPPhoneState"):Setup("empty", "Vous n'appartenez à aucune organisation.", "shield")
			local b = UI.Button(page, "Fonder ou rejoindre", "plus", function() MRP_Gang.Open() end)
			page:Add(b)
			b:SetTall(P.S(50))
			return
		end

		local online = 0
		for _, m in ipairs(state.members or {}) do if m.online then online = online + 1 end end
		local rank = MRP_Gang.MyRank and MRP_Gang.MyRank()

		





		local hero = page:Add("MRPPanel")
		hero:SetTall(P.S(128))
		hero.Paint = function(_, w, h)
			local c = gangColor(state)
			local r = P.S(T.Card)
			Draw.RoundedBox(0, 0, w, h, r, MRP.Color.Surface)
			UI.Edge(0, 0, w, h, r, MRP.S(4), c)

			local pad = P.S(T.Pad)
			local dot = P.S(5)
			local th = draw.GetFontHeight(P.F("sub"))
			Draw.Circle(pad + dot, pad + th / 2, dot, c)
			Draw.Text("[" .. (state.tag or "") .. "]", P.F("sub"), pad + dot * 2 + P.S(6), pad, MRP.Color.TextMuted)
			Draw.Text(MRP.Truncate(state.name or "", P.F("big"), w - pad * 2), P.F("big"), pad, h / 2, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			Draw.Text(MRP.Truncate(state.motto or "", P.F("sub"), w - pad * 2), P.F("sub"), pad, h - pad, MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		end

		if MRP_Gang.Asleep and MRP_Gang.Asleep() then
			note(page, "Vous portez l'uniforme : votre appartenance est en sommeil.")
		end

		local g = page:Group()
		g:Row({ icon = "users", accent = "indigo", title = "Membres", value = online .. " / " .. #(state.members or {}), chevron = true,
			onClick = function() A:Push("Membres", function(pg) membersPage(pg, MRP_Gang.State or state) end) end })
		g:Row({ icon = "bank", accent = "citron", title = "Coffre", value = MRP.Money(state.vault or 0), chevron = true,
			onClick = function() A:Push("Coffre", function(pg) vaultPage(pg, MRP_Gang.State or state) end) end })
		g:Row({ icon = "clock", accent = "lilas", title = "Journal", chevron = true,
			onClick = function() A:Push("Journal", function(pg) logPage(pg, MRP_Gang.State or state) end) end })
		if #(state.applies or {}) > 0 then
			g:Row({ icon = "message", accent = "corail", title = "Candidatures", value = tostring(#state.applies), chevron = true,
				onClick = function() MRP_Gang.Open() end })
		end
		if rank then g:Row({ icon = "shield", accent = "azur", title = "Votre rang", value = rank.name }) end

		local b = UI.Button(page, "Gérer l'organisation", "settings", function() MRP_Gang.Open() end, "secondary")
		page:Add(b)
		b:SetTall(P.S(50))

		page:InvalidateLayout(true)
	end

	render()

	 
	local key = "mrp_phone.gang." .. tostring(page)
	if MRP_Gang.OnChange then MRP_Gang.OnChange(key, function() if IsValid(page) then render() end end) end
	page.OnRemove = function() if MRP_Gang.StopListening then MRP_Gang.StopListening(key) end end
end

