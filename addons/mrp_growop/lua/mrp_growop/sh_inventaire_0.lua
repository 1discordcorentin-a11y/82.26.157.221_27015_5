-- oink.industries
-- lua source: addons/mrp_growop/lua/mrp_growop/sh_inventaire.lua





















MRP_GROWOP = MRP_GROWOP or {}

 
local FORMES = {
	zgo2_weedblock = { nom = "Bloc" },
	zgo2_jar       = { nom = "Bocal", weed = true, vide = "Bocal vide" },
	zgo2_baggy     = { nom = "Sachet", weed = true, vide = "Sachet vide" },
	zgo2_joint_ent = { nom = "Joint", weed = true },
	zgo2_edible    = { nom = "Préparation", weed = true },
	zgo2_seed      = { nom = "Graines" },
}
MRP_GROWOP.FormesInventaire = FORMES













MRP_GROWOP.SacADos = "zgo2_backpack"
MRP_GROWOP.RefusSac = "La weed se transporte dans le sac à dos de weed, en vente chez le receleur."

 
local HORS_SAC = { zgo2_weedbranch = true }
for classe in pairs(FORMES) do HORS_SAC[classe] = true end
MRP_GROWOP.HorsSac = HORS_SAC

hook.Add("MRP.Inventory.DenyClass", "MRP_GROWOP.Herbe", function(kind, class)
	if kind == "entity" and HORS_SAC[class] then return MRP_GROWOP.RefusSac end
	if kind == "weapon" and class == MRP_GROWOP.SacADos then
		return "Le sac à dos de weed reste sur votre dos."
	end
end)

 
function MRP_GROWOP.HerbePrete() return zgo2 and zgo2.Plant and zgo2.config and true or false end

