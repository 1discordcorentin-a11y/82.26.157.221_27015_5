-- oink.industries
-- lua source: addons/mrp_pause/lua/mrp_pause/cl_entries.lua








local Add = MRP_Pause.AddEntry

local function openURL(key)
	return function()
		local url = MRP_Pause.URL(key)
		if url then gui.OpenURL(url) end
	end
end

 
 
 

Add({
	id = "resume", group = "main", order = 10,
	label = "Reprendre", icon = "play",
	keepOpen = true,
	run = function(menu) menu:Close() end,
})

Add({
	id = "tebex", group = "main", order = 20,
	label = "Boutique en ligne", icon = "star", external = true,
	enabled = function() return MRP_Pause.URL("tebex_url") ~= nil end,
	badge = function() if not MRP_Pause.URL("tebex_url") then return "Bientôt" end end,
	 
	 
	run = function()
		if MRP_Gold and isfunction(MRP_Gold.LienDirect) and MRP_Gold.LienDirect() and isfunction(MRP_Gold.ChoisirPack) then
			return MRP_Gold.ChoisirPack("echap")
		end

		MRP_Pause.OpenTebex()
	end,
})

 
 
 
local function shopReady()
	local page = MRP_Pause.Pages.shop
	return page ~= nil and page.ready ~= nil and MRP_Pause.Safe(page.ready, false) == true
end

Add({
	id = "shop", group = "main", order = 30,
	label = "Boutique en jeu", icon = "bag",
	page = function() if not MRP_Pause.ShopOpen then return "shop" end end,
	badge = function() if not (MRP_Pause.ShopOpen or shopReady()) then return "Bientôt" end end,
	run = function() if MRP_Pause.ShopOpen then MRP_Pause.ShopOpen() end end,
})

Add({
	id = "options", group = "main", order = 40,
	label = "Options", icon = "settings", page = "options",
})

Add({
	id = "keys", group = "main", order = 50,
	label = "Touches", icon = "keyboard", page = "keys",
	canSee = function() return MRP.Keys ~= nil and MRP.Keys.Build ~= nil end,
})

Add({
	id = "quit", group = "bottom", order = 90,
	label = "Quitter", icon = "logout", page = "quit", tone = "danger",
})

 
 
 

Add({
	id = "f4", group = "links", order = 10,
	label = "Menu F4", icon = "menu", hint = "Métiers, achats et actions rapides.",
	canSee = function() return MRP_F4 ~= nil and MRP_F4.Open ~= nil end,
	run = function() MRP_F4.Open() end,
})

Add({
	id = "quests", group = "links", order = 20,
	label = "Quêtes et succès", icon = "flag", hint = "Ce qu'il y a à faire aujourd'hui.",
	canSee = function() return MRP_Quests ~= nil and MRP_Quests.Open ~= nil end,
	run = function() MRP_Quests.Open() end,
})

Add({
	id = "pass", group = "links", order = 30,
	label = "Passe de saison", icon = "sparkle", hint = "Paliers, récompenses et Ultra.",
	canSee = function() return MRP_Pass ~= nil and MRP_Pass.Open ~= nil end,
	run = function() MRP_Pass.Open() end,
})

 
 
 

 
 

Add({
	id = "rules", group = "links", order = 70,
	label = "Règlement", icon = "shield", hint = "Ce qui se fait en ville, et ce qui ne se fait pas.",
	external = true,
	canSee = function() return MRP_Pause.URL("rules_url") ~= nil end,
	run = openURL("rules_url"),
})

Add({
	id = "native", group = "links", order = 80,
	label = "Menu de Garry's Mod", icon = "layers", hint = "Serveurs, paramètres, addons.",
	run = function() MRP_Pause.OpenNative() end,
})

 
 
Add({
	id = "config", group = "links", order = 90,
	label = "Réglages du serveur", icon = "tool", hint = "mrp_config : réservé à la haute direction.",
	canSee = function()
		local ply = LocalPlayer()

		return MRP.OpenConfig ~= nil and IsValid(ply)
			and MRP.HasAccess ~= nil and MRP.HasAccess(ply, "mrp_settings")
	end,
	run = function() MRP.OpenConfig() end,
})

 
 
 

local Section, Option = MRP_Pause.AddOptionSection, MRP_Pause.AddOption

Section("menu", "Menu Échap", 10)
Section("interface", "Interface", 20)
Section("jeu", "En jeu", 30)
Section("son", "Son", 40)
Section("touches", "Touches et jeu", 50)

Option({
	id = "style", section = "menu", kind = "custom", order = 10,
	build = function(body, menu) return MRP_Pause.StylePicker(body, menu) end,
})

Option({
	id = "ui_scale", section = "interface", kind = "slider", order = 20,
	label = "Taille de l'interface", min = 80, max = 150, suffix = " %",
	help = "Agrandit ou réduit toutes les fenêtres du serveur. Celles déjà ouvertes suivent à leur réouverture.",
	canSee = function() return MRP.UIScale ~= nil end,
	get = function() return math.Round(MRP.UIScale() * 100) end,
	set = function(v) MRP.SetUIScale(v / 100) end,
})

Option({
	id = "hud_scale", section = "interface", kind = "slider", order = 25,
	label = "Taille du HUD", min = 60, max = 120, suffix = " %",
	help = "Vie, argent, sélecteur d'armes et tout ce qui se pose sur l'image du jeu.",
	canSee = function() return MRP.HudScaleSetting ~= nil end,
	get = function() return math.Round(MRP.HudScaleSetting() * 100) end,
	set = function(v) MRP.SetHudScale(v / 100) end,
})

Option({ id = "ui_sounds", section = "interface", order = 30, convar = "mrp_ui_sounds",
	label = "Sons de l'interface", help = "Survols, clics, fenêtres et notifications." })

Option({ id = "ui_smooth", section = "interface", order = 40, convar = "mrp_ui_smooth",
	label = "Lisser les bords", help = "Formes plus nettes, pour un coût minime." })

 
 
Option({ id = "streamer", section = "interface", order = 50, convar = "mrp_streamer",
	label = "Mode streamer",
	help = "Cache sur votre écran vos codes, numéros de compte et de carte, papiers et fréquence radio, pour diffuser en direct sans les montrer." })

Option({ id = "acc_show", section = "jeu", order = 10, convar = "mrp_accessories_show",
	label = "Accessoires des autres joueurs", help = "Chapeaux, sacs et lunettes portés autour de vous." })

Option({ id = "acc_dist", section = "jeu", order = 11, convar = "mrp_accessories_distance",
	kind = "slider", percent = true, min = 25, max = 100,
	label = "Distance d'affichage des accessoires" })

Option({ id = "combat_view", section = "jeu", order = 20, convar = "mrp_combat_vue",
	label = "Caméra d'épaule au corps à corps", help = "Poings en main, la vue passe au-dessus de l'épaule." })

Option({ id = "emote_view", section = "jeu", order = 30, convar = "mrp_emotes_thirdperson",
	label = "Se voir pendant une émote", help = "La caméra recule le temps de l'animation." })

Option({ id = "quests_hud", section = "jeu", order = 40, convar = "mrp_quests_hud",
	label = "Suivi des quêtes à l'écran" })

Option({ id = "lean_toggle", section = "jeu", order = 50, convar = "mrp_lean_toggle",
	label = "Pencher d'une seule pression", help = "Sinon, il faut maintenir la touche." })

Option({ id = "prone_double", section = "jeu", order = 60, convar = "mrp_prone_doubletap",
	label = "S'allonger en double appui", help = "Évite de se coucher par mégarde." })

Option({ id = "lab_focus", section = "jeu", order = 70, convar = "mrp_fentanyl_focus",
	label = "Laboratoire : cadrer l'appareil", help = "La caméra se centre sur le geste en cours." })

Option({ id = "radio_vol", section = "son", order = 10, convar = "mrp_radio_volume",
	kind = "slider", percent = true, label = "Volume des radios" })

Option({ id = "casino_vol", section = "son", order = 20, convar = "mrp_casino_music",
	kind = "slider", percent = true, label = "Musique du casino" })

Option({ id = "quests_snd", section = "son", order = 30, convar = "mrp_quests_sound",
	label = "Son de fin de quête" })

Option({ id = "pass_snd", section = "son", order = 40, convar = "mrp_pass_sound",
	label = "Son des paliers du passe" })

Option({ id = "fx_voix", section = "son", order = 50, convar = "mrp_fx_voix",
	label = "Voix de l'annonceur", help = "Dit à voix haute les tampons et combos des métiers (« Pile poil ! »)." })

Option({ id = "fx_voix_vol", section = "son", order = 51, convar = "mrp_fx_voix_volume",
	kind = "slider", percent = true, label = "Volume de l'annonceur" })

Option({
	id = "keys", section = "touches", kind = "button", order = 10,
	label = "Touches du serveur", help = "Toutes les actions de ModernlyRP, réglées au même endroit.",
	button = "Régler", icon = "keyboard",
	canSee = function() return MRP.Keys ~= nil and MRP.Keys.Build ~= nil end,
	run = function(menu) menu:SetPage("keys") end,
})

Option({
	id = "game_options", section = "touches", kind = "button", order = 20,
	label = "Paramètres de Garry's Mod", help = "Graphismes, son, souris et touches du jeu.",
	button = "Ouvrir", icon = "external",
	run = function() MRP_Pause.OpenNative("OpenOptionsDialog") end,
})

 
 
 

 
 
cvars.AddChangeCallback("mrp_ui_scale", function()
	timer.Simple(0, function()
		local m = MRP_Pause.Menu
		if IsValid(m) and not m:IsClosing() then m:Rebuild() end
	end)
end, "MRP_Pause.Scale")

