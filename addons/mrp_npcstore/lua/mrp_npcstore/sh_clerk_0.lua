-- oink.industries
-- lua source: addons/mrp_npcstore/lua/mrp_npcstore/sh_clerk.lua


















MRP_NPCStore = MRP_NPCStore or {}
MRP_NPCStore.Clerk = MRP_NPCStore.Clerk or {}

local K = MRP_NPCStore.Clerk

K.JobCommand   = "employe_commerce"
K.ScannerClass = "mrp_npcstore_scanner"
K.CaisseClass  = "mrp_npcstore_caisse"
K.ArticleClass = "mrp_npcstore_article"
K.CartonClass  = "mrp_npcstore_carton"
K.LayoutKey    = "mrp_npcstore.layout"

 
 
K.Models = {
	Scanner = "models/modernlyrp/commerce/v2/scannette.mdl",  
	Caisse = "models/modernlyrp/commerce/v3/caisse.mdl",
	Carton = "models/modernlyrp/cooking/v3/carton.mdl",  
}

 
function K.Model(wanted, fallback)
	if util.IsValidModel(wanted) then return wanted end

	return fallback
end

 
K.Limits = {
	MaxCaisses   = 24,
	MaxEtalages  = 96,
	MaxReserves  = 24,
	RestockStep  = 0.5,    
	MaxCart      = 40,     
	MaxCounter   = 16,     
	CodeDigits   = 4,
}

 
 
 
 
 
 
 
 

K.Fields = {
	{ key = "tenable", type = "bool", default = false, label = "Tenable par un joueur",
	  help = "Un employé de commerce peut prendre la caisse : l'épicier s'efface tant qu'il est à son poste." },
	{ key = "places", type = "number", default = 1, min = 1, max = 4, decimals = 0,
	  label = "Places de caissier", help = "Combien d'employés en même temps (une caisse posée par place)." },
	{ key = "rayon_poste", type = "number", default = 0, min = 0, max = 5000, decimals = 0, suffix = " u",
	  label = "Rayon du poste",
	  help = "Jusqu'où l'employé peut s'éloigner de sa caisse. 0 : automatique, toute la boutique (étalages et réserve compris)." },
	{ key = "commission", type = "number", default = 15, min = 0, max = 50, decimals = 0, suffix = " %",
	  label = "Commission", help = "Part de chaque vente versée au caissier." },
	{ key = "prix_min", type = "number", default = -20, min = -50, max = 0, decimals = 0, suffix = " %",
	  label = "Baisse de prix permise", help = "Le caissier peut baisser les prix d'un rayon jusque-là." },
	{ key = "prix_max", type = "number", default = 20, min = 0, max = 50, decimals = 0, suffix = " %",
	  label = "Hausse de prix permise", help = "Le caissier peut monter les prix d'un rayon jusque-là." },
	{ key = "clients", type = "bool", default = true, label = "Clients PNJ",
	  help = "Des passants viennent remplir un panier quand un employé tient la caisse." },
	{ key = "clients_groupe", type = "text", default = "", maxlen = 32, label = "Groupe d'apparition des clients",
	  help = "Le groupe des points « clients.apparition » d'où viennent les passants. Vide : devant la boutique." },
	{ key = "clients_intervalle", type = "number", default = 50, min = 10, max = 900, decimals = 0, suffix = " s",
	  label = "Un client toutes les", help = "Divisé par le nombre d'employés en caisse." },
	{ key = "clients_file", type = "number", default = 3, min = 1, max = 8, decimals = 0,
	  label = "Clients PNJ en même temps" },
	{ key = "clients_patience", type = "number", default = 90, min = 20, max = 600, decimals = 0, suffix = " s",
	  label = "Patience d'un client" },
	{ key = "clients_articles", type = "number", default = 4, min = 1, max = 12, decimals = 0,
	  label = "Articles par client (moyenne)" },
	{ key = "clients_budget", type = "number", default = 400, min = 20, max = 100000, decimals = 0, suffix = " $",
	  label = "Budget d'un client", help = "Un client PNJ ne dépense jamais plus : c'est ce qui borne la commission." },
	{ key = "clients_sensibilite", type = "number", default = 1.5, min = 0, max = 5, decimals = 1,
	  label = "Sensibilité aux prix",
	  help = "1,5 : à +20 % les clients prennent 30 % d'articles en moins, à -20 % 30 % de plus. 0 : indifférents." },
	{ key = "prime_client", type = "number", default = 200, min = 0, max = 100000, decimals = 0, suffix = " $",
	  label = "Prime par client PNJ servi", help = "Versée au caissier en plus de sa commission." },
	{ key = "express_articles", type = "number", default = 5, min = 2, max = 20, decimals = 0,
	  label = "Caisse express : articles d'affilée" },
	{ key = "express_delai", type = "number", default = 1.5, min = 0.3, max = 5, decimals = 1, suffix = " s",
	  label = "Caisse express : délai entre deux bips" },
	{ key = "express_prime", type = "number", default = 50, min = 0, max = 10000, decimals = 0, suffix = " $",
	  label = "Caisse express : prime" },
	{ key = "code_abime", type = "number", default = 8, min = 0, max = 100, decimals = 0, suffix = " %",
	  label = "Codes-barres abîmés", help = "La part d'articles dont le code se tape à la main." },
	{ key = "stock_etalage", type = "number", default = 20, min = 1, max = 200, decimals = 0,
	  label = "Articles par étalage",
	  help = "Ce que tient un étalage plein. Les clients PNJ le vident ; l'employé le remplit avec des cartons de la réserve." },
	{ key = "stock_carton", type = "number", default = 10, min = 1, max = 200, decimals = 0,
	  label = "Articles par carton", help = "Ce qu'un carton de la réserve remet en rayon." },
}

K.FieldByKey = {}

for _, f in ipairs(K.Fields) do K.FieldByKey[f.key] = f end

 
function K.Defaults()
	local out = {}

	for _, f in ipairs(K.Fields) do out[f.key] = f.default end

	return out
end

 
 
 
function K.CleanSettings(raw)
	raw = istable(raw) and raw or {}

	local out = {}

	for _, f in ipairs(K.Fields) do
		local v = raw[f.key]

		if f.type == "bool" then
			if v == nil then out[f.key] = f.default else out[f.key] = v == true or v == 1 or v == "1" end
		elseif f.type == "number" then
			local n = tonumber(v)

			if not n or n ~= n then n = f.default end

			n = math.Clamp(n, f.min, f.max)

			if (f.decimals or 0) == 0 then n = math.floor(n + 0.5) end

			out[f.key] = n
		else
			local s = isstring(v) and v or f.default

			s = string.Trim(string.gsub(string.sub(s, 1, f.maxlen or 32), "[%c]", " "))

			out[f.key] = s
		end
	end

	return out
end

 
 
 

 
function K.ClampPct(pct, settings)
	settings = settings or K.Defaults()

	pct = math.floor((tonumber(pct) or 0) + 0.5)

	return math.Clamp(pct, settings.prix_min or -20, settings.prix_max or 20)
end

 
function K.Price(product, pct)
	local base = istable(product) and tonumber(product.price) or 0

	return math.max(0, math.floor(base * (1 + (tonumber(pct) or 0) / 100) + 0.5))
end

 
 
 
function K.DemandFactor(pct, sensitivity)
	return math.Clamp(1 - (tonumber(sensitivity) or 0) * (tonumber(pct) or 0) / 100, 0.2, 2)
end

 
 
 

 
 
 
 
 
 
 
function K.EtalageBox(pos, yaw, largeur, profondeur, hauteur)
	local quarter = math.floor(((tonumber(yaw) or 0) % 360 + 45) / 90) % 4
	local hx, hy = (largeur or 96) / 2, (profondeur or 48) / 2

	if quarter == 1 or quarter == 3 then hx, hy = hy, hx end

	local half = Vector(hx, hy, (hauteur or 80) / 2)

	return pos - half, pos + half
end

 
function K.IsClerkJob(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false end

	 
	 
	local team = RPExtraTeams and RPExtraTeams[ply:Team()]

	return team ~= nil and team.command == K.JobCommand
end

