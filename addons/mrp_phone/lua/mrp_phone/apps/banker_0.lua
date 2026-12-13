-- oink.industries
-- lua source: addons/mrp_phone/lua/mrp_phone/apps/banker.lua















local P = MRP_Phone

local app = P.RegisterApp("banker", {
	name = "Banquier",
	icon = "bag",
	accent = "lagon",
	order = 17,
	folder = "travail",
	desc = "Banquiers : clients aux guichets, appels, et les prêts quand la banque en accorde.",
	available = function() return MRP_Bank ~= nil and MRP_Bank.IsBanker ~= nil and (CLIENT or (MRP_Bank.Remote and MRP_Bank.Remote.Desk) ~= nil) end,
	check = function(ply) return MRP_Bank.IsBanker(ply) end,
	rates = { fetch = 1, locate = 1 },
})

 
 
 

if SERVER then
	 
	include("mrp_phone/apps_sv/banker.lua")
	return
end

 
 
 

local Draw = MRP.Draw
local T = MRP.Phone
local UI = P.UI

local function delay(sec)
	sec = math.max(0, math.floor(sec or 0))
	if sec < 60 then return "moins d'une minute" end
	return math.floor(sec / 60) .. " min"
end

local function locate(A, id)
	A:Request("locate", { id = tonumber(id) }, function(ok, msg, res)
		if not ok then return P.OS.Toast(msg or "Introuvable.", "warning") end
		if P.SetWaypoint then P.SetWaypoint(Vector(res.pos.x, res.pos.y, res.pos.z), "Guichet") end
		P.OS.Toast("Balise posée sur le guichet.", "success")
	end)
end

 
 
local function summaryCard(page, sum)
	local card = page:Add("MRPPanel")
	card:SetTall(P.S(118))
	card.Paint = function(_, w, h)
		local pad = P.S(T.Pad)
		Draw.RoundedBox(0, 0, w, h, P.S(T.Card), MRP.Color.Surface)

		Draw.Text("Encours des prêts", P.F("sub"), pad, pad, MRP.Color.TextMuted)
		Draw.Text(MRP.Money(sum.total or 0), P.F("num"), pad, pad + draw.GetFontHeight(P.F("sub")), MRP.Color.Text)

		local line = ("%d prêt(s), dont %d signé(s) par vous"):format(sum.count or 0, sum.mine or 0)
		Draw.Text(line, P.F("caption"), pad, h - pad, MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)

		if (sum.lateCount or 0) > 0 then
			local txt = ("%d en retard : %s"):format(sum.lateCount, MRP.Money(sum.late))
			local tw = MRP.TextWidth(txt, P.F("caption")) + P.S(16)
			Draw.RoundedBox(w - pad - tw, pad, tw, P.S(22), P.S(11), MRP.Color.WarningSoft)
			Draw.Text(txt, P.F("caption"), w - pad - tw / 2, pad + P.S(11), MRP.Color.Warning, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
	return card
end

local function loansPage(pg, d)
	if #d.loans == 0 then
		return pg:Add("MRPPhoneState"):Setup("empty", "Aucun prêt en cours.", "bank")
	end

	local g = pg:Group()
	for _, l in ipairs(d.loans) do
		g:Row({
			icon = l.late > 0 and "warning" or "user",
			accent = l.late > 0 and "corail" or (l.mine and "lagon" or "graphite"),
			title = l.name .. (l.mine and " (vous)" or ""),
			sub = l.late > 0 and ("Retard " .. MRP.Money(l.late) .. (l.online and "" or ", hors ligne"))
				or ("Échéance de " .. MRP.Money(l.installment) .. " dans " .. delay(l.next)),
			value = MRP.Money(l.remaining),
		})
	end
end

function app.build(page, A)
	local state = page:Add("MRPPhoneState")
	state:Setup("loading")

	local shown
	local built = {}
	local last

	local function clear()
		for _, p in ipairs(built) do if IsValid(p) then p:Remove() end end
		built = {}
	end

	local function keep(p) built[#built + 1] = p return p end

	local function render(d)
		clear()
		state:SetVisible(false)

		 
		 
		local loans = d.loansOn ~= false or (d.summary.count or 0) > 0

		if loans then keep(summaryCard(page, d.summary)) end

		 
		keep(page:Section("Guichets"))
		if #d.desks == 0 then
			keep(page:Add("MRPPhoneState")):Setup("empty", "Aucun guichet posé.", "bank")
		else
			local g = keep(page:Group())
			for _, desk in ipairs(d.desks) do
				local n = #desk.waiting
				local asks = 0
				for _, c in ipairs(desk.waiting) do if c.request then asks = asks + 1 end end

				g:Row({
					icon = "pin",
					accent = n > 0 and "soleil" or "graphite",
					title = desk.name,
					sub = (desk.banker and ((desk.mine and "Vous y êtes" or desk.banker) .. ", ") or "Sans banquier, ")
						.. (n == 0 and "personne n'attend" or (n .. " client(s)" .. (asks > 0 and (", " .. asks .. " demande(s)") or ""))),
					chevron = true,
					onClick = function() locate(A, desk.id) end,
				})

				for _, c in ipairs(desk.waiting) do
					g:Row({
						icon = "user", accent = c.request and "soleil" or "lagon",
						title = c.name,
						sub = c.request or (c.loan and "A un prêt en cours" or "Au guichet"),
					})
				end
			end
		end

		 
		if #d.calls > 0 then
			keep(page:Section("Appels récents"))
			local g = keep(page:Group())
			for _, c in ipairs(d.calls) do
				g:Row({ icon = "bell", accent = "soleil", title = c.name, sub = "Vous attend, " .. P.Ago(c.at),
					chevron = true, onClick = function() locate(A, c.counter) end })
			end
		end

		 
		if loans then
			keep(page:Section("Portefeuille"))
			local g = keep(page:Group())
			g:Row({ icon = "bank", accent = "lagon", title = "Tous les prêts", value = tostring(d.summary.count or 0), chevron = true,
				onClick = function() A:Push("Prêts", function(pg) loansPage(pg, last or d) end) end })
			g:Row({ icon = "wallet", accent = "citron", title = "Votre commission", value = (d.commission or 0) .. " % des intérêts" })
		end

		local note = keep(page:Add("MRPPanel"))
		note:SetTall(P.S(44))
		note.Paint = function(_, w)
			for i, l in ipairs(MRP.WrapText(loans and "Servir un client et proposer un prêt se font au guichet, en face de lui." or "Servir un client se fait au guichet, en face de lui.", P.F("caption"), w - P.S(12))) do
				Draw.Text(l, P.F("caption"), P.S(6), (i - 1) * draw.GetFontHeight(P.F("caption")), MRP.Color.TextMuted)
			end
		end

		page:InvalidateLayout(true)
	end

	local function refresh()
		A:Request("fetch", nil, function(ok, msg, d)
			if not IsValid(page) then return end
			if not ok then
				clear()
				shown = nil
				state:SetVisible(true)
				return state:Setup("error", msg or "Pas de réseau.")
			end

			last = d

			 
			 
			local sig = { d.summary.count, d.summary.lateCount, d.summary.total }
			for _, desk in ipairs(d.desks) do
				sig[#sig + 1] = desk.id .. (desk.banker or "")
				for _, c in ipairs(desk.waiting) do sig[#sig + 1] = c.name .. (c.request or "") end
			end
			for _, c in ipairs(d.calls) do sig[#sig + 1] = c.name .. c.at end
			sig = table.concat(sig, "|")

			if sig ~= shown then
				shown = sig
				render(d)
			end
		end)
	end

	refresh()
	A:Every(4, refresh)

	 
	if A.Ref and tonumber(A.Ref) then locate(A, A.Ref) end
end

