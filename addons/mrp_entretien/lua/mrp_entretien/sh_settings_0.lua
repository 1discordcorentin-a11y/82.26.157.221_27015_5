-- oink.industries
-- lua source: addons/mrp_entretien/lua/mrp_entretien/sh_settings.lua








local E = MRP_Entretien

E.ADDON = "mrp_entretien"
E.PRIV_VISITE = "mrp_entretien_visite"







E.Verrous = {
	{
		key = "v_metier", label = "Métier et personnage",
		help = "Ni changer de métier, ni de nom, ni de personnage. Un changement imposé par le staff (ulx, tableau des joueurs) passe.",
		hooks = { "playerCanChangeTeam", "canChangeJob", "CanChangeRPName", "MRP_Char.CanLoad", "MRP_Char.CanCreate" },
	},
	{
		key = "v_objets", label = "Objets, armes et outils",
		help = "Ni poser, ni ramasser, ni lâcher, ni sortir quoi que ce soit (props, entités, armes, outils, physgun, inventaire, poche).",
		hooks = { "PlayerSpawnProp", "PlayerSpawnSENT", "PlayerSpawnSWEP", "PlayerGiveSWEP", "PlayerSpawnVehicle", "PlayerSpawnNPC",
			"PlayerSpawnEffect", "PlayerSpawnRagdoll", "PlayerSpawnObject", "CanTool", "CanProperty", "PhysgunPickup",
			"GravGunPickupAllowed", "AllowPlayerPickup", "PlayerCanPickupWeapon", "PlayerCanPickupItem", "canDropWeapon",
			"canPocket", "CanDrive", "CanPlayerUnfreeze", "PlayerUse" },
		inventaire = true,
	},
	{
		key = "v_achats", label = "Achats",
		help = "Aucun achat : F4, armurier, magasins.",
		hooks = { "canBuyPistol", "canBuyAmmo", "canBuyShipment", "canBuyCustomEntity", "canBuyVehicle",
			"MRP_NPCStore.CanBuy", "MRP_GunShop.CanBuy" },
	},
	{
		key = "v_roleplay", label = "Gestes de jeu de rôle",
		help = "Ni annonce, ni vote, ni destitution, ni avis de recherche, ni mandat, ni arrestation, ni crochetage, ni clés.",
		hooks = { "canAdvert", "canStartVote", "canDemote", "canArrest", "canLockpick", "canKeysLock", "canKeysUnlock", "canEditLaws",
			"canRequestWarrant", "canWanted" },
		actor = { canRequestWarrant = 2, canWanted = 2 },
	},
	{
		key = "v_vehicule", label = "Véhicules",
		help = "Ne monter dans aucun véhicule.",
		hooks = { "CanPlayerEnterVehicle" },
	},
	{
		key = "v_suicide", label = "Suicide",
		help = "Ni « kill » en console ni autre moyen de mourir pour couper court.",
		hooks = { "CanPlayerSuicide" },
	},
	{
		key = "v_degats", label = "Dégâts et contraintes",
		help = "Un convoqué ne reçoit ni ne donne aucun dégât, et personne ne peut le menotter, le taser, l'attacher ou le fouiller.",
	},
	{
		key = "v_sortie", label = "Sortie de la salle",
		help = "Le convoqué ne peut pas quitter la salle d'entretien avant la fin (menu des appartements, sortie, noclip).",
	},
	{
		key = "v_biens", label = "Ses biens à l'abri",
		help = "Pendant l'entretien, ses véhicules sortis et les portes de ses propriétés restent verrouillés : " ..
			"personne ne peut les crocheter, les forcer au bélier, les ouvrir avec des clés ni revendre ses véhicules au receleur. " ..
			"À la fin, ce qui était ouvert avant l'entretien est rouvert.",
	},
}









function E.Protege(ent)
	return IsValid(ent) and ent:GetNW2Bool("MRPEntretienProtege", false) == true
end

E.MSG_BIENS = "Son propriétaire est en entretien avec le staff : on n'y touche pas pour l'instant."

hook.Add("canLockpick", "MRP_Entretien.Biens", function(ply, ent)
	if not E.Protege(ent) then return end

	if SERVER and IsValid(ply) and (ply.MRP_EntretienRefus or 0) < CurTime() then
		ply.MRP_EntretienRefus = CurTime() + 3
		MRP.NotifyPlayer(ply, E.MSG_BIENS, "warning", 4)
	end

	return false
end, HOOK_HIGH)

if not MRP.Settings then return end

local S = MRP.Settings

S.Addon(E.ADDON, "Entretiens",
	"Les entretiens du staff (sReport) : une salle hors de la carte pour chaque entretien, et ce que les convoqués ne peuvent pas faire.",
	"users")

S.Section(E.ADDON, "salle", "La salle")

S.Register(E.ADDON, {
	key = "salles", type = "bool", default = true,
	label = "Une salle hors de la carte par entretien",
	help = "Chaque entretien a sa propre salle, rangée hors de la carte : les autres joueurs n'y voient ni n'y entendent rien, " ..
		"et les armes restent rangées dans la ville jusqu'à la fin. Éteint : les places d'entretien de sReport (Administration > Tickets).",
})

S.Register(E.ADDON, {
	key = "bandeau", type = "bool", default = true,
	label = "Bandeau « Entretien en cours » pour le convoqué",
	help = "Un bandeau discret en haut de l'écran rappelle au convoqué qu'il est en entretien, et avec qui.",
})

S.Register(E.ADDON, {
	key = "visiter", type = "action",
	label = "Visiter une salle d'entretien",
	help = "Ouvre une salle vide et t'y emmène, pour la voir. Ressors par « Quitter la visite » ou en sortant en noclip.",
	button = "Visiter", icon = "eye", variant = "primary",
	onClick = CLIENT and function()
		net.Start("mrp_entretien.Visite") net.WriteBool(true) net.SendToServer()
	end or nil,
})

S.Register(E.ADDON, {
	key = "quitter_visite", type = "action",
	label = "Quitter la visite",
	button = "Quitter", icon = "logout", variant = "secondary",
	onClick = CLIENT and function()
		net.Start("mrp_entretien.Visite") net.WriteBool(false) net.SendToServer()
	end or nil,
})

S.Section(E.ADDON, "verrous", "Les convoqués",
	"Ce qu'un joueur convoqué ne peut pas faire tant que l'entretien dure. Le staff de l'entretien n'est jamais concerné.")

for _, v in ipairs(E.Verrous) do
	S.Register(E.ADDON, { key = v.key, type = "bool", default = true, label = v.label, help = v.help })
end

function E.Get(key)
	local v = S.Get(E.ADDON, key)

	if v == nil then return true end

	return v
end

MRP.RegisterPrivilege(E.PRIV_VISITE, "admin", "Visiter une salle d'entretien vide (mrp_config > Entretiens)")

