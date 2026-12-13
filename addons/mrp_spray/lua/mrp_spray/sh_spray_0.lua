-- oink.industries
-- lua source: addons/mrp_spray/lua/mrp_spray/sh_spray.lua














local S = MRP_Spray

S.Net = {
	Points  = "mrp_spray.Points",   
	Coulure = "mrp_spray.Coulure",  
	Effacer = "mrp_spray.Effacer",  
	Retirer = "mrp_spray.Retirer",  
	Vider   = "mrp_spray.Vider",    
	Couleur = "mrp_spray.Couleur",  
	Staff   = "mrp_spray.Staff",    
}

S.CLASSE = "mrp_spray"
S.CLASSE_SOLVANT = "mrp_spray_solvant"
S.PRIVILEGE = "mrp_spray_staff"

 
 
S.Palette = {
	{ nom = "Noir",       col = Color(25, 25, 25) },
	{ nom = "Blanc",      col = Color(240, 240, 240) },
	{ nom = "Gris",       col = Color(130, 130, 135) },
	{ nom = "Rouge",      col = Color(220, 30, 30) },
	{ nom = "Bordeaux",   col = Color(140, 20, 45) },
	{ nom = "Orange",     col = Color(250, 130, 20) },
	{ nom = "Jaune",      col = Color(250, 215, 50) },
	{ nom = "Vert",       col = Color(30, 150, 75) },
	{ nom = "Vert pomme", col = Color(140, 220, 60) },
	{ nom = "Turquoise",  col = Color(30, 190, 190) },
	{ nom = "Bleu ciel",  col = Color(110, 180, 240) },
	{ nom = "Bleu",       col = Color(25, 70, 180) },
	{ nom = "Violet",     col = Color(120, 60, 170) },
	{ nom = "Rose",       col = Color(240, 110, 170) },
	{ nom = "Marron",     col = Color(115, 70, 40) },
	{ nom = "Beige",      col = Color(225, 205, 170) },
}
S.SOLVANT = Color(225, 240, 245)  

function S.CouleurDe(idx)
	local p = S.Palette[idx]
	return p and p.col or S.Palette[1].col
end

 
S.SEG, S.FIN = 5, 6
S.TAILLES = { 5, 9, 16 }  

S.PORTEE = 110           
S.CADENCE = 0.05         
S.PEINTURE_MAX = 100
S.PEINTURE_POINT = 0.25  
S.POINTS_GRAFFITI = 1500  

 
 
 

S.Reglages = {
	max_joueur  = { defaut = 5,     min = 1, max = 30,     label = "Graffitis par joueur",
		aide = "Au-delà, son plus ancien graffiti disparaît quand il en commence un nouveau." },
	max_points  = { defaut = 15000, min = 1000, max = 40000, label = "Points de peinture sur le serveur",
		aide = "Au-delà, les plus anciens graffitis disparaissent. Une bombe pleine pose 400 points." },
	duree_heures = { defaut = 0,    min = 0, max = 72,     label = "Durée de vie d'un graffiti (heures)",
		aide = "0 : il reste jusqu'au redémarrage ou jusqu'à ce qu'on le nettoie." },
}

function S.Num(cle)
	local def = S.Reglages[cle]
	local v = MRP and MRP.Settings and tonumber(MRP.Settings.Get("mrp_spray", cle))
	if not v or v ~= v then return def.defaut end
	return math.Clamp(v, def.min, def.max)
end

function S.Bool(cle, defaut)
	local v = MRP and MRP.Settings and MRP.Settings.Get("mrp_spray", cle)
	if v == nil then return defaut end
	return v == true
end

local declare = false

function S.DeclarerReglages()
	if declare or not (MRP and MRP.Settings and MRP.Settings.Register) then return end
	declare = true

	if MRP.RegisterPrivilege then
		MRP.RegisterPrivilege(S.PRIVILEGE, "admin", "Graffitis : identifier l'auteur, effacer")
	end

	MRP.Settings.Addon("mrp_spray", "Graffitis",
		"La bombe de peinture des joueurs. Leur nettoyage est une mission de l'employé municipal (onglet Employé municipal).", "palette")

	local function register(def) MRP.Settings.Register("mrp_spray", def) end

	local function geste(action)
		return CLIENT and function()
			net.Start(S.Net.Staff)
				net.WriteUInt(action, 2)
			net.SendToServer()
		end or nil
	end

	register({ key = "identifier", type = "action", label = "Qui a peint le graffiti visé ?",
		help = "Visez un graffiti : son auteur, sa taille et son âge s'affichent.",
		button = "Identifier", icon = "search", variant = "secondary", onClick = geste(1) })

	register({ key = "effacer", type = "action", label = "Effacer le graffiti visé",
		help = "Le graffiti entier disparaît, pour tout le monde.",
		button = "Effacer", icon = "trash", variant = "secondary", onClick = geste(2) })

	register({ key = "tout_effacer", type = "action", label = "Effacer tous les graffitis",
		help = "Toute la peinture de la ville disparaît.",
		button = "Tout effacer", icon = "trash", variant = "danger",
		onClick = CLIENT and function()
			local envoyer = geste(3)
			if MRP.Confirm then
				MRP.Confirm("Effacer tous les graffitis", "Toute la peinture de la ville disparaît, pour tout le monde.",
					envoyer, { confirmLabel = "Tout effacer", variant = "danger" })
			else
				envoyer()
			end
		end or nil })

	register({ key = "actif", type = "bool", default = true, label = "Peinture autorisée",
		help = "Coupé, les bombes ne peignent plus (ce qui est déjà peint reste)." })

	 
	 
	 
	register({ key = "tags_gmod", type = "bool", default = false, label = "Tags de Garry's Mod (touche T)",
		help = "Le logo personnel que le jeu pose sur les murs. Coupé par défaut : une image trop lourde peut faire ramer ou planter le serveur." })

	for _, cle in ipairs({ "max_joueur", "max_points", "duree_heures" }) do
		local d = S.Reglages[cle]
		register({ key = cle, type = "number", default = d.defaut, min = d.min, max = d.max,
			decimals = d.decimales, label = d.label, help = d.aide })
	end
end

 
 
 

 
 
local function generateur(graine)
	local s = graine % 2147483647
	if s <= 0 then s = s + 2147483646 end
	return function(a, b)
		s = (s * 16807) % 2147483647
		return a + (b - a) * ((s - 1) / 2147483646)
	end
end

local PAS = 0.8  

 
 
 
function S.CheminCoulure(pos, normale, graine, petit)
	local R = generateur(graine)
	local longueur = R(4, 14) * (petit and 0.8 or 1.2)
	local vitesse = R(4, 8)
	local attente = R(0.5, 1.5)

	local cote = normale:Cross(vector_up)
	if cote:LengthSqr() < 0.01 then return {} end
	cote:Normalize()

	local cur = pos - vector_up + cote * R(-1, 1)
	local couru, derive, t = 0, 0, attente
	local pts = {}

	while couru < longueur and #pts < 24 do
		local tr = util.TraceLine({ start = cur + normale * 3, endpos = cur - normale * 4, mask = MASK_SOLID_BRUSHONLY })
		if not tr.Hit or math.abs(tr.HitNormal.z) > 0.7 then break end

		pts[#pts + 1] = { tr.HitPos, tr.HitNormal, t }
		couru = couru + PAS
		derive = math.Clamp(derive + R(-0.08, 0.08), -0.16, 0.16)
		cur = tr.HitPos - vector_up * PAS + cote * derive
		t = t + PAS / (vitesse * (1 - math.min(couru / longueur, 1) * 0.85))
	end

	local fin = #pts > 1 and (cur + vector_up * 0.5) or nil
	return pts, fin, t
end

