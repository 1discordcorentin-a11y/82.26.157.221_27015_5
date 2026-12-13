-- oink.industries
-- lua source: addons/mrp_livreur/lua/mrp_livreur/sh_config.lua








local L = MRP_Livreur

L.ID = "mrp_livreur"
L.Privilege = "mrp_livreur_manage"
L.JobCommand = "livreur"
L.SwepClass = "mrp_livreur_colis"
L.Metier = "livreur"    

L.Classes = {
	paquet = "mrp_livreur_paquet",
}

 
 
L.VendorType = "livreur_depot"
L.NetDepot = "mrp_livreur.Depot"    

L.Pose = {
	garage = "livreur.garage",
	adresse = "livreur.adresse",
}





L.Models = {
	colis   = "models/modernlyrp/metiers/livreur/colis.mdl",
	mystere = "models/modernlyrp/metiers/livreur/colis_mystere.mdl",
	casse   = "models/modernlyrp/metiers/livreur/colis_casse.mdl",
}

function L.Model(key)
	return L.Models[key] or L.Models.colis
end

L.DepotName = "Rockford Parcel Service"

 
L.U2M = 0.01905

 
 
 
 

L.Mysteres = {
	{ id = "carte_postale", nom = "Carte postale de 1962",     rarete = 1, prime = 400,  gold = 0,
		final = "models/modernlyrp/metiers/livreur/collection/carte_postale.mdl",
		desc = "« Bons baisers de Rockford ». Le timbre vaut plus que la carte." },
	{ id = "poupee",        nom = "Poupée hawaïenne",          rarete = 1, prime = 450,  gold = 0,
		final = "models/modernlyrp/metiers/livreur/collection/poupee.mdl",
		desc = "Pour tableau de bord. Elle danse encore." },
	{ id = "nain",          nom = "Nain de jardin voyageur",   rarete = 2, prime = 900,  gold = 0,
		final = "models/modernlyrp/metiers/livreur/collection/nain.mdl",
		desc = "Il a fait le tour du pays. Il a des photos." },
	{ id = "vinyle",        nom = "Vinyle dédicacé",            rarete = 2, prime = 1000, gold = 0,
		final = "models/modernlyrp/metiers/livreur/collection/vinyle.mdl",
		desc = "Une signature au feutre, un groupe dont personne ne se souvient." },
	{ id = "boule_neige",   nom = "Boule à neige de Rockford", rarete = 3, prime = 2200, gold = 0.01,
		final = "models/modernlyrp/metiers/livreur/collection/boule_neige.mdl",
		desc = "Le pont, la mairie, et de la neige qui ne tombe jamais ici." },
	{ id = "montre",        nom = "Montre à gousset en or",    rarete = 4, prime = 6000, gold = 0.05,
		final = "models/modernlyrp/metiers/livreur/collection/montre.mdl",
		desc = "Gravée « À H., pour 40 ans de service ». Personne ne l'a réclamée." },
}

L.MystereById = {}
for i, m in ipairs(L.Mysteres) do
	m.index = i
	L.MystereById[m.id] = m
end

function L.MystereModel(m)
	return m.final or L.Model("mystere")
end

 
 
 

L.Ameliorations = {
	fourgon = { nom = "Fourgon", desc = "Plus de colis par chargement, moins d'allers-retours au dépôt." },
	visee   = { nom = "Visée", desc = "L'arc de lancer s'affiche plus loin, le paillasson compte plus large." },
}

 
 
 

L.Lines = {
	perfect = { "Pile sur le paillasson !", "En plein dans le mille !", "Livraison de chef !" },
	ok      = { "Livré", "Colis déposé", "C'est livré" },
	near    = { "Un peu court...", "Le client a dû le chercher", "Presque !" },
	broken  = { "Colis cassé !", "Fragile, c'était écrit dessus", "Ça a fait crac" },
	thanks  = { "Merci !", "Enfin !", "Parfait, merci", "Il était temps" },
	angry   = { "C'est cassé !", "Je vais me plaindre", "Sérieusement ?" },
	mystere = "« Ce n'est pas à moi. Gardez-le, je n'en veux pas. »",
}

function L.Pick(list) return list[math.random(#list)] end

 
 
 
 
 

L.Kinds = {
	normal     = { nom = "Colis",       tone = nil },
	fragile    = { nom = "Fragile",     tone = "Danger",  aide = "Fragile : lancez doucement" },
	encombrant = { nom = "Encombrant",  tone = "Warning", aide = "Encombrant : clic gauche sur le paillasson pour le poser" },
	express    = { nom = "Express",     tone = "Primary", aide = "Express : livrez avant la fin du chrono" },
	enlevement = { nom = "Enlèvement",  tone = "Success", aide = "Enlèvement : reprenez le colis devant la porte ({touche:+use})" },
	retour     = { nom = "Colis repris", tone = "Success", aide = "Clic droit à l'arrière du fourgon pour le charger" },
}
L.KindOrder = { "normal", "fragile", "encombrant", "express", "enlevement" }

 
function L.KindNoThrow(kind) return kind == "encombrant" or kind == "retour" end

 
function L.BreakSpeed(kind)
	local v = L.Num("break_speed")
	if kind == "fragile" then v = v * L.Num("fragile_break") / 100 end
	return v
end

 
 
 

function L.IsLivreur(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false end
	local job = RPExtraTeams and RPExtraTeams[ply:Team()]
	return job ~= nil and job.command == L.JobCommand
end





 
L.VanColor = Color(255, 196, 24)

function L.ThrowVelocity(ply, power)
	local ang = ply:EyeAngles()
	ang.p = math.Clamp(ang.p - L.Num("throw_lift"), -80, 80)

	local speed = Lerp(math.Clamp(power, 0, 1), L.Num("throw_min"), L.Num("throw_max"))
	return ang:Forward() * speed
end

function L.ThrowOrigin(ply)
	return ply:EyePos() + ply:EyeAngles():Forward() * 18 - Vector(0, 0, 10)
end







hook.Add("SetupMove", "MRP_Livreur.Heavy", function(ply, mv)
	local mul = ply:GetNW2Float("mrpLivHeavy", 0)
	if mul <= 0 then return end
	mv:SetMaxClientSpeed(math.min(mv:GetMaxClientSpeed(), ply:GetWalkSpeed() * mul))
	if mv:KeyDown(IN_JUMP) then mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(IN_JUMP))) end
end)

