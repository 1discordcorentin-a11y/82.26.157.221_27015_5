-- oink.industries
-- lua source: addons/mrp_sreport/lua/mrp_sreport/sh_textes.lua
















MRP_SReport = MRP_SReport or {}

local T = MRP_SReport

 
T.Motifs = {
	RDM    = "Meurtre sans raison (RDM)",
	FailRP = "Non-respect du rôle (FailRP)",
	NLR    = "Retour sur les lieux de sa mort (NLR)",
	RDA    = "Arrestation abusive (RDA)",
	Other  = "Autre",
}

 
 
T.Phrases = {
	create_ticket             = "Signaler un problème",
	you_submitted_report      = "Signalement envoyé",
	closing_in                = "Fermeture dans %s s",
	submit                    = "Envoyer",
	reason                    = "Motif",
	offender                  = "Joueur concerné",
	comment                   = "Votre message",
	select_a_player           = "Choisissez le joueur concerné.",
	reached_max_reports_limit = "Vous avez déjà %s signalement(s) en cours : attendez qu'il soit traité.",
	min_comment_reached       = "Votre message doit faire au moins %s caractères.",
	max_comment_reached       = "Votre message ne peut pas dépasser %s caractères.",
	created_report            = "Signalement envoyé : un membre du staff va s'en occuper.",
	report_been_claimed       = "%s s'occupe de votre signalement.",
	the_reporter_left         = "L'auteur du signalement est parti : signalement clos.",

	rate_report_title         = "Votre signalement est traité",
	how_was_report_handeled   = "Comment le staff s'en est-il occupé ?",

	added_to_a_sit            = "Un membre du staff vous a fait rejoindre un entretien.",
	you_removed_from_sit      = "Vous avez quitté l'entretien.",
	the_sit_now_finished      = "L'entretien est terminé.",
	closed_sit_no_staff       = "L'entretien est clos : plus aucun membre du staff n'y participe.",
	closed_sit_afk_staff      = "L'entretien est clos : le staff est resté inactif trop longtemps.",

	sit_invite                = "Invitation à un entretien",
	person_seeks_assistance   = "%s demande de l'aide",
	deny                      = "Refuser %s",
	join                      = "Rejoindre %s",

	 
	 
	add_to_sit                = "Appuyez sur R pour l'ajouter à l'entretien",
	remove_from_sit           = "Appuyez sur R pour le retirer de l'entretien",
}

function T.PoserTextes()
	local cfg = sReport.config

	cfg.language = "fr"

	for id, texte in pairs(T.Phrases) do
		slib.setLang("sreport", "fr", id, texte)
	end

	 
	T.MotifsOrigine = T.MotifsOrigine or table.Copy(cfg.reasons or {})

	local sansJoueur = {}

	for i, nom in ipairs(T.MotifsOrigine) do
		local fr = T.Motifs[nom] or nom
		cfg.reasons[i] = fr

		if cfg.no_player_reasons and (cfg.no_player_reasons[nom] or cfg.no_player_reasons[fr]) then
			sansJoueur[nom] = true
			sansJoueur[fr] = true
		end
	end

	cfg.no_player_reasons = sansJoueur

	 
	if sReport.reasonTypes then
		for i, nom in ipairs(cfg.reasons) do sReport.reasonTypes[i] = nom end
	end

	cfg.prefix = ""
end

 
function T.IndexMotif(nom)
	for i, n in ipairs(T.MotifsOrigine or {}) do
		if n == nom then return i end
	end
end

