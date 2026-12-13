-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/sh_vip.lua






























MRP = MRP or {}

local NW = "mrp_vip"

if MRP.Settings then
	MRP.Settings.Section("mrp_core", "vip", "Statut VIP")

	MRP.Settings.Register("mrp_core", {
		key = "vip_groups", type = "groups", default = {},
		label = "Rangs VIP permanents",
		help = "Ces rangs sont VIP sans rien acheter (partenaires, créateurs). "
			.. "Le VIP de saison, acheté en Gold dans le passe, s'y ajoute sans "
			.. "changer le rang du joueur.",
	})

	MRP.Settings.Register("mrp_core", {
		key = "ultra_name", type = "text", default = "Ultra", maxlen = 24,
		label = "Nom du grade",
		help = "Le nom que les addons affichent pour ce statut (« Réservée à l'Ultra », « remise Ultra »), "
			.. "lu par MRP.UltraName(). Jamais « VIP » écrit en dur dans un texte de joueur.",
	})

	MRP.Settings.Register("mrp_core", {
		key = "ultra_cosmetic_discount", type = "number", default = 15, min = 0, max = 90, decimals = 0, suffix = " %",
		label = "Remise Ultra sur les cosmétiques",
		help = "Vêtements, teintures, accessoires, tatouages, cicatrices, démarches et danses payés en dollars : "
			.. "le joueur Ultra voit et paie le prix remisé. 0 : pas de remise.",
	})
end

 
 
 
 
 
function MRP.UltraName()
	local name = MRP.Settings and MRP.Settings.Get("mrp_core", "ultra_name")
	name = isstring(name) and string.Trim(name) or ""

	return name ~= "" and name or "Ultra"
end

 
function MRP.IsVIP(ply)
	if CLIENT and ply == nil then ply = LocalPlayer() end

	return IsValid(ply) and ply:IsPlayer() and ply:GetNW2Bool(NW, false) == true
end

 
 
 
 
 
 
function MRP.HasUltraAccess(ply)
	if CLIENT and ply == nil then ply = LocalPlayer() end
	if not IsValid(ply) or not ply:IsPlayer() then return false end

	if MRP.IsVIP(ply) or ply:IsSuperAdmin() then return true end

	return hook.Run("MRP.UltraAccess", ply) == true
end

 
function MRP.UltraCosmeticDiscount()
	local pct = MRP.Settings and tonumber(MRP.Settings.Get("mrp_core", "ultra_cosmetic_discount")) or 15

	return math.Clamp(pct or 15, 0, 90)
end

 
 
 
 
 
function MRP.UltraCosmeticPrice(ply, price)
	price = math.floor(tonumber(price) or 0)
	if price <= 0 or not MRP.HasUltraAccess(ply) then return price end

	return math.floor(price * (100 - MRP.UltraCosmeticDiscount()) / 100 + 0.5)
end

