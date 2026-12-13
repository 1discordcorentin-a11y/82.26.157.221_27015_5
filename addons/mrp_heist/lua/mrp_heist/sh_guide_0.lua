-- oink.industries
-- lua source: addons/mrp_heist/lua/mrp_heist/sh_guide.lua

















MRP_Heist = MRP_Heist or {}

local H = MRP_Heist

H.GuideClass = "mrp_heist_guide"
H.GuideImages = "modernlyrp/heist_guide/"

H.GuideChapters = H.GuideChapters or {}

 
 
 
 
 
function H.RegisterGuideChapter(def)
	assert(istable(def) and isstring(def.id) and istable(def.pages), "chapitre invalide")

	H.GuideChapters[def.id] = def
end

 
function H.GuideChapterList()
	local out = {}

	for _, c in pairs(H.GuideChapters) do out[#out + 1] = c end
	table.sort(out, function(a, b) return (a.order or 100) < (b.order or 100) end)

	return out
end

local function money(n) return MRP.Money and MRP.Money(n) or (tostring(n) .. " $") end
local function minutes(s) return math.max(1, math.Round(s / 60)) end

 
local function count(n, word) return ("%d %s%s"):format(n, word, n > 1 and "s" or "") end

 
 
 
local function robberJobsSentence()
	local J = MRP.Jobs
	if not (J and J.MetierPeut) then return "Tous les métiers peuvent braquer, sauf la police." end

	local sauf = {}

	for _, job in pairs(RPExtraTeams or {}) do
		if istable(job) and isstring(job.command) and job.command ~= "mrp_staff" and not J.MetierPeut(job.command, "braquer") then
			sauf[#sauf + 1] = job.name or job.command
		end
	end

	if #sauf == 0 then return "Tous les métiers peuvent braquer." end

	table.sort(sauf)

	return ("Tous les métiers peuvent braquer, sauf : %s."):format(table.concat(sauf, ", "))
end

 
 
 

H.RegisterGuideChapter({
	id = "intro", title = "Avant le coup", icon = "info", order = 1,
	pages = {
		{
			image = "cover_02.jpg",
			title = "Ce carnet",
			text = function()
				return "Il passe de main en main depuis des années. Il dit comment on s'y prend, " ..
					"pas comment on s'en sort.\n\n" ..
					"Un braquage ne se lance pas seul. Il faut assez de monde sur place, et des " ..
					"policiers en service : sans police en ville, personne ne bouge. " ..
					robberJobsSentence() .. " Chaque chapitre dit ce qu'il faut.\n\n" ..
					"Un seul coup à la fois dans cette ville. Et après chaque coup, réussi ou non, " ..
					"l'endroit reste sous surveillance un long moment."
			end,
		},
		{
			image = "camera_02.jpg",
			title = "Rester un inconnu",
			text = "Un visage vu, c'est un avis de recherche. Portez un masque : cagoule, bandana, " ..
				"n'importe quoi qui cache le visage, à la boutique de vêtements. Masqué, vous n'avez " ..
				"plus de nom, même pour ceux qui vous connaissent.\n\n" ..
				"/masque l'enlève ou le remet d'un geste. Enfilez-le devant la porte, pas dans la rue.\n\n" ..
				"Les caméras filment les visages découverts. Une caméra abattue ne voit plus rien ; un " ..
				"brouilleur de drone les aveugle. Arrêté, on vous retire le masque, et l'agent " ..
				"apprend votre nom.",
		},
	},
})

 
 
 

H.RegisterGuideChapter({
	id = "bank", title = "La banque", icon = "bank", order = 2,
	pages = {
		{
			image = "keypad_02.jpg",
			title = "L'entrée de service",
			text = function()
				return ("Il faut %s devant l'entrée, %s en service, et la banque au calme : %d " ..
					"minutes après le dernier coup.\n\n"):format(count(H.MinRobbers(), "braqueur"),
						count(H.MinPolice(), "policier"), minutes(H.Cooldown())) ..
					("Achetez un cracker de digicode au receleur (%s). Gardez-le sur vous, et " ..
					"appuyez sur {touche:+use} devant le digicode de l'entrée de service : il s'y plaque.\n\n" ..
					"Le rouleau fait défiler les chiffres. Arrêtez chacun quand il passe au centre, " ..
					"%d fois, de plus en plus vite. Un raté bloque la main un instant.\n\n" ..
					"Le code tombe, les portes s'ouvrent, et l'alarme part : la police arrive. " ..
					"Gardez le cracker : il resservira aux digicodes suivants."):format(money(H.CrackerPrice()), H.CrackDigits())
			end,
		},
		{
			image = "breaker_02.jpg",
			title = "Couper le courant",
			text = function()
				return ("Trouvez le disjoncteur et tenez {touche:+use} dessus : le courant tombe pendant " ..
					"%d secondes, puis le secours le relance. Il faudra alors recouper.\n\n" ..
					"Tant que le courant passe, le terminal de sécurité est intouchable. Un complice " ..
					"près du disjoncteur fait gagner beaucoup de temps."):format(math.Round(H.PowerOff()))
			end,
		},
		{
			image = "terminal_02.jpg",
			title = "Le terminal",
			text = function()
				return ("Courant coupé, un boîtier de piratage sur vous (%s chez le receleur), " ..
					"appuyez sur {touche:+use} devant le terminal.\n\n" ..
					"Le cadran tourne : arrêtez l'aiguille dans la zone, trois anneaux par manche, %d " ..
					"manches. On peut pirater à plusieurs, chacun sur son boîtier.\n\n" ..
					"Quand la sécurité tombe, le boîtier grille. La police le sait aussitôt : " ..
					"pressez-vous."):format(money(H.HackKitPrice()), H.HackRounds())
			end,
		},
		{
			image = "drill_02.jpg",
			title = "La perceuse",
			text = function()
				return ("Le receleur pose la perceuse thermique (%s) à ses pieds. Portez-la ({touche:+use}) " ..
					"jusqu'au coffre : près du volant, {touche:+use} la monte. Elle perce seule, environ %d " ..
					"minutes.\n\n" ..
					"Elle s'enraye de temps en temps : {touche:+use} dessus pour la relancer. Ratez, et vous prenez " ..
					"une décharge.\n\n" ..
					"La police peut la saboter en tenant {touche:+use} dessus : elle recule. Quelqu'un doit la " ..
					"garder. Percée, elle tombe, et le coffre s'ouvre."):format(money(H.DrillPrice()), minutes(H.DrillTime()))
			end,
		},
		{
			image = "vault_02.jpg",
			title = "Le coffre",
			text = function()
				return ("Un sac en main (%s pièce chez le receleur), tenez {touche:+use} sur une étagère : les " ..
					"liasses s'enchaînent jusqu'à ce que le sac soit plein. Une liasse pèse 1, un " ..
					"lingot 3, un sac porte %d : venez à plusieurs, ou faites des allers-retours.\n\n" ..
					"Un sac plein ne rentre pas dans le sac à dos : chargez-le dans le coffre d'un véhicule.\n\n" ..
					"Les lingots, c'est le Gold des clients de la banque en ligne à ce moment-là. Il " ..
					"leur revient si vous ne le revendez pas.\n\n" ..
					"Un sac plein ralentit. Clic droit pour le poser."):format(money(H.BagPrice()), H.BankBagCapacity())
			end,
		},
		{
			image = "fence_02.jpg",
			title = "Filer, et revendre",
			text = function()
				return "Un sac se range dans le coffre d'une voiture ou dans le sac à dos. Abattu, " ..
					"arrêté ou déconnecté, son porteur le perd, et la police saisit ce qui traîne.\n\n" ..
					"Le receleur rachète les sacs sur-le-champ, {touche:+use} avec le sac en main. L'argent va aux " ..
					"braqueurs présents, les lingots paient en Gold.\n\n" ..
					("Au bout de %d minutes de braquage, ce qui n'est pas revendu ne vaut plus rien : " ..
					"c'est tracé."):format(minutes(H.MaxDuration()))
			end,
		},
	},
})

