-- oink.industries
-- lua source: addons/mrp_flechettes/lua/mrp_flechettes/sh_regles.lua





















MRP_Flechettes = MRP_Flechettes or {}

local F = MRP_Flechettes
local Rg = F.Regles or {}
F.Regles = Rg

Rg.M501, Rg.HORLOGE = 0, 1
Rg.DEPART = 501
Rg.VOLEES_MAX = 20
Rg.PAR_VOLEE = 3
Rg.TAUREAU = 21                 
Rg.NOMS = { [0] = "501", [1] = "Tour de l'horloge" }

 
 
 

 
 
 
function Rg.Segment(G, u, v)
	local r = math.sqrt(u * u + v * v)
	if r <= G.R_BULL then return { n = 25, mult = 2, pts = 50 } end
	if r <= G.R_OUTER then return { n = 25, mult = 1, pts = 25 } end
	if r > G.R_D_OUT then return { n = 0, mult = 0, pts = 0 } end
	local th = math.deg(math.atan2(u, v)) % 360
	local k = math.floor((th + 9) / 18) % 20
	local n = G.Order[k + 1]
	local mult = 1
	if r >= G.R_T_IN and r < G.R_T_OUT then mult = 3 elseif r >= G.R_D_IN then mult = 2 end
	return { n = n, mult = mult, pts = n * mult }
end

 
function Rg.Support(G, u, v)
	if u * u + v * v <= G.R_BOARD * G.R_BOARD then return "sisal" end
	local w2 = G.CAB_W2 - G.WOOD
	if math.abs(u) < w2 - 0.3 and v > G.CAB_Z0 + G.WOOD - G.ZC + 0.3 and v < G.CAB_Z1 - G.WOOD - G.ZC - 0.3 then
		return "liege"
	end
	return "dehors"
end

 
function Rg.DistanceFil(G, u, v)
	local r = math.sqrt(u * u + v * v)
	local best = math.huge
	for _, R in ipairs({ G.R_BULL, G.R_OUTER, G.R_T_IN, G.R_T_OUT, G.R_D_IN, G.R_D_OUT }) do
		best = math.min(best, math.abs(r - R))
	end
	if r > G.R_OUTER and r < G.R_D_OUT then
		local th = math.deg(math.atan2(u, v)) % 360
		local d = (th - 9) % 18
		d = math.min(d, 18 - d)
		best = math.min(best, r * math.sin(math.rad(d)))
	end
	return best
end

 
function Rg.Court(seg)
	if not seg or seg.mult == 0 then return "-" end
	if seg.n == 25 then return seg.mult == 2 and "50" or "25" end
	if seg.mult == 3 then return "T" .. seg.n end
	if seg.mult == 2 then return "D" .. seg.n end
	return tostring(seg.n)
end

 
function Rg.Long(seg)
	if not seg or seg.mult == 0 then return "à côté" end
	if seg.n == 25 then return seg.mult == 2 and "le taureau" or "le 25" end
	if seg.mult == 3 then return "triple " .. seg.n end
	if seg.mult == 2 then return "double " .. seg.n end
	return "le " .. seg.n
end

 
function Rg.NomCible(c)
	if c >= Rg.TAUREAU then return "le taureau" end
	return "le " .. c
end

 
 
 

 
function Rg.Nouvelle(mode)
	return {
		mode = mode,
		scores = { Rg.DEPART, Rg.DEPART },    
		cibles = { 1, 1 },                    
		lances = { 0, 0 },                    
		volees = { 0, 0 },                    
		volee = {},                           
		debut = Rg.DEPART,                    
		tour = 1,
	}
end

 
function Rg.TotalVolee(g)
	local t = 0
	for _, s in ipairs(g.volee) do t = t + s.pts end
	return t
end

 
 
 
 
 
 
function Rg.Lancer(g, seg)
	local j = g.tour
	local v = { finVolee = false }
	g.lances[j] = g.lances[j] + 1
	g.volee[#g.volee + 1] = seg

	if g.mode == Rg.HORLOGE then
		local c = g.cibles[j]
		if (c < Rg.TAUREAU and seg.n == c) or (c >= Rg.TAUREAU and seg.n == 25) then
			v.avance = true
			if c >= Rg.TAUREAU then
				g.cibles[j] = Rg.TAUREAU + 1
				v.gagne, v.finVolee = true, true
				v.texte = "{joueur} touche le taureau : tour de l'horloge bouclé en " .. g.lances[j] .. " fléchettes !"
				return v
			end
			g.cibles[j] = c + 1
		end
		if #g.volee >= Rg.PAR_VOLEE then v.finVolee = true end
		return v
	end

	 
	local reste = g.scores[j] - seg.pts
	local depasse = reste < 0
	if g.doubleFin and (reste == 1 or (reste == 0 and seg.mult ~= 2)) then depasse = true end
	if depasse then
		g.scores[j] = g.debut
		v.depasse, v.finVolee = true, true
		if g.doubleFin and reste >= 0 then
			v.texte = "{joueur} doit finir sur un double : la volée ne compte pas."
		else
			v.texte = "{joueur} dépasse : la volée ne compte pas."
		end
		return v
	end
	g.scores[j] = reste
	if reste == 0 then
		v.gagne, v.finVolee = true, true
		v.texte = "{joueur} finit pile sur " .. Rg.Long(seg) .. " : partie gagnée !"
		return v
	end
	if #g.volee >= Rg.PAR_VOLEE then v.finVolee = true end
	return v
end

 
 
 
function Rg.FinVolee(g, v)
	local j = g.tour
	local r = {}
	g.volees[j] = g.volees[j] + 1

	if v.gagne then
		r.fin, r.gagnant = true, j
		return r
	end

	if not v.depasse then
		if g.mode == Rg.HORLOGE then
			r.texte = "{joueur} vise maintenant " .. Rg.NomCible(g.cibles[j]) .. "."
		else
			local t = Rg.TotalVolee(g)
			if t == 180 then
				r.texte = "Cent quatre-vingts pour {joueur} !"
			else
				r.texte = "{joueur} marque " .. t .. ", il reste " .. g.scores[j] .. "."
			end
		end
	end

	 
	local suivant = g.solo and j or (3 - j)
	local dernier = g.solo or j == 2
	if dernier and g.volees[j] >= Rg.VOLEES_MAX then
		r.fin = true
		if g.solo then
			r.gagnant = 0
		elseif g.mode == Rg.HORLOGE then
			r.gagnant = g.cibles[1] > g.cibles[2] and 1 or (g.cibles[2] > g.cibles[1] and 2 or 0)
		else
			r.gagnant = g.scores[1] < g.scores[2] and 1 or (g.scores[2] < g.scores[1] and 2 or 0)
		end
		return r
	end

	g.tour = suivant
	g.volee = {}
	g.debut = g.scores[suivant]
	return r
end

