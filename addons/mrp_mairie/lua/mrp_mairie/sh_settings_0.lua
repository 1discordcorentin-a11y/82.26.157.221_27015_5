-- oink.industries
-- lua source: addons/mrp_mairie/lua/mrp_mairie/sh_settings.lua








local M = MRP_Mairie
local ID = "mrp_mairie"

M.SetupPrivilege = "mrp_mairie_setup"
M.AdminPrivilege = "mrp_mairie_admin"

local function setting(key, fallback)
	local value = MRP.Settings.Get(ID, key)

	if value == nil then return fallback end

	return value
end

local function num(key, fallback, min, max)
	local value = tonumber(setting(key, fallback))

	if not value or value ~= value then return fallback end

	return math.Clamp(value, min, max)
end

local function int(key, fallback, min, max) return math.floor(num(key, fallback, min, max)) end

 
 
 

function M.PrixLicence()      return int("licence_prix", 5000, 0, 100000) end  
function M.LicenceGardee()    return setting("licence_garde", true) == true end
function M.LicenceCasier()    return setting("licence_casier", true) == true end
 
function M.RelaisGrades()
	local out = {}

	for part in string.gmatch(tostring(setting("licence_relais", "108, 2304") or ""), "[^,;%s]+") do
		local ref = math.floor(tonumber(part) or 0)
		if ref > 0 and #out < 20 then out[#out + 1] = ref end
	end

	return out
end

function M.DemandeExpire()    return int("demande_expire", 900, 60, 7200) end

 
function M.TauxMaxBase()      return int("impot_max", 15, 0, M.Limits.Taux) end
function M.TauxMax()
	if M.EstDictature and M.EstDictature() then return M.DictImpotMax() end
	return M.TauxMaxBase()
end
function M.TauxDefaut()       return int("impot_defaut", 5, 0, M.Limits.Taux) end
function M.Exemptes()         return M.JobSet(setting("impot_exempt", "mayor")) end
function M.PartAmendes()      return num("amendes_part", 0, 0, 100) / 100 end  

function M.PrimeMontant()
	if M.EstDemocratie and M.EstDemocratie() then return M.DemoPrimeMontant() end
	return int("prime_montant", 600, 0, 100000)
end
function M.PrimeDelai()       return int("prime_delai", 600, 0, 7200) end
function M.FeteMontant()      return int("fete_montant", 150, 0, 10000) end
function M.FeteDelai()        return int("fete_delai", 1800, 0, 14400) end
function M.MisePrixMax()
	if M.EstDictature and M.EstDictature() then return M.DictMisePrixMax() end
	return int("miseprix_max", 5000, 0, 100000)
end
function M.MisePrixDelai()    return int("miseprix_delai", 300, 0, 7200) end

function M.AnnonceDelai()
	if M.EstDictature and M.EstDictature() then return M.DictAnnonceDelai() end
	return int("annonce_delai", 60, 5, 3600)
end
 
function M.BandeauDelai()  return int("bandeau_delai", 60, 5, 3600) end
 
function M.BandeauAttente() return int("bandeau_attente", 5, 0, 60) end
function M.CouvreFeuDuree()
	if M.EstDictature and M.EstDictature() then return M.DictCouvreFeu() end
	return int("couvrefeu_duree", 300, 0, 3600)
end

 
function M.RegimeActif()        return setting("regime", true) == true end
function M.RegimeChoixDelai()   return int("regime_choix", 120, 0, 900) end
function M.RegimeBasculeDelai() return int("regime_bascule", 1200, 0, 14400) end
function M.DictImpotMax()       return int("dict_impot_max", 30, 0, M.Limits.Taux) end
function M.DictMisePrixMax()    return int("dict_miseprix_max", 10000, 0, 100000) end
function M.DictCouvreFeu()      return int("dict_couvrefeu", 0, 0, 3600) end
function M.DictAnnonceDelai()   return int("dict_annonce_delai", 20, 5, 3600) end
function M.DictAnnonceDuree()   return int("dict_annonce_duree", 16, 5, 60) end
function M.DictPrimeTete()      return int("dict_prime_tete", 3000, 0, 100000) end
function M.DictPrimeApres()     return int("dict_prime_apres", 300, 0, 7200) end
function M.DemoBonusPaie()      return int("demo_bonus", 5, 0, 50) end
function M.DemoPrimeMontant()   return int("demo_prime_montant", 900, 0, 100000) end
function M.DemoOrdresMaire()    return setting("demo_ordres_maire", false) == true end
function M.DestitutionActive()  return setting("destitution", true) == true end
function M.DestitutionFrais()   return int("destitution_frais", 500, 0, 100000) end
function M.DestitutionDelai()   return int("destitution_delai", 1200, 0, 14400) end
function M.DestitutionVote()    return int("destitution_vote", 60, 20, 300) end
function M.DestitutionMin()     return int("destitution_min", 3, 1, 64) end

function M.ElectionAuto()      return setting("election_auto", true) == true end
function M.ElectionFrais()     return int("election_frais", 500, 0, 100000) end
function M.ElectionCandidatures() return int("election_candidatures", 60, 15, 600) end
function M.ElectionVote()      return int("election_vote", 150, 30, 900) end
function M.ElectionDelai()     return int("election_delai", 120, 0, 3600) end
function M.NomsPublics()       return setting("noms_publics", true) == true end
function M.MaireAssassine()    return setting("maire_assassinat", true) == true end

function M.PaniqueSeuil()      return int("panique_seuil", 30, 0, 90) end
function M.PaniqueDelai()      return int("panique_delai", 20, 5, 600) end

function M.CoffrePart()        return num("coffre_part", 30, 0, 100) / 100 end
function M.CoffrePlafond()     return int("coffre_plafond", 25000, 0, 1000000) end
function M.CoffreLiasses()     return int("coffre_liasses", 10, 1, 40) end
function M.CoffreForcer()      return num("coffre_forcer", 8, 1, 60) end
function M.CoffrePrise()       return num("coffre_prise", 1.5, 0.3, 10) end
function M.CoffreOuvert()      return int("coffre_ouvert", 300, 30, 1800) end
function M.CoffreDelai()       return int("coffre_delai", 1800, 0, 14400) end
function M.CoffrePortee()      return int("coffre_portee", 160, 64, 600) end
function M.CoffreRevente()     return int("coffre_revente", 1200, 60, 7200) end
function M.CoffrePrimeSaisie() return int("coffre_prime_saisie", 0, 0, 100000) end  

function M.RanconMin()         return int("rancon_min", 500, 0, 1000000) end
function M.RanconMax()         return int("rancon_max", 15000, 0, 1000000) end

function M.JobsServices()     return M.JobSet(setting("services_jobs", "police, motard, acu, swat, commandantswat, chief, mayor, medic, chefems, pompier, chefrfd, legiste")) end

 
function M.TitreActif()       return setting("titre", true) == true end
function M.JobsTitre()        return M.JobSet(setting("titre_jobs", "mayor, gardemaire")) end

 
 
function M.TitreDe(ply)
	if not M.TitreActif() then return nil end
	local cmd = M.JobCommand(ply)
	if not cmd or not M.JobsTitre()[string.lower(cmd)] then return nil end
	 
	if M.EstMaire(ply) and M.TitreRegime then
		local t = M.TitreRegime()
		if t then return t end
	end
	local name = team.GetName(ply:Team())
	return isstring(name) and name ~= "" and name or nil
end

 
function M.EstService(ply)
	local cmd = M.JobCommand(ply)

	return cmd ~= nil and M.JobsServices()[string.lower(cmd)] == true
end

 
 
 

MRP.Settings.Addon(ID, "Mairie", "Demandes, licences, caisse de la ville, lois, annonces et canal des services", "flag")

MRP.RegisterPrivilege(M.SetupPrivilege, "superadmin", "Poser et retirer les postes et le coffre de la mairie")
MRP.RegisterPrivilege(M.AdminPrivilege, "superadmin", "Corriger la caisse de la ville")

local function reg(def) MRP.Settings.Register(ID, def) end
local function section(id, label, help) MRP.Settings.Section(ID, id, label, help) end

 
 
MRP.Settings.PoseButton(ID, "Les postes du bureau du maire et le coffre de la ville se posent, " ..
	"se déplacent et se retirent dans l'éditeur de pose ({touche:@mrp_pose}).")

section("licence", "Licences et demandes")

reg({ key = "licence_prix", type = "number", default = 5000, min = 0, max = 100000,  
	label = "Prix de la licence d'arme",
	help = "Payé à la demande, rendu si elle est refusée ou expire. Il va dans la caisse de la ville." })
reg({ key = "licence_garde", type = "bool", default = true,
	label = "La licence suit le personnage",
	help = "Gardée d'une session à l'autre, jusqu'à ce que la mairie la retire." })
reg({ key = "licence_casier", type = "bool", default = true,
	label = "La prison retire la licence",
	help = "Un personnage écroué perd sa licence d'arme." })
reg({ key = "licence_relais", type = "classes", kind = "grade", default = "108, 2304", maxlen = 120,
	label = "Sans maire ni chef : grades qui accordent licences et mandats",
	help = "Sans maire, le chef de police accorde les licences d'arme et les mandats de perquisition (téléphone, ordinateur du poste de police). " ..
		"Sans chef non plus, les grades cochés et ceux au-dessus prennent le relais (échelles de mrp_config > Grades). " ..
		"Au départ : Lieutenant du R.P.D. et Lieutenant de l'A.C.U. Aucun coché : personne. " ..
		"Les avis de recherche, eux, se tranchent par ceux qui ont le grade pour en lancer (mrp_config > Grades)." })
reg({ key = "demande_expire", type = "number", default = 900, min = 60, max = 7200,
	label = "Une demande expire après (s)" })

section("impot", "Impôt et amendes")

reg({ key = "impot_defaut", type = "number", default = 5, min = 0, max = M.Limits.Taux,
	label = "Impôt sur les salaires au démarrage (%)" })
reg({ key = "impot_max", type = "number", default = 15, min = 0, max = M.Limits.Taux,
	label = "Impôt maximal que le maire peut fixer (%)" })
reg({ key = "impot_exempt", type = "jobs", empty = "none", default = "mayor", maxlen = 200,
	label = "Métiers exonérés d'impôt",
	help = "Leur salaire n'est pas taxé." })
reg({ key = "amendes_part", type = "number", default = 0, min = 0, max = 100,  
	label = "Part des amendes versée à la caisse (%)",
	help = "0 par défaut : une amende est un puits, elle détruit l'argent (ECONOMIE.md §8)." })

section("depenses", "Primes, fête et mises à prix", "Ce que le maire peut dépenser depuis la caisse de la ville.")

reg({ key = "prime_montant", type = "number", default = 600, min = 0, max = 100000,
	label = "Prime aux services : montant total",
	help = "Partagé entre la police et les médecins en ligne (le maire exclu)." })
reg({ key = "prime_delai", type = "number", default = 600, min = 0, max = 7200,
	label = "Prime aux services : délai entre deux (s)" })
reg({ key = "fete_montant", type = "number", default = 150, min = 0, max = 10000,
	label = "Fête de la ville : cadeau par habitant" })
reg({ key = "fete_delai", type = "number", default = 1800, min = 0, max = 14400,
	label = "Fête de la ville : délai entre deux (s)" })
reg({ key = "miseprix_max", type = "number", default = 5000, min = 0, max = 100000,
	label = "Mise à prix maximale" })
reg({ key = "miseprix_delai", type = "number", default = 300, min = 0, max = 7200,
	label = "Mise à prix : délai entre deux (s)",
	help = "Empêche un maire et un agent complices de vider la caisse en boucle sur le même suspect." })

section("annonces", "Annonces et couvre-feu")

reg({ key = "annonce_delai", type = "number", default = 60, min = 5, max = 3600,
	label = "Délai entre deux annonces (s)" })
reg({ key = "bandeau_delai", type = "number", default = 60, min = 5, max = 3600,
	label = "Impôt et lois : un bandeau au plus toutes les (s)",
	help = "Les changements faits entre-temps se regroupent : la ville ne voit que le dernier impôt et le compte des nouvelles lois." })
reg({ key = "bandeau_attente", type = "number", default = 5, min = 0, max = 60,
	label = "Impôt et lois : attente avant le bandeau (s)",
	help = "Le temps que le maire finisse de régler : un impôt changé trois fois de suite ne s'annonce qu'une fois." })
reg({ key = "couvrefeu_duree", type = "number", default = 300, min = 0, max = 3600,
	label = "Le couvre-feu se lève tout seul après (s)",
	help = "0 : il dure jusqu'à ce que le maire le lève." })

section("election", "Élections")

reg({ key = "election_auto", type = "bool", default = true,
	label = "Élection automatique quand le fauteuil est vide",
	help = "Le maire part, démissionne ou est assassiné : les candidatures s'ouvrent toutes seules." })
reg({ key = "election_frais", type = "number", default = 500, min = 0, max = 100000,
	label = "Frais de candidature",
	help = "Versés à la caisse de la ville, jamais rendus." })
reg({ key = "election_candidatures", type = "number", default = 60, min = 15, max = 600,
	label = "Durée des candidatures (s)" })
reg({ key = "election_vote", type = "number", default = 150, min = 30, max = 900,
	label = "Durée du vote (s)" })
reg({ key = "election_delai", type = "number", default = 120, min = 0, max = 3600,
	label = "Délai avant de relancer une élection sans candidat (s)" })
reg({ key = "noms_publics", type = "bool", default = true,
	label = "Le maire et les candidats sont connus de tous",
	help = "Leur nom s'affiche pour tout le monde sans présentation (tableau des joueurs, tchat, annonces), le temps du mandat ou de l'élection. Décoché : ils restent des inconnus pour qui ne les a pas rencontrés." })
reg({ key = "maire_assassinat", type = "bool", default = true,
	label = "Le maire assassiné perd son mandat",
	help = "Tué par un autre joueur, il redevient citoyen et une élection anticipée s'ouvre." })

section("regime", "Régime : démocratie ou dictature",
	"Le maire élu choisit son régime à son installation, puis peut en changer depuis son bureau. " ..
	"Les habitants le lisent au guichet (onglet Lois) et dans l'application Mairie.")

reg({ key = "regime", type = "bool", default = true,
	label = "Le maire choisit son régime",
	help = "Décoché : ni démocratie ni dictature, la mairie fonctionne comme avant (réglages ci-dessus)." })
reg({ key = "regime_choix", type = "number", default = 120, min = 0, max = 900,
	label = "Temps pour choisir à l'installation (s)",
	help = "Sans choix, la ville reste en démocratie. Pendant ce temps, changer d'avis ne compte pas comme une bascule." })
reg({ key = "regime_bascule", type = "number", default = 1200, min = 0, max = 14400,
	label = "Délai entre deux changements de régime (s)" })

reg({ key = "dict_impot_max", type = "number", default = 30, min = 0, max = M.Limits.Taux,
	label = "Dictature : impôt maximal (%)" })
reg({ key = "dict_miseprix_max", type = "number", default = 10000, min = 0, max = 100000,
	label = "Dictature : mise à prix maximale" })
reg({ key = "dict_couvrefeu", type = "number", default = 0, min = 0, max = 3600,
	label = "Dictature : le couvre-feu se lève tout seul après (s)",
	help = "0 : il dure jusqu'à ce que le dictateur le lève (ou quitte la mairie)." })
reg({ key = "dict_annonce_delai", type = "number", default = 20, min = 5, max = 3600,
	label = "Dictature : délai entre deux annonces (s)" })
reg({ key = "dict_annonce_duree", type = "number", default = 16, min = 5, max = 60,
	label = "Dictature : durée d'affichage d'une annonce (s)",
	help = "La propagande reste plus longtemps à l'écran (9 s en démocratie)." })
reg({ key = "dict_prime_tete", type = "number", default = 3000, min = 0, max = 100000,
	label = "Dictature : prime sur la tête du dictateur",
	help = "Payée par la caisse de la ville au joueur qui le tue (le reste de la caisse s'il y a moins). 0 : pas de prime." })
reg({ key = "dict_prime_apres", type = "number", default = 300, min = 0, max = 7200,
	label = "Dictature : la prime n'est due qu'après (s)",
	help = "Le temps que la dictature doit avoir duré : un maire qui bascule pour se faire tuer par un complice ne vide pas la caisse." })

reg({ key = "demo_bonus", type = "number", default = 5, min = 0, max = 50,
	label = "Démocratie : bonus sur les salaires (%)",
	help = "Ajouté à la paie de chaque habitant, maire excepté. 0 : pas de bonus." })
reg({ key = "demo_prime_montant", type = "number", default = 900, min = 0, max = 100000,
	label = "Démocratie : prime aux services (montant total)",
	help = "Remplace la prime ordinaire tant que la ville est en démocratie." })
reg({ key = "demo_ordres_maire", type = "bool", default = false,
	label = "Démocratie : le maire lance lui-même avis et mandats",
	help = "Décoché : en démocratie, le maire tranche les demandes des agents mais ne lance ni avis de recherche ni mandat de sa propre initiative. En dictature, il les ordonne depuis son bureau." })
reg({ key = "destitution", type = "bool", default = true,
	label = "Démocratie : vote de destitution au guichet" })
reg({ key = "destitution_frais", type = "number", default = 500, min = 0, max = 100000,
	label = "Destitution : frais pour lancer le vote",
	help = "Versés à la caisse de la ville." })
reg({ key = "destitution_delai", type = "number", default = 1200, min = 0, max = 14400,
	label = "Destitution : délai entre deux votes (s)" })
reg({ key = "destitution_vote", type = "number", default = 60, min = 20, max = 300,
	label = "Destitution : durée du vote (s)" })
reg({ key = "destitution_min", type = "number", default = 3, min = 1, max = 64,
	label = "Destitution : voix « pour » nécessaires",
	help = "Il faut plus de pour que de contre, et au moins ce nombre de pour." })

section("panique", "Alerte du maire")

reg({ key = "panique_seuil", type = "number", default = 30, min = 0, max = 90,
	label = "Alerte automatique du maire sous (% de vie)",
	help = "0 : seulement le bouton." })
reg({ key = "panique_delai", type = "number", default = 20, min = 5, max = 600,
	label = "Délai entre deux alertes du maire (s)" })

section("coffre", "Coffre de la ville", "Le braquage : maire en otage, liasses, revente au receleur.")

reg({ key = "coffre_part", type = "number", default = 30, min = 0, max = 100,
	label = "Coffre : part de la caisse qu'il contient (%)" })
reg({ key = "coffre_plafond", type = "number", default = 25000, min = 0, max = 1000000,
	label = "Coffre : butin maximal" })
reg({ key = "coffre_liasses", type = "number", default = 10, min = 1, max = 40,
	label = "Coffre : nombre de liasses",
	help = "Le butin est partagé en liasses ; une liasse pèse 1 dans un sac (mrp_heist)." })
reg({ key = "coffre_forcer", type = "number", default = 8, min = 1, max = 60,
	label = "Coffre : temps pour forcer le maire à l'ouvrir (s)" })
reg({ key = "coffre_prise", type = "number", default = 1.5, min = 0.3, max = 10,
	label = "Coffre : temps pour prendre une liasse (s)" })
reg({ key = "coffre_ouvert", type = "number", default = 300, min = 30, max = 1800,
	label = "Coffre : il se referme après (s)" })
reg({ key = "coffre_delai", type = "number", default = 1800, min = 0, max = 14400,
	label = "Coffre : délai entre deux braquages (s)" })
reg({ key = "coffre_portee", type = "number", default = 160, min = 64, max = 600,
	label = "Coffre : le maire otage doit être à moins de (unités)" })
reg({ key = "coffre_revente", type = "number", default = 1200, min = 60, max = 7200,
	label = "Coffre : le butin se revend pendant (s)",
	help = "Passé ce délai, les billets sont signalés et le receleur n'y touche plus." })
reg({ key = "coffre_prime_saisie", type = "number", default = 0, min = 0, max = 100000,  
	label = "Coffre : prime à l'agent qui saisit un sac",
	help = "Payée par la caisse, qui récupère le contenu du sac." })

section("rancon", "Rançon")

reg({ key = "rancon_min", type = "number", default = 500, min = 0, max = 1000000,
	label = "Rançon minimale" })
reg({ key = "rancon_max", type = "number", default = 15000, min = 0, max = 1000000,
	label = "Rançon maximale",
	help = "Payée par l'otage, de son portefeuille puis de son compte en banque (/payerrancon). La caisse de la ville ne paie plus." })

section("services", "Canal Services")

reg({ key = "services_jobs", type = "jobs", empty = "none", default = "police, motard, acu, swat, commandantswat, chief, mayor, medic, chefems, pompier, chefrfd, legiste", maxlen = 200,
	label = "Métiers du canal Services",
	help = "Ceux qui lisent et écrivent dans le canal du téléphone." })

section("titre", "Titre au-dessus de la tête")

reg({ key = "titre", type = "bool", default = true,
	label = "Afficher le titre",
	help = "Le nom du métier au-dessus de la tête de celui qu'on vise, lisible par tous : « Maire », « Garde du maire »." })
reg({ key = "titre_jobs", type = "jobs", empty = "none", default = "mayor, gardemaire", maxlen = 200,
	label = "Métiers qui portent un titre",
	help = "Leur nom de métier s'affiche quand on les vise, même sans les connaître." })

 
 
 







section("caisse", "Caisse de la ville")

local function action(key, def)
	def.key, def.type = key, "action"
	reg(def)
end

action("staff_caisse", {
	label = "Caisse de la ville",
	help = "Le solde, l'impôt en vigueur et le journal des mouvements ; le solde se corrige depuis la fenêtre.",
	button = "Ouvrir", icon = "money", variant = "secondary",
	onClick = CLIENT and function() M.StaffSend("caisse") end or nil,
})


