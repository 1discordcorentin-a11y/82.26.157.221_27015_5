-- oink.industries
-- lua source: addons/mrp_basket/lua/mrp_basket/sh_regles.lua











local B = MRP_Basket
local Rg = {}
B.Regles = Rg

Rg.TIRS = 10

function Rg.Nouvelle(solo)
	return { solo = solo and true or false, tour = 1, tirs = { 0, 0 }, paniers = { 0, 0 }, serie = { 0, 0 },
		hist = { {}, {} } }
end

 
function Rg.Tir(r, panier)
	local j = r.tour
	r.tirs[j] = r.tirs[j] + 1
	r.hist[j][r.tirs[j]] = panier and true or false
	if panier then
		r.paniers[j] = r.paniers[j] + 1
		r.serie[j] = r.serie[j] + 1
	else
		r.serie[j] = 0
	end
	local res = { serie = r.serie[j], joueur = j }
	if not r.solo then
		local autre = 3 - j
		if r.tirs[autre] < Rg.TIRS then r.tour = autre end
	end
	res.fini = Rg.Fini(r)
	return res
end

 
function Rg.Rate(r)
	return Rg.Tir(r, false)
end

function Rg.Fini(r)
	if r.solo then return r.tirs[1] >= Rg.TIRS end
	return r.tirs[1] >= Rg.TIRS and r.tirs[2] >= Rg.TIRS
end

function Rg.Gagnant(r)
	if r.solo then return 0 end
	if r.paniers[1] > r.paniers[2] then return 1 end
	if r.paniers[2] > r.paniers[1] then return 2 end
	return 0
end

 
function Rg.Etoiles(n)
	if n >= 8 then return 3 end
	if n >= 6 then return 2 end
	if n >= 4 then return 1 end
	return 0
end

 
function Rg.Bits(h)
	local b = 0
	for k = Rg.TIRS, 1, -1 do b = b * 2 + (h[k] and 1 or 0) end
	return b
end

function Rg.DeBits(b, n)
	local h = {}
	for k = 1, n do
		h[k] = b % 2 == 1
		b = math.floor(b / 2)
	end
	return h
end

