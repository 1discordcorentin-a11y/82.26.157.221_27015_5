-- oink.industries
-- lua source: addons/mrp_growop/lua/mrp_growop/sh_pnj.lua
































MRP_GROWOP = MRP_GROWOP or {}
MRP_GROWOP.PNJ = MRP_GROWOP.PNJ or {}

local PNJ = MRP_GROWOP.PNJ

 
PNJ.Classes = PNJ.Classes or {}

 
 
 
 
 
 
 
 
PNJ.Classes.zgo2_npc = {
	genre = "revendeur", nom = "Revendeur",
	titre = "Revendeur de weed", sousTitre = "Herbe et meth rachetées, bongs",
	modele = "models/player/group03/male_07.mdl",
}
PNJ.Classes.zgo2_npc_export = {
	genre = "exportateur", nom = "Exportateur",
	titre = "Exportateur de drogue", sousTitre = "Marchés à l'étranger",
	modele = "models/player/group01/male_02.mdl",
}

 
function PNJ.Modele(classe)
	local d = PNJ.Classes[classe]
	return d and d.modele or nil
end

 
function PNJ.Table(classe)
	local d = PNJ.Classes[classe]
	if not d then return nil end

	local ENT = {
		Type = "anim",
		Base = "base_anim",
		AutomaticFrameAdvance = true,
		PrintName = d.nom,
		Author = "ModernlyRP (Zero's GrowOP 2)",
		Category = "Zeros GrowOP 2",
		Spawnable = true,
		AdminOnly = true,
		 
		DisableDuplicator = true,
		Model = d.modele,

		MRPGrowPnj = true,
		MRPGrowGenre = d.genre,
		 
		MRPTitre = d.titre or d.nom,
		MRPSousTitre = d.sousTitre,
		 
		MRPPnjCaractere = "louche",
		MRPPnjFamille = "fentanyl",
	}

	 
	 
	if SERVER and MRP_GROWOP.PNJServeur then MRP_GROWOP.PNJServeur(ENT) end

	return ENT
end

 
 
 
 
function MRP_GROWOP.EnregistrerPNJ()
	for classe in pairs(PNJ.Classes) do
		local ENT = PNJ.Table(classe)
		if ENT then scripted_ents.Register(ENT, classe) end

		if CLIENT and MRP and MRP.PNJ and MRP.PNJ.Est and MRP.PNJ.Suivis then
			for _, ent in ipairs(ents.FindByClass(classe)) do
				if MRP.PNJ.Est(ent) then MRP.PNJ.Suivis[ent] = true end
			end
		end
	end

	return true
end

 
hook.Add("PreRegisterSENT", "MRP_GROWOP.PNJ", function(t, classe)
	if not PNJ.Classes[classe] or not istable(t) or t.MRPGrowPnj then return end

	local ENT = PNJ.Table(classe)
	if not ENT then return end

	for k in pairs(t) do t[k] = nil end
	for k, v in pairs(ENT) do t[k] = v end
end)

if CLIENT then
	function MRP_GROWOP.PoserPNJ() return MRP_GROWOP.EnregistrerPNJ() end
end

