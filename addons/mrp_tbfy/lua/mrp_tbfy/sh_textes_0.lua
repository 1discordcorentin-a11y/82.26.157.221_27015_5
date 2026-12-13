-- oink.industries
-- lua source: addons/mrp_tbfy/lua/mrp_tbfy/sh_textes.lua











MRP_TBFY = MRP_TBFY or {}

MRP_TBFY.Textes = {
	RestrainedBy        = "%s vous a attaché.",
	Restrainer          = "Vous avez attaché %s.",
	ReleasedBy          = "%s vous a détaché.",
	Releaser            = "Vous avez détaché %s.",
	BlindfoldedBy       = "%s vous a bandé les yeux.",
	Blindfolder         = "Vous avez bandé les yeux de %s.",
	UnBlindfoldedBy     = "%s vous a retiré le bandeau.",
	UnBlindfolder       = "Vous avez retiré le bandeau de %s.",
	GaggedBy            = "%s vous a bâillonné.",
	Gagger              = "Vous avez bâillonné %s.",
	UnGaggedBy          = "%s vous a retiré le bâillon.",
	UnGagger            = "Vous avez retiré le bâillon de %s.",
	RobbCD              = "%s vient d'être fouillé : réessayez dans %s s.",
	CantAfford          = "%s n'a pas autant d'argent sur lui.",
	RobberSuccess       = "Vous avez pris $%s à %s.",
	RobbedSuccess       = "%s vous a pris $%s.",
	CantEnterVehicle    = "Impossible de monter dans un véhicule : vous êtes attaché.",
	CantLeaveVehicle    = "Impossible de sortir du véhicule : vous êtes attaché.",
	CantSpawnProps      = "Impossible de poser des objets : vous êtes attaché.",
	CantChangeTeam      = "Impossible de changer de métier : vous êtes attaché.",
	CantSwitchSeat      = "Impossible de changer de place : vous êtes attaché.",
	KnockedOut          = "Assommé. Vous revenez à vous dans %s s.",
	KnockedOutPlayer    = "une personne assommée",
	UnRestrain          = "Détacher",
	Drag                = "Traîner",
	Blindfold           = "Bander les yeux",
	Inspect             = "Fouiller",
	Gag                 = "Bâillonner",
	RestrainedText      = "Vous êtes attaché",
	SurrenderedText     = "Vous vous êtes rendu",
	CantRestrainCuffed  = "Cette personne est déjà menottée.",
	JobCantBeRestrained = "Ce métier ne peut pas être attaché.",
	NoSeats             = "Aucune place libre dans le véhicule.",
	PlayerPutInDriver   = "La personne a été mise au volant.",
	RestrainingText     = "Vous attachez %s",
	DisconnectRestrained = "Vous vous êtes déconnecté attaché : vous voilà rendu à celui qui vous tenait.",
	AttatchedPlayer     = "Vous avez attaché %s au décor.",
	UnAttatchedPlayer   = "Vous avez détaché %s du décor.",
	MustBeFrozen        = "L'objet doit être figé.",
	TooFarAway          = "La personne traînée est trop loin de cet endroit.",
	AutoUnrestrain      = "Vous avez été détaché automatiquement (réglage du serveur).",
}







MRP_TBFY.Types = {
	Restrainer = "success", Releaser = "success", Blindfolder = "success", UnBlindfolder = "success",
	Gagger = "success", UnGagger = "success", RobberSuccess = "success", AttatchedPlayer = "success",
	UnAttatchedPlayer = "success", PlayerPutInDriver = "success",

	RestrainedBy = "warning", BlindfoldedBy = "warning", GaggedBy = "warning", RobbedSuccess = "warning",
	KnockedOut = "warning", DisconnectRestrained = "warning",

	ReleasedBy = "info", UnBlindfoldedBy = "info", UnGaggedBy = "info", AutoUnrestrain = "info",

	RobbCD = "danger", CantAfford = "danger", CantEnterVehicle = "danger", CantLeaveVehicle = "danger",
	CantSpawnProps = "danger", CantChangeTeam = "danger", CantSwitchSeat = "danger",
	CantRestrainCuffed = "danger", JobCantBeRestrained = "danger", NoSeats = "danger",
	MustBeFrozen = "danger", TooFarAway = "danger",
}






MRP_TBFY.EnDur = {
	["This job can't use this SWEP."] = { "Votre métier ne permet pas d'utiliser cet objet.", "danger" },
	["This job can't be knocked out."] = { "Ce métier ne peut pas être assommé.", "danger" },
	["Players may not be attached to entities."] = { "Impossible d'attacher quelqu'un à un objet sur ce serveur.", "danger" },
}

 
MRP_TBFY.Armes = {
	tbfy_surrendered   = { name = "Mains en l'air" },
	weapon_r_restrained = { name = "Attaché" },
	weapon_r_restrains = { name = "Liens", instructions = "Clic gauche : attacher ou détacher.\nClic droit : faire sortir d'un véhicule.\n{touche:+reload} : bander les yeux, bâillonner, fouiller." },
	weapon_r_baton     = { name = "Matraque", instructions = "Clic gauche : assommer (de dos seulement)." },
}

function MRP_TBFY.PoserTextes()
	local langues = TBFY_SH and TBFY_SH.Languages
	local dico = langues and langues.rkidnap

	if dico then
		for id, texte in pairs(MRP_TBFY.Textes) do dico[id] = texte end
	end

	for class, t in pairs(MRP_TBFY.Armes) do
		local swep = weapons.GetStored(class)

		if swep then
			if t.name then swep.PrintName = t.name end
			if t.instructions then
				 
				local texte = t.instructions
				if CLIENT and MRP and MRP.Keys and MRP.Keys.Fill then
					texte = MRP.Keys.Fill(texte)
				else
					texte = string.gsub(texte, "{touche:%+reload}", "R")
				end
				swep.Instructions = texte
			end
		end
	end
end

