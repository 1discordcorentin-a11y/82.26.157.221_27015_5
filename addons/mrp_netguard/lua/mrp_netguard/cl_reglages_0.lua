-- oink.industries
-- lua source: addons/mrp_netguard/lua/mrp_netguard/cl_reglages.lua










local G = MRP_NetGuard
local UI = MRP.ConfigUI
local NET = "mrp_netguard.Reglages"
local S = MRP.S

local fen, etat, travail
local poignees, acquits = {}, {}
local ouvrirAuRetour = false

local MODES = {
	{ value = 0, label = "Éteinte : rien de plus que GMod" },
	{ value = 1, label = "Observe : note ce qui aurait été refusé, ne refuse rien" },
	{ value = 2, label = "Applique : refuse, puis expulse" },
}

local function demander(reglages)
	net.Start(NET)
		net.WriteBool(reglages ~= nil)
		if reglages then MRP.Net.WriteTable(reglages) end
	net.SendToServer()
end

 
 
local function pousser(modifier)
	return function(v, onAck)
		if not travail then return onAck(false, "les réglages ne sont pas encore arrivés.") end

		modifier(travail, v)
		acquits[#acquits + 1] = onAck

		timer.Create("MRP_NetGuard.Envoi", 0.35, 1, function() demander(travail) end)
		timer.Create("MRP_NetGuard.Attente", 5, 1, function()
			local liste = acquits
			acquits = {}
			for _, f in ipairs(liste) do f(false, "timeout") end
		end)
	end
end

 
local function nomsMessages()
	local out, vu = {}, {}

	for i = 1, 8192 do
		local nom = util.NetworkIDToString(i)
		if not nom then break end

		nom = string.lower(nom)
		if not vu[nom] then
			vu[nom] = true
			out[#out + 1] = { value = nom, label = nom }
		end
	end

	table.sort(out, function(a, b) return a.value < b.value end)

	return out
end

 
local function nomsCommandes()
	local out = {}
	for _, nom in ipairs(etat and etat.cmds or {}) do out[#out + 1] = { value = nom, label = nom } end
	return out
end

local function colonnes(burst, rate)
	local L = G.Bornes.Ligne
	return {
		{ key = "burst", label = "D'un coup", type = "number", min = L.burst[1], max = L.burst[2], decimals = 0, default = burst },
		{ key = "rate", label = "Par seconde", type = "number", min = L.rate[1], max = L.rate[2], decimals = 0, default = rate },
		{ key = "actif", label = "Active", type = "bool", default = true },
	}
end

local function construire()
	if not IsValid(fen) or not travail then return end

	local defil = fen.Defil
	defil:Clear()
	poignees = {}

	local function titre(texte, aide)
		local t = defil:Add("Panel")
		t:Dock(TOP)
		t:SetTall(S(aide and 58 or 36))
		t:DockMargin(0, S(10), 0, S(6))
		function t:Paint()
			draw.SimpleText(texte, MRP.Font.Title, 0, 0, MRP.Color.Text)
			if aide then draw.SimpleText(aide, MRP.Font.Small, 0, S(30), MRP.Color.TextMuted) end
		end
	end

	local function carte(def, get, modifier)
		local h = UI.Build(defil, def, { get = get, push = pousser(modifier) })
		if not h then return end
		if IsValid(h.card) then h.card:Dock(TOP) h.card:DockMargin(0, 0, 0, S(8)) end
		poignees[#poignees + 1] = h
	end

	local function budget(cle, nom, aide)
		local B = G.Bornes[cle]
		titre(nom, aide)
		carte({ key = cle .. "_burst", type = "number", min = B.burst[1], max = B.burst[2], decimals = 0, label = "D'un coup",
			help = "Ce qu'un joueur peut envoyer en rafale avant d'être freiné." },
			function() return travail.budgets[cle].burst end, function(t, v) t.budgets[cle].burst = v end)
		carte({ key = cle .. "_rate", type = "number", min = B.rate[1], max = B.rate[2], decimals = 0, label = "Par seconde",
			help = "Ce qui se recharge chaque seconde." },
			function() return travail.budgets[cle].rate end, function(t, v) t.budgets[cle].rate = v end)
	end

	 
	 
	titre("Refus depuis le démarrage", etat.refus and #etat.refus > 0 and "Le plus refusé en haut. Un message du jeu ici ? Donnez-lui une exception plus bas."
		or "Rien n'a été refusé.")
	for _, r in ipairs(etat.refus or {}) do
		local ligne = defil:Add("MRPListItem")
		ligne:Dock(TOP)
		ligne:DockMargin(0, 0, 0, S(4))
		ligne:SetLabel(r.nom:sub(1, 2) == "> " and ("Commande " .. r.nom:sub(3)) or r.nom)
		ligne:SetMeta(("%d refus, pic %d/s"):format(r.n or 0, r.pic or 0))
	end

	titre("Mode")
	carte({ key = "mode", type = "choice", choices = MODES, label = "La garde est",
		help = "Observe d'abord sous charge réelle, puis Applique quand les refus ne concernent plus aucun joueur normal." },
		function() return travail.mode end, function(t, v) t.mode = tonumber(v) or t.mode end)

	budget("Global", "Tous messages confondus", "Par joueur, tous les messages réseau ensemble.")
	budget("Message", "Chaque message", "Par joueur et par nom de message, sauf exception plus bas.")

	local BY = G.Bornes.Bytes
	titre("Volume reçu", "Par joueur, tous messages confondus. Un message plafonne à 64 Ko.")
	carte({ key = "bytes_burst", type = "number", min = BY.burst[1] / 1024, max = BY.burst[2] / 1024, decimals = 0, suffix = " Ko", label = "D'un coup",
		help = "Ce qu'un joueur peut envoyer en rafale." },
		function() return math.floor(travail.bytes.burst / 1024) end, function(t, v) t.bytes.burst = math.floor(v) * 1024 end)
	carte({ key = "bytes_rate", type = "number", min = BY.rate[1] / 1024, max = BY.rate[2] / 1024, decimals = 0, suffix = " Ko", label = "Par seconde",
		help = "Ce qui se recharge chaque seconde." },
		function() return math.floor(travail.bytes.rate / 1024) end, function(t, v) t.bytes.rate = math.floor(v) * 1024 end)

	budget("Command", "Commandes console", "Par joueur, toutes les commandes des addons ensemble (pas celles du moteur).")
	budget("Chat", "Tchat", "Par joueur. Un joueur qui tape normalement ne s'en aperçoit pas.")

	titre("Expulsion", "Chaque refus coûte 1 faute, un message inconnu 10 (sondage de portes dérobées).")
	carte({ key = "kick", type = "number", min = G.Bornes.Kick[1], max = G.Bornes.Kick[2], decimals = 0, label = "Fautes avant expulsion",
		help = "En mode Applique seulement." },
		function() return travail.strike.kick end, function(t, v) t.strike.kick = v end)
	carte({ key = "decay", type = "number", min = G.Bornes.Decay[1], max = G.Bornes.Decay[2], decimals = 0, label = "Fautes effacées par seconde",
		help = "Un joueur qui a dérapé un instant repart de zéro." },
		function() return travail.strike.decay end, function(t, v) t.strike.decay = v end)

	titre("Exceptions", "Un message ou une commande légitimement rapide reçoit son propre budget, plutôt que de relever celui de tous.")
	carte({ key = "messages", type = "rows", label = "Messages réseau", lowerkey = true, maxkey = 64,
		help = "Choisissez dans la liste des messages du serveur.",
		addlabel = "Ajouter un message…", options = nomsMessages, columns = colonnes(120, 60) },
		function() return travail.messages end, function(t, v) t.messages = v end)
	carte({ key = "commandes", type = "rows", label = "Commandes console", lowerkey = true, maxkey = 64,
		help = "Les commandes déjà envoyées par des joueurs depuis le démarrage.",
		addlabel = "Ajouter une commande…", emptylabel = "Aucune autre commande vue depuis le démarrage",
		options = nomsCommandes, columns = colonnes(80, 30) },
		function() return travail.commandes end, function(t, v) t.commandes = v end)
end

function G.OuvrirReglages()
	ouvrirAuRetour = true
	demander()
end

local function ouvrir()
	if IsValid(fen) then fen:Remove() end

	local f = vgui.Create("MRPFrame")
	fen = f
	f:SetTitle("Garde réseau")
	if f.SetSubtitle then f:SetSubtitle("Mode, budgets et exceptions, appliqués tout de suite") end
	if f.SetResponsiveSize then f:SetResponsiveSize(0.46, 0.84, 760, 620, 1040, 1040) else f:SetSize(900, 900) f:Center() end
	if f.Open then f:Open() else f:MakePopup() end

	local body = f.Body or f

	local barre = vgui.Create("Panel", body)
	barre:Dock(TOP)
	barre:SetTall(S(40))
	barre:DockMargin(0, 0, 0, S(8))

	local actualiser = vgui.Create("MRPButton", barre)
	actualiser:Dock(LEFT)
	actualiser:SetButtonSize("sm")
	actualiser:SetVariant("secondary")
	actualiser:SetIcon("refresh")
	actualiser:SetLabel("Relire les refus")
	actualiser:SizeToLabel(MRP.Space.MD)
	actualiser.DoClick = function() demander() end

	f.Defil = vgui.Create("MRPScrollPanel", body)
	f.Defil:Dock(FILL)

	function f:Think()
		for _, h in ipairs(poignees) do h:Settle() end
	end

	construire()
end

net.Receive(NET, function()
	local data = MRP.Net.ReadTable()
	if not istable(data) or not istable(data.reglages) then return end

	etat = data
	travail = table.Copy(data.reglages)

	timer.Remove("MRP_NetGuard.Attente")
	local liste = acquits
	acquits = {}
	for _, f in ipairs(liste) do f(true) end

	if ouvrirAuRetour then
		ouvrirAuRetour = false
		return ouvrir()
	end

	if not IsValid(fen) then return end

	 
	 
	if #liste > 0 then
		for _, h in ipairs(poignees) do h:Sync() end
	else
		construire()
	end
end)

