-- oink.industries
-- lua source: addons/mrp_fentanyl/lua/mrp_fentanyl/sh_darkrp.lua


















local F = MRP_Fentanyl

F.DarkRPReady = F.DarkRPReady or false

 
F.ShopOrder = { "reactor", "hood", "dryer", "scale", "press", "crate", "solvent", "binder", "jar", "bags", "ppe" }

local function defOf(kind) return F.Stations[kind] or F.Items[kind] end

local function ensureCategory(name, categorises, sort)
	local cats = DarkRP.getCategories and DarkRP.getCategories()
	if not cats or not cats[categorises] then return false end

	for _, c in ipairs(cats[categorises]) do
		if c.name == name then return true end
	end

	DarkRP.createCategory({
		name = name,
		categorises = categorises,
		startExpanded = true,
		 
		color = Color(0, 100, 253),
		canSee = function() return true end,
		sortOrder = sort,
	})

	return true
end

local function spawn(ply, tr, item)
	local def = defOf(item.mrpFentanyl)
	local ent = ents.Create(def.class)
	if not IsValid(ent) then error("classe " .. def.class .. " introuvable") end

	ent:SetPos(tr.HitPos)
	ent.SID = ply.SID
	ent.DarkRPItem = item
	ent:Spawn()
	ent:Activate()

	if ent.Setowning_ent then ent:Setowning_ent(ply) end
	if ent.CPPISetOwner then ent:CPPISetOwner(ply) end
	if F.SetHolder then F.SetHolder(ent, ply) end

	 
	if ent.MRPFentanylStation then ent:SetAngles(Angle(0, ply:EyeAngles().y + 180, 0)) end

	DarkRP.placeEntity(ent, tr, ply)

	local phys = ent:GetPhysicsObject()
	if IsValid(phys) then phys:Wake() end

	hook.Run("MRP_Fentanyl.Bought", ply, item.mrpFentanyl, item.price)
	return ent
end

local function fill(item, kind, category, index)
	local def = defOf(kind)

	item.name = def.name
	 
	 
	item.model = F.ShopModel(kind)
	item.price = F.Stations[kind] and F.StationPrice(kind) or F.ItemPrice(kind)
	item.max = F.Int("max_" .. kind)
	item.getMax = function() return F.Int("max_" .. kind) end
	item.sortOrder = index
	item.category = category
	item.mrpFentanyl = kind
end

local function syncLab()
	local category = F.Text("category_lab", "Laboratoire")
	if category == "" then category = "Laboratoire" end
	if not ensureCategory(category, "entities", 46) then return end

	local done = {}

	 
	for i, item in pairs(DarkRPEntities) do
		local kind = istable(item) and item.mrpFentanyl

		if kind then
			if not defOf(kind) or done[kind] or item.category ~= category then
				DarkRP.removeEntity(i)
			else
				fill(item, kind, category, table.KeyFromValue(F.ShopOrder, kind) or 99)
				done[kind] = true
			end
		end
	end

	for index, kind in ipairs(F.ShopOrder) do
		local def = defOf(kind)

		 
		 
		if not done[kind] and scripted_ents.GetStored(def.class) then
			local item = {
				ent = def.class,
				cmd = "buyfentanyl_" .. kind,
				allowTools = false,
				customCheck = function(ply) return F.CanProduce(ply) == true end,
				CustomCheckFailMsg = function(ply)
					local _, why = F.CanProduce(ply)
					return why ~= "" and why or "Indisponible."
				end,
				spawn = spawn,
			}

			fill(item, kind, category, index)
			DarkRP.createEntity(def.name, item)
		end
	end
end

local function syncNaloxone()
	local category = F.Text("category", "Santé")
	if category == "" then category = "Santé" end
	if not ensureCategory(category, "weapons", 60) then return end

	local found = false

	for i, item in pairs(CustomShipments) do
		if istable(item) and item.mrpFentanylNaloxone then
			if found or item.category ~= category then
				DarkRP.removeShipment(i)
			else
				item.pricesep = F.Int("naloxone_price")
				item.model = F.Models.naloxone
				found = true
			end
		end
	end

	if found or not weapons.GetStored(F.NaloxoneClass) then return end

	DarkRP.createShipment("Naloxone", {
		model = F.Models.naloxone,
		entity = F.NaloxoneClass,
		price = 0,
		amount = 1,
		separate = true,
		pricesep = F.Int("naloxone_price"),
		noship = true,
		category = category,
		mrpFentanylNaloxone = true,
	})
end

function F.SyncF4()
	if not F.DarkRPReady or not DarkRP or not DarkRP.createEntity or not DarkRPEntities or not CustomShipments then return end

	 
	for i, item in pairs(CustomShipments) do
		if istable(item) and item.mrpFentanyl == true then DarkRP.removeShipment(i) end
	end

	syncLab()
	syncNaloxone()
end

hook.Add("loadCustomDarkRPItems", "MRP_Fentanyl.F4", function()
	F.DarkRPReady = true
	timer.Simple(0, F.SyncF4)
end)

if not table.IsEmpty(RPExtraTeams or {}) then
	F.DarkRPReady = true
	timer.Simple(0, F.SyncF4)
end

 
 
 
hook.Add("InitPostEntity", "MRP_Fentanyl.F4", function() F.SyncF4() end)

hook.Add("MRP.SettingChanged", "MRP_Fentanyl.F4", function(addon, key)
	if addon ~= "mrp_fentanyl" then return end

	if key == "category" or key == "category_lab" or key == "naloxone_price" or key == "articles"
		or string.StartWith(key, "price_") or string.StartWith(key, "max_") then
		F.SyncF4()
	end
end)

