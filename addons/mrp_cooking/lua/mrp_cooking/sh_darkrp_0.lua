-- oink.industries
-- lua source: addons/mrp_cooking/lua/mrp_cooking/sh_darkrp.lua















local C = MRP_Cooking

C.DarkRPReady = C.DarkRPReady or false

local function cmdOf(kind) return "buycooking_" .. kind end

local function canBuy(ply)
	if not C.IsCook(ply) then return false, "Réservé au cuisinier." end
	return true
end

local function spawn(ply, tr, item)
	local def = C.Stations[item.mrpCooking]
	local ent = ents.Create(def.class)
	if not IsValid(ent) then error("classe " .. def.class .. " introuvable") end

	ent:Setowning_ent(ply)
	ent:SetPos(tr.HitPos)
	ent.SID = ply.SID
	ent.DarkRPItem = item
	ent:Spawn()
	ent:Activate()

	if ent.CPPISetOwner then ent:CPPISetOwner(ply) end

	DarkRP.placeEntity(ent, tr, ply)

	local phys = ent:GetPhysicsObject()
	if IsValid(phys) then phys:Wake() end

	hook.Run("MRP_Cooking.Bought", ply, ent, item.mrpCooking)

	return ent
end

local function ensureCategory(name)
	local cats = DarkRP.getCategories and DarkRP.getCategories()
	if not cats or not cats.entities then return false end

	for _, c in ipairs(cats.entities) do
		if c.name == name then return true end
	end

	DarkRP.createCategory({
		name = name,
		categorises = "entities",
		startExpanded = true,
		 
		 
		color = Color(0, 100, 253),
		canSee = function() return true end,
		sortOrder = 45,
	})

	return true
end

local function fill(item, kind)
	local def = C.Stations[kind]

	item.name = def.name
	item.model = def.model
	item.price = C.StationPrice(kind)
	item.max = def.max
	item.sortOrder = def.sort
	item.mrpCooking = kind
end










local function pretCmd(id) return "buycookingpret_" .. id end

 
 
local function pretOn() return C.PretOn and C.PretOn() or false end
local function pretPct() return C.PretCostPct and C.PretCostPct() or 35 end
local function pretMax() return C.PretMax and C.PretMax() or 4 end

local function canBuyPret(ply, id)
	if not pretOn() then return false, "Les plats tout prêts ne sont pas en vente." end
	if not C.IsCook(ply) then return false, "Réservé au cuisinier." end
	if not C.Dish(id) then return false, "Ce plat n'est plus à la carte." end
	return true
end

 
local function pretLayers(dish)
	local out = {}
	for i, part in ipairs(dish.parts or {}) do
		local def = C.Foods and C.Foods[part.food]
		local skin
		if def and def.cook then skin = (part.form == "bolo") and 3 or 1 end
		out[i] = { food = part.food, form = part.form, cooked = part.cooked and true or false, q = 1, skin = skin }
	end
	return out
end

local function spawnPret(ply, tr, item)
	local dish = C.Dish(item.mrpCookingPret)
	local plate = ents.Create(C.PlateClass)
	if not (dish and IsValid(plate)) then error("plat tout prêt impossible : " .. tostring(item.mrpCookingPret)) end

	plate:SetContainer(dish.container)
	plate:Setowning_ent(ply)
	plate:SetPos(tr.HitPos)
	plate.SID = ply.SID
	plate.DarkRPItem = item
	plate:Spawn()
	plate:Activate()
	plate:SetBorn(CurTime())
	if plate.CPPISetOwner then plate:CPPISetOwner(ply) end

	 
	if dish.container == "pizza" and C.Game and C.Game.RollEncode then
		local full = {}
		for i = 1, C.RollSectors or 12 do full[i] = 1 end
		plate:SetShape(C.Game.RollEncode(full))
		plate.ShapeQ = 1
	end
	if dish.baked then plate:SetBake(1) end

	plate.mrpLayers = pretLayers(dish)
	C.PublishLayers(plate)

	 
	plate:SetDishID(dish.id)
	plate:SetStars(3)
	plate:SetEnergy(math.max(1, math.floor(dish.energy + 0.5)))

	plate:SetServed(true)
	plate:SetServedAt(CurTime())
	plate:SetPrice(C.PriceOf(C.Kitchen(ply), dish))
	plate.mrpPret = true

	DarkRP.placeEntity(plate, tr, ply)
	local phys = plate:GetPhysicsObject()
	if IsValid(phys) then phys:Wake() end

	MRP.NotifyPlayer(ply, ("%s posé : en vente à %s, le prix de votre borne."):format(dish.name, MRP.Money(plate:GetPrice())), "success", 5)
	hook.Run("MRP_Cooking.PretBought", ply, plate, dish.id)
	return plate
end

local function fillPret(item, dish)
	local cont = C.ContainerByID[dish.container] or C.Containers[1]
	item.name = dish.name .. " (tout prêt)"
	item.model = cont and cont.model or "models/props_junk/garbage_takeoutcarton001a.mdl"
	item.price = math.floor((tonumber(dish.price) or 0) * pretPct() / 100)
	item.max = pretMax()
	item.sortOrder = 100 + (tonumber(dish.sort) or 0)
	item.mrpCookingPret = dish.id
end

 
function C.SyncF4()
	if not C.DarkRPReady or not DarkRP or not DarkRP.createEntity or not DarkRPEntities then return end

	local category = C.CategoryName()
	if not ensureCategory(category) then return end

	local done, donePret = {}, {}

	 
	for i, item in pairs(DarkRPEntities) do
		local kind = istable(item) and item.mrpCooking
		local pret = istable(item) and item.mrpCookingPret

		if pret then
			local dish = C.Dish(pret)
			if not pretOn() or not dish or donePret[pret] or item.category ~= category then
				DarkRP.removeEntity(i)
			else
				fillPret(item, dish)
				donePret[pret] = true
			end
		elseif kind then
			if not C.Stations[kind] or done[kind] or item.category ~= category then
				DarkRP.removeEntity(i)
			else
				fill(item, kind)
				done[kind] = true
			end
		end
	end

	for _, kind in ipairs(C.StationOrder) do
		 
		 
		if not done[kind] and scripted_ents.GetStored(C.Stations[kind].class) then
			local item = {
				ent = C.Stations[kind].class,
				cmd = cmdOf(kind),
				category = category,
				allowTools = false,
				customCheck = function(ply) return canBuy(ply) == true end,
				CustomCheckFailMsg = function(ply)
					local _, why = canBuy(ply)
					return why or "Indisponible."
				end,
				spawn = spawn,
			}

			fill(item, kind)
			DarkRP.createEntity(C.Stations[kind].name, item)
		end
	end

	if not pretOn() or not scripted_ents.GetStored(C.PlateClass) then return end

	for _, dish in ipairs(C.Dishes()) do
		local id = dish.id
		if isstring(id) and id:match("^[%w_]+$") and not donePret[id] then
			local item = {
				ent = C.PlateClass,
				cmd = pretCmd(id),
				category = category,
				allowTools = false,
				customCheck = function(ply) return canBuyPret(ply, id) == true end,
				CustomCheckFailMsg = function(ply)
					local _, why = canBuyPret(ply, id)
					return why or "Indisponible."
				end,
				spawn = spawnPret,
			}

			fillPret(item, dish)
			DarkRP.createEntity(item.name, item)
		end
	end
end

hook.Add("loadCustomDarkRPItems", "MRP_Cooking.F4", function()
	C.DarkRPReady = true

	 
	timer.Simple(0, C.SyncF4)
end)

 
if not table.IsEmpty(RPExtraTeams or {}) then
	C.DarkRPReady = true
	timer.Simple(0, C.SyncF4)
end

hook.Add("MRP.SettingChanged", "MRP_Cooking.F4", function(addon, key)
	if addon ~= "mrp_cooking" then return end
	if key == "category" or key == "postes" or string.StartWith(key, "price_") or string.StartWith(key, "pret_") then C.SyncF4() end
end)

 
if SERVER then
	hook.Add("MRP_Cooking.CatalogChanged", "MRP_Cooking.F4", function() timer.Simple(0, C.SyncF4) end)
elseif MRP.Sync and MRP.Sync.OnChange then
	MRP.Sync.OnChange(C.SyncKey, "mrp_cooking.f4", function() timer.Simple(0, C.SyncF4) end)
end

