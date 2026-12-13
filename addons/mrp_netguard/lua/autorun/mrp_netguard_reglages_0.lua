-- oink.industries
-- lua source: addons/mrp_netguard/lua/autorun/mrp_netguard_reglages.lua












AddCSLuaFile()

if SERVER then AddCSLuaFile("mrp_netguard/cl_reglages.lua") end

MRP_NetGuard = MRP_NetGuard or {}

local G = MRP_NetGuard

 
 
G.Bornes = {
	Global  = { burst = { 10, 5000 }, rate = { 5, 2000 } },
	Message = { burst = { 5, 2000 },  rate = { 1, 1000 } },
	Command = { burst = { 5, 1000 },  rate = { 1, 500 } },
	Chat    = { burst = { 1, 30 },    rate = { 1, 20 } },
	Bytes   = { burst = { 64 * 1024, 16 * 1024 * 1024 }, rate = { 32 * 1024, 8 * 1024 * 1024 } },
	Ligne   = { burst = { 1, 5000 },  rate = { 1, 2000 } },
	Kick    = { 20, 5000 },
	Decay   = { 0, 100 },
}

if not (MRP and MRP.Settings and MRP.Settings.Addon) then return end

local S = MRP.Settings

S.Addon("mrp_netguard", "Garde réseau",
	"La limite posée en amont de tous les messages réseau et de toutes les commandes que les joueurs envoient au serveur : un client qui spamme ne peut plus déconnecter tout le monde.",
	"shield")

S.Register("mrp_netguard", {
	key = "ouvrir", type = "action",
	label = "Mode, budgets et exceptions",
	help = "Le mode de la garde (éteinte, observe, applique), ce que chaque joueur peut envoyer, et les messages ou commandes qui ont droit à plus. Tout s'applique tout de suite. Les valeurs ne partent qu'à ceux qui ont l'accès « Garde réseau » : elles n'ont rien à faire chez les joueurs.",
	button = "Ouvrir les réglages", icon = "shield", variant = "primary",
	onClick = CLIENT and function() if G.OuvrirReglages then G.OuvrirReglages() end end or nil,
})

 
 
S.Register("mrp_netguard", {
	key = "eprotect", type = "action",
	label = "eProtect (anti-triche)",
	help = "Son propre limiteur de messages (relevé le 04/12 : 500 messages en 3 s par joueur, puis expulsion), "
		.. "les comptes secondaires, les VPN et les failles connues se règlent dans son menu, réservé au superadmin. "
		.. "Les captures d'écran de joueurs y sont coupées : elles passaient par le serveur de son auteur.",
	button = "Ouvrir eProtect", icon = "shield", variant = "secondary",
	onClick = CLIENT and function() RunConsoleCommand("eprotect_menu") end or nil,
})

if CLIENT then include("mrp_netguard/cl_reglages.lua") end

