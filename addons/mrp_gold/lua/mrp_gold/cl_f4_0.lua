-- oink.industries
-- lua source: addons/mrp_gold/lua/mrp_gold/cl_f4.lua









MRP_Gold = MRP_Gold or {}

 
 
 
 
 
 
 
local function hauteurBloc(lignesDeNote)
	return MRP.S(MRP.Space.MD) * 2
		+ MRP.LineHeight("Label")
		+ MRP.S(MRP.Space.XS)
		+ MRP.LineHeight("MoneyLarge")
		+ MRP.LineHeight("Caption") * (lignesDeNote or 2)
end

local PANEL = {}

function PANEL:Init()
	self.Corps = vgui.Create("MRPScrollPanel", self)
	self.Corps:Dock(FILL)
	self.Corps:SetItemSpacing(MRP.Space.SM)

	self:Refaire()

	 
	 
	 
	hook.Add("MRP.Gold.Synced", self, function()
		if IsValid(self) then self:Refaire() end
	end)
end

function PANEL:Refaire()
	self.Corps:Clear()

	local etat = MRP_Gold.Mien()

	if not etat.ok then
		 
		MRP_Gold.DemanderSiVide()

		local vide = self.Corps:Add("MRPEmptyState")
		vide:Dock(TOP)
		vide:SetIcon("warning")
		vide:SetTitle("Service indisponible")
		vide:SetDescription("Le Gold ne répond pas pour le moment. Vos avoirs ne sont " ..
			"pas perdus, seulement injoignables.")

		return
	end

	local function grilleDe(colonnes)
		local g = self.Corps:Add("MRPGrid")
		g:Dock(TOP)
		g:SetColumns(colonnes)
		g:SetGap(MRP.Space.SM)

		return g
	end

	local function bloc(grille, titre, valeur, col, note, icone, lignes, plus)
		local p = grille:Add("MRPPanel")
		p:SetVariant("elevated")
		p:SetRadius(MRP.Radius.LG)
		p:SetPadding(MRP.Space.MD)
		p:SetTall(hauteurBloc(lignes or 2))

		local l = p:Add("MRPLabel")
		l:Dock(TOP)
		l:SetRole("Label")
		l:SetColor(MRP.Color.TextMuted)
		l:SetText(titre)

		local v = p:Add("MRPLabel")
		v:Dock(TOP)
		v:DockMargin(0, MRP.S(MRP.Space.XS), 0, 0)
		v:SetRole("MoneyLarge")
		 
		v:SetColor(col)
		v:SetText(valeur)

		local n = p:Add("MRPLabel")
		n:Dock(TOP)
		n:SetRole("Caption")
		n:SetColor(MRP.Color.TextMuted)
		n:SetWrap(true)
		n:SetAutoHeight(true)
		n:SetText(note)

		local base = p.Paint

		p.Paint = function(s, w, h)
			base(s, w, h)

			local t = MRP.S(22)

			MRP.Icon(icone, w - t - MRP.S(MRP.Space.MD), MRP.S(MRP.Space.MD), t,
				MRP.Color.TextMuted)
		end

		 
		 
		local b = plus and MRP_Gold.BoutonPlus and MRP_Gold.BoutonPlus(p, plus, 32)

		if b then
			local layout = p.PerformLayout

			p.PerformLayout = function(s, w, h)
				if layout then layout(s, w, h) end
				b:SetPos(w - b:GetWide() - MRP.S(22) - MRP.S(MRP.Space.MD) * 2, MRP.S(MRP.Space.MD) - MRP.S(5))
			end
		end
	end

	local function titre(texte)
		local sep = self.Corps:Add("MRPDivider")
		sep:Dock(TOP)
		sep:DockMargin(0, MRP.S(MRP.Space.MD), 0, MRP.S(MRP.Space.MD))
		sep:SetLabel(texte)
	end

	local function regle(icone, texte)
		local li = self.Corps:Add("MRPListItem")
		li:Dock(TOP)
		li:SetIcon(icone)
		li:SetLabel(texte)
		li:SetMuted(true)
	end

	local soldes = grilleDe(2)

	bloc(soldes, "Au coffre", MRP_Gold.Format(etat.coffre), MRP.Color.Text, MRP_Gold.NoteCoffre(), "lock", nil, "solde_f4")
	bloc(soldes, "Sur vous", MRP_Gold.Format(etat.poche), MRP.Color.Warning, MRP_Gold.NotePoche(), "unlock")

	 
	 
	 
	 
	 
	 
	 
	 
	titre("Où je peux perdre du Gold")

	local r = MRP_Gold.Regles()

	if r then
		local pertes = grilleDe(3)

		bloc(pertes, "Une fouille", MRP_Gold.Pourcent(r.fouilleBp), MRP.Color.Warning,
			("De ce que vous portez, %s au plus. Le coffre n'est jamais fouillé."):format(MRP_Gold.Format(r.fouilleMax)),
			"search", 3)

		bloc(pertes, "Un braquage de la banque", MRP_Gold.Pourcent(r.braqueBp), MRP.Color.Warning,
			("Du coffre, si vous êtes connecté : %s au plus, rendu si le braquage échoue."):format(MRP_Gold.Format(r.braqueMax)),
			"bank", 3)

		if r.mort > 0 then
			bloc(pertes, "Une mort infligée", MRP_Gold.Pourcent(r.mort), MRP.Color.Warning,
				"De ce que vous portez tombe au sol, et se ramasse.", "error", 3)
		else
			bloc(pertes, "La mort", "Rien", MRP.Color.Success,
				"Mourir ne vous coûte pas de Gold, quelle qu'en soit la cause.", "shield", 3)
		end
	else
		regle("search", "Une fouille prend une petite part de ce que vous portez.")
		regle("bank",   "Un braquage de la banque prend une petite part du coffre.")
	end

	regle("success", "Rien d'autre. Le coffre de l'appartement, rien ne l'atteint.")

	titre("Comment ça marche")

	regle("lock",  "Le Gold acheté arrive au coffre, à l'abri de la fouille.")
	regle("gold",  "Les gains de jeu arrivent sur vous : rentrez les déposer.")
	regle("clock", "Le Gold acheté devient échangeable après sept jours.")
end

vgui.Register("MRPGoldTab", PANEL, "EditablePanel")

hook.Add("Initialize", "mrp_gold.f4", function()
	if not MRP_F4 or not MRP_F4.AddTab then return end

	MRP_F4.AddTab({
		id    = "gold",
		label = "Or",
		icon  = "gold",
		class = "MRPGoldTab",
		order = 5,
	})
end)

