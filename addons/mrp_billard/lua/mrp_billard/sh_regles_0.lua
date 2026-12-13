-- oink.industries
-- lua source: addons/mrp_billard/lua/mrp_billard/sh_regles.lua























MRP_Billard = MRP_Billard or {}

local B = MRP_Billard
local Rg = B.Regles or {}
B.Regles = Rg

Rg.PLEINES, Rg.RAYEES = 1, 2
Rg.NOMS = { [1] = "pleines", [2] = "rayées" }

 
function Rg.Famille(n)
	if n == 0 then return 0 end
	if n == 8 then return 8 end
	return n < 8 and Rg.PLEINES or Rg.RAYEES
end

 
function Rg.Restantes(pos, fam)
	local c = 0
	for n = 1, 15 do
		if pos[n] and Rg.Famille(n) == fam then c = c + 1 end
	end
	return c
end

 
 
 
 
 
 
 
 
 
 
 
function Rg.Juger(g, avant, res)
	local tour = g.tour
	local autre = g.solo and tour or (3 - tour)
	local fam = g.familles[tour]
	local v = { familles = { g.familles[1], g.familles[2] }, garde = false, enMain = false }

	local blanche, huit, miennes, autres = false, false, 0, {}
	for _, n in ipairs(res.pocketed) do
		local f = Rg.Famille(n)
		if f == 0 then blanche = true
		elseif f == 8 then huit = true
		else
			if fam and f == fam then miennes = miennes + 1 end
			autres[#autres + 1] = n
		end
	end

	 
	local surLa8 = fam ~= nil and Rg.Restantes(avant, fam) == 0

	 
	if g.casse then
		if huit then
			v.retriangle, v.garde = true, true
			v.texte = "La 8 à la casse : on remet le triangle, {joueur} recasse."
			return v
		end
		if blanche then
			v.faute, v.enMain = "blanche", true
			v.texte = "{joueur} rentre la blanche à la casse : faute."
			return v
		end
		v.garde = #autres > 0
		v.texte = v.garde and "Belle casse de {joueur}, qui garde la main." or nil
		return v
	end

	 
	local first = res.first
	if blanche then
		v.faute = "blanche"
	elseif first == nil then
		v.faute = "rien"
	elseif fam == nil then
		if first == 8 then v.faute = "huit" end
	elseif surLa8 then
		if first ~= 8 then v.faute = "famille" end
	elseif Rg.Famille(first) ~= fam then
		v.faute = "famille"
	end

	 
	if huit then
		if surLa8 and not v.faute then
			v.gagnant, v.perdant = tour, (not g.solo) and autre or nil
			v.texte = "{joueur} rentre la 8 : partie gagnée !"
		else
			v.perdant, v.gagnant = tour, (not g.solo) and autre or nil
			v.texte = v.faute and "{joueur} rentre la 8 sur une faute : partie perdue." or "{joueur} rentre la 8 trop tôt : partie perdue."
		end
		return v
	end

	if v.faute then
		v.enMain = true
		v.texte = ({
			blanche = "{joueur} rentre la blanche : faute.",
			rien = "{joueur} ne touche aucune bille : faute.",
			huit = "{joueur} touche la 8 en premier : faute.",
			famille = "{joueur} touche d'abord une bille adverse : faute.",
		})[v.faute]
		return v
	end

	 
	if fam == nil and #autres > 0 then
		local f = Rg.Famille(autres[1])
		v.familles[tour] = f
		if not g.solo then v.familles[autre] = 3 - f end
		v.garde = true
		v.texte = "{joueur} joue les " .. Rg.NOMS[f] .. "."
		return v
	end

	v.garde = miennes > 0
	return v
end

