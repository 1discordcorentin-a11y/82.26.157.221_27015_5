-- oink.industries
-- lua source: addons/mrp_phone/lua/mrp_phone/apps/bank.lua








local P = MRP_Phone

local app = P.RegisterApp("bank", {
	name = "Banque",
	icon = "bank",
	accent = "azur",
	order = 18,
	folder = "patrimoine",
	desc = "Consulter ses comptes, leur historique, et virer (frais compris).",
	available = function() return MRP_Bank ~= nil and (CLIENT or MRP_Bank.Remote ~= nil) end,
	rates = { transfer = 2, quote = 0.3, history = 0.3 },
})

P.RegisterWidget("bank", {
	name = "Banque",
	app = "bank",
	order = 25,
	interval = 12,
	sizes = { { 2, 2 }, { 4, 2 } },
})

 
 
 

if SERVER then
	 
	include("mrp_phone/apps_sv/bank.lua")
	return
end

 
 
 

local Draw = MRP.Draw
local T = MRP.Phone
local UI = P.UI

local KINDS = {
	deposit = { "Dépôt", "arrowdown" }, withdraw = { "Retrait", "arrowup" },
	transfer_in = { "Virement reçu", "arrowdown" }, transfer_out = { "Virement envoyé", "arrowup" },
	fee = { "Frais", "minus" }, salary = { "Salaire", "money" }, interest = { "Intérêts", "star" },
	savings_in = { "Vers le livret", "arrowright" }, savings_out = { "Depuis le livret", "arrowleft" },
	card = { "Paiement par carte", "wallet" }, open = { "Ouverture", "check" },
}

local function kindOf(k) return KINDS[k] or { k, "money" } end

local function accIcon(acc)
	return acc.kind == "savings" and "star" or acc.kind == "joint" and "users" or "wallet"
end

 
local TX = {}

function TX:Init()
	self:SetTall(P.S(58))
end

function TX:Paint(w, h)
	local r = self.r
	if not r then return end

	local k = kindOf(r.kind)
	local credit = r.amount > 0
	local s = P.S(34)

	UI.IconChip(P.S(8), (h - s) / 2, s, k[2], P.AccentOf(credit and "menthe" or "graphite"))

	local x = P.S(8) + s + P.S(10)
	local fh = draw.GetFontHeight(P.F("title"))
	local top = (h - fh - draw.GetFontHeight(P.F("sub"))) / 2

	local amount = (credit and "+" or "") .. MRP.Money(r.amount)
	local aw = MRP.TextWidth(amount, P.F("title"))
	Draw.Text(amount, P.F("title"), w - P.S(10), top, credit and MRP.Color.Success or MRP.Color.Text, TEXT_ALIGN_RIGHT)

	local title = (r.other ~= "" and r.other) or k[1]
	Draw.Text(MRP.Truncate(title, P.F("title"), w - x - aw - P.S(20)), P.F("title"), x, top, MRP.Color.Text)

	local sub = k[1] .. (r.memo ~= "" and (", " .. r.memo) or "")
	local ago = P.Ago(r.at)
	Draw.Text(MRP.Truncate(sub, P.F("sub"), w - x - MRP.TextWidth(ago, P.F("caption")) - P.S(20)), P.F("sub"), x, top + fh, MRP.Color.TextMuted)
	Draw.Text(ago, P.F("caption"), w - P.S(10), top + fh + P.S(2), MRP.Color.TextMuted, TEXT_ALIGN_RIGHT)
end

vgui.Register("MRPPhoneTx", TX, "Panel")

 
local function historyPage(page, A, acc)
	local filter = nil
	local current = 1
	local rows = {}
	local more

	local seg = page:Add("MRPPhoneSegmented", MRP.Space.SM)

	local list = page:Add("MRPColumn")
	list:SetGap(0)

	local state = page:Add("MRPPhoneState")
	state:Setup("loading")

	local function load(p, reset)
		if reset then
			for _, r in ipairs(rows) do r:Remove() end
			rows = {}
		end

		state:SetVisible(true)
		state:Setup("loading")

		A:Request("history", { acc = acc.id, page = p, filter = filter }, function(ok, msg, d)
			if not IsValid(page) then return end

			if not ok then return state:Setup("error", msg or "Pas de réseau.") end

			current = d.page

			if #d.rows == 0 and #rows == 0 then
				state:Setup("empty", "Aucune opération.", "bank")
			else
				state:SetVisible(false)
			end

			for _, r in ipairs(d.rows) do
				local tx = list:Add("MRPPhoneTx")
				tx.r = r
				rows[#rows + 1] = tx
			end

			if IsValid(more) then more:SetVisible(d.page < d.pages) end
			page:InvalidateLayout(true)
		end)
	end

	seg:Setup({ { id = "all", name = "Tout" }, { id = "in", name = "Entrées" }, { id = "out", name = "Sorties" } }, "all", function(id)
		filter = id ~= "all" and id or nil
		load(1, true)
	end)

	more = UI.Button(page, "Plus ancien", "chevrondown", function() load(current + 1) end, "secondary")
	page:Add(more)
	more:SetTall(P.S(44))
	more:SetVisible(false)

	load(1, true)
end

 
local function transferPage(page, A, data, done)
	local sources = {}
	for _, acc in ipairs(data.accounts) do
		if acc.transfer and not acc.frozen then sources[#sources + 1] = acc end
	end

	if #sources == 0 then
		local st = page:Add("MRPPhoneState")
		return st:Setup("empty", "Aucun compte ne vous permet de virer.", "bank")
	end

	local from = sources[1]

	page:Section("Depuis")
	local g = page:Group()
	local fromRows = {}

	for _, acc in ipairs(sources) do
		fromRows[acc.id] = g:Row({
			icon = accIcon(acc), accent = "azur", title = acc.name, sub = MRP.Money(acc.balance), check = acc == from,
			onClick = function()
				from = acc
				for id, r in pairs(fromRows) do r:SetCheck(id == acc.id) end
			end,
		})
	end

	page:Section("Vers")

	local number = page:Add("MRPTextEntry", MRP.Space.XS)
	number:SetPlaceholder("Numéro de compte (8 chiffres)")
	number:SetIcon("bank")
	number:SetNumeric(true)
	number:SetMaximumCharCount(11)
	number:SetUpdateOnType(true)

	if #(data.recent or {}) > 0 then
		local rg = page:Group()
		for _, r in ipairs(data.recent) do
			rg:Row({ icon = "user", accent = "lilas", title = r.name, sub = r.label, onClick = function() number:SetValue(r.number) number:OnValueChange() end })
		end
	end

	page:Section("Montant")

	local amount = page:Add("MRPTextEntry", MRP.Space.XS)
	amount:SetPlaceholder("0")
	amount:SetIcon("money")
	amount:SetNumeric(true)
	amount:SetUpdateOnType(true)

	local memo = page:Add("MRPTextEntry", MRP.Space.SM)
	memo:SetPlaceholder("Motif (facultatif)")
	memo:SetMaximumCharCount(40)

	 
	local quote
	local recap = page:Add("MRPPanel", MRP.Space.MD)
	recap:SetTall(P.S(76))
	recap.Paint = function(_, w, h)
		Draw.RoundedBox(0, 0, w, h, P.S(T.Card), MRP.Color.Surface)
		local pad = P.S(T.Pad)

		if not quote then
			Draw.Text("Saisissez un numéro et un montant.", P.F("sub"), w / 2, h / 2, MRP.Color.TextMuted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			return
		end

		if quote.err then
			Draw.Text(MRP.Truncate(quote.err, P.F("sub"), w - pad * 2), P.F("sub"), pad, h / 2, MRP.Color.Danger, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			return
		end

		local n = tonumber(amount:GetValue()) or 0
		local fh = draw.GetFontHeight(P.F("title"))
		Draw.Text(MRP.Truncate(quote.name, P.F("title"), w - pad * 2), P.F("title"), pad, P.S(12), MRP.Color.Text)
		Draw.Text(quote.number, P.F("sub"), pad, P.S(12) + fh, MRP.Color.TextMuted)
		Draw.Text(quote.fee > 0 and ("Frais " .. MRP.Money(quote.fee)) or "Sans frais", P.F("sub"), w - pad, P.S(12), MRP.Color.TextMuted, TEXT_ALIGN_RIGHT)
		Draw.Text(MRP.Money(n + quote.fee), P.F("title"), w - pad, P.S(12) + fh, MRP.Color.Text, TEXT_ALIGN_RIGHT)
	end

	local function requote()
		timer.Create("mrp_phone.bank.quote", 0.45, 1, function()
			if not IsValid(page) then return end
			local num = string.gsub(number:GetValue() or "", "%D", "")
			if #num ~= 8 then quote = nil return end

			A:Request("quote", { number = num, amount = tonumber(amount:GetValue()) or 0 }, function(ok, msg, d)
				quote = ok and d or { err = msg or "Numéro inconnu." }
			end)
		end)
	end

	number.OnValueChange = requote
	amount.OnValueChange = requote

	local send = UI.Button(page, "Virer", "arrowup", function(btn)
		local num = string.gsub(number:GetValue() or "", "%D", "")
		local n = math.floor(tonumber(amount:GetValue()) or 0)

		if #num ~= 8 then return P.OS.Toast("Numéro de compte : 8 chiffres.", "warning") end
		if n <= 0 then return P.OS.Toast("Montant invalide.", "warning") end
		if quote and quote.err then return P.OS.Toast(quote.err, "warning") end

		local who = quote and quote.name or MRP_Bank.FormatNumber(num)
		local fee = quote and quote.fee or 0

		MRP.Confirm("Virement", ("Envoyer %s à %s ?%s"):format(MRP.Money(n), who,
			fee > 0 and ("\nFrais : %s, total %s."):format(MRP.Money(fee), MRP.Money(n + fee)) or ""), function()
			btn:SetLoading(true)
			A:Request("transfer", { from = from.id, number = num, amount = n, memo = memo:GetValue() or "" }, function(ok, msg)
				if IsValid(btn) then btn:SetLoading(false) end
				P.OS.Toast(msg or (ok and "Virement effectué." or "Échec du virement."), ok and "success" or "warning")
				if ok then
					MRP.Play("Success")
					done()
				end
			end)
		end)
	end)
	page:Add(send, MRP.Space.SM)
	send:SetTall(P.S(52))

	local note = page:Add("MRPPanel")
	note:SetTall(P.S(40))
	note.Paint = function(_, w)
		for i, l in ipairs(MRP.WrapText("Retraits et dépôts se font au distributeur ou au guichet de la banque.", P.F("caption"), w - P.S(12))) do
			Draw.Text(l, P.F("caption"), P.S(6), (i - 1) * draw.GetFontHeight(P.F("caption")), MRP.Color.TextMuted)
		end
	end
end

function app.build(page, A)
	local data
	local items = {}
	local refresh

	local function clear()
		for _, p in ipairs(items) do if IsValid(p) then p:Remove() end end
		items = {}
	end

	local function add(p) items[#items + 1] = p return p end

	local function render(d)
		data = d
		clear()

		local main = d.accounts[1]

		 
		 
		 
		local hero = add(page:Add("MRPPanel"))
		hero:SetTall(P.S(132))
		hero.Paint = function(_, w, h)
			Draw.RoundedBox(0, 0, w, h, P.S(T.Card), MRP.Color.Surface)
			local pad = P.S(T.Pad)

			Draw.Text(main and main.name or "Compte", P.F("sub"), pad, pad, MRP.Color.TextMuted)
			Draw.Text(main and MRP.Money(main.balance) or "-", P.F("num"), pad, h / 2 + P.S(4), MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			Draw.Text(main and MRP.StreamerHide(main.number) or "", P.F("sub"), pad, h - pad, MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
			UI.IconChip(w - pad - P.S(34), pad, P.S(34), "bank", P.AccentOf("azur"))
		end

		if d.remote then
			local b = add(UI.Button(page, "Virer", "arrowup", function()
				A:Push("Virement", function(pg) transferPage(pg, A, data, function() A:Pop() refresh() end) end)
			end))
			page:Add(b, MRP.Space.MD)
			b:SetTall(P.S(50))
		end

		add(page:Section("Mes comptes"))
		local g = add(page:Group())

		for _, acc in ipairs(d.accounts) do
			g:Row({
				icon = accIcon(acc), accent = acc.kind == "savings" and "soleil" or acc.kind == "joint" and "lilas" or "azur",
				title = acc.name, sub = MRP.StreamerHide(acc.number) .. (acc.frozen and ", gelé" or acc.pending and (", retrait en attente : " .. MRP.Money(acc.pending)) or ""),
				value = MRP.Money(acc.balance), chevron = true,
				onClick = function() A:Push(acc.name, function(pg) historyPage(pg, A, acc) end) end,
			})
		end

		local note = add(page:Add("MRPPanel"))
		note:SetTall(P.S(40))
		note.Paint = function(_, w)
			for i, l in ipairs(MRP.WrapText("Retraits et dépôts au distributeur ou au guichet de la banque.", P.F("caption"), w - P.S(12))) do
				Draw.Text(l, P.F("caption"), P.S(6), (i - 1) * draw.GetFontHeight(P.F("caption")), MRP.Color.TextMuted)
			end
		end

		page:InvalidateLayout(true)
	end

	local state = page:Add("MRPPhoneState")
	state:Setup("loading")

	refresh = function()
		A:Request("fetch", nil, function(ok, msg, d)
			if not IsValid(page) then return end

			if not ok then
				if IsValid(state) then state:Setup("error", msg or "Pas de réseau.") end
				return
			end

			if IsValid(state) then state:Remove() end
			render(d)
		end)
	end

	refresh()
	A:Every(15, refresh)
end

 
 
 

P.Widgets.bank.draw = function(x, y, w, h, data, it)
	local pad = P.S(16)
	UI.AppIcon(x + pad, y + pad, P.S(26), "bank", P.AccentOf("azur"))

	local acc = data and data.accounts and data.accounts[1]
	if not acc then return UI.Spinner(x + w / 2, y + h / 2 + P.S(8), P.S(10), T.OnWall) end

	local fh = draw.GetFontHeight(P.F("caption"))
	Draw.TextShadow(MRP.Money(acc.balance), P.F("title"), x + pad, y + h - pad - fh, T.OnWall, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	Draw.TextShadow((it.w or 2) >= 4 and (acc.name .. ", " .. MRP.StreamerHide(acc.number)) or acc.name, P.F("caption"), x + pad, y + h - pad, T.OnWallSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
end

