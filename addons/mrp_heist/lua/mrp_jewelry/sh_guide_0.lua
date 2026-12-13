-- oink.industries
-- lua source: addons/mrp_heist/lua/mrp_jewelry/sh_guide.lua









MRP_Jewelry = MRP_Jewelry or {}

local J = MRP_Jewelry
local H = MRP_Heist

if not (H and H.RegisterGuideChapter) then return end

local function money(n) return MRP.Money and MRP.Money(n) or (tostring(n) .. " $") end
local function minutes(s) return math.max(1, math.Round(s / 60)) end

 
local function count(n, word) return ("%d %s%s"):format(n, word, n > 1 and "s" or "") end
local function percent(x) return math.Round(x * 100) end

 
local function jewelerJobExists()
	for _, job in pairs(RPExtraTeams or {}) do
		if istable(job) and job.mrpJeweler == true then return true end
	end

	return false
end

H.RegisterGuideChapter({
	id = "jewelry", title = "La bijouterie", icon = "sparkle", order = 3,
	pages = {
		{
			image = "jewelry_night_02.jpg",
			title = "Deux façons de faire",
			text = function()
				return ("Le contraire de la banque : quelques minutes, du verre qui éclate, et un " ..
					"choix dès l'entrée. Il faut %s, %s en service, et une boutique au calme : %d " ..
					"minutes après le dernier coup.\n\n"):format(count(J.MinRobbers(), "braqueur"),
						count(J.MinPolice(), "policier"), minutes(J.Cooldown())) ..
					"De jour, la boutique est ouverte : on entre par la porte, arme au poing.\n\n" ..
					"De nuit, elle est fermée : on entre par la porte de service, derrière, en crackant " ..
					"son digicode (cracker de digicode, comme à la banque et au casino). Seule la nuit, " ..
					"alarme coupée, ouvre la vitrine de prestige, le Cœur de Rockford."
			end,
		},
		{
			image = "hammer_02.jpg",
			title = "À la brutale",
			text = function()
				local w = J.Clerk()
				return ("Arme en main, {touche:+use} sur %s : %s lève les mains. Ne %s lâchez pas des "):format(w.le, w.il, w.lo) ..
					("yeux. Si personne ne %s tient en joue, %s presse l'alarme sous le comptoir, et "):format(w.lo, w.il) ..
					("vous n'en saurez rien. %s retient aussi les visages découverts.\n\n"):format(w.Il) ..
					((J.SafeCount and J.SafeCount() > 0 and J.SafeOpenMode() ~= "never")
						and ("Tenu%s en joue, %s ouvre le coffre-fort de la boutique : sac en main, {touche:+use} dessus "):format(w.e, w.il) ..
							"pour prendre les pièces fines qu'il garde.\n\n" or "") ..
					("Les vitrines cèdent en trois coups de marteau brise-vitre (%s chez le receleur) " ..
					"ou trois balles : il faut frapper, rien ne se brise à mains nues.\n\n"):format(money(J.CrowbarPrice())) ..
					"Le verre et les coups de feu s'entendent : les voisins appellent la police au bout " ..
					"d'un moment." ..
					(jewelerJobExists() and " Si le bijoutier est là, il a un bouton d'alarme : tenez-le " ..
						"en joue lui aussi." or "")
			end,
		},
		{
			image = "cutter_02.jpg",
			title = "En douceur",
			text = function()
				return ("La nuit, l'alarme est armée. Désarmez-la au boîtier d'alarme, {touche:+use} avec un " ..
					"boîtier de piratage sur vous : %d manches, à plusieurs si vous voulez. Le boîtier " ..
					"grille à la fin.\n\n"):format(J.HackRounds()) ..
					"Tant qu'elle est armée, les caméras cherchent les silhouettes : un œil se remplit " ..
					"sous votre viseur quand l'une d'elles vous voit. Plein, la sirène hurle, masque ou " ..
					"pas.\n\n" ..
					("Puis le coupe-verre (%s), EN MAIN : {touche:+use} sur une vitrine, trois passes lentes, sans " ..
					"un bruit. Trois ratés sur la même vitre et elle se fend."):format(money(J.CutterPrice())) ..
					(J.AlertDeadline and J.AlertDeadline() > 0 and
						("\n\nMême sans un bruit, la police finit par savoir : %s après le début du coup au plus tard.")
							:format(MRP.FormatDuration(J.AlertDeadline())) or "")
			end,
		},
		{
			image = "laser_02.jpg",
			title = "Le Cœur de Rockford",
			text = "Un diamant seul sur son piédestal, sous verre blindé et sous lasers. Les balles et " ..
				"le marteau n'y font rien.\n\n" ..
				"Alarme désarmée, coupe-verre en main, {touche:+use} sur la vitrine : cinq faisceaux à franchir " ..
				"un par un. Effleurer un laser se pardonne deux fois ; au troisième, l'alarme part " ..
				"quand même, le capteur de la vitrine est autonome.\n\n" ..
				"Dès que la police sait, un rideau blindé tombe sur le Cœur. Il faut donc que personne " ..
				"n'ait rien vu.",
		},
		{
			image = "ink_02.jpg",
			title = "Le sac, et la revente",
			text = function()
				return "Sac en main, tenez {touche:+use} sur une vitrine ouverte : les bijoux s'enchaînent jusqu'au " ..
					"sac plein.\n\n" ..
					("Un sac sur %d cache une cartouche d'encre, que rien ne signale. Elle éclate quand " ..
					"vous sortez de la boutique : vous voilà bleu pendant %d minutes, visible de tous, " ..
					"même masqué, le butin abîmé de %d %%, et la police sait où.\n\n"):format(
						math.max(1, math.Round(1 / math.max(J.DyeChance(), 0.01))), minutes(J.DyeTime()), percent(J.DyeLoss())) ..
					"Le receleur de la banque rachète les bijoux. Plus on lui en apporte, moins il paie : " ..
					"le marché sature, puis se remet avec le temps."
			end,
		},
	},
})

