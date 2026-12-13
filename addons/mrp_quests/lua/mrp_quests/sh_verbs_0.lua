-- oink.industries
-- lua source: addons/mrp_quests/lua/mrp_quests/sh_verbs.lua



























MRP_Quests = MRP_Quests or {}

MRP_Quests.Verbs = {}
MRP_Quests.VerbOrder = MRP_Quests.VerbOrder or {}

local GROUPS = {
	{ id = "economy", label = "Économie",     icon = "money" },
	{ id = "job",     label = "Métier",       icon = "license" },
	{ id = "crime",   label = "Criminalité",  icon = "unlock" },
	{ id = "gang",    label = "Organisation", icon = "users" },
	{ id = "police",  label = "Police",       icon = "shield" },
	{ id = "combat",  label = "Combat",       icon = "weapon" },
	{ id = "explore", label = "Exploration",  icon = "pin" },
	{ id = "life",    label = "Présence",     icon = "heart" },
}

MRP_Quests.VerbGroups = GROUPS

 
 
 
 
 
 
 
 
local function verb(id, def)
	def.id = id
	def.unit = def.unit or "count"
	 
	 
	def.absolute = def.absolute or false
	def.tags = def.tags or {}
	def.group = def.group or "life"

	if not MRP_Quests.Verbs[id] then
		MRP_Quests.VerbOrder[#MRP_Quests.VerbOrder + 1] = id
	end

	MRP_Quests.Verbs[id] = def
end

MRP_Quests.Verb = verb

 
 
 
 
 
 
local ALL_TIME = {
	"kill", "death", "arrest", "wanted", "hit.done", "search.loot",
	"police.cuff", "police.jail", "police.fine", "police.stun", "police.identify",
	"police.seize", "printer.steal", "wood.steal", "gang.war",
	"combat.counter", "combat.takedown",
}

 
function MRP_Quests.AllTimeOnly(id)
	local def = MRP_Quests.Verbs[id]

	return def ~= nil and def.allTime == true
end

 
function MRP_Quests.SharedOnly(id)
	local def = MRP_Quests.Verbs[id]

	return def ~= nil and def.sharedOnly == true
end

 
 
 

verb("money.earn", {
	label = "Gagner de l'argent", group = "economy", unit = "money", icon = "money",
	hint = "Tout ce qui fait monter le portefeuille : salaire, vente, don reçu.",
	tags = { { key = "job", label = "En étant", options = "job" } },
})

verb("money.spend", {
	label = "Dépenser de l'argent", group = "economy", unit = "money", icon = "wallet",
	tags = { { key = "job", label = "En étant", options = "job" } },
})

verb("salary", {
	label = "Toucher un salaire", group = "economy", icon = "bank",
	tags = { { key = "job", label = "En étant", options = "job" } },
})

verb("shop.buy", {
	label = "Acheter chez un commerçant", group = "economy", icon = "bag",
	hint = "Les boutiques PNJ de mrp_npcstore.",
	tags = {
		{ key = "item",  label = "Produit",  options = "shopitem" },
		{ key = "store", label = "Boutique", options = "store" },
	},
})

verb("gunshop.buy", {
	label = "Acheter une arme", group = "economy", icon = "weapon",
	tags = { { key = "class", label = "Classe d'arme", options = "weapon" } },
})

verb("darkrp.buy", {
	label = "Acheter dans le menu {touche:gm_showspare2}", group = "economy", icon = "menu",
	hint = "Entités, munitions, armes, cargaisons et véhicules du menu DarkRP.",
	tags = { { key = "what", label = "Catégorie", options = "darkrpbuy" } },
})

verb("door.buy", { label = "Acheter une porte", group = "economy", icon = "key" })

verb("money.give", {
	label = "Donner de l'argent", group = "economy", unit = "money", icon = "users",
	hint = "Ce qui part vers un autre joueur. Une quête de don se plafonne : " ..
		"deux comptes qui se renvoient la même somme la rempliraient sinon.",
})

 
 
 

verb("job.take", {
	label = "Prendre un métier", group = "job", icon = "license",
	tags = { { key = "job", label = "Métier", options = "job" } },
})

verb("job.time", {
	label = "Rester en poste", group = "job", unit = "time", icon = "clock",
	hint = "Temps passé dans un métier, compté seulement quand le joueur est vivant.",
	tags = { { key = "job", label = "Métier", options = "job" } },
})

verb("license.get", { label = "Obtenir une licence", group = "job", icon = "license" })

verb("duty.start", {
	label = "Prendre son service", group = "job", icon = "shield",
	hint = "Prise de service à l'armurerie (police, secours...).",
	tags = { { key = "job", label = "Métier", options = "job" } },
})

verb("duty.time", {
	label = "Être en service", group = "job", unit = "time", icon = "shield",
	hint = "Temps passé en service (police, secours, pompiers...), compté vivant seulement.",
	tags = { { key = "job", label = "Métier", options = "job" } },
})

verb("medic.revive", {
	label = "Réanimer un joueur", group = "job", icon = "heart",
	hint = "Relever un blessé à terre ou sauver une overdose.",
	tags = { { key = "job", label = "En étant", options = "job" } },
})

 
 
 

verb("arrest", {
	label = "Arrêter un joueur", group = "crime", icon = "lock",
	tags = { { key = "job", label = "En étant", options = "job" } },
})

verb("wanted", { label = "Être recherché", group = "crime", icon = "warning" })

verb("store.rob", {
	label = "Braquer un commerce", group = "crime", icon = "unlock",
	tags = { { key = "store", label = "Boutique", options = "store" } },
})

verb("holdup.win",  { label = "Réussir un braquage", group = "crime", icon = "bank" })
verb("holdup.lose", { label = "Échouer un braquage", group = "crime", icon = "error" })

verb("hit.done", { label = "Remplir un contrat", group = "crime", icon = "shield" })

verb("drug.sell", {
	label = "Vendre de la drogue", group = "crime", icon = "money",
	hint = "Une vente : un lot d'herbe ou de meth au marché ou au revendeur, des cachets de fentanyl à l'acheteur.",
})

verb("search.loot", {
	label = "Fouiller un joueur", group = "crime", icon = "search",
	hint = "Prendre quelque chose dans l'inventaire de quelqu'un.",
})

 
 
 

verb("kill", {
	label = "Tuer un joueur", group = "combat", icon = "weapon",
	tags = {
		{ key = "weapon", label = "Avec l'arme", options = "weapon" },
		{ key = "job",    label = "En étant",   options = "job" },
		{ key = "target", label = "Une cible",  options = "job" },
	},
})

verb("death", { label = "Mourir", group = "combat", icon = "heart" })

 
 
 

verb("zone.visit", {
	label = "Se rendre quelque part", group = "explore", icon = "pin",
	hint = "Les lieux se posent en jeu, depuis l'éditeur : on se place, on nomme.",
	tags = { { key = "zone", label = "Lieu", options = "zone", required = true } },
})

verb("zone.stay", {
	label = "Rester dans un lieu", group = "explore", unit = "time", icon = "clock",
	hint = "Temps passé dans le cercle, vivant. Monter la garde, tenir une position.",
	tags = { { key = "zone", label = "Lieu", options = "zone", required = true } },
})

verb("drive.distance", {
	label = "Conduire", group = "explore", unit = "distance", icon = "gauge",
	hint = "Distance parcourue au volant, en mètres (10 000 pour 10 km).",
	tags = {
		{ key = "class", label = "Véhicule (classe)" },
		{ key = "job", label = "En étant", options = "job" },
	},
})

verb("npc.visit", {
	label = "Aller voir un PNJ", group = "explore", icon = "users",
	hint = "Parler (touche {touche:+use}) à un PNJ déjà en jeu : acheteur de bois, banquier, épicier...",
	tags = { { key = "class", label = "PNJ (classe d'entité)", options = "npc", required = true } },
})

verb("event.pickup", {
	label = "Ramasser un événement", group = "explore", icon = "sparkle",
	tags = { { key = "event", label = "Événement", options = "event" } },
})

verb("gold.pickup", {
	label = "Ramasser de l'or", group = "explore", icon = "gold",
	hint = "Compté en unités d'or, pas en tas.",
})

verb("item.gain", {
	label = "Récupérer un objet", group = "explore", icon = "bag",
	tags = { { key = "class", label = "Objet", options = "item" } },
})

 
 
 

verb("playtime", {
	label = "Jouer", group = "life", unit = "time", icon = "clock",
	hint = "Temps de présence sur le serveur pendant le cycle.",
})

verb("connect", {
	label = "Se connecter", group = "life", icon = "home",
	hint = "Se remplit tout seul à la connexion. La quête d'accueil d'une " ..
		"série : elle ne demande rien, elle donne le premier pas.",
})

verb("level.reach", {
	label = "Atteindre un niveau", group = "life", icon = "star", absolute = true,
	hint = "L'objectif est le niveau visé, pas un nombre de niveaux gagnés.",
})

verb("guide.done", {
	label = "Suivre un guide jusqu'au bout", group = "life", icon = "flag",
	hint = "Un parcours guidé des tutoriels de métier, terminé (pas passé).",
	tags = {
		{ key = "guide", label = "Guide (identifiant : premiers_pas...)" },
		{ key = "job", label = "Métier", options = "job" },
	},
})

 
 
 
 
 
 
 
 

local num = function(key, label) return { key = key, label = label, numeric = true } end

 
verb("wood.fell", { label = "Abattre un arbre", group = "job", icon = "tool",
	tags = { { key = "species", label = "Essence", options = "treetype" }, num("quality", "Qualité (%)") } })
verb("wood.buck", { label = "Tronçonner une grume", group = "job", icon = "tool" })
verb("wood.mill", { label = "Débiter à la scierie", group = "job", icon = "tool",
	hint = "Compté pour le propriétaire de la scierie.",
	tags = { { key = "product", label = "Produit", options = "woodproduct" } } })
verb("wood.sell", { label = "Vendre du bois", group = "job", icon = "money",
	hint = "Compté en unités vendues (grumes, paquets, stères).",
	tags = { { key = "product", label = "Produit", options = "woodproduct" } } })
verb("wood.truck", { label = "Sortir un camion de bois", group = "job", icon = "key" })
verb("wood.steal", { label = "Voler un chargement de bois", group = "crime", icon = "unlock" })

 
verb("mine.ore", { label = "Extraire du minerai", group = "job", icon = "tool",
	hint = "Compté en morceaux.", tags = { { key = "ore", label = "Minerai", options = "ore" } } })
verb("mine.coal", { label = "Extraire du charbon", group = "job", icon = "tool" })
verb("mine.smelt", { label = "Fondre au four", group = "job", icon = "tool",
	tags = { { key = "ore", label = "Minerai", options = "ore" } } })
verb("mine.sell", { label = "Vendre du minerai ou des lingots", group = "job", icon = "money",
	hint = "Compté en unités vendues.",
	tags = { { key = "ore", label = "Minerai", options = "ore" }, { key = "kind", label = "Forme (raw, ingot...)" } } })
verb("mine.contract", { label = "Remplir un contrat de mine", group = "job", icon = "license" })

 
verb("cook.cut", { label = "Découper un aliment", group = "job", icon = "food",
	tags = { { key = "food", label = "Aliment" } } })
verb("cook.prep", { label = "Préparer (rouler, verser)", group = "job", icon = "food" })
verb("cook.serve", { label = "Servir un plat", group = "job", icon = "food",
	tags = { { key = "dish", label = "Plat", options = "dish" }, num("stars", "Étoiles"),
		{ key = "client", label = "Client (npc, player)" } } })
verb("cook.eat", { label = "Manger un plat", group = "life", icon = "food",
	tags = { { key = "dish", label = "Plat", options = "dish" }, num("stars", "Étoiles") } })

 
verb("medic.bill", { label = "Soigner un patient", group = "job", icon = "medkit",
	hint = "Un soin facturé. Le même patient ne compte qu'une fois par quart d'heure." })
verb("fire.extinguish", { label = "Éteindre un feu", group = "job", icon = "shield" })
verb("city.task", { label = "Finir une tâche de voirie", group = "job", icon = "tool" })
verb("mech.order", { label = "Livrer une commande de garage", group = "job", icon = "tool",
	hint = "Compté pour le mécanicien." })
verb("mech.repair", { label = "Réparer un véhicule (mécanicien)", group = "job", icon = "tool" })
verb("mech.kit", { label = "Poser un kit de tuning", group = "job", icon = "tool",
	tags = { { key = "kit", label = "Kit" } } })
verb("stunt.land", { label = "Réussir une cascade", group = "job", icon = "star",
	tags = { { key = "kind", label = "Type", options = "stuntkind" } } })
verb("dc.create", { label = "Créer au datacenter", group = "job", icon = "image",
	tags = { { key = "style", label = "Style" } } })
verb("dc.sell", { label = "Vendre à la galerie", group = "job", icon = "money", hint = "Compté en œuvres vendues." })
verb("dc.level", { label = "Niveau de l'IA du datacenter", group = "job", icon = "star", absolute = true,
	hint = "L'objectif est le niveau visé." })

 
verb("police.cuff", { label = "Menotter", group = "police", icon = "lock",
	hint = "La même personne ne compte qu'une fois par quart d'heure." })
verb("police.jail", { label = "Incarcérer", group = "police", icon = "lock",
	tags = { num("minutes", "Peine (minutes)"), num("fine", "Amende ($)") } })
verb("police.fine", { label = "Verbaliser", group = "police", icon = "license",
	tags = { num("amount", "Amende ($)") } })
verb("police.identify", { label = "Contrôler une identité", group = "police", icon = "search" })
verb("police.stun", { label = "Étourdir à la matraque", group = "police", icon = "melee" })
verb("police.seize", { label = "Saisir du matériel illégal", group = "police", icon = "shield",
	tags = { { key = "what", label = "Quoi (printer, jammer)" } } })
verb("police.tracker", { label = "Poser un traceur GPS", group = "police", icon = "pin" })
verb("police.bodycam", { label = "Enregistrer à la bodycam", group = "police", icon = "camera",
	tags = { num("seconds", "Durée (secondes)") } })

 
verb("crime.escape", { label = "S'évader", group = "crime", icon = "unlock",
	hint = "De prison, ou en se défaisant des menottes." })
verb("crime.armory", { label = "Braquer l'armurerie de police", group = "crime", icon = "weapon" })
verb("crime.sabotage", { label = "Détruire une caméra ou un drone", group = "crime", icon = "warning",
	tags = { { key = "what", label = "Quoi (cctv, drone)" } } })
verb("printer.buy", { label = "Acheter une imprimante", group = "crime", icon = "printer" })
verb("printer.collect", { label = "Ramasser l'argent d'une imprimante", group = "crime", unit = "money", icon = "printer" })
verb("printer.steal", { label = "Voler une imprimante", group = "crime", icon = "printer" })
verb("printer.upgrade", { label = "Améliorer une imprimante", group = "crime", icon = "printer",
	tags = { { key = "part", label = "Pièce" }, num("level", "Niveau atteint") } })
verb("heist.start", { label = "Lancer le braquage de banque", group = "crime", icon = "bank" })
verb("heist.success", { label = "Réussir le braquage de banque", group = "crime", icon = "bank",
	hint = "Le butin revendu ; compté pour chaque braqueur." })
verb("jewel.take", { label = "Prendre un bijou", group = "crime", icon = "gold",
	tags = { num("tier", "Gamme") } })
verb("jewel.sell", { label = "Revendre des bijoux", group = "crime", icon = "money" })
verb("bank.hack", { label = "Pirater un distributeur", group = "crime", icon = "unlock" })
verb("bank.cassette", { label = "Forcer une cassette de convoi", group = "crime", icon = "unlock" })
verb("bank.van", { label = "Ouvrir un fourgon blindé", group = "crime", icon = "unlock" })
verb("bank.vaultbag", { label = "Livrer un sac du coffre", group = "crime", icon = "bag" })
verb("vendor.rob", { label = "Braquer un vendeur", group = "crime", icon = "unlock" })
















local territory = { key = "zone", label = "Territoire", options = "gangzone" }
local target = { key = "cible", label = "Cible (organisation, libre)" }

verb("gang.found", { label = "Fonder une organisation", group = "gang", icon = "users" })
verb("gang.join", { label = "Rejoindre une organisation", group = "gang", icon = "users" })
verb("gang.capture", { label = "Prendre un territoire", group = "gang", icon = "flag", gangOnce = true,
	hint = "Compté pour chaque membre connecté de l'organisation ; une fois par prise en quête d'organisation.",
	tags = { territory, target } })
verb("gang.war", { label = "Gagner une guerre", group = "gang", icon = "flag", gangOnce = true,
	hint = "Compté pour chaque membre connecté de l'organisation gagnante." })
verb("gang.raid", { label = "Lancer une prise de territoire", group = "gang", icon = "flag",
	hint = "Compté pour le membre qui lance la prise, qu'elle réussisse ou non.",
	tags = { territory, target } })
verb("gang.defend", { label = "Repousser une prise de territoire", group = "gang", icon = "shield", gangOnce = true,
	hint = "Compté pour chaque défenseur vivant sur le territoire (organisation et alliés) quand la prise échoue ; " ..
		"une fois par prise repoussée en quête d'organisation.",
	tags = { territory } })
verb("gang.hold", { label = "Tenir un territoire", group = "gang", unit = "time", icon = "clock", sharedOnly = true,
	hint = "Quête d'organisation seulement : temps pendant lequel l'organisation possède le territoire, " ..
		"membres connectés ou non (comme le classement).",
	tags = { territory } })
verb("gang.tabac", { label = "Vendre des paquets de cigarettes", group = "gang", icon = "money",
	hint = "Au receleur, compté en paquets vendus.",
	tags = { num("cartouches", "Paquets d'une vente") } })
verb("gang.coup", { label = "Réussir un coup inscrit au palmarès", group = "gang", icon = "bank", gangOnce = true,
	hint = "Un braquage réussi inscrit au mur des trophées du hangar : compté pour chaque braqueur de " ..
		"l'organisation, une fois par coup en quête d'organisation.",
	tags = { { key = "site", label = "Site", options = "coupsite" } } })
verb("gang.trophy", { label = "Décrocher un trophée du hangar", group = "gang", icon = "star", gangOnce = true,
	hint = "Compté pour les braqueurs du coup qui l'apporte (à défaut, pour les membres connectés) ; " ..
		"une fois par trophée en quête d'organisation.",
	tags = { { key = "trophee", label = "Trophée", options = "trophy" } } })

 
verb("bank.deposit", { label = "Déposer à la banque", group = "economy", unit = "money", icon = "bank" })
verb("bank.transfer", { label = "Faire un virement", group = "economy", unit = "money", icon = "bank" })
verb("bank.loan", { label = "Signer un prêt", group = "economy", icon = "bank" })
 
 
verb("property.buy", { label = "Acheter un bien", group = "economy", icon = "home" })
verb("vehicle.buy", { label = "Acheter un véhicule", group = "economy", icon = "key",
	hint = "À la concession, en dollars.", tags = { { key = "class", label = "Véhicule (classe)" } } })
verb("tuning.buy", { label = "Acheter une pièce de tuning", group = "economy", icon = "tool",
	hint = "En dollars.", tags = { { key = "part", label = "Pièce" } } })
verb("casino.bet", { label = "Miser au casino", group = "economy", unit = "money", icon = "money",
	tags = { { key = "game", label = "Jeu", options = "casinogame" } } })
verb("casino.win", { label = "Gagner au casino", group = "economy", unit = "money", icon = "money",
	tags = { { key = "game", label = "Jeu", options = "casinogame" } } })
verb("id.introduce", { label = "Se présenter à quelqu'un", group = "life", icon = "user",
	hint = "La même personne ne compte qu'une fois par jour." })
verb("phone.call", { label = "Passer un appel", group = "life", icon = "phone" })
verb("phone.post", { label = "Publier sur le fil", group = "life", icon = "fil" })
verb("emote.play", { label = "Faire une émote", group = "life", icon = "smiley",
	tags = { { key = "pose", label = "Émote" } } })
verb("char.create", { label = "Créer un personnage", group = "life", icon = "user" })
verb("intro.done", { label = "Finir l'introduction", group = "life", icon = "play" })
verb("pass.tier", { label = "Atteindre un palier du Pass", group = "life", icon = "sparkle", absolute = true,
	hint = "L'objectif est le palier visé." })

 
verb("btp.order", { label = "Finir une commande de chantier", group = "job", icon = "tool",
	hint = "BTP : compté pour chaque ouvrier payé.",
	tags = { { key = "kind", label = "Poste", options = "btpkind" }, num("team", "Ouvriers payés") } })
verb("tattoo.get", { label = "Se faire tatouer", group = "life", icon = "palette",
	hint = "Compté par motif posé ; les cicatrices du chirurgien aussi (sorte « scar »).",
	tags = { { key = "kind", label = "Sorte (tat, scar)" }, { key = "design", label = "Motif", options = "tattoo" } } })
verb("tattoo.remove", { label = "Effacer un tatouage au laser", group = "life", icon = "palette" })
verb("style.buy", { label = "Acheter un style (démarche, posture...)", group = "life", icon = "user",
	tags = { { key = "kind", label = "Sorte", options = "stylekind" } } })
verb("pet.pat", { label = "Caresser un animal", group = "life", icon = "heart",
	tags = { { key = "species", label = "Espèce (cat, dog)" } } })
verb("rappel.place", { label = "Poser une corde de rappel", group = "explore", icon = "tool" })
verb("rappel.descend", { label = "Descendre en rappel", group = "explore", unit = "distance", icon = "arrowdown",
	hint = "En mètres descendus." })

 
verb("combat.counter", { label = "Contrer un coup", group = "combat", icon = "fist" })
verb("combat.takedown", { label = "Placer une prise (suplex, dropkick, projection)", group = "combat", icon = "fist",
	hint = "La même cible ne compte qu'une fois par quart d'heure.",
	tags = { { key = "move", label = "Prise (suplex, dropkick, slam)" } } })

for _, id in ipairs(ALL_TIME) do
	if MRP_Quests.Verbs[id] then MRP_Quests.Verbs[id].allTime = true end
end

 
 
 
 
do
	local order, seen, keep = MRP_Quests.VerbOrder, {}, 0

	for i = 1, #order do
		local id = order[i]

		if not seen[id] then
			seen[id] = true
			keep = keep + 1
			order[keep] = id
		end
	end

	for i = #order, keep + 1, -1 do order[i] = nil end
end

 
 
 

 
function MRP_Quests.VerbDef(id)
	return MRP_Quests.Verbs[id]
end

 
function MRP_Quests.ValidVerb(id)
	return MRP_Quests.Verbs[id] ~= nil
end

 
function MRP_Quests.VerbTags(id)
	local def = MRP_Quests.Verbs[id]
	local out = {}

	if not def then return out end

	for _, tag in ipairs(def.tags) do out[tag.key] = tag end

	return out
end

 
function MRP_Quests.VerbsByGroup()
	local out = {}

	for _, g in ipairs(GROUPS) do out[g.id] = {} end

	for _, id in ipairs(MRP_Quests.VerbOrder) do
		local def = MRP_Quests.Verbs[id]
		local bucket = out[def.group] or out.life

		bucket[#bucket + 1] = def
	end

	return out
end

