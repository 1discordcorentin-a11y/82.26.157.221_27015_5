-- oink.industries
-- lua source: addons/mrp_gang/lua/mrp_gang/cl_vault.lua














local Pages = MRP_Gang.Pages

 
local function allowanceText(me)
	if not me then return "Inconnu" end
	if me.allowance and me.allowance < 0 then return "Sans plafond" end
	if not me.allowance or me.allowance == 0 then return "Aucun retrait" end

	return MRP.Money(me.allowance)
end

 
 
 

local function balance(parent, state)
	local color = MRP_Gang.Color(state.color)
	local me = state.me or {}

	 
	 
	local card = parent:Add("MRPPanel")
	card:SetVariant("elevated")
	card:SetTall(MRP.S(120))

	card.PaintOver = function(_, w, h)
		local pad = MRP.S(MRP.Space.MD)

		MRP.Icon("bank", pad, pad, MRP.S(22), MRP.Color.TextSoft)
		draw.SimpleText(MRP.Upper("Coffre commun"), MRP.Font.Caption,
			pad + MRP.S(30), pad + MRP.S(3), MRP.Color.TextSoft)

		draw.SimpleText(MRP.Money(state.vault or 0), MRP.Font.MoneyLarge,
			pad, pad + MRP.S(32), MRP.Color.Text)

		local line = ("Vous pouvez encore retirer : %s"):format(allowanceText(me))

		draw.SimpleText(line, MRP.Font.Small, pad, h - pad - MRP.S(16),
			MRP.Color.TextMuted)

		 
		 
		MRP.Draw.RoundedBox(w - MRP.S(6) - pad, pad, MRP.S(4), h - pad * 2,
			MRP.S(2), color)
	end

	return card
end

 
 
 

local function ask(title, label, confirmLabel, onConfirm, help)
	MRP.Prompt(title, label, function(value)
		local amount = math.floor(tonumber(value) or 0)

		if amount <= 0 then return MRP.Notify("Montant invalide.", "warning") end

		onConfirm(amount)
	end, {
		numeric = true,
		min = 1,
		max = 1000000000,
		confirmLabel = confirmLabel,
		subtitle = help,
	})
end

 
 
 

function Pages.vault(parent, state)
	local scroll = vgui.Create("MRPScrollPanel", parent)
	scroll:Dock(FILL)

	local column = vgui.Create("MRPColumn", scroll)
	column:Dock(TOP)
	column:SetGap(MRP.Space.SM)

	balance(column, state)

	local me = state.me or {}
	local moves = state.vaultLog or {}

	local actions = column:Add("MRPRow")
	actions:SetGap(MRP.Space.XS)
	actions:SetAlign("left")

	local put = actions:Add("MRPButton")
	put:SetLabel("Déposer")
	put:SetIcon("money")
	put:SizeToLabel()
	put.DoClick = function()
		ask("Déposer au coffre", "Montant", "Déposer", function(amount)
			MRP_Gang.Send("vault_put", { amount = amount })
		end, "L'argent quitte vos poches pour celles de l'organisation.")
	end

	local canTake = me.allowance ~= nil and me.allowance ~= 0

	local take = actions:Add("MRPButton")
	take:SetVariant("outline")
	take:SetLabel("Retirer")
	take:SetIcon("wallet")
	take:SizeToLabel()
	take.DoClick = function()
		if not canTake then
			return MRP.Notify("Votre rang ne permet pas de retirer du coffre.", "warning")
		end

		ask("Retirer du coffre", "Montant", "Retirer", function(amount)
			MRP_Gang.Send("vault_take", { amount = amount })
		end, ("Disponible : %s, votre reste du jour : %s")
			:format(MRP.Money(state.vault or 0), allowanceText(me)))
	end

	if not canTake then
		local help = column:Add("MRPLabel")
		help:SetRole("Small")
		help:SetWrap(true)
		help:SetAutoHeight(true)
		help:SetColor(MRP.Color.TextMuted)
		help:SetText("Vous pouvez déposer, mais votre rang ne retire pas. Le plafond " ..
			"de retrait se règle rang par rang, dans l'onglet Rangs.")
	elseif me.allowance and me.allowance > 0 then
		local help = column:Add("MRPLabel")
		help:SetRole("Small")
		help:SetWrap(true)
		help:SetAutoHeight(true)
		help:SetColor(MRP.Color.TextMuted)
		help:SetText(("Votre rang autorise un retrait par tranche de 24 heures. " ..
			"Vous avez déjà pris %s sur cette tranche.")
			:format(MRP.Money(me.taken or 0)))
	end

	local title = column:Add("MRPSectionTitle")
	title:SetText("Mouvements")

	if #moves == 0 then
		local empty = column:Add("MRPEmptyState")
		empty:SetIcon("bank")
		empty:SetTitle("Coffre vide, et jamais ouvert")
		empty:SetDescription("Les dépôts et les retraits s'inscriront ici, avec le nom " ..
			"de qui les a faits.")

		return
	end

	for _, entry in ipairs(moves) do
		local deposit = entry.amount >= 0
		local row = column:Add("MRPListItem")
		row:SetIcon(deposit and "arrowdown" or "arrowup")
		row:SetLabel(("%s %s %s"):format(entry.nick,
			deposit and "dépose" or "retire", MRP.Money(math.abs(entry.amount))))
		row:SetMeta(MRP.Money(entry.balance))
		row:SetMetaColor(deposit and MRP.Color.Success or MRP.Color.Warning)
		row:SetCursor("arrow")
	end
end

