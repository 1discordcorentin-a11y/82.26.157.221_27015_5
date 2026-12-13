-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_police/sh_code.lua
























local P = MRP_Police

P.SyncCode = "mrp_police.code"

P.CodeDefaut = {
	{ id = 1,  label = "Refus d'obtempérer",               minutes = 2,  amende = 2500 },
	{ id = 2,  label = "Outrage à agent",                  minutes = 1,  amende = 1500 },
	{ id = 3,  label = "Port d'arme illégal",              minutes = 3,  amende = 7500 },
	{ id = 4,  label = "Vol simple",                       minutes = 3,  amende = 5000 },
	{ id = 5,  label = "Vol à main armée",                 minutes = 6,  amende = 20000 },
	{ id = 6,  label = "Braquage de commerce",             minutes = 8,  amende = 30000 },
	{ id = 7,  label = "Braquage de banque ou bijouterie", minutes = 12, amende = 50000 },
	{ id = 8,  label = "Coups et blessures",               minutes = 3,  amende = 5000 },
	{ id = 9,  label = "Homicide",                         minutes = 10, amende = 40000 },
	{ id = 10, label = "Tentative d'homicide sur agent",   minutes = 10, amende = 40000 },
	{ id = 11, label = "Enlèvement, séquestration",        minutes = 8,  amende = 25000 },
	{ id = 12, label = "Trafic de stupéfiants",            minutes = 6,  amende = 25000 },
	{ id = 13, label = "Conduite dangereuse",              minutes = 1,  amende = 4000 },
	{ id = 14, label = "Délit de fuite",                   minutes = 2,  amende = 5000 },
	{ id = 15, label = "Dénonciation calomnieuse",         minutes = 2,  amende = 5000 },
	{ id = 21, label = "Évasion",                          minutes = 5,  amende = 10000 },

	{ id = 16, label = "Stationnement gênant",             contravention = true, amende = 1250 },
	{ id = 17, label = "Excès de vitesse",                 contravention = true, amende = 2500 },
	{ id = 18, label = "Tapage, trouble de voisinage",     contravention = true, amende = 1500 },
	{ id = 19, label = "Conduite sans permis",             contravention = true, amende = 5000 },
	{ id = 20, label = "Arme exhibée sur la voie publique", contravention = true, amende = 3000 },
	{ id = 22, label = "Uriner sur la voie publique",      contravention = true, amende = 750 },
}

 
P.ChefFuite = { id = 250, label = "Fuite en étant menotté" }

P.CodeMaxEntries = 60
P.CodeMaxLabel = 60
P.CodeMaxId = 249
P.CautionMax = 5000000

 
 
 

 
 
 
function P.NettoyerCode(raw)
	if not istable(raw) then return nil, "Liste invalide." end
	if #raw == 0 then return nil, "Le code ne peut pas être vide." end
	if #raw > P.CodeMaxEntries then return nil, ("%d entrées au plus."):format(P.CodeMaxEntries) end

	local out, seen, maxId = {}, {}, 0

	for _, e in ipairs(raw) do
		local id = math.floor(tonumber(istable(e) and e.id) or 0)

		if id >= 1 and id <= P.CodeMaxId then maxId = math.max(maxId, id) end
	end

	for _, e in ipairs(raw) do
		if not istable(e) then return nil, "Entrée invalide." end

		local label = MRP.CleanLine and MRP.CleanLine(e.label, P.CodeMaxLabel) or tostring(e.label or "")

		if label == "" then return nil, "Une entrée n'a pas d'intitulé." end

		local id = math.floor(tonumber(e.id) or 0)

		if id < 1 or id > P.CodeMaxId or seen[id] then
			maxId = maxId + 1
			if maxId > P.CodeMaxId then return nil, "Plus d'identifiant libre." end
			id = maxId
		end

		seen[id] = true

		local contravention = e.contravention == true
		local minutes = contravention and 0 or math.Clamp(math.Round(tonumber(e.minutes) or 0, 1), 0.5, 60)
		local amende = math.Clamp(math.floor(tonumber(e.amende) or 0), 0, 500000)
		 
		local caution = not contravention and math.Clamp(math.floor(tonumber(e.caution) or 0), 0, P.CautionMax) or 0

		out[#out + 1] = { id = id, label = label, minutes = minutes, amende = amende,
			caution = caution > 0 and caution or nil, contravention = contravention or nil }
	end

	return out
end

 
 
 

local cache, cacheSrc, byId = nil, nil, {}

 
function P.Code()
	local src = (SERVER and P.CodeActif) or (CLIENT and MRP.Sync and MRP.Sync.Get and MRP.Sync.Get(P.SyncCode))

	if not istable(src) or #src == 0 then src = P.CodeDefaut end

	if src ~= cacheSrc then
		cacheSrc, byId = src, {}

		for _, e in ipairs(src) do byId[e.id] = e end
	end

	return src
end

function P.Delits()
	local out = {}

	for _, e in ipairs(P.Code()) do if not e.contravention then out[#out + 1] = e end end

	return out
end

function P.Contraventions()
	local out = {}

	for _, e in ipairs(P.Code()) do if e.contravention then out[#out + 1] = e end end

	return out
end

 
function P.Chef(id)
	if id == P.ChefFuite.id then return P.ChefFuite end

	P.Code()

	return byId[id]
end

 
 
function P.CautionChef(chef)
	local propre = math.floor(tonumber(chef and chef.caution) or 0)

	if propre > 0 then return propre end

	return math.floor((tonumber(chef and chef.amende) or 0) * P.CautionFacteur())
end

 
 
 
 
 
 
 
 
function P.Calculer(ids, marge)
	local seen, chefs = {}, {}
	local minutes, amende, caution = 0, 0, 0

	for _, id in ipairs(ids or {}) do
		local chef = P.Chef(tonumber(id) or -1)

		if chef and not chef.contravention and chef.minutes and not seen[chef.id] then
			seen[chef.id] = true
			chefs[#chefs + 1] = chef
			minutes = minutes + chef.minutes
			amende = amende + (chef.amende or 0)
			caution = caution + P.CautionChef(chef)
		end
	end

	if #chefs == 0 then return nil end

	local m = P.Marge()

	marge = math.Clamp(tonumber(marge) or 0, -m, m)

	minutes = math.Clamp(minutes * (1 + marge), 1, P.PlafondPeine())
	amende = math.Clamp(math.Round(amende * (1 + marge)), 0, P.PlafondAmende())
	caution = P.CautionActive() and math.Clamp(math.Round(caution * (1 + marge)), 0, P.PlafondCaution and P.PlafondCaution() or P.CautionMax) or 0

	return math.Round(minutes, 1), amende, chefs, caution
end

