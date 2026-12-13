-- oink.industries
-- lua source: addons/mrp_tuto/lua/mrp_tuto/sh_settings.lua

















MRP_Tuto = MRP_Tuto or {}

local CFG = MRP_Tuto.Config

 
 
 
 
 
 

local function setting(key, fallback)
	if not MRP.Settings then return fallback end

	local value = MRP.Settings.Get("mrp_tuto", key)

	if value == nil then return fallback end

	return value
end

 
function MRP_Tuto.OpenDelay()
	return math.Clamp(tonumber(setting("open_delay", CFG.OpenDelay)) or 4, 0, 30)
end

 
function MRP_Tuto.ReplayOnUpdate()
	return setting("replay_on_update", CFG.ReplayOnUpdate) == true
end

 
 
 
 
 
function MRP_Tuto.ImageDomains()
	if MRP.ImgHosts then return MRP.ImgHosts() end

	return CFG.ImageDomains or {}
end

 
if MRP.Settings and MRP.Settings.Defs and MRP.Settings.Defs.mrp_tuto then
	MRP.Settings.Defs.mrp_tuto.image_domains = nil
	if MRP.Settings.Order.mrp_tuto then table.RemoveByValue(MRP.Settings.Order.mrp_tuto, "image_domains") end
end

 
 
 

if not MRP.Settings then return end

MRP.Settings.Addon("mrp_tuto", "Tutoriels de métier",
	"Ce qu'un joueur voit à sa première prise de poste.", "license")

MRP.Settings.Register("mrp_tuto", {
	key = "open_delay",
	type = "number",
	default = CFG.OpenDelay,
	min = 0, max = 30, decimals = 0, suffix = " s",
	label = "Délai avant ouverture",
	help = "Le joueur vient d'apparaître : lui poser une fenêtre sur les yeux " ..
		"dans la seconde est désagréable, et il n'a encore rien vu de ce dont " ..
		"on lui parle.",
})

MRP.Settings.Register("mrp_tuto", {
	key = "replay_on_update",
	type = "bool",
	default = CFG.ReplayOnUpdate,
	label = "Reproposer un tutoriel modifié",
	help = "Ne s'applique jamais à un joueur qui a coché « ne plus afficher » : " ..
		"son choix l'emporte sur les mises à jour.",
})

MRP.Settings.Register("mrp_tuto", {
	key = "edit",
	type = "action",
	label = "Contenu des tutoriels",
	help = "Une étape par idée : légende, titre, texte et illustration. " ..
		"Même fenêtre que la commande /tutoedit.",
	button = "Ouvrir l'éditeur",
	icon = "edit",
	variant = "primary",
	onClick = CLIENT and function() MRP_Tuto.OpenEditor() end or nil,
})

MRP.Settings.Register("mrp_tuto", {
	key = "reset_all",
	type = "action",
	label = "Historique des joueurs",
	help = "Efface ce que tout le monde a déjà vu : chacun se verra reproposer " ..
		"le tutoriel de son métier, y compris ceux qui avaient refusé.",
	button = "Tout reproposer",
	icon = "refresh",
	variant = "danger",
	onClick = CLIENT and function()
		MRP.Confirm("Tout reproposer",
			"Tous les joueurs reverront le tutoriel de leur métier, y compris " ..
			"ceux qui avaient demandé à ne plus le voir.", function()
				net.Start("mrp_tuto.ResetAll")
					net.WriteString("")    
				net.SendToServer()
			end)
	end or nil,
})

MRP.Settings.Register("mrp_tuto", {
	key = "guide_reset",
	type = "action",
	label = "Parcours guidés d'un joueur",
	help = "Oublie ce qu'un joueur connecté a déjà fait et ce qu'il avait en " ..
		"cours : ses parcours lui seront proposés comme au premier jour.",
	button = "Choisir un joueur",
	icon = "refresh",
	onClick = CLIENT and function()
		local choices = {}

		for _, ply in ipairs(player.GetHumans()) do
			choices[#choices + 1] = { label = MRP.NomStaff(ply), data = ply }
		end

		if #choices == 0 then return MRP.Notify("Aucun joueur connecté.", "info") end

		 
		MRP.Choose("Parcours d'un joueur", choices, function(_, _, ply)
			if not IsValid(ply) then return end

			net.Start("mrp_tuto.GuideResetFor")
				net.WriteEntity(ply)
			net.SendToServer()
		end)
	end or nil,
})

