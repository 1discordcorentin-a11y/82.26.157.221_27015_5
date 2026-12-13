-- oink.industries
-- lua source: addons/mrp_bucheron/lua/mrp_bucheron/sh_darkrp.lua









local B = MRP_Bucheron

 
 
 

B.Shop = {
	{ kind = "mill",     name = "Scie de tête",       model = B.Models.mill },
	{ kind = "pallet",   name = "Palette",            model = B.Models.pallet },
	{ kind = "jerrican", name = "Jerrican d'essence", model = B.Models.jerrican },
}

B.DarkRPReady = B.DarkRPReady or false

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
		color = Color(168, 112, 62),
		canSee = function() return true end,
		sortOrder = 47,
	})

	return true
end

local function spawn(ply, tr, item)
	local ent = ents.Create(B.Classes[item.mrpBucheron])
	if not IsValid(ent) then error("classe " .. tostring(item.mrpBucheron) .. " introuvable") end

	ent:SetPos(tr.HitPos)
	ent.SID = ply.SID
	ent.DarkRPItem = item
	ent:Spawn()
	ent:Activate()

	if ent.Setowning_ent then ent:Setowning_ent(ply) end
	if ent.CPPISetOwner then ent:CPPISetOwner(ply) end

	 
	if item.mrpBucheron == "mill" then ent:SetAngles(Angle(0, ply:EyeAngles().y + 90, 0)) end

	DarkRP.placeEntity(ent, tr, ply)

	local phys = ent:GetPhysicsObject()
	if IsValid(phys) then phys:Wake() end

	return ent
end

local function fill(item, def, category, index)
	item.name = def.name
	item.model = def.model
	item.price = B.Int("price_" .. def.kind)
	item.max = B.Int("max_" .. def.kind)
	item.getMax = function() return B.Int("max_" .. def.kind) end
	item.sortOrder = index
	item.category = category
	item.mrpBucheron = def.kind
end

function B.SyncF4()
	if not B.DarkRPReady or not DarkRP or not DarkRP.createEntity or not DarkRPEntities then return end

	local category = B.Text("category", "Bûcheron")
	if not ensureCategory(category) then return end

	local done = {}

	for i, item in pairs(DarkRPEntities) do
		local kind = istable(item) and item.mrpBucheron

		if kind then
			local index, def
			for k, d in ipairs(B.Shop) do
				if d.kind == kind then index, def = k, d end
			end

			if not def or done[kind] or item.category ~= category then
				DarkRP.removeEntity(i)
			else
				fill(item, def, category, index)
				done[kind] = true
			end
		end
	end

	for index, def in ipairs(B.Shop) do
		 
		 
		if not done[def.kind] and scripted_ents.GetStored(B.Classes[def.kind]) then
			local item = {
				ent = B.Classes[def.kind],
				cmd = "buybucheron_" .. def.kind,
				allowTools = false,
				customCheck = function(ply) return B.IsLumberjack(ply) end,
				CustomCheckFailMsg = "Réservé aux bûcherons.",
				spawn = spawn,
			}

			fill(item, def, category, index)
			DarkRP.createEntity(def.name, item)
		end
	end
end

hook.Add("loadCustomDarkRPItems", "MRP_Bucheron.F4", function()
	B.DarkRPReady = true
	timer.Simple(0, B.SyncF4)
end)

if not table.IsEmpty(RPExtraTeams or {}) then
	B.DarkRPReady = true
	timer.Simple(0, B.SyncF4)
end

hook.Add("MRP.SettingChanged", "MRP_Bucheron.F4", function(addon, key)
	if addon ~= B.SettingsID then return end
	if key == "category" or string.StartWith(key, "price_") or string.StartWith(key, "max_") then B.SyncF4() end
end)

