-- oink.industries
-- lua source: addons/mrp_gold/lua/mrp_gold/cl_bank.lua













MRP_Gold = MRP_Gold or {}

local ONGLET = "gold"

 
 
 

 
 
 
 
 
 
 
local function hauteurCarte(lignesDeNote)
	return MRP.S(MRP.Space.MD) * 2
		+ MRP.LineHeight("Label")
		+ MRP.S(MRP.Space.XS)
		+ MRP.LineHeight("MoneyLarge")
		+ MRP.LineHeight("Caption") * (lignesDeNote or 2)
end

local function carte(parent, titre, montant, icone, col, note, plus)
	local p = parent:Add("MRPPanel")
	p:SetVariant("elevated")
	p:SetRadius(MRP.Radius.LG)
	p:SetPadding(MRP.Space.MD)
	p:SetTall(hauteurCarte(2))

	local haut = p:Add("MRPRow")
	haut:Dock(TOP)

	local lbl = haut:Add("MRPLabel")
	lbl:SetRole("Label")
	lbl:SetColor(MRP.Color.TextMuted)
	lbl:SetText(titre)
	lbl:SizeToContentsX()

	haut:SizeToChildren()

	local val = p:Add("MRPLabel")
	val:Dock(TOP)
	val:DockMargin(0, MRP.S(MRP.Space.XS), 0, 0)
	val:SetRole("MoneyLarge")
	 
	 
	val:SetColor(col)
	val:SetText(MRP_Gold.Format(montant))

	local sub = p:Add("MRPLabel")
	sub:Dock(TOP)
	sub:SetRole("Caption")
	sub:SetColor(MRP.Color.TextMuted)
	sub:SetWrap(true)
	sub:SetAutoHeight(true)
	sub:SetText(note)

	 
	 
	local basePaint = p.Paint

	p.Paint = function(self, w, h)
		basePaint(self, w, h)

		local t = MRP.S(22)

		MRP.Icon(icone, w - t - MRP.S(MRP.Space.MD), MRP.S(MRP.Space.MD), t,
			MRP.Color.TextMuted)
	end

	 
	local bp = plus and MRP_Gold.BoutonPlus and MRP_Gold.BoutonPlus(p, plus, 32)

	if bp then
		local layout = p.PerformLayout

		p.PerformLayout = function(self, w, h)
			if layout then layout(self, w, h) end
			bp:SetPos(w - bp:GetWide() - MRP.S(22) - MRP.S(MRP.Space.MD) * 2, MRP.S(MRP.Space.MD) - MRP.S(5))
		end
	end

	return p
end

 
 
 

local function construire(content)
	local etat = MRP_Gold.Mien()

	 
	 
	 
	if not etat.ok then
		 
		MRP_Gold.DemanderSiVide()

		local vide = content:Add("MRPEmptyState")
		vide:Dock(TOP)
		vide:SetIcon("warning")
		vide:SetTitle("Service indisponible")
		vide:SetDescription("Le coffre d'or ne répond pas. Vos avoirs ne sont pas perdus : " ..
			"ils sont simplement injoignables. Réessayez dans un instant.")

		return
	end

	local grille = content:Add("MRPGrid")
	grille:Dock(TOP)
	grille:SetColumns(2)
	grille:SetGap(MRP.Space.SM)

	carte(grille, "Au coffre", etat.coffre, "lock", MRP.Color.Text,
		MRP_Gold.NoteCoffre(), "solde_banque")

	carte(grille, "Sur vous", etat.poche, "unlock", MRP.Color.Warning,
		MRP_Gold.NotePoche())

	local sep = content:Add("MRPDivider")
	sep:Dock(TOP)
	sep:DockMargin(0, MRP.S(MRP.Space.MD), 0, MRP.S(MRP.Space.MD))
	sep:SetLabel("Déplacer")

	 
	local ligne = content:Add("MRPPanel")
	ligne:SetVariant("ghost")
	ligne:SetPadding(0)
	ligne:Dock(TOP)
	ligne:SetTall(MRP.S(54))

	local deposer = ligne:Add("MRPButton")
	deposer:Dock(RIGHT)
	deposer:DockMargin(MRP.S(MRP.Space.XS), 0, 0, 0)
	deposer:SetWide(MRP.S(150))
	deposer:SetVariant("primary")
	deposer:SetIcon("lock")
	deposer:SetLabel("Déposer")

	local retirer = ligne:Add("MRPButton")
	retirer:Dock(RIGHT)
	retirer:DockMargin(MRP.S(MRP.Space.XS), 0, 0, 0)
	retirer:SetWide(MRP.S(150))
	retirer:SetVariant("outline")
	retirer:SetIcon("unlock")
	retirer:SetLabel("Retirer")

	local champ = ligne:Add("MRPTextEntry")
	champ:Dock(FILL)
	champ:SetIcon("gold")
	champ:SetSuffix("G")
	champ:SetPlaceholder("0,0000")

	local function envoyer(versCoffre)
		local ug = MRP_Gold.Parse(champ:GetValue())

		if not ug then
			return MRP.Notify("Montant illisible. Exemple : 1,25", "warning")
		end

		 
		 
		 
		local dispo = versCoffre and MRP_Gold.Mien().poche or MRP_Gold.Mien().coffre

		if ug > dispo then
			return MRP.Notify(("Vous n'avez que %s de ce côté."):format(
				MRP_Gold.Format(dispo)), "warning")
		end

		champ:SetValue("")

		if versCoffre then
			MRP_Gold.DemanderDepot(ug)
		else
			MRP_Gold.DemanderRetrait(ug)
		end
	end

	deposer.DoClick = function() envoyer(true) end
	retirer.DoClick = function() envoyer(false) end

	 
	 
	champ.OnEnter = function() envoyer(true) end

	 
	local tout = content:Add("MRPButton")
	tout:Dock(TOP)
	tout:DockMargin(0, MRP.S(MRP.Space.XS), 0, 0)
	tout:SetVariant("ghost")
	tout:SetIcon("check")
	tout:SetLabel("Tout mettre à l'abri")
	tout:SetEnabled(etat.poche > 0)

	tout.DoClick = function()
		MRP_Gold.DemanderDepot(MRP_Gold.Mien().poche)
	end

	local note = content:Add("MRPLabel")
	note:Dock(TOP)
	note:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)
	note:SetRole("Caption")
	note:SetColor(MRP.Color.TextMuted)
	note:SetWrap(true)
	note:SetAutoHeight(true)
	note:SetText("Le Gold acheté arrive toujours au coffre, et n'en sort que si vous " ..
		"le décidez. Ce qui est sur vous s'expose à la fouille : c'est le prix de l'avoir " ..
		"sous la main. Tout ce qu'on peut perdre est écrit dans l'onglet Or du menu ({touche:gm_showspare2}).")
end

 
 
 

 
 
 
local fenetre = nil

hook.Add("MRP.Inventory.BankTabs", "mrp_gold.onglet", function(tabs, frame)
	tabs:AddTab(ONGLET, "Or", "gold")

	fenetre = frame
end)

hook.Add("MRP.Inventory.BankTabBuild", "mrp_gold.onglet", function(tab, content)
	if tab ~= ONGLET then return end

	construire(content)
end)

 
 
 
hook.Add("MRP.Gold.Synced", "mrp_gold.onglet", function()
	if not MRP_Inventory or not MRP_Inventory.RebuildBank then return end
	if not IsValid(fenetre) or not IsValid(fenetre.Tabs) then return end
	if fenetre.Tabs:GetActiveTab() ~= ONGLET then return end

	MRP_Inventory.RebuildBank()
end)

