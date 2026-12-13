-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/sh_shelf.lua


































MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning

T.ShelfClass = "mrp_tuning_shelf"
T.TyreRackClass = "mrp_tuning_tyrerack"

 
T.ShelfModel = "models/modernlyrp/tuning/etagere_01.mdl"
T.TyreRackModel = "models/modernlyrp/tuning/rack_pneus_01.mdl"
T.PotModel = "models/modernlyrp/tuning/pot_peinture_01.mdl"
T.KitBoxModel = "models/modernlyrp/tuning/kit_reparation_01.mdl"
T.TyreModel = "models/modernlyrp/tuning/pneu_01.mdl"

if SERVER then
	for _, m in ipairs({ T.ShelfModel, T.TyreRackModel, T.PotModel, T.KitBoxModel, T.TyreModel }) do
		util.PrecacheModel(m)
	end
end

 
 
 

local function row(x, ys, z)
	local out = {}

	for _, y in ipairs(ys) do out[#out + 1] = Vector(x, y, z) end

	return out
end

local POT_Y = { -32.52, -23.228, -13.937, -4.646, 4.646, 13.937, 23.228, 32.52 }
local KIT_Y = { -30.709, -18.425, -6.142, 6.142, 18.425, 30.709 }
local TYRE_Y = { -26.772, -8.924, 8.924, 26.772 }






T.ShelfAnchors = {
	pots = {},
	kits = row(0, KIT_Y, 17.218),
}

for _, z in ipairs({ 81.89, 56.693, 31.496 }) do
	for _, v in ipairs(row(3.675, POT_Y, z)) do T.ShelfAnchors.pots[#T.ShelfAnchors.pots + 1] = v end
end

T.TyreRackAnchors = {
	tyres = {},
}

for _, z in ipairs({ 23.034, 59.78 }) do
	for _, v in ipairs(row(-0.098, TYRE_Y, z)) do T.TyreRackAnchors.tyres[#T.TyreRackAnchors.tyres + 1] = v end
end

 
 
 

if MRP.Settings then
	local function register(def) MRP.Settings.Register("mrp_tuning", def) end

	register({
		key = "garage_shelf_pots", type = "number", default = 24,
		min = 1, max = 100, decimals = 0,
		label = "Étagère : pots de peinture rangés",
		help = "La place d'une étagère. Le stock maximum de pots est cette place fois le nombre d'étagères "
			.. "du mécanicien (posées ou rangées). 24 se voient sur l'étagère ; au-delà, ils comptent sans se voir.",
	})

	register({
		key = "garage_shelf_kits", type = "number", default = 6,
		min = 1, max = 100, decimals = 0,
		label = "Étagère : kits de réparation rangés",
		help = "La place d'une étagère pour les caisses à outils (6 se voient, sur la tablette du bas).",
	})

	register({
		key = "garage_rack_tyres", type = "number", default = 8,
		min = 1, max = 100, decimals = 0,
		label = "Rack : pneus neufs rangés",
		help = "La place d'un rack à pneus (8 se voient, sur deux niveaux).",
	})

	register({
		key = "garage_supply_range", type = "number", default = 600,
		min = 150, max = 3000, decimals = 0, suffix = " u",
		label = "Portée des meubles de rangement",
		help = "Une fourniture ne sert que si l'un des meubles du mécanicien qui la range (étagère, rack) est "
			.. "posé à moins de cette distance de lui. 600 u : une dizaine de mètres.",
	})
end

local function number(key, fallback, min, max)
	local v = MRP.Settings and tonumber(MRP.Settings.Get("mrp_tuning", key))

	if not v or v ~= v then return fallback end

	return math.Clamp(math.floor(v), min, max)
end

 
function T.StorageCapacity(id)
	if id == "paint" then return number("garage_shelf_pots", 24, 1, 100) end
	if id == "repairkit" then return number("garage_shelf_kits", 6, 1, 100) end
	if id == "tyre" then return number("garage_rack_tyres", 8, 1, 100) end

	return 0
end

 
function T.GarageSupplyRange()
	return number("garage_supply_range", 600, 150, 3000)
end

 
 
 

function T.IsShelf(ent)
	return IsValid(ent) and ent:GetClass() == T.ShelfClass
end

function T.IsTyreRack(ent)
	return IsValid(ent) and ent:GetClass() == T.TyreRackClass
end

 
function T.ShelfShown(ent)
	local n = ent.GetStock and ent:GetStock() or 0

	if T.IsShelf(ent) then return n % 256, math.floor(n / 256) end

	return n, 0
end

 
local HOME_NAME = { shelf = "une étagère d'atelier", tyrerack = "un rack à pneus" }
local HOME_NEAR = { shelf = "une de vos étagères", tyrerack = "votre rack à pneus" }
local THEIR = { paint = "Vos pots de peinture", repairkit = "Vos kits de réparation", tyre = "Vos pneus neufs" }

 
 
 
 
 
 
 
 
 
function T.GarageSupplyUsable(id, ply)
	local item = T.GarageItemByID and T.GarageItemByID[id]

	if not item or not item.storage then return true end

	local home = item.storage
	if not T.GarageItemByID[home] then return true end

	if CLIENT and not IsValid(ply) then ply = LocalPlayer() end
	if not IsValid(ply) then return false, "Joueur inconnu" end

	local range = T.GarageSupplyRange()
	local r2 = range * range
	local feet = ply:GetPos()
	local any = false

	if SERVER then
		for ent, pid in pairs(T.GaragePlacedOf and T.GaragePlacedOf(ply) or {}) do
			if pid == home then
				any = true

				if ent:GetPos():DistToSqr(feet) <= r2 then return true end
			end
		end
	else
		for _, r in ipairs(T.Garage and T.Garage.placed or {}) do
			if r.id == home then
				local pos = IsValid(r.ent) and r.ent:GetPos() or r.pos

				any = true

				if isvector(pos) and pos:DistToSqr(feet) <= r2 then return true end
			end
		end
	end

	local their = THEIR[id] or ("Vos " .. string.lower(item.name or id))

	if not any then
		return false, ("%s se rangent sur %s : posez-en %s (tablette, Mes objets ou Magasin)"):format(their,
			HOME_NAME[home] or "un meuble", home == "shelf" and "une" or "un")
	end

	return false, ("%s sont trop loin : il faut %s à moins de %d m de vous"):format(their,
		HOME_NEAR[home] or "votre meuble", math.floor(range * 0.01905 + 0.5))
end

 
 
 

local function register(class, name, model)
	local ENT = {}

	ENT.Type = "anim"
	ENT.Base = "base_anim"
	ENT.PrintName = name
	ENT.Author = "ModernlyRP"
	ENT.Category = "ModernlyRP"
	ENT.Spawnable = false
	ENT.AdminOnly = true
	ENT.RenderGroup = RENDERGROUP_OPAQUE
	ENT.MRPModel = model

	function ENT:SetupDataTables()
		 
		self:NetworkVar("Entity", 0, "owning_ent")
		 
		self:NetworkVar("Int", 0, "Stock")
	end

	function ENT:Initialize()
		self:SetModel(self.MRPModel)

		if SERVER then
			if T.ShelfInitServer then T.ShelfInitServer(self) end
		elseif T.ShelfInitClient then
			T.ShelfInitClient(self)
		end
	end

	if CLIENT then
		function ENT:Draw(flags)
			if T.ShelfDraw then T.ShelfDraw(self, flags) else self:DrawModel(flags) end
		end
	end

	scripted_ents.Register(ENT, class)
end

register(T.ShelfClass, "Étagère d'atelier", T.ShelfModel)
register(T.TyreRackClass, "Rack à pneus", T.TyreRackModel)

