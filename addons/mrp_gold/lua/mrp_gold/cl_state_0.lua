-- oink.industries
-- lua source: addons/mrp_gold/lua/mrp_gold/cl_state.lua











MRP_Gold = MRP_Gold or {}

 
 
local NET = MRP_Gold.Net or {}

local etat = { ok = false, coffre = 0, poche = 0 }
local coffreOuvert = nil

local prevenu = {}

 
 
 
 
 
 
 
 
 
 
 
 
 
local function envoyer(nom, quoi)
	if not isstring(nom) then
		if not prevenu[quoi] then
			prevenu[quoi] = true

			 
			MsgC(MRP.Color.Rarity[5], "[mrp_gold] ", color_white,
				("message « %s » inconnu de ce client : reconnectez-vous\n"):format(quoi))
		end

		return false
	end

	net.Start(nom)

	return true
end

 
 
 
function MRP_Gold.Mien()
	return etat
end

 
function MRP_Gold.CoffreOuvert()
	return IsValid(coffreOuvert) and coffreOuvert or nil
end

 
 
 
 
 
 
 
 
 
 
function MRP_Gold.Demander()
	if not envoyer(NET.Demande, "Demande") then return end

	net.SendToServer()
end

 
 
local prochaine = 0

 
function MRP_Gold.DemanderSiVide()
	if etat.ok then return end
	if CurTime() < prochaine then return end

	prochaine = CurTime() + 2

	MRP_Gold.Demander()
end

 
function MRP_Gold.DemanderDepot(ug)
	if not envoyer(NET.Deposer, "Deposer") then return end

	net.WriteUInt(math.Clamp(math.floor(ug or 0), 0, 4294967295), MRP_Gold.NET_BITS)
	net.SendToServer()
end

function MRP_Gold.DemanderRetrait(ug)
	if not envoyer(NET.Retirer, "Retirer") then return end

	net.WriteUInt(math.Clamp(math.floor(ug or 0), 0, 4294967295), MRP_Gold.NET_BITS)
	net.SendToServer()
end

net.Receive(NET.Sync, function()
	etat.ok = net.ReadBool()

	if etat.ok then
		etat.coffre = net.ReadDouble()
		etat.poche  = net.ReadDouble()
	end

	 
	 
	 
	if net.ReadBool() then
		etat.regles = {
			mort       = net.ReadUInt(14),
			fouilleBp  = net.ReadUInt(14),
			fouilleMax = net.ReadDouble(),
			braqueBp   = net.ReadUInt(14),
			braqueMax  = net.ReadDouble(),
		}
	end

	hook.Run("MRP.Gold.Synced", etat)
end)

 
 
 

 
function MRP_Gold.Regles()
	return etat.regles
end

 
function MRP_Gold.Pourcent(bp)
	bp = tonumber(bp) or 0

	local texte = bp % 100 == 0 and tostring(bp / 100) or (string.format("%.2f", bp / 100):gsub("0+$", ""))

	return (texte:gsub("%.", ",")) .. " %"
end

 
function MRP_Gold.NotePoche()
	local r = etat.regles

	if r and r.mort > 0 then
		return ("Exposé. Une mort infligée par un joueur en fait tomber %s au sol."):format(MRP_Gold.Pourcent(r.mort))
	end

	if r then
		return ("Une fouille en prend %s, %s au plus. Déposez-le pour le mettre à l'abri."):format(
			MRP_Gold.Pourcent(r.fouilleBp), MRP_Gold.Format(r.fouilleMax))
	end

	return "Exposé à la fouille. Déposez-le pour le mettre à l'abri."
end

 
function MRP_Gold.NoteCoffre()
	return "À l'abri de la fouille. Seul un braquage de la banque en prend une petite part, rendue s'il échoue."
end

net.Receive(NET.BankOpen, function()
	coffreOuvert = net.ReadEntity()

	hook.Run("MRP.Gold.BankOpened", coffreOuvert)
end)

net.Receive(NET.BankClose, function()
	coffreOuvert = nil

	hook.Run("MRP.Gold.BankClosed")
end)

 
 
 
timer.Simple(1, function() MRP_Gold.Demander() end)

 
 
 
 
 
 
local ETATS = { paye = "en attente", livre = "livré", rembourse = "remboursé" }

net.Receive(NET.AchatsListe, function()
	local n = net.ReadUInt(16)
	local json = n > 0 and util.Decompress(net.ReadData(n)) or nil
	local t = json and util.JSONToTable(json)

	if not istable(t) or not istable(t.lignes) then return end

	MsgC(MRP.Color.Accent, "\n[Gold] ", MRP.Color.Text, tostring(t.titre or "Registre"), "\n")

	for _, r in ipairs(t.lignes) do
		if t.genre == "ventes" then
			print(("  %s  %-40s %-16s x%-4d %s"):format(os.date("!%d/%m", (tonumber(r.jour) or 0) * 86400),
				tostring(r.libelle or r.article or ""), tostring(r.vendeur or ""), tonumber(r.n) or 0, MRP_Gold.Format(r.total)))
		else
			print(("  n° %-6s %s  %-11s %-40s %-16s %s  %s"):format(tostring(r.id), os.date("%d/%m %H:%M", tonumber(r.achat_ts) or 0),
				ETATS[r.etat] or tostring(r.etat), tostring(r.libelle or r.article or ""), tostring(r.vendeur or ""),
				MRP_Gold.Format(r.prix), tostring(r.nom or r.steamid or "")))
		end
	end

	MRP.Notify(("%s : %d ligne(s), dans votre console (touche ²)."):format(tostring(t.titre or "Registre"), #t.lignes), "info")
end)

 
 
 
 
 
 
 
 
 

 
function MRP_Gold.PeutObtenir()
	 
	return isfunction(MRP_Gold.ObtenirURL) and MRP_Gold.ObtenirURL() ~= nil
end

 
 
function MRP_Gold.ManqueLocal(prix, coffreSeul)
	if not etat.ok then return nil end

	prix = tonumber(prix) or 0
	local dispo = coffreSeul and (etat.coffre or 0) or math.max(etat.coffre or 0, etat.poche or 0)

	return math.max(0, prix - dispo)
end












local attente

function MRP_Gold.Obtenir(origine, manque, opts)
	opts = opts or {}

	if not MRP_Gold.PeutObtenir() then return false end

	local page = MRP_Gold.ObtenirURL()
	local direct = isfunction(MRP_Gold.LienDirect) and MRP_Gold.LienDirect()
	local conseil, pack

	if manque and manque > 0 and MRP_Gold.ConseilPack then conseil, pack = MRP_Gold.ConseilPack(manque) end

	local ug = tonumber(opts.ug) or (pack and pack.ug) or 0

	if ug <= 0 and direct and not opts.sansChoix and MRP_Gold.ChoisirPack then
		return MRP_Gold.ChoisirPack(origine)
	end

	if MRP_Gold.Origines and MRP_Gold.Origines[origine] and envoyer("mrp_gold.Obtenir", "Obtenir") then
		MRP.Net.WriteString(origine, 24)
		net.WriteDouble(direct and ug or 0)
		net.SendToServer()
	end

	MRP.Play("Click")

	if direct and ug > 0 then
		attente = { page = page, fin = RealTime() + 6 }

		MRP.Notify({ title = "Obtenir du Gold", icon = "gold", kind = "brand", life = 5,
			text = ("Le paiement du pack de %s s'ouvre, déjà à votre nom."):format(MRP_Gold.FormatCourt(ug)) })

		timer.Create("mrp_gold.lien", 6, 1, function()
			if attente then local pg = attente.page attente = nil gui.OpenURL(pg) end
		end)

		return true
	end

	if conseil and not opts.silence then
		MRP.Notify({ title = "Obtenir du Gold", icon = "gold", kind = "brand", life = 12,
			text = ("Il vous manque %s. %s Le Gold arrive au coffre en quelques minutes."):format(MRP_Gold.Format(manque), conseil) })
	end

	gui.OpenURL(page)

	return true
end

net.Receive("mrp_gold.Lien", function()
	local url = MRP.Net.ReadString(250)

	if not attente then return end

	local page = attente.page
	attente = nil
	timer.Remove("mrp_gold.lien")

	gui.OpenURL(isstring(url) and url:match("^https://") and url or page)
end)

 
 
 
 
function MRP_Gold.ChoisirPack(origine)
	local packs = MRP_Gold.Packs and MRP_Gold.Packs() or {}

	if #packs == 0 then return MRP_Gold.Obtenir(origine, nil, { sansChoix = true }) end

	local base = packs[1].euros / (packs[1].ug / MRP_Gold.UG)
	local choix = {}

	for _, p in ipairs(packs) do
		local plein = p.ug / MRP_Gold.UG * base
		local gagne = math.floor(plein - p.euros + 0.5)
		local label = ("%s pour %s"):format(MRP_Gold.FormatCourt(p.ug), MRP_Gold.Euros(p.euros))

		if gagne >= 1 then label = label .. (", %s d'économie"):format(MRP_Gold.Euros(gagne)) end

		choix[#choix + 1] = { label = label, icon = "gold", data = p.ug }
	end

	choix[#choix + 1] = { label = "Voir toute la boutique", icon = "external", data = 0 }

	MRP.Play("Click")
	MRP.Choose("Obtenir du Gold", choix, function(_, _, ug)
		if (tonumber(ug) or 0) <= 0 then return MRP_Gold.Obtenir(origine, nil, { sansChoix = true }) end

		MRP_Gold.Obtenir(origine, nil, { ug = ug })
	end, { subtitle = "Le paiement s'ouvre déjà à votre nom", cancelLabel = "Plus tard" })
end

 
 
 
 
function MRP_Gold.BoutonPlus(parent, origine, taille)
	if not MRP_Gold.PeutObtenir() then return nil end

	local b = vgui.Create("MRPIconButton", parent)
	b:SetIcon("plus")
	b:SetButtonSize(taille or 28)    
	b:SetRadius(MRP.Radius.SM)
	b:SetFilled(true)
	b:SetIconColor(MRP.Color.Primary)
	b:SetIconHoverColor(MRP.Color.Text)
	b:MRPTooltip("Obtenir du Gold")
	b.DoClick = function() MRP_Gold.Obtenir(origine) end

	return b
end

 
local function texteManque(manque, libelle, ultra, coffreSeul)
	local lignes = {}

	lignes[#lignes + 1] = libelle ~= "" and ("Il vous manque %s pour %s."):format(MRP_Gold.Format(manque),
		libelle:match("^l['’]") and libelle or ("« " .. libelle .. " »")) or ("Il vous manque %s."):format(MRP_Gold.Format(manque))

	if coffreSeul then lignes[#lignes + 1] = "Il se paie depuis le coffre de la banque." end

	local conseil = MRP_Gold.ConseilPack and MRP_Gold.ConseilPack(manque)
	if conseil then lignes[#lignes + 1] = conseil end

	if ultra and ultra > 0 then
		lignes[#lignes + 1] = ("Avec l'Ultra, cet article vous coûterait %s."):format(MRP_Gold.Format(ultra))
	end

	lignes[#lignes + 1] = "Le Gold acheté arrive au coffre en quelques minutes, même si vous jouez."

	return table.concat(lignes, "\n")
end

 
 
 
 
function MRP_Gold.ProposerObtenir(manque, libelle, origine, ultra, coffreSeul)
	if not MRP_Gold.PeutObtenir() or not manque or manque <= 0 then return end

	local texte = texteManque(manque, libelle or "", ultra, coffreSeul)

	if not vgui.CursorVisible() then
		return MRP.Notify({ title = "Obtenir du Gold", icon = "gold", kind = "brand", life = 12,
			text = texte .. "\nLa boutique en ligne est dans le menu Échap." })
	end

	MRP.Confirm(("Il vous manque %s"):format(MRP_Gold.Format(manque)), texte, function()
		MRP_Gold.Obtenir(origine or "refus", manque, { silence = true })
	end, { confirmLabel = "Obtenir du Gold", cancelLabel = "Plus tard" })
end

net.Receive("mrp_gold.Manque", function()
	local manque  = net.ReadDouble()
	local libelle = MRP.Net.ReadString(160)
	local _cle    = MRP.Net.ReadString(96)
	local origine = MRP.Net.ReadString(24)
	local ultra   = net.ReadDouble()
	local coffre  = net.ReadBool()

	 
	timer.Simple(0.3, function()
		MRP_Gold.ProposerObtenir(manque, libelle, MRP_Gold.Origines and MRP_Gold.Origines[origine] and origine or "refus", ultra, coffre)
	end)
end)







local reprise

local function ouvrirReprise(r)
	local fiche = r.cle ~= "" and MRP_Shop and isfunction(MRP_Shop.Open)
	local quoi = r.libelle ~= "" and (r.libelle:match("^l['’]") and r.libelle or ("« " .. r.libelle .. " »")) or "votre achat"
	local titre = ("%s sont arrivés"):format(MRP_Gold.Format(r.ug))

	if not fiche then
		return MRP.Notify({ title = titre, icon = "gold", kind = "success", life = 12,
			text = ("Merci pour votre soutien ! Retournez chez le vendeur pour finir l'achat de %s."):format(quoi) })
	end

	MRP.Confirm(titre, ("Merci pour votre soutien ! Le Gold est dans votre coffre. Voulez-vous finir l'achat de %s ?")
		:format(quoi), function()
		MRP_Shop.Open({ key = r.cle })
	end, { confirmLabel = "Finir l'achat", cancelLabel = "Plus tard" })
end

net.Receive("mrp_gold.Reprise", function()
	local r = { ug = net.ReadDouble(), libelle = MRP.Net.ReadString(160), cle = MRP.Net.ReadString(96), prix = net.ReadDouble() }

	MRP_Gold.Demander()

	if vgui.CursorVisible() then return ouvrirReprise(r) end

	reprise = { r = r, fin = CurTime() + 600 }

	MRP.Notify({ title = ("%s sont arrivés"):format(MRP_Gold.Format(r.ug)), icon = "gold", kind = "success", life = 10,
		text = "Merci pour votre soutien ! Le Gold est dans votre coffre." })

	timer.Create("mrp_gold.reprise", 0.5, 0, function()
		if not reprise or CurTime() > reprise.fin then reprise = nil return timer.Remove("mrp_gold.reprise") end
		if not vgui.CursorVisible() then return end

		local rr = reprise.r
		reprise = nil
		timer.Remove("mrp_gold.reprise")

		 
		timer.Simple(0.4, function() ouvrirReprise(rr) end)
	end)
end)

