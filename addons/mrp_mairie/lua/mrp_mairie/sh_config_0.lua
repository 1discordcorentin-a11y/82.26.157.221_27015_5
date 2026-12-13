-- oink.industries
-- lua source: addons/mrp_mairie/lua/mrp_mairie/sh_config.lua








local M = MRP_Mairie

M.Config = {
	PosteClass = "mrp_mairie_pc",
	PosteRange = 150,

	












	PosteModel = "models/unconid/pc_models/monitors/lcd_acer_16x9.mdl",

	 
	 
	PosteYaw = 0,

	Ecran = {
		origin = Vector(1.6224, -14.138, 20.7215),
		right  = Vector(0, 1, 0),
		down   = Vector(0, 0, -1),
		width  = 28.276,
		height = 15.901,
	},
}

 
 
M.Config.VoixCouvreFeu = "modernlyrp/mairie/couvrefeu_02.ogg"

 
M.Config.VoixCandidatures = "modernlyrp/mairie/election_candidatures_01.ogg"
M.Config.VoixVote = "modernlyrp/mairie/election_vote_01.ogg"












M.Config.CoffreClass = "mrp_mairie_coffre"
M.Config.CoffreModel = "models/modernlyrp/mairie/coffre_fort.mdl"
M.Config.CoffreSkin = 0

M.VendorType = "mairie_guichet"

 
 
 
M.Types = {
	licence = { label = "Licence d'arme",         icon = "license", f = true },
	mandat  = { label = "Mandat de perquisition", icon = "search",  police = true },
	avis    = { label = "Avis de recherche",      icon = "warning", police = true },
	requete = { label = "Requête",                icon = "message", f = true },
	rancon  = { label = "Rançon",                 icon = "money",   f = true },
}

 
M.Limits = {
	Motif    = 200,     
	Loi      = 120,     
	Annonce  = 160,     
	Canal    = 200,     
	Pending  = 40,      
	ParAgent = 3,       
	Journal  = 30,      
	CanalKeep = 60,     
	Taux     = 30,      
	Caisse   = 2000000,
}

 
 
 

 
function M.JobCommand(ply)
	local t = RPExtraTeams and IsValid(ply) and RPExtraTeams[ply:Team()]
	return t and t.command
end

 
 
function M.JobSet(text) return MRP.JobSet(text) end

function M.EstMaire(ply)
	if not IsValid(ply) or not ply.isMayor then return false end

	local ok, yes = pcall(ply.isMayor, ply)

	return ok and yes == true
end

function M.EstChef(ply)
	if not IsValid(ply) or not ply.isChief then return false end

	local ok, yes = pcall(ply.isChief, ply)

	return ok and yes == true
end

function M.MaireEnLigne()
	for _, ply in player.Iterator() do
		if M.EstMaire(ply) then return ply end
	end
end

function M.ChefEnLigne()
	for _, ply in player.Iterator() do
		if M.EstChef(ply) then return ply end
	end
end

 
 
 
function M.EstDecideur(ply)
	if M.EstMaire(ply) then return true end

	return M.EstChef(ply) and not M.MaireEnLigne()
end

 
function M.DecideurEnLigne()
	return M.MaireEnLigne() or M.ChefEnLigne()
end

