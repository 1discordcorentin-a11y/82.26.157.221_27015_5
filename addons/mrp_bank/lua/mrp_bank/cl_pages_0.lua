-- oink.industries
-- lua source: addons/mrp_bank/lua/mrp_bank/cl_pages.lua













local UI = MRP_Bank.UI
local Kind = MRP_Bank.Kind

local W, H = MRP_Bank.CanvasW, MRP_Bank.CanvasH
local BX, BY, BW, BH = 24, 92, 592, 610     

local Ov = UI.Col

UI.Page = UI.Page or "home"
UI.Sel = UI.Sel or nil
UI.Toast = UI.Toast or nil
UI.Busy = UI.Busy or 0
UI.Transfer = UI.Transfer or nil
UI.JointSel = UI.JointSel or nil
UI.Filter = UI.Filter or "all"
UI.HistPage = UI.HistPage or 1

local Pages = {}
UI.Pages = Pages

 
 
 

function UI.Go(page)
	UI.Page = page
	UI.Focus = nil
	UI.ClearFields(page .. ".")
	UI.Hot = nil
end

 
local function send(tbl)
	UI.Busy = RealTime() + 4
	MRP_Bank.Send(tbl)
end

local function toast(ok, msg)
	if not msg or msg == "" then return end

	UI.Toast = { ok = ok, msg = msg, t = RealTime() }
end

local function accounts(state) return state.accounts or {} end

local function accountById(state, id)
	for _, acc in ipairs(accounts(state)) do
		if acc.id == id then return acc end
	end
end

local function selected(state)
	local acc = accountById(state, UI.Sel)

	if not acc then
		acc = accounts(state)[1]
		UI.Sel = acc and acc.id or nil
	end

	return acc
end

local function kindLabel(acc)
	if acc.kind == Kind.PERSONAL then return "Compte courant" end
	if acc.kind == Kind.SAVINGS then return "Livret d'épargne" end

	return acc.name
end

function UI.OnState(state, previous)
	local was = previous and previous.stage

	 
	UI.StateAt = RealTime()

	if state.stage ~= was then
		UI.Toast = nil
		UI.Busy = 0

		if state.stage == "cards" then UI.Go("cards")
		elseif state.stage == "pin" then UI.Go("pin")
		elseif state.stage == "pin_new" or state.stage == "pin_reset" then
			UI.PinStep = 1
			UI.Go(state.stage)
		elseif state.stage == "hack" then UI.Go("hack")
		elseif state.stage == "main" then
			UI.Sel = nil
			UI.Go("home")
			MRP.Play("Open")
		end
	end

	 
	if UI.JointSel and state.stage == "main" and not accountById(state, UI.JointSel) then
		UI.JointSel = nil
		if UI.Page == "joint_manage" then UI.Go("joint") end
	end
end

function UI.OnResult(res)
	UI.Busy = 0

	local op, ok = res.op, res.ok

	if op == "pin" or op == "pin_new" or op == "pin_reset" then
		if not ok then
			UI.SetValue("pin.code", "")
			UI.SetValue("pin_new.code", "")
			UI.SetValue("pin_new.confirm", "")
			UI.SetValue("pin_reset.code", "")
			UI.SetValue("pin_reset.confirm", "")
			UI.PinStep = 1
			MRP.Play("Danger")
		end

		toast(ok, res.msg)
		return
	end

	if op == "transfer_check" then
		if ok then
			UI.Transfer = res.data
			UI.Go("transfer_amount")
		else
			toast(false, res.msg)
			MRP.Play("Warning")
		end

		return
	end

	toast(ok, res.msg)
	MRP.Play(ok and "Success" or "Warning")

	if not ok then return end

	if op == "withdraw" or op == "deposit" or op == "transfer" or op == "savings_in" or op == "savings_out"
		or op == "gang" or op == "pin_change" or op == "oppose" or op == "loan_pay" then
		UI.Go("home")
	elseif op == "joint_create" then
		UI.JointSel = res.data and res.data.id
		UI.Go("joint_manage")
	elseif op == "joint_leave" or op == "joint_close" then
		UI.JointSel = nil
		UI.Go("joint")
	elseif op == "joint_invite" then
		UI.SetValue("joint_manage.invite", "")
	end

	if op == "withdraw" and MRP_Bank.CashAnim then MRP_Bank.CashAnim() end
end

 
 
 

 
function UI.CameraMode()
	local page = UI.Page

	if page == "pin" or page == "pin_new" or page == "pin_reset" or page == "hack" then return "keypad" end

	return "screen"
end

local function title(text, sub)
	UI.Text(UI.Fit(text, MRP.Font.H2, BW), MRP.Font.H2, BX, BY, Ov("Text"))

	if sub then UI.Text(UI.Fit(sub, MRP.Font.Body, BW), MRP.Font.Body, BX, BY + 40, Ov("Soft")) end
end

local function label(text, y)
	UI.Text(MRP.Upper(text), MRP.Font.Label, BX, y, Ov("Soft"))
end






local function balanceCard(acc, x, y, w, h)
	UI.Rect(x, y, w, h, MRP.Radius.XL, Ov("Raise"))
	UI.Outline(x, y, w, h, MRP.Radius.XL, 1, Ov("Border"))

	local ink = Ov("Text")
	local soft = Ov("Soft")

	UI.Text(MRP.Upper(kindLabel(acc)), MRP.Font.Label, x + 24, y + 22, soft)
	UI.Text(MRP.Money(acc.balance), MRP.Font.MoneyLarge, x + 24, y + 44, ink)
	UI.Text(MRP.StreamerHide(MRP_Bank.FormatNumber(acc.number)), MRP.Font.BodyStrong, x + 24, y + h - 38, soft)

	if acc.frozen then
		UI.Rect(x + w - 132, y + 20, 110, 30, MRP.Radius.Pill, MRP.Color.WarningSoft)
		UI.Icon("lock", x + w - 122, y + 26, 18, MRP.Color.Warning)
		UI.Text("GELÉ", MRP.Font.Label, x + w - 98, y + 35, MRP.Color.Warning, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

 
local function quickAmounts(prefix, x, y, w, max, amounts)
	local cols, gap = 3, 12
	local bw = (w - gap * (cols - 1)) / cols

	for i, amount in ipairs(amounts) do
		local col, row = (i - 1) % cols, math.floor((i - 1) / cols)
		local bx, by = x + col * (bw + gap), y + row * 66

		if UI.Button(prefix .. i, bx, by, bw, 56, MRP.Money(amount), {
			font = MRP.Font.Money, disabled = max ~= nil and amount > max,
		}) then
			return amount
		end
	end
end

local function amountValue(id)
	return MRP_Bank.ParseAmount(UI.Value(id))
end

local function hint(text)
	UI.Text(UI.Fit(text, MRP.Font.Caption, BW), MRP.Font.Caption, BX, BY + BH - 16, Ov("Muted"))
end

 
local function infoRow(x, y, w, h, left, right, rightCol)
	UI.Rect(x, y, w, h, MRP.Radius.SM, Ov("Bg"))
	UI.Text(left, MRP.Font.Body, x + 18, y + h / 2, Ov("Soft"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	UI.Text(right, MRP.Font.BodyStrong, x + w - 18, y + h / 2, rightCol or Ov("Text"), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

 
 
 

function Pages.cards(state)
	title("Insérez une carte", "Vous avez plusieurs cartes sur vous.")

	local gap = 16
	local cw, ch = (BW - gap) / 2, 176

	for i, card in ipairs(state.choices or {}) do
		local col, row = (i - 1) % 2, math.floor((i - 1) / 2)
		local x, y = BX + col * (cw + gap), BY + 100 + row * (ch + gap)
		local hover = UI.Hover(x, y, cw, ch)
		local yy = y - (hover and 6 or 0)
		local ink = Ov("Text")

		 
		 
		 
		UI.Rect(x, yy, cw, ch, MRP.Radius.LG, hover and MRP.Color.SurfaceHover or Ov("Raise"))

		if hover then
			UI.Outline(x, yy, cw, ch, MRP.Radius.LG, MRP.Stroke.Thin, Ov("Text"))
		else
			UI.Outline(x, yy, cw, ch, MRP.Radius.LG, 1, Ov("Border"))
		end

		UI.Text(card.own and "VOTRE CARTE" or "CARTE", MRP.Font.Label, x + 18, yy + 18, card.own and MRP.Color.Accent or Ov("Soft"))
		 
		UI.Rect(x + 18, yy + 46, 40, 28, MRP.Radius.SM, MRP.Alpha(MRP.Color.Warning, 220))
		UI.Text("•••• " .. MRP.StreamerHide(card.digits ~= "" and card.digits or "????"), MRP.Font.Money, x + 18, yy + 88, ink)
		UI.Text(UI.Fit(MRP.Upper(card.name or ""), MRP.Font.SmallStrong, cw - 36), MRP.Font.SmallStrong, x + 18, yy + ch - 32, ink)

		if UI.Pressed(x, y - 6, cw, ch + 6) then
			MRP.Play("Select")
			send({ a = "card", i = i })
		end
	end
end

local function pinPad(id, onFull)
	UI.Field(id, W / 2 - 150, BY + 190, 300, 80, "pin")
	UI.FocusField(id)

	if #UI.Value(id) >= MRP_Bank.Limits.PinLength then
		local code = UI.Value(id)
		UI.SetValue(id, "")
		onFull(code)
	end

	UI.Text("Tapez votre code au pavé, en dessous.", MRP.Font.Body, W / 2, BY + 310, Ov("Soft"), TEXT_ALIGN_CENTER)
	UI.Text("Les touches s'allument : cachez-les de la main.", MRP.Font.Small, W / 2, BY + 342, Ov("Muted"), TEXT_ALIGN_CENTER)
	UI.Icon("arrowdown", W / 2 - 16, BY + 400, 32, MRP.Color.Accent)
end

function Pages.pin(state)
	UI.Text("Code secret", MRP.Font.H1, W / 2, BY + 40, Ov("Text"), TEXT_ALIGN_CENTER)
	UI.Text(state.own and "Carte à votre nom" or ("Carte de " .. (state.card or "?")),
		MRP.Font.Body, W / 2, BY + 96, Ov("Soft"), TEXT_ALIGN_CENTER)

	pinPad("pin.code", function(code) send({ a = "pin", pin = code }) end)

	 
	if state.own and UI.Button("pin.forgot", W / 2 - 150, BY + 470, 300, 52, "Code oublié ?", {
		icon = "key", font = MRP.Font.SmallStrong }) then
		MRP.Play("Select")
		send({ a = "pin_forgot" })
	end
end

UI.PinStep = UI.PinStep or 1

 
local function choosePin(page, firstTitle, firstSub)
	local first = UI.PinStep ~= 2

	UI.Text(first and firstTitle or "Confirmez votre code", MRP.Font.H1, W / 2, BY + 40, Ov("Text"), TEXT_ALIGN_CENTER)
	UI.Text(first and firstSub or "Tapez-le une seconde fois.",
		MRP.Font.Body, W / 2, BY + 96, Ov("Soft"), TEXT_ALIGN_CENTER)

	if first then
		pinPad(page .. ".code", function(code)
			UI.PinFirst = code
			UI.PinStep = 2
		end)
	else
		pinPad(page .. ".confirm", function(code)
			UI.PinStep = 1

			if code ~= UI.PinFirst then
				toast(false, "Les deux codes ne correspondent pas. Recommencez.")
				MRP.Play("Warning")
				return
			end

			send({ a = page, pin = code, confirm = UI.PinFirst })
		end)
	end
end

function Pages.pin_new()
	choosePin("pin_new", "Choisissez votre code", "Quatre chiffres, que vous seul connaissez.")
end

function Pages.pin_reset()
	choosePin("pin_reset", "Nouveau code", "Quatre chiffres. L'ancien ne marchera plus.")
end

 
 
 

function Pages.home(state)
	local acc = selected(state)
	if not acc then return end

	balanceCard(acc, BX, BY, BW, 132)

	 
	local list = accounts(state)
	local perRow = #list > 3 and 4 or math.max(1, #list)
	local gap = 8
	local cw = (BW - gap * (perRow - 1)) / perRow
	local y = BY + 146

	if #list > 1 then
		for i, a in ipairs(list) do
			local col, row = (i - 1) % perRow, math.floor((i - 1) / perRow)
			local x, yy = BX + col * (cw + gap), y + row * 56

			if row > 1 then break end

			if UI.Button("home.acc" .. a.id, x, yy, cw, 48, "", { selected = a.id == acc.id }) then UI.Sel = a.id end

			UI.Text(UI.Fit(kindLabel(a), MRP.Font.SmallStrong, cw - 20), MRP.Font.SmallStrong, x + 10, yy + 7, Ov("Text"))
			UI.Text(UI.Fit(MRP.Money(a.balance), MRP.Font.Caption, cw - 20), MRP.Font.Caption, x + 10, yy + 27,
				a.id == acc.id and Ov("Text") or Ov("Soft"))
		end

		y = y + (#list > perRow and 112 or 56) + 6
	end

	 
	local tiles = {}

	if acc.kind == Kind.SAVINGS then
		tiles[#tiles + 1] = { id = "savings", label = "Gérer le livret", icon = "star",
			sub = ("%s %% par heure de jeu"):format(tostring(state.savings and state.savings.rate or 0)) }
	else
		local canOut = MRP_Bank.HasRight(acc.rights, "WITHDRAW")

		tiles[#tiles + 1] = { id = "withdraw", label = "Retirer", icon = "money", disabled = not canOut,
			sub = canOut and ("Jusqu'à " .. MRP.Money(math.min(acc.balance, state.stolenLeft or math.huge))) or "Droit manquant" }
		tiles[#tiles + 1] = { id = "deposit", label = "Déposer", icon = "wallet",
			sub = state.wallet and ("En poche : " .. MRP.Money(state.wallet)) or nil,
			disabled = not MRP_Bank.HasRight(acc.rights, "DEPOSIT") }
		tiles[#tiles + 1] = { id = "transfer", label = "Virement", icon = "arrowright",
			sub = "Vers un numéro de compte", disabled = not MRP_Bank.HasRight(acc.rights, "TRANSFER") }
	end

	tiles[#tiles + 1] = { id = "history", label = "Historique", icon = "clock", sub = "Tous les mouvements" }

	if state.own then
		tiles[#tiles + 1] = { id = "joint", label = "Comptes communs", icon = "users", sub = "Partager un compte" }

		if state.gang then
			tiles[#tiles + 1] = { id = "gang", label = "Organisation", icon = "shield", sub = state.gang.name }
		end

		if state.loan then
			tiles[#tiles + 1] = { id = "loan", label = "Prêt", icon = "calendar",
				sub = state.loan.late > 0 and ("En retard : " .. MRP.Money(state.loan.late)) or ("Reste " .. MRP.Money(state.loan.remaining)) }
		end

		tiles[#tiles + 1] = { id = "settings", label = "Réglages", icon = "settings", sub = "Salaire, code, opposition" }
	end

	local tgap = 10
	local tw = (BW - tgap) / 2
	local rows = math.ceil(#tiles / 2)
	local th = math.min(84, (BY + BH - y - (rows - 1) * tgap) / rows)

	for i, t in ipairs(tiles) do
		local col, row = (i - 1) % 2, math.floor((i - 1) / 2)
		local x, ty = BX + col * (tw + tgap), y + row * (th + tgap)

		if UI.Button("home.t." .. t.id, x, ty, tw, th, t.label, { variant = "tile", icon = t.icon, sub = t.sub, disabled = t.disabled }) then
			if t.id == "joint" then UI.JointSel = nil end
			UI.Go(t.id)
		end
	end

	if not state.own then
		hint(state.stolenLeft and ("Carte d'un tiers : encore %s aujourd'hui, compte courant seulement."):format(MRP.Money(state.stolenLeft))
			or "Carte d'un tiers : seul son compte courant est accessible.")
	end
end

 
 
 

 
local function amountForm(id, y, buttonLabel, max, onSubmit, variant)
	UI.Field(id, BX, y + 24, BW, 64, "amount", { label = "Autre montant", placeholder = "$0" })

	local amount = amountValue(id)
	local ok = amount ~= nil and (not max or amount <= max)

	local submit = function() if ok then onSubmit(amount) end end
	UI.Enter = submit

	if UI.Button(id .. ".go", BX, y + 104, BW, 58, buttonLabel, { variant = variant or "primary", disabled = not ok }) then
		submit()
	end
end

function Pages.withdraw(state)
	local acc = selected(state)
	if not acc then return end

	local max = math.min(acc.balance, state.stolenLeft or math.huge)

	title("Retrait", kindLabel(acc) .. ", solde " .. MRP.Money(acc.balance))

	local picked = quickAmounts("withdraw.q", BX, BY + 96, BW, max, MRP_Bank.QuickList())
	if picked then send({ a = "withdraw", acc = acc.id, amount = picked }) end

	amountForm("withdraw.amount", BY + 246, "Retirer", max, function(amount)
		send({ a = "withdraw", acc = acc.id, amount = amount })
	end)

	hint("Pavé de la machine ou clavier. Entrée pour valider.")
end

function Pages.deposit(state)
	local acc = selected(state)
	if not acc then return end

	local wallet = state.wallet or 0

	title("Dépôt", "En poche : " .. MRP.Money(wallet))

	local amounts = {}
	local list = MRP_Bank.QuickList()
	for i = 1, math.min(5, #list) do amounts[i] = list[i] end

	local picked = quickAmounts("deposit.q", BX, BY + 96, BW, wallet, amounts)
	if picked then send({ a = "deposit", acc = acc.id, amount = picked }) end

	 
	local bw = (BW - 24) / 3

	if UI.Button("deposit.all", BX + 2 * (bw + 12), BY + 162, bw, 56, "Tout", { font = MRP.Font.Money, disabled = wallet <= 0 }) then
		send({ a = "deposit", acc = acc.id, amount = wallet })
	end

	amountForm("deposit.amount", BY + 246, "Déposer", wallet, function(amount)
		send({ a = "deposit", acc = acc.id, amount = amount })
	end)

	UI.Text("Déposé, votre argent est à l'abri : il ne se perd pas à la mort.", MRP.Font.Small, BX, BY + 430, Ov("Soft"))

	hint("Pavé de la machine ou clavier. Entrée pour valider.")
end

 
 
 

function Pages.transfer(state)
	local acc = selected(state)
	if not acc then return end

	title("Virement", "Depuis : " .. kindLabel(acc) .. ", " .. MRP.Money(acc.balance))

	UI.Field("transfer.number", BX, BY + 110, BW, 64, "digits", { label = "Numéro de compte", placeholder = "0000 0000", max = 8 })

	local number = UI.Value("transfer.number")
	local submit = function()
		if #number == 8 then send({ a = "transfer_check", from = acc.id, number = number }) end
	end

	UI.Enter = submit

	if UI.Button("transfer.next", BX, BY + 186, BW, 56, "Continuer", { variant = "primary", disabled = #number ~= 8 }) then
		submit()
	end

	local y = BY + 268

	local function person(id, name, right, icon, onClick)
		if y > BY + BH - 70 then return end

		if UI.Button(id, BX, y, BW, 46, "", {}) then onClick() end

		UI.Icon(icon, BX + 14, y + 13, 20, Ov("Soft"))
		UI.Text(UI.Fit(name, MRP.Font.SmallStrong, BW - 220), MRP.Font.SmallStrong, BX + 44, y + 23, Ov("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		if right then
			UI.Text(right, MRP.Font.Small, BX + BW - 14, y + 23, Ov("Soft"), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end

		y = y + 52
	end

	local recent = state.recent or {}

	if #recent > 0 then
		label("Récents", y)
		y = y + 24

		for i, r in ipairs(recent) do
			person("transfer.r" .. i, r.name or "?", MRP_Bank.FormatNumber(r.number), "clock", function()
				send({ a = "transfer_check", from = acc.id, number = r.number })
			end)
		end

		y = y + 8
	end

	 
	 
	local me = LocalPlayer()
	local near = {}

	for _, p in player.Iterator() do
		if p ~= me and not p:IsBot() and p:GetPos():DistToSqr(me:GetPos()) <= MRP_Bank.Reach.Nearby ^ 2 then
			near[#near + 1] = p
		end
	end

	if #near > 0 and y < BY + BH - 110 then
		label("À proximité", y)
		y = y + 24

		for _, p in ipairs(near) do
			person("transfer.p" .. p:EntIndex(), p:Nick(), nil, "user", function()
				send({ a = "transfer_check", from = acc.id, ply = p:EntIndex() })
			end)
		end
	end

	hint("Le numéro figure sur la carte et l'accueil du destinataire.")
end

function Pages.transfer_amount(state)
	local acc = selected(state)
	local t = UI.Transfer

	if not acc or not t then return UI.Go("transfer") end

	title("Vers " .. (t.name or "?"), "Compte " .. MRP_Bank.FormatNumber(t.number))

	UI.Field("transfer_amount.amount", BX, BY + 110, BW, 64, "amount", { label = "Montant", placeholder = "$0" })
	UI.Field("transfer_amount.memo", BX, BY + 210, BW, 56, "text", { label = "Motif (facultatif)",
		placeholder = "Loyer, remboursement...", max = MRP_Bank.Limits.MemoMax, font = MRP.Font.Body })

	local amount = amountValue("transfer_amount.amount")
	local fee = 0

	if amount and not t.free and state.fee then
		fee = math.floor(amount * state.fee.pct / 100)
		if state.fee.cap > 0 then fee = math.min(fee, state.fee.cap) end
	end

	local y = BY + 292

	infoRow(BX, y, BW, 44, "Montant", MRP.Money(amount or 0))
	infoRow(BX, y + 50, BW, 44, t.free and "Frais (entre vos comptes)" or ("Frais (%s %%)"):format(tostring(state.fee and state.fee.pct or 0)), MRP.Money(fee))

	UI.Rect(BX, y + 100, BW, 52, MRP.Radius.SM, Ov("Bg"))
	UI.Text("Débité", MRP.Font.BodyStrong, BX + 18, y + 126, Ov("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	UI.Text(MRP.Money((amount or 0) + fee), MRP.Font.Title, BX + BW - 18, y + 126, Ov("Text"), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

	local ok = amount and amount + fee <= acc.balance

	local submit = function()
		if ok then
			send({ a = "transfer", from = acc.id, number = t.number, amount = amount, memo = UI.Value("transfer_amount.memo") })
		end
	end

	UI.Enter = submit

	if UI.Button("transfer_amount.go", BX, y + 172, BW, 58, "Confirmer le virement", { variant = "primary", disabled = not ok }) then
		submit()
	end

	if amount and not ok then
		UI.Text("Solde insuffisant.", MRP.Font.Small, BX, y + 244, MRP.Color.Danger)
	end
end

 
 
 

local FILTERS = { { "all", "Tout" }, { "in", "Entrées" }, { "out", "Sorties" } }

local function requestHistory(acc)
	MRP_Bank.HistoryPage = nil
	MRP_Bank.Send({ a = "history", acc = acc.id, page = UI.HistPage, filter = UI.Filter })
	UI.HistWant = acc.id .. ":" .. UI.HistPage .. ":" .. UI.Filter
end

function Pages.history(state)
	local acc = selected(state)
	if not acc then return end

	local want = acc.id .. ":" .. UI.HistPage .. ":" .. UI.Filter

	if UI.HistWant ~= want then requestHistory(acc) end

	title("Historique", kindLabel(acc) .. ", " .. MRP.Money(acc.balance))

	local fw = (BW - 16) / 3

	for i, f in ipairs(FILTERS) do
		if UI.Button("history.f" .. f[1], BX + (i - 1) * (fw + 8), BY + 78, fw, 40, f[2], { selected = UI.Filter == f[1], font = MRP.Font.SmallStrong }) then
			UI.Filter = f[1]
			UI.HistPage = 1
		end
	end

	local page = MRP_Bank.HistoryPage
	local y = BY + 130

	if not page or page.acc ~= acc.id then
		UI.Text("Chargement...", MRP.Font.Body, W / 2, BY + 260, Ov("Soft"), TEXT_ALIGN_CENTER)
		return
	end

	if #page.rows == 0 then
		UI.Icon("clock", W / 2 - 20, BY + 220, 40, Ov("Muted"))
		UI.Text("Aucun mouvement.", MRP.Font.Body, W / 2, BY + 280, Ov("Soft"), TEXT_ALIGN_CENTER)
	end

	for _, row in ipairs(page.rows) do
		local pos = row.amount > 0

		UI.Rect(BX, y, BW, 42, MRP.Radius.SM, Ov("Bg"))
		UI.Rect(BX, y, 4, 42, MRP.Radius.XS, pos and MRP.Color.Money or MRP.Color.Debt)

		local detail = row.other ~= "" and row.other or row.memo
		if row.memo ~= "" and row.other ~= "" then detail = row.other .. " : " .. row.memo end
		if detail == "" then detail = row.who end

		UI.Text((MRP_Bank.TxLabel[row.kind] or row.kind) .. "  " .. os.date("%d/%m %H:%M", row.at),
			MRP.Font.SmallStrong, BX + 14, y + 4, Ov("Text"))
		UI.Text(UI.Fit(detail, MRP.Font.Caption, BW - 200), MRP.Font.Caption, BX + 14, y + 22, Ov("Soft"))
		UI.Text((pos and "+" or "") .. MRP.Money(row.amount), MRP.Font.SmallStrong, BX + BW - 14, y + 13,
			pos and MRP.Color.Money or Ov("Text"), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		UI.Text(MRP.Money(row.balance), MRP.Font.Caption, BX + BW - 14, y + 31, Ov("Muted"), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

		y = y + 46
	end

	 
	local py = BY + BH - 40

	UI.Text(("%d / %d"):format(page.page, page.pages), MRP.Font.Small, W / 2, py + 20, Ov("Soft"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	if UI.Button("history.prev", BX, py, 150, 40, "Précédente", { disabled = page.page <= 1, font = MRP.Font.SmallStrong }) then
		UI.HistPage = math.max(1, UI.HistPage - 1)
	end

	if UI.Button("history.next", BX + BW - 150, py, 150, 40, "Suivante", { disabled = page.page >= page.pages, font = MRP.Font.SmallStrong }) then
		UI.HistPage = UI.HistPage + 1
	end
end

 
 
 

local function ofKind(state, kind)
	for _, a in ipairs(accounts(state)) do
		if a.kind == kind then return a end
	end
end

 
local function inlineAmount(id, y, labelText, buttonLabel, max, onSubmit, variant)
	UI.Field(id, BX, y, BW - 176, 58, "amount", { label = labelText, placeholder = "$0" })

	local amount = amountValue(id)

	if UI.Button(id .. ".go", BX + BW - 164, y, 164, 58, buttonLabel, {
		variant = variant, disabled = not amount or (max ~= nil and amount > max) }) then
		onSubmit(amount)
	end
end

function Pages.savings(state)
	local sav, cur = ofKind(state, Kind.SAVINGS), ofKind(state, Kind.PERSONAL)
	if not sav or not cur then return UI.Go("home") end

	local cfg = state.savings or {}

	title("Livret d'épargne", ("%s %% par heure de jeu, retrait en %s"):format(tostring(cfg.rate or 0), MRP.FormatDuration(cfg.delay or 0)))

	balanceCard(sav, BX, BY + 84, BW, 120)

	inlineAmount("savings.in", BY + 244, "Placer depuis le compte courant", "Placer", cur.balance, function(amount)
		send({ a = "savings_in", amount = amount })
	end, "primary")

	local y = BY + 344

	if (sav.pend or 0) > 0 then
		UI.Rect(BX, y, BW, 84, MRP.Radius.LG, Ov("Bg"))
		UI.Icon("clock", BX + 18, y + 18, 24, MRP.Color.Warning)
		UI.Text(("Retrait de %s en cours"):format(MRP.Money(sav.pend)), MRP.Font.BodyStrong, BX + 54, y + 16, Ov("Text"))

		local left = math.max(0, (sav.due or 0) - (RealTime() - (UI.StateAt or RealTime())))

		UI.Text("Arrivée dans " .. MRP.FormatDuration(math.ceil(left)), MRP.Font.Small, BX + 54, y + 46, Ov("Soft"))

		if UI.Button("savings.cancel", BX + BW - 136, y + 20, 120, 44, "Annuler", { font = MRP.Font.SmallStrong }) then
			send({ a = "savings_cancel" })
		end
	else
		inlineAmount("savings.out", y + 24, "Retirer vers le compte courant", "Demander", sav.balance, function(amount)
			send({ a = "savings_out", amount = amount })
		end)
	end

	UI.Text("Compte courant : " .. MRP.Money(cur.balance), MRP.Font.Small, BX, BY + 470, Ov("Soft"))

	if (cfg.cap or 0) > 0 then
		UI.Text("Rémunéré jusqu'à " .. MRP.Money(cfg.cap) .. ".", MRP.Font.Small, BX, BY + 496, Ov("Soft"))
	end

	hint("Les intérêts ne courent que pendant que vous jouez.")
end

 
 
 

function Pages.joint(state)
	title("Comptes communs", "Un compte partagé, des droits par membre.")

	local owned, y = 0, BY + 84

	for _, a in ipairs(accounts(state)) do
		if a.kind == Kind.JOINT then
			if a.owner then owned = owned + 1 end

			if y < BY + 330 then
				if UI.Button("joint.a" .. a.id, BX, y, BW, 60, "", {}) then
					UI.JointSel = a.id
					UI.Go("joint_manage")
				end

				UI.Icon("users", BX + 16, y + 19, 22, MRP.Color.Accent)
				UI.Text(UI.Fit(a.name, MRP.Font.BodyStrong, BW - 240), MRP.Font.BodyStrong, BX + 50, y + 10, Ov("Text"))
				UI.Text((a.owner and "Titulaire  " or "Membre  ") .. MRP.StreamerHide(MRP_Bank.FormatNumber(a.number)), MRP.Font.Caption, BX + 50, y + 34, Ov("Soft"))
				UI.Text(MRP.Money(a.balance), MRP.Font.BodyStrong, BX + BW - 16, y + 30, Ov("Text"), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

				y = y + 68
			end
		end
	end

	if y == BY + 84 then
		UI.Text("Vous n'êtes membre d'aucun compte commun.", MRP.Font.Body, BX, y + 10, Ov("Soft"))
	end

	 
	local fy = BY + 380

	label("Ouvrir un compte", fy)
	UI.Field("joint.name", BX, fy + 24, BW, 56, "text", { placeholder = "Nom du compte", max = MRP_Bank.Limits.NameMax, font = MRP.Font.Body })

	local name = string.Trim(UI.Value("joint.name"))
	local can = owned < (state.jointMax or 3) and (utf8.len(name) or 0) >= MRP_Bank.Limits.NameMin
	local submit = function() if can then send({ a = "joint_create", name = name }) end end

	UI.Enter = submit

	if UI.Button("joint.create", BX, fy + 94, BW, 54, "Ouvrir", { variant = "primary", disabled = not can }) then submit() end

	hint(("%d / %d comptes ouverts à votre nom."):format(owned, state.jointMax or 3))
end

local RIGHTS = MRP_Bank.RightList

function Pages.joint_manage(state)
	local acc = accountById(state, UI.JointSel)
	if not acc then return UI.Go("joint") end

	local manage = MRP_Bank.HasRight(acc.rights, "MANAGE")

	title(acc.name, ("%s : %s"):format(MRP.StreamerHide(MRP_Bank.FormatNumber(acc.number)), MRP.Money(acc.balance)))

	local y = BY + 80
	local nameW = 160

	for _, m in ipairs(acc.members or {}) do
		if y > BY + 330 then break end

		UI.Rect(BX, y, BW, 50, MRP.Radius.SM, Ov("Bg"))

		 
		if manage and not m.owner and UI.Pressed(BX, y, nameW, 50) then
			send({ a = "joint_rights", acc = acc.id, member = m.key, rights = m.rights, daily = amountValue("joint_manage.daily") or 0 })
		end

		UI.Text(UI.Fit(m.name, MRP.Font.SmallStrong, nameW - 20), MRP.Font.SmallStrong, BX + 12, y + 8, Ov("Text"))

		if m.owner then
			UI.Text("Titulaire", MRP.Font.Caption, BX + 12, y + 28, MRP.Color.Accent)
		else
			UI.Text(m.daily > 0 and (MRP.Compact and MRP.Compact(m.daily) or MRP.Money(m.daily)) .. " / 24 h" or "Sans sortie",
				MRP.Font.Caption, BX + 12, y + 28, Ov("Muted"))

			for i, r in ipairs(RIGHTS) do
				local on = MRP_Bank.HasRight(m.rights, r.key)
				local bx = BX + nameW + (i - 1) * 88

				if UI.Button("jm." .. m.key .. r.key, bx, y + 9, 82, 32, r.label, {
					selected = on, disabled = not manage, font = MRP.Font.Caption, radius = MRP.Radius.Pill }) then
					send({ a = "joint_rights", acc = acc.id, member = m.key, rights = bit.bxor(m.rights, MRP_Bank.Right[r.key]), daily = m.daily })
				end
			end

			if manage then
				if UI.Button("jm.kick" .. m.key, BX + BW - 44, y + 9, 34, 32, "", { radius = MRP.Radius.SM }) then
					send({ a = "joint_kick", acc = acc.id, member = m.key })
				end

				UI.Icon("close", BX + BW - 37, y + 15, 20, MRP.Color.Danger)
			end
		end

		y = y + 56
	end

	if manage then
		local fy = BY + 350

		UI.Field("joint_manage.invite", BX, fy + 24, BW - 176, 54, "digits", { label = "Ajouter (n° de compte courant)", placeholder = "0000 0000", max = 8 })

		local number = UI.Value("joint_manage.invite")

		if UI.Button("joint_manage.add", BX + BW - 164, fy + 24, 164, 54, "Ajouter", { disabled = #number ~= 8 }) then
			send({ a = "joint_invite", acc = acc.id, number = number })
		end

		UI.Field("joint_manage.daily", BX, fy + 112, 260, 50, "amount", { label = "Plafond 24 h", placeholder = "$0", font = MRP.Font.BodyLarge })
		UI.Text("Puis cliquez le nom d'un membre", MRP.Font.Caption, BX + 276, fy + 130, Ov("Muted"))
		UI.Text("pour le lui appliquer.", MRP.Font.Caption, BX + 276, fy + 148, Ov("Muted"))
	end

	local by = BY + BH - 52

	if acc.owner then
		if UI.Button("joint_manage.close", BX, by, BW, 48, UI.ConfirmClose == acc.id and "Confirmer la clôture" or "Clôturer le compte", {
			variant = "danger", font = MRP.Font.SmallStrong }) then
			if UI.ConfirmClose == acc.id then
				send({ a = "joint_close", acc = acc.id })
				UI.ConfirmClose = nil
			else
				UI.ConfirmClose = acc.id
				toast(false, "Le solde reviendra sur votre compte courant.")
			end
		end
	elseif UI.Button("joint_manage.leave", BX, by, BW, 48, "Quitter le compte", { variant = "danger", font = MRP.Font.SmallStrong }) then
		send({ a = "joint_leave", acc = acc.id })
	end
end

 
 
 

function Pages.gang(state)
	local g = state.gang
	if not g then return UI.Go("home") end

	title(g.name, "Coffre : " .. MRP.Money(g.vault))

	UI.Field("gang.amount", BX, BY + 110, BW, 64, "amount", { label = "Montant", placeholder = "$0" })

	local amount = amountValue("gang.amount")
	local cur = ofKind(state, Kind.PERSONAL)
	local allow = g.allowance
	local bw = (BW - 12) / 2

	label("Verser au coffre", BY + 196)

	if UI.Button("gang.in.cash", BX, BY + 220, bw, 54, "Depuis la poche", { icon = "wallet", disabled = not amount or amount > (state.wallet or 0) }) then
		send({ a = "gang", dir = "put", from = "cash", amount = amount })
	end

	if UI.Button("gang.in.bank", BX + bw + 12, BY + 220, bw, 54, "Depuis le compte", { icon = "bank", disabled = not amount or not cur or amount > cur.balance }) then
		send({ a = "gang", dir = "put", from = "bank", amount = amount })
	end

	label("Retirer du coffre", BY + 300)

	local canTake = allow ~= 0 and amount and amount <= g.vault and (allow < 0 or amount <= allow)

	if UI.Button("gang.out.cash", BX, BY + 324, bw, 54, "Vers la poche", { icon = "wallet", disabled = not canTake }) then
		send({ a = "gang", dir = "take", to = "cash", amount = amount })
	end

	if UI.Button("gang.out.bank", BX + bw + 12, BY + 324, bw, 54, "Vers le compte", { icon = "bank", disabled = not canTake }) then
		send({ a = "gang", dir = "take", to = "bank", amount = amount })
	end

	UI.Text(allow < 0 and "Votre rang retire sans plafond."
		or allow == 0 and "Votre rang ne permet pas de retirer."
		or ("Vous pouvez encore retirer %s aujourd'hui."):format(MRP.Money(allow)),
		MRP.Font.Small, BX, BY + 396, Ov("Soft"))

	hint("Les retraits sont annoncés à toute l'organisation.")
end

 
 
 

function Pages.loan(state)
	local loan = state.loan
	if not loan then return UI.Go("home") end

	local cur = ofKind(state, Kind.PERSONAL)

	title("Prêt", loan.banker ~= "" and ("Signé avec " .. loan.banker) or nil)

	local y = BY + 84

	infoRow(BX, y, BW, 46, "Reste à rembourser", MRP.Money(loan.remaining))
	infoRow(BX, y + 52, BW, 46, "Échéance", MRP.Money(loan.installment))

	local left = math.max(0, (loan.next or 0) - (RealTime() - (UI.StateAt or RealTime())))
	infoRow(BX, y + 104, BW, 46, "Prochaine échéance", MRP.FormatDuration(math.ceil(left)))

	if loan.late > 0 then
		infoRow(BX, y + 156, BW, 46, "En retard", MRP.Money(loan.late), MRP.Color.Danger)
	end

	inlineAmount("loan.pay", BY + 300, "Rembourser maintenant", "Rembourser", cur and cur.balance or 0, function(amount)
		send({ a = "loan_pay", amount = amount })
	end, "primary")

	hint("Les échéances sont prélevées seules. Un retard est repris sur vos salaires.")
end

 
 
 

function Pages.settings(state)
	title("Réglages", "Votre carte et votre salaire.")

	local bw = (BW - 12) / 2

	label("Salaire", BY + 84)

	if UI.Button("settings.cash", BX, BY + 108, bw, 52, "En liquide", { selected = not state.salary, icon = "wallet" }) and state.salary then
		send({ a = "salary", bank = false })
	end

	if UI.Button("settings.bank", BX + bw + 12, BY + 108, bw, 52, "Sur le compte", { selected = state.salary, icon = "bank" }) and not state.salary then
		send({ a = "salary", bank = true })
	end

	label("Changer de code", BY + 190)

	 
	UI.Field("settings.new", BX, BY + 214, bw, 58, "pin")
	UI.Field("settings.confirm", BX + bw + 12, BY + 214, bw, 58, "pin")
	UI.Text("Nouveau code", MRP.Font.Caption, BX + bw / 2, BY + 280, Ov("Muted"), TEXT_ALIGN_CENTER)
	UI.Text("Encore une fois", MRP.Font.Caption, BX + bw * 1.5 + 12, BY + 280, Ov("Muted"), TEXT_ALIGN_CENTER)

	local new, confirm = UI.Value("settings.new"), UI.Value("settings.confirm")
	local len = MRP_Bank.Limits.PinLength

	if UI.Button("settings.pin", BX, BY + 308, BW, 50, "Changer mon code", {
		variant = "primary", disabled = #new ~= len or #confirm ~= len, font = MRP.Font.SmallStrong }) then
		if new ~= confirm then
			toast(false, "Les deux codes ne correspondent pas.")
			MRP.Play("Warning")
		else
			send({ a = "pin_change", new = new, confirm = confirm })
		end

		UI.SetValue("settings.new", "")
		UI.SetValue("settings.confirm", "")
	end

	local oy = BY + 386

	UI.Rect(BX, oy, BW, 170, MRP.Radius.LG, Ov("Bg"))
	UI.Icon("shield", BX + 20, oy + 18, 26, MRP.Color.Danger)
	UI.Text("Faire opposition", MRP.Font.Title, BX + 58, oy + 20, Ov("Text"))

	local lines = MRP.WrapText("Carte perdue ou volée : toutes vos cartes en circulation sont refusées, et une nouvelle vous est remise.",
		MRP.Font.Small, (BW - 40) * UI.K())

	for i, line in ipairs(lines) do
		UI.Text(line, MRP.Font.Small, BX + 20, oy + 56 + (i - 1) * 22, Ov("Soft"))
	end

	if UI.Button("settings.oppose", BX + 20, oy + 110, BW - 40, 44, UI.ConfirmOppose and "Confirmer l'opposition" or "Faire opposition", {
		variant = "danger", font = MRP.Font.SmallStrong }) then
		if UI.ConfirmOppose then
			send({ a = "oppose" })
			UI.ConfirmOppose = nil
		else
			UI.ConfirmOppose = true
		end
	end
end

 
 
 

function Pages.hack(state)
	local h = state.hack
	if not h then return end

	local red = MRP.Color.Danger

	UI.Text("DÉCHIFFREMENT", MRP.Font.Label, W / 2, BY + 10, red, TEXT_ALIGN_CENTER)
	UI.Text(("Manche %d / %d"):format(h.round or 1, h.rounds or 3), MRP.Font.H1, W / 2, BY + 40, Ov("Text"), TEXT_ALIGN_CENTER)

	for i = 1, h.maxErrors or 3 do
		UI.Circle(W / 2 - 30 + (i - 1) * 30, BY + 112, 8, i <= (h.errors or 0) and red or Ov("Track"))
	end

	if h.seq then
		local digits = MRP.Chars(h.seq)
		local elapsed = (h.len * 0.75 + 0.6) - math.max(0, (h.showLeft or 0) - (RealTime() - (UI.StateAt or RealTime())))
		local shown = math.Clamp(math.floor(elapsed / 0.75) + 1, 1, #digits)
		local gap = math.min(86, (BW - 20) / #digits)
		local x0 = W / 2 - (#digits - 1) * gap / 2

		for i, d in ipairs(digits) do
			local lit = i <= shown

			UI.Rect(x0 + (i - 1) * gap - 34, BY + 170, 68, 96, MRP.Radius.MD, lit and MRP.Alpha(red, 60) or Ov("Bg"))

			if lit then UI.Text(d, MRP.Font.Display, x0 + (i - 1) * gap, BY + 218, Ov("Text"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
		end

		UI.Text("Mémorisez la suite.", MRP.Font.Body, W / 2, BY + 300, Ov("Soft"), TEXT_ALIGN_CENTER)
		UI.Focus = nil
	else
		UI.Field("hack.code", W / 2 - 220, BY + 180, 440, 80, "digits", { max = h.len, placeholder = "Retapez la suite", font = MRP.Font.Display })
		UI.FocusField("hack.code")

		local code = UI.Value("hack.code")

		if #code >= (h.len or 99) then
			UI.SetValue("hack.code", "")
			send({ a = "hack_code", code = code })
		end

		local left = math.max(0, (h.timeLeft or 0) - (RealTime() - (UI.StateAt or RealTime())))

		UI.Text(("%d s"):format(math.ceil(left)), MRP.Font.H2, W / 2, BY + 300, left < 6 and red or Ov("Soft"), TEXT_ALIGN_CENTER)
	end

	hint("Restez près de la machine. La police arrive.")
end

 
 
 

local BACK = {
	withdraw = "home", deposit = "home", transfer = "home", transfer_amount = "transfer",
	history = "home", savings = "home", joint = "home", joint_manage = "joint",
	gang = "home", settings = "home", loan = "home",
}

 
function UI.DrawSession(state)
	UI.Enter = nil

	UI.Rect(0, 0, W, H, 0, Ov("Bg"))

	 
	 
	 
	local K = UI.K()
	local logo = MRP.LogoSize.Min

	MRP.Logo.DrawMark(24 * K, (36 - logo / 2) * K, logo * K, nil, MRP.IsDark())
	UI.Text("Banque", MRP.Font.Title, 24 + logo + 12, 36, Ov("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	if state.card and state.stage ~= "hack" then
		local who = (state.own and "" or "Carte de ") .. state.card
		UI.Text(UI.Fit(who, MRP.Font.SmallStrong, 360), MRP.Font.SmallStrong, W - 24, 36, Ov("Soft"), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	UI.Rect(24, 72, W - 48, 1, 0, Ov("Border"))

	 
	if state.stage == "main" and not Pages[UI.Page] then UI.Go("home") end

	local page = Pages[UI.Page] and UI.Page or "home"
	local ok, err = pcall(Pages[page], state)

	if not ok then
		UI.Text("Erreur d'affichage", MRP.Font.Body, W / 2, H / 2, MRP.Color.Danger, TEXT_ALIGN_CENTER)
		ErrorNoHalt("[mrp_bank] page " .. page .. " : " .. tostring(err) .. "\n")
	end

	 
	UI.Rect(24, H - 84, W - 48, 1, 0, Ov("Border"))

	if state.stage ~= "hack" then
		if UI.Button("foot.end", W - 24 - 160, H - 68, 160, 48, "Terminer", { icon = "logout", font = MRP.Font.SmallStrong }) then
			MRP_Bank.Send({ a = "close" })
		end
	end

	if BACK[page] and state.stage == "main" then
		if UI.Button("foot.back", 24, H - 68, 150, 48, "Retour", { icon = "chevronleft", font = MRP.Font.SmallStrong }) then
			UI.Go(BACK[page])
		end
	else
		UI.Text("Échap pour quitter", MRP.Font.Caption, 24, H - 44, Ov("Muted"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	 
	if UI.Busy > RealTime() then
		local a = (RealTime() * 360) % 360

		 
		UI.Rect(0, 0, W, H, 0, MRP.Alpha(Ov("Bg"), 190))
		UI.Arc(W / 2, H / 2, 28, 5, a, a + 250, MRP.Color.Primary)
	end

	 
	local t = UI.Toast

	if t then
		local age = RealTime() - t.t
		local life = 4 + #t.msg / 30

		if age > life then
			UI.Toast = nil
		else
			local alpha = math.Clamp(math.min(age * 6, (life - age) * 3), 0, 1)
			local lines = MRP.WrapText(t.msg, MRP.Font.BodyStrong, (W - 120) * K)
			local th = 20 + #lines * 24
			 
			 
			local col = t.ok and MRP.Color.Success or MRP.Color.Danger
			local soft = t.ok and MRP.Color.SuccessSoft or MRP.Color.DangerSoft
			local ink = MRP.Alpha(col, 255 * alpha)

			UI.Rect(24, 84, W - 48, th, MRP.Radius.LG, MRP.Alpha(Ov("Raise"), 255 * alpha))
			UI.Rect(24, 84, W - 48, th, MRP.Radius.LG, MRP.Alpha(soft, soft.a * alpha))
			UI.Icon(t.ok and "check" or "warning", 40, 84 + th / 2 - 12, 24, ink)

			for i, line in ipairs(lines) do
				UI.Text(line, MRP.Font.BodyStrong, 76, 84 + 10 + (i - 1) * 24, ink)
			end
		end
	end

	 
	UI.Click = false
end

