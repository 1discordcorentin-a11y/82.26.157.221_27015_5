-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/sh_clients.lua












MRP = MRP or {}
MRP.Clients = MRP.Clients or {}

local Cl = MRP.Clients

Cl.Class = "mrp_client"

 
Cl.NW = {
	Icon = "mrpCliIcon",        
	Text = "mrpCliText",        
	Mood = "mrpCliMood",        
	PatEnd = "mrpCliPatEnd",    
	PatLen = "mrpCliPatLen",    
	Name = "mrpCliName",        
}

Cl.Humeurs = { content = true, impatient = true, fache = true, neutre = true }

 
 
 

local Settings = MRP.Settings

if Settings then
	Settings.Addon("mrp_metiers", "Métiers",
		"Effets, clients PNJ, collections, améliorations d'outil et paie des métiers", "briefcase")

	Settings.Section("mrp_metiers", "clients", "Clients PNJ",
		"Les passants qui viennent au comptoir des métiers (cuisine, commerce, livraisons…). "
			.. "Leurs points d'apparition se posent dans l'éditeur de pose ({touche:@mrp_pose}), type « Apparition de clients ».")

	Settings.Register("mrp_metiers", {
		key = "clients_max", type = "number", default = 16, min = 0, max = 64, decimals = 0,
		label = "Clients en scène au plus",
		help = "Plafond pour tout le serveur, tous métiers confondus. Un métier qui demande un client "
			.. "au-delà n'en reçoit pas.",
	})

	Settings.Register("mrp_metiers", {
		key = "clients_patience", type = "number", default = 90, min = 10, max = 600, decimals = 0, suffix = " s",
		label = "Patience par défaut",
		help = "Combien de temps un client attend au comptoir avant de repartir fâché, "
			.. "quand le métier ne précise rien.",
	})

	Settings.Register("mrp_metiers", {
		key = "clients_vitesse", type = "number", default = 95, min = 40, max = 220, decimals = 0, suffix = " u/s",
		label = "Vitesse de marche",
		help = "Allure des clients quand ils viennent et repartent.",
	})

	Settings.Register("mrp_metiers", {
		key = "clients_vie_max", type = "number", default = 900, min = 60, max = 3600, decimals = 0, suffix = " s",
		label = "Durée de vie maximale",
		help = "Filet de sécurité : un client encore en scène après ce délai est retiré, "
			.. "quoi que fasse le métier.",
	})
end

function Cl.Num(key, default)
	local v = Settings and Settings.Get("mrp_metiers", key)

	return tonumber(v) or default
end

 
 
 

local ENT = {}

ENT.Base = "base_nextbot"
ENT.Type = "nextbot"
ENT.PrintName = "Client"
ENT.Author = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.MRPClient = true

function ENT:SetupDataTables() end

 
 
Cl.ENT = ENT

