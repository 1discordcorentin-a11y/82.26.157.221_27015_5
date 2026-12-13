-- oink.industries
-- lua source: addons/mrp_f4/lua/mrp_f4/cl_lang.lua











MRP_F4 = MRP_F4 or {}

MRP_F4.L = {
	 
	Search          = "Rechercher...",
	Favorites       = "Favoris",
	ShowFavorites   = "Favoris en tête",
	Unavailable     = "Indisponible",
	RequiresLevel   = "Niveau {level} requis",
	Full            = "Complet",
	BetaLifted      = "Bêta : condition levée",
	Other           = "Autres",

	 
	PlayersOnline   = "Joueurs connectés",
	Wallet          = "Vos avoirs",
	JobSpread       = "Répartition des métiers",
	QuickActions    = "Actions rapides",
	StaffOnline     = "Staff en ligne",
	NoStaff         = "Aucun membre du staff en ligne",
	NoStaffDesc     = "Passez par le Discord pour joindre l'équipe.",
	CopOnline       = "policier en ligne",
	CopsOnline      = "policiers en ligne",

	 
	ChooseJob       = "Choisis ton métier",
	SearchJob       = "Rechercher un métier",
	All             = "Tous",
	PickJob         = "Choisis un métier dans la liste.",
	PerPay          = "par paie",
	Pay             = "paie",
	Places          = "places",
	LevelRequired   = "Niv. {level} requis",
	Salary          = "Salaire",
	NoJob           = "Aucun métier ne correspond",
	NoJobDesc       = "Essayez un autre terme de recherche.",
	Become          = "Devenir",
	RequestVote     = "Demander un vote",
	CurrentJob      = "Métier actuel",
	TakeAnyway      = "Prendre quand même (passe-droit)",
	Description     = "Description",
	Weapons         = "Équipement",
	NoDescription   = "Aucune description pour ce métier.",
	NoWeapons       = "Aucun équipement fourni.",
	Models          = "Apparences",
	Unlimited       = "Illimité",
	CitizenHint     = "Pas besoin d'un métier dédié : la grande majorité des activités illégales (drogue, braquages, vols, imprimantes...) se jouent en {job}.",
	DontShowAgain   = "Ne plus afficher",

	 
	SearchItem      = "Rechercher un article",
	PickItem        = "Choisis un article dans la liste.",
	BuyFor          = "Acheter pour {price}",
	MaxOwned        = "Max. {max}",
	Ultra           = "Ultra",
	AmmoGiven       = "{amount} munitions",
	Energy          = "+{energy} d'énergie",
	Price           = "Prix",
	Entities        = "Entités",
	Guns            = "Armes",
	Shipments       = "Cargaisons",
	Ammo            = "Munitions",
	Food            = "Nourriture",
	NoItem          = "Aucun article ne correspond",
	NoItemDesc      = "Essayez un autre terme de recherche.",
	CannotAfford    = "Fonds insuffisants",
}

 
 
 
 
function MRP_F4.T(key, vars)
	local text = MRP_F4.L[key] or key

	if not vars then return text end

	return (text:gsub("{(%w+)}", function(name)
		local value = vars[name]
		return value ~= nil and tostring(value) or ("{" .. name .. "}")
	end))
end

