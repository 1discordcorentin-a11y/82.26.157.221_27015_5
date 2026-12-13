-- oink.industries
-- lua source: addons/mrp_legiste/lua/mrp_legiste/sh_job.lua
















local L = MRP_Legiste

 
 
 
L.JobColor = Color(214, 224, 230)

 
 
function L.PeutPrendre(ply)
	return IsValid(ply) and MRP and MRP.HasUltraAccess and MRP.HasUltraAccess(ply) == true or false
end

hook.Add("loadCustomDarkRPItems", "MRP_Legiste.Job", function()
	if L.JobDeclared then return end
	if not DarkRP or not DarkRP.createJob then return end

	L.JobDeclared = true

	if DarkRP.getJobByCommand and DarkRP.getJobByCommand(L.JobCommand) then return end

	local def = {
		name = "Médecin légiste",
		color = L.JobColor,
		model = { "models/player/Group01/male_07.mdl", "models/player/Group01/female_02.mdl" },
		description = [[Vous êtes le médecin légiste de la brigade criminelle. Quand on vous appelle sur une scène de crime, vous relevez les indices : photos à l'appareil, puis à la trousse prélèvements d'ADN, douilles et armes sous scellés, examen du corps. Le corps part ensuite dans une housse, au fond de votre fourgon, jusqu'à la morgue.
Au labo, vos analyses donnent des profils ADN et le modèle des armes. Votre rapport part au fichier de police : à eux de décider.
Quand la ville est calme, elle vous envoie sur des scènes à reconstituer.]],
		weapons = { L.Appareil, L.Trousse },
		command = L.JobCommand,
		max = 2,
		salary = 450,
		admin = 0,
		vote = false,
		hasLicense = false,
		candemote = false,
		category = "Forces de l'ordre",
		sortOrder = 14,
		mrp = { ultra = true },
	}

	 
	 
	 
	if MRP and MRP.Jobs and MRP.Jobs.Declarer then
		TEAM_LEGISTE = MRP.Jobs.Declarer("TEAM_LEGISTE", def)
		return
	end

	 
	def.mrp = nil
	def.customCheck = function(ply) return L.PeutPrendre(ply) end
	def.CustomCheckFailMsg = "Métier réservé à l'Ultra."
	TEAM_LEGISTE = DarkRP.createJob(def.name, def)
end)

