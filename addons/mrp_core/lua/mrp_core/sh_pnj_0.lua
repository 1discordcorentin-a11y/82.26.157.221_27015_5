-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/sh_pnj.lua























MRP = MRP or {}
MRP.PNJ = MRP.PNJ or {}

local P = MRP.PNJ

 
 
 
function P.GenreModele(model)
	local m = string.lower(tostring(model or ""))

	if string.find(m, "femme", 1, true) or string.find(m, "female", 1, true)
		or string.find(m, "mossman", 1, true) or string.find(m, "alyx", 1, true) then
		return "f"
	end

	return "h"
end

function P.GenreDe(ent)
	if not IsValid(ent) then return "h" end
	if ent.MRPPnjGenre == "f" or ent.MRPPnjGenre == "h" then return ent.MRPPnjGenre end

	return P.GenreModele(ent:GetModel())
end

P.Addon = "mrp_pnj"

 
 
 

local HEAD = "ValveBiped.Bip01_Head1"

 
function P.Est(ent)
	if not IsValid(ent) or ent:IsPlayer() or not ent:IsScripted() then return false end
	if ent.Type ~= "anim" or ent.MRPPnj == false then return false end

	 
	local mdl = ent:GetModel()
	if ent.mrpPnjModel == mdl then return ent.mrpPnjOk == true end

	ent.mrpPnjModel = mdl
	ent.mrpPnjOk = isstring(mdl) and ent:LookupBone(HEAD) ~= nil
		and (ent:LookupPoseParameter("head_yaw") or -1) >= 0

	return ent.mrpPnjOk
end

 
 
 
 
 
 
 
function P.Absent(ent)
	return ent:GetNoDraw() or not ent:IsSolid()
end

 
 
 
 
 
P.PorteeE = 120

function P.Vise(ply, portee)
	portee = portee or P.PorteeE
	local eye = ply:EyePos()
	local ray = ply:GetAimVector() * portee
	local best, bestF

	for _, ent in ipairs(ents.FindInSphere(eye, portee + 48)) do
		if P.Est(ent) and not P.Absent(ent) then
			local _, _, f = util.IntersectRayWithOBB(eye, ray, ent:GetPos(), ent:GetAngles(), ent:OBBMins(), ent:OBBMaxs())
			if f and (not bestF or f < bestF) then best, bestF = ent, f end
		end
	end

	return best
end

 
 
 
 
 
 
 
 
 

P.Caracteres = P.Caracteres or {}

local function caractere(id, def) P.Caracteres[id] = def end

 
 
 
 
 
 
 
 
caractere("comptoir", {
	poses = { pose_standing_02 = 1, pose_standing_01 = 1 },
	tic = { menu_gman = 1 }, ticChance = 0.25,
	salut = { gesture_wave = 2, gesture_agree = 3 },
})

caractere("garde", {
	poses = { pose_standing_01 = 3, pose_standing_02 = 1 },
	salut = { gesture_agree = 1 },
})

caractere("louche", {
	poses = { pose_standing_01 = 3, pose_standing_02 = 2 },
	salut = { gesture_agree = 2, gesture_becon = 2 },
})

caractere("detendu", {
	poses = { pose_standing_02 = 3, pose_standing_01 = 2 },
	tic = { menu_gman = 1 }, ticChance = 0.15,
	salut = { gesture_wave = 3, gesture_agree = 2 },
})

 
P.Gestes = P.Gestes or {}
P.Gestes.donner = { gesture_item_give = 1 }
P.Gestes.poser = { gesture_item_place = 1 }
P.Gestes.non = { gesture_disagree = 1 }
P.Gestes.oui = { gesture_agree = 1 }

 
 
 
P.Calmes = P.Calmes or {}
for _, s in ipairs({ "idle_all_01", "idle_all_02", "idle_subtle", "idle_angry", "idle01", "idle",
	"idle_passive", "idle_suitcase", "idle_all_angry" }) do
	P.Calmes[s] = true
end

 
P.ParClasse = P.ParClasse or {}
for cls, car in pairs({
	mrp_armory = "garde", mrp_bank_depot = "garde",
	mrp_delits_receleur = "louche", mrp_fentanyl_npc = "louche",
	mrp_bucheron_acheteur = "detendu", mrp_cascadeur_assureur = "detendu", mrp_chasse_comptoir = "detendu",
	mrp_miner_negociant = "detendu", mrp_peche_criee = "detendu", mrp_tresors_antiquaire = "detendu",
}) do P.ParClasse[cls] = car end

P.ParVendeur = P.ParVendeur or {}
for typ, car in pairs({
	police_accueil = "garde", police_greffe = "garde",
	heist_fence = "louche", concession_fence = "louche", receleur = "louche",
	service_garage = "detendu", tuning = "detendu", style_coach = "detendu",
}) do P.ParVendeur[typ] = car end

 
function P.Caractere(ent)
	if isstring(ent.MRPPnjCaractere) and P.Caracteres[ent.MRPPnjCaractere] then return ent.MRPPnjCaractere end

	if ent.GetVendorType then
		local typ = ent:GetVendorType()
		if P.ParVendeur[typ] then return P.ParVendeur[typ] end

		 
		local titre = ent.GetVendorTitle and string.lower(ent:GetVendorTitle() or "") or ""
		if string.find(titre, "contreband", 1, true) or string.find(titre, "receleur", 1, true) then return "louche" end
		if typ == "concession_service" then return "garde" end
	end

	return P.ParClasse[ent:GetClass()] or "comptoir"
end

 
 
function P.Tirer(ent, poids, sauf)
	if not poids then return nil end

	local total, dispo = 0, {}
	for nom, w in pairs(poids) do
		if nom ~= sauf and (ent:LookupSequence(nom) or -1) >= 0 then
			total = total + w
			dispo[#dispo + 1] = { nom, w }
		end
	end

	if total <= 0 then return nil end

	table.sort(dispo, function(a, b) return a[1] < b[1] end)
	local r = math.Rand(0, total)
	for _, d in ipairs(dispo) do
		r = r - d[2]
		if r <= 0 then return d[1] end
	end

	return dispo[#dispo][1]
end

 
 
 

local Settings = MRP.Settings

if Settings then
	Settings.Addon(P.Addon, "PNJ", "Poses, regard et voix des PNJ de la ville", "user")

	Settings.Register(P.Addon, { key = "poses", type = "bool", default = true,
		label = "Poses variées", help = "Les PNJ changent de posture de temps en temps au lieu de rester figés." })
	Settings.Register(P.Addon, { key = "rythme_min", type = "number", default = 20, min = 5, max = 600, decimals = 0, suffix = " s",
		label = "Nouvelle pose au plus tôt après" })
	Settings.Register(P.Addon, { key = "rythme_max", type = "number", default = 45, min = 5, max = 900, decimals = 0, suffix = " s",
		label = "Nouvelle pose au plus tard après" })
	Settings.Register(P.Addon, { key = "gestes", type = "bool", default = true,
		label = "Gestes", help = "Salut à l'approche, objet tendu à l'achat, non de la tête au refus." })
	Settings.Register(P.Addon, { key = "salut_approche", type = "bool", default = true,
		label = "Salut à l'approche", help = "Le PNJ salue le joueur qui entre dans la portée de son regard. Sans lui, il salue quand on lui parle." })
	Settings.Register(P.Addon, { key = "resalut", type = "number", default = 60, min = 10, max = 1800, decimals = 0, suffix = " s",
		label = "Resaluer le même joueur après", help = "Un joueur qui s'éloigne puis revient est de nouveau salué passé ce délai." })
	Settings.Register(P.Addon, { key = "regard", type = "bool", default = true,
		label = "La tête suit le joueur", help = "Calculé chez chaque joueur : chacun voit le PNJ le regarder." })
	Settings.Register(P.Addon, { key = "regard_portee", type = "number", default = 250, min = 80, max = 600, decimals = 0, suffix = " u",
		label = "Portée du regard", help = "250 u, environ 4,5 m : la distance d'un comptoir." })
	Settings.Register(P.Addon, { key = "clignement", type = "bool", default = true,
		label = "Clignement des yeux" })
	Settings.Register(P.Addon, { key = "voix", type = "bool", default = true,
		label = "Voix", help = "Une phrase quand on leur parle, entendue du seul joueur qui interagit." })
end

 
function P.Reglage(key, default)
	if not Settings then return default end
	local v = Settings.Get(P.Addon, key)
	if v == nil then return default end
	return v
end

