-- oink.industries
-- lua source: addons/mrp_heist/lua/mrp_heist/sh_fence.lua

















MRP_Heist = MRP_Heist or {}

local H = MRP_Heist

 
 
H.HackKitClass = "mrp_bank_hacktool"

MRP.Receleur = MRP.Receleur or {}
MRP.Receleur.Objets = MRP.Receleur.Objets or {}

local O = MRP.Receleur.Objets

 
 
 
local function objet(key, def)
	O[key] = O[key] or {}
	for k, v in pairs(def) do O[key][k] = v end
end

objet("heist_drill", {
	label = "Perceuse thermique",
	desc = "Se plaque contre la porte du coffre. Elle chauffe, elle s'enraye : il faut la relancer.",
	icon = "tool", rayon = "materiel",
	defaut = { prix = 12000, braqueur = true },
})

objet("heist_bag", {
	label = "Sac de sport",
	desc = "Pour vider le coffre. Trois liasses par sac ; un lingot d'or le remplit à lui seul. En main, ou dans le sac à dos si vous en tenez déjà un.",
	icon = "bag", rayon = "materiel",
	defaut = { prix = 1000, braqueur = true },
})

objet("heist_bags", {
	label = "Lot de 6 sacs de sport",
	desc = "Pour toute l'équipe : un en main, les autres dans le sac à dos.",
	icon = "bag", rayon = "materiel",
	defaut = { prix = 6000, braqueur = true },
})

objet("heist_hackkit", {
	label = "Boîtier de piratage",
	desc = "Pour le terminal de sécurité de la banque et l'alarme de la bijouterie, où il grille quand la sécurité tombe. Il pirate aussi les distributeurs et les fourgons.",
	icon = "shield", rayon = "materiel",
	defaut = { prix = 8000, braqueur = true },
})

objet("heist_cracker", {
	label = "Cracker de digicode",
	desc = "Se plaque sur un digicode et en fait défiler les chiffres : banque, casino ou porte d'un joueur. Il resservira au suivant.",
	icon = "key", rayon = "materiel",
	defaut = { prix = 6000, braqueur = true },
})

objet("heist_guide", {
	label = "Carnet du braqueur",
	desc = "Tout ce qu'il faut savoir avant un coup, croquis à l'appui : la banque, la bijouterie, le matériel, les pièges.",
	icon = "info", rayon = "materiel",
	defaut = { prix = 500, braqueur = true },
})

