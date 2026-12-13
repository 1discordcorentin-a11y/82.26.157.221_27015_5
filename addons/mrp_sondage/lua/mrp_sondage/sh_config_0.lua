-- oink.industries
-- lua source: addons/mrp_sondage/lua/mrp_sondage/sh_config.lua









MRP_Sondage = MRP_Sondage or {}

local S = MRP_Sondage

S.ID = "mrp_sondage"

S.PrivGerer = "mrp_sondage_gerer"
S.PrivResultats = "mrp_sondage_resultats"

 
S.SyncBadges = "mrp_sondage.badges"

S.NET = {
	Propose     = "mrp_sondage.Propose",       
	Repondre    = "mrp_sondage.Repondre",      
	Refuser     = "mrp_sondage.Refuser",       
	Liste       = "mrp_sondage.Liste",         
	Enregistrer = "mrp_sondage.Enregistrer",   
	Geste       = "mrp_sondage.Geste",         
	Stats       = "mrp_sondage.Stats",         
}

for _, name in pairs(S.NET) do MRP.Net.Register(name) end

 
S.Max = {
	Questions = 5,
	Reponses = 6,
	MinReponses = 2,
	Titre = 64,
	Question = 140,
	Reponse = 60,
	Badge = 24,
	Commentaire = 300,
	Sondages = 64,        
	Commentaires = 200,   
}

S.Op = { RETIRER = 1, REMISE = 2 }

local INT_MAX = 2147483647

 
 
 

local function reader()
	S.R = S.R or (MRP.Settings and MRP.Settings.Reader and MRP.Settings.Reader(S.ID))
	return S.R
end

function S.Actif()
	local R = reader()
	return not R or R.Bool("enabled", true)
end

function S.ArgentMax()
	local R = reader()
	return R and R.Int("argent_max") or 50000
end

 
 
 

 
 
 
 
function S.NettoyerQuestions(raw)
	if not istable(raw) then return nil, "Questions illisibles." end

	local out = {}

	for _, q in ipairs(raw) do
		if #out >= S.Max.Questions then break end

		if istable(q) then
			local texte = MRP.CleanLine(q.q, S.Max.Question)
			local reps = {}

			for _, r in ipairs(istable(q.r) and q.r or {}) do
				if #reps >= S.Max.Reponses then break end

				local t = MRP.CleanLine(r, S.Max.Reponse)
				if t ~= "" then reps[#reps + 1] = t end
			end

			if texte ~= "" or #reps > 0 then
				local n = #out + 1

				if texte == "" then return nil, ("La question %d n'a pas de texte."):format(n) end
				if #reps < S.Max.MinReponses then
					return nil, ("La question %d demande au moins %d réponses."):format(n, S.Max.MinReponses)
				end

				out[n] = { q = texte, r = reps }
			end
		end
	end

	if #out == 0 then return nil, "Ajoutez au moins une question." end

	return out
end

 
 
function S.Nettoyer(raw)
	if not istable(raw) then return nil, "Sondage illisible." end

	local titre = MRP.CleanLine(raw.titre, S.Max.Titre)
	if titre == "" then return nil, "Donnez un titre au sondage." end

	local questions, raison = S.NettoyerQuestions(raw.questions)
	if not questions then return nil, raison end

	local argent = MRP.CleanInt(raw.argent, 0, INT_MAX, 0)
	if argent > S.ArgentMax() then
		return nil, ("Récompense au-dessus du plafond (%s)."):format(MRP.Money(S.ArgentMax()))
	end

	local debut = MRP.CleanInt(raw.debut, 0, INT_MAX, 0)
	local fin = MRP.CleanInt(raw.fin, 0, INT_MAX, 0)

	if debut > 0 and fin > 0 and fin <= debut then
		return nil, "La date de fin doit venir après la date de début."
	end

	return {
		titre = titre,
		questions = questions,
		commentaire = raw.commentaire == true,
		argent = argent,
		badge = MRP.CleanLine(raw.badge or "", S.Max.Badge),
		debut = debut,
		fin = fin,
		actif = raw.actif == true,
	}
end

 
function S.MemesQuestions(a, b)
	if not istable(a) or not istable(b) or #a ~= #b then return false end

	for i, qa in ipairs(a) do
		local qb = b[i]

		if not istable(qb) or qa.q ~= qb.q or #qa.r ~= #qb.r then return false end

		for j, r in ipairs(qa.r) do
			if r ~= qb.r[j] then return false end
		end
	end

	return true
end

 
function S.Ouvert(sd, now)
	if not istable(sd) or not sd.actif or sd.retire then return false end
	if not istable(sd.questions) or #sd.questions == 0 then return false end

	now = now or os.time()

	if (sd.debut or 0) > 0 and now < sd.debut then return false end
	if (sd.fin or 0) > 0 and now > sd.fin then return false end

	return true
end

