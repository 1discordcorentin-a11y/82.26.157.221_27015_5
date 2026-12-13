-- oink.industries
-- lua source: addons/mrp_bucheron/lua/mrp_bucheron/sh_carnet.lua













local B = MRP_Bucheron

B.CarnetID = "bucheron"

 
B.Rares = {
	merisier   = { name = "Merisier",        from = { hetre = true, charme = true }, setting = "rare_chance" },
	centenaire = { name = "Chêne centenaire", from = { chene = true },               setting = "centenaire_chance" },
}

B.NW_RARE = "mrpBucheronRare"    
B.NW_MARK = "mrpBucheronMark"    

B.CarnetDef = {
	titre = "Carnet d'essences",
	couverture = "bois",
	onglet = "mrp_bucheron",
	records = { { cle = "qualite", nom = "Qualité", unite = "%" } },
	objets = {
		{ id = "peuplier",   nom = "Peuplier",         rarete = 1, modele = "models/props_foliage/tree_poplar_01.mdl",     gold = 0,
			description = "Droit et léger, il pousse vite au bord des routes." },
		{ id = "hetre",      nom = "Hêtre",            rarete = 1, modele = "models/props_foliage/tree_deciduous_01a.mdl", gold = 0,
			description = "Le bois de tous les jours : planches, bûches, manches d'outils." },
		{ id = "charme",     nom = "Charme",           rarete = 1, modele = "models/props_foliage/tree_deciduous_03a.mdl", gold = 0,
			description = "Dur et serré, il se coupe vite et chauffe longtemps." },
		{ id = "chene",      nom = "Chêne",            rarete = 2, modele = "models/props_foliage/oak_tree01.mdl",         gold = 0,
			description = "Large et lent à tomber : quatre grumes au pied." },
		{ id = "merisier",   nom = "Merisier",         rarete = 3, modele = "models/props_foliage/tree_deciduous_01a.mdl", gold = 0.01,
			description = "Un bois rosé que les ébénistes s'arrachent. Il se cache parmi les hêtres et les charmes." },
		{ id = "centenaire", nom = "Chêne centenaire", rarete = 4, modele = "models/props_foliage/oak_tree01.mdl",         gold = 0.05,
			description = "Planté avant la fondation de Rockford. On en voit un par saison, quand on a de la chance." },
	},
}

 
function B.CarnetItem(tree)
	local rare = tree:GetNW2String(B.NW_RARE, "")
	if B.Rares[rare] then return rare end
	return B.TreeType(tree).id
end

 
function B.TreeName(tree)
	local rare = B.Rares[tree:GetNW2String(B.NW_RARE, "")]
	return rare and rare.name or B.TreeType(tree).name
end

 
function B.OnMark(tree)
	local mark = tree:GetNW2Float(B.NW_MARK, -1)
	if mark < 0 then return false end
	return math.abs(math.AngleDifference(tree:GetFallYaw(), mark)) <= B.Num("mark_tolerance")
end

function B.RegisterCarnet()
	if B.CarnetRegistered then return true end
	if not (MRP and MRP.Metiers and MRP.Metiers.Collection) then return false end
	MRP.Metiers.Collection(B.CarnetID, table.Copy(B.CarnetDef))
	B.CarnetRegistered = true
	return true
end

 
if not B.RegisterCarnet() then
	hook.Add("InitPostEntity", "MRP_Bucheron.Carnet", function() B.RegisterCarnet() end)
end

