-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_modules/mrp_boutique/sh_descriptions.lua




















MRP = MRP or {}
MRP.Boutique = MRP.Boutique or {}

local B = MRP.Boutique

B.Descriptions = {
     
    buyprinterrack = "Un meuble de six baies pour ranger vos machines. Posez une imprimante contre le rack, elle s'y range toute seule. Son écran récupère toutes les réserves et recharge toutes les batteries d'un coup, et il encaisse les tirs à la place des machines. Il ne protège ni du piratage ni de la saisie.",

    buyprinter_bronze = "L'entrée de gamme. Lente, peu de réserve, elle ne fera la fortune de personne, mais c'est la machine de ceux qui commencent : elle apprend à recharger, à vider et à cacher une imprimante avant d'y risquer plus gros.",

    buyprinter_argent = "Le premier vrai pas. Elle imprime nettement plus que la Bronze pour un entretien à peine plus lourd. C'est la machine qui commence à rapporter, et donc celle qui commence à attirer les curieux.",

    buyprinter_or = "Le milieu de gamme sérieux. Un rendement qui fait une différence sur une soirée, à condition de passer vider sa réserve à temps. À ce niveau, un piratage ou une saisie coûte cher : choisissez bien où vous la posez.",

    buyprinter_emeraude = "Une machine de professionnel. Elle tourne vite et rapporte gros, ce qui en fait une cible de choix pour les pirates comme pour la police. Pensez au blindage et aux alertes.",

    buyprinter_platine = "Le haut de gamme. Elle imprime en une heure ce que les petites machines font en une soirée. Ceux qui la possèdent ont rarement besoin de s'en vanter : sa vapeur et son bruit s'en chargent.",

    buyprinter_diamant = "La plus rapide de la ville, réservée aux réseaux bien installés. Elle rapporte une fortune et fait de son propriétaire la cible prioritaire de tout le monde. On ne la pose pas sans un lieu sûr et de quoi la défendre.",

     
    buytablettegrowop = "La tablette du cultivateur, et la porte d'entrée de la culture : pots, terre, lampes, graines et machines s'achètent depuis son écran. Elle ne se jette pas et se perd à la mort. Gardez-la pour vous.",

     
    buytentemeth = "Une tente à monter où vous voulez : l'abri du labo, à l'écart des regards. On y installe les machines de la cuisine, et on la replie quand il faut partir.",

    buyequipementmeth = "La caisse qui fournit le labo. Elle sert à poser les machines de la cuisine (mélangeur, four, filtre, congélateur, table d'emballage…) là où vous les voulez. Sans elle, pas de labo.",

    buyplaquemeth = "Un plateau de congélation. Le produit liquide y est versé pour durcir dans le congélateur avant d'être cassé et emballé. Plusieurs plateaux, c'est un labo qui ne s'arrête pas.",

    buybriseglacemeth = "Une amélioration de la table d'emballage : le produit congelé est cassé et mis en sachets tout seul, sans passer chaque plateau à la main. Cher, mais c'est ce qui sépare un petit labo d'une vraie production.",

    buypalettemeth = "Une palette pour regrouper les caisses de produit et les charger d'un seul bloc dans un véhicule. Indispensable quand la production dépasse ce qu'on peut porter à la main.",

     
    buyfentanyl_reactor = "Le cœur du laboratoire : c'est ici que les précurseurs et le solvant réagissent sous la chaleur. Il se pilote à la main (chauffe, vanne, vidange) et ne pardonne pas l'inattention.",

    buyfentanyl_hood = "La hotte aspire les vapeurs du réacteur dans sa zone. Sans elle, celui qui cuisine respire ce qu'il fabrique, et le produit perd en qualité.",

    buyfentanyl_dryer = "L'étuve sèche le produit sorti du réacteur jusqu'à en faire une poudre. On y glisse les bacs, on referme la porte et on attend.",

    buyfentanyl_scale = "La balance pèse la poudre au milligramme près. Un mauvais dosage, et ce sont vos clients qui tombent.",

    buyfentanyl_press = "La presse transforme la poudre et le liant en cachets, au dosage choisi. Les cachets s'ensachent ensuite avec une boîte de sachets amenée contre son bac.",

    buyfentanyl_crate = "Un fût de précurseurs chimiques, la matière première de toute la chaîne. On le verse dans le réacteur.",

    buyfentanyl_solvent = "Un bidon de solvant à verser dans le réacteur avec les précurseurs. Pas de solvant, pas de réaction.",

    buyfentanyl_binder = "Le liant qui tient la poudre en cachets. Il se charge dans la presse avec la poudre pesée.",

    buyfentanyl_jar = "Un bocal pour recueillir la poudre sèche et l'amener jusqu'à la balance.",

    buyfentanyl_bags = "Une boîte de sachets pour conditionner les cachets à la sortie de la presse. Chaque sachet fermé arrive directement dans vos mains, prêt à être rangé.",

    buyfentanyl_ppe = "Combinaison, gants et masque. Elle protège celui qui manipule le produit des expositions qui mènent à l'overdose. Un cuisinier prudent ne s'en passe pas.",

     
    buydronejammer = "Un brouilleur qui coupe la liaison des drones de police à proximité. Posé près d'un labo ou d'une planque, il aveugle l'œil du ciel.",

    mrp_bank_hacktool = "Un boîtier électronique pour pirater les distributeurs, les fourgons de la banque, son terminal de sécurité et l'alarme d'une bijouterie. C'est l'outil des braqueurs, et la police sait le reconnaître.",

    weapon_r_restrains = "Des liens en plastique pour immobiliser quelqu'un les mains dans le dos. Rapides à poser, difficiles à défaire seul.",

     
    tipjar = "Un pot à poser sur votre comptoir ou à côté de vous : les passants y glissent ce qu'ils veulent. Idéal pour un musicien, un barman ou un commerce qui soigne son accueil.",

    buyterminal = "Un terminal de paiement sans contact pour votre commerce. Vous tapez le montant, le client paie par carte, sans liquide.",

    buycctvcamera = "Une caméra à fixer pour surveiller une entrée, un comptoir ou un entrepôt. Elle se regarde depuis un moniteur de surveillance.",

    buycctvmonitor = "L'écran qui affiche vos caméras de surveillance. Posez-le dans un bureau ou une arrière-boutique pour garder un œil sur tout.",

    mrp_fentanyl_naloxone = "Un antidote à injecter en cas d'overdose aux opioïdes. Il peut ramener quelqu'un qui est en train de partir.",

    weapon_mrp_talkie = "Un talkie-walkie pour parler à votre groupe sur une fréquence choisie, où que vous soyez en ville.",

    weapon_mrp_scanner = "Un scanner qui capte la bande libre et les canaux de la police et des secours. Savoir où ils vont avant qu'ils arrivent n'a pas de prix.",

     
    buybucheron_mill = "La scie de tête débite les grumes en planches ou en bûches. Amenez une grume contre la trémie, la lame fait le reste. C'est l'outil qui transforme le bois coupé en marchandise.",

    buybucheron_pallet = "Une palette à poser au bout de la scie : elle reçoit la production, se charge sur n'importe quel véhicule et se vend au négociant.",

    buybucheron_jerrican = "L'essence de vos machines. Sans carburant, la scie s'arrête.",

     
    buycooking_fridge = "Le réfrigérateur garde vos ingrédients au frais. C'est le premier poste de toute cuisine.",

    buycooking_board = "Le plan de travail, où l'on découpe et prépare les ingrédients avant la cuisson.",

    buycooking_stove = "Le fourneau, pour tout ce qui se cuit à la poêle ou à la casserole.",

    buycooking_oven = "Le four, pour les plats qui demandent une cuisson longue.",

    buycooking_pass = "La passe, où les plats terminés attendent d'être servis. C'est là que la cuisine rencontre la salle.",

    buycooking_kiosk = "Une borne où les clients passent commande seuls. Les commandes arrivent en cuisine sans personne au comptoir.",

     
    stungun = "Des cartouches pour recharger le taser de service.",
}

 
function B.Description(item)
    if not istable(item) then return nil end

    local d = item.description
    if isstring(d) and string.Trim(d) ~= "" then return d end

    return B.Descriptions[item.cmd or ""]
        or B.Descriptions[item.entity or ""]
        or B.Descriptions[item.ammoType or ""]
end

