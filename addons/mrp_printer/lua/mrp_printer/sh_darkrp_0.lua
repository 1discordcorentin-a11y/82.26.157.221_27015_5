-- oink.industries
-- lua source: addons/mrp_printer/lua/mrp_printer/sh_darkrp.lua


































local P = MRP_Printer

P.DarkRPReady = P.DarkRPReady or false

local function cmdOf(id) return "buyprinter_" .. id end

 
 
 

 
function P.CountOwned(ply)
	local n = 0

	for _, ent in ipairs(ents.FindByClass(P.Class)) do
		if ent.Getowning_ent and ent:Getowning_ent() == ply then n = n + 1 end
	end

	return n
end

 
 
function P.CanBuy(ply, t)
	if not IsValid(ply) or not t then return false, "Imprimante indisponible." end

	 
	 
	if MRP.Jobs and isfunction(MRP.Jobs.Peut) and not MRP.Jobs.Peut(ply, "imprimer") then
		return false, "Votre métier ne peut pas acheter d'imprimante."
	end

	if #t.jobs > 0 then
		local job = ply.getJobTable and ply:getJobTable()
		local cmd = job and job.command

		if not cmd or not table.HasValue(t.jobs, cmd) then
			return false, "Votre métier ne permet pas d'acheter cette imprimante."
		end
	end

	local cap = P.MaxTotal()

	 
	 
	if SERVER and cap > 0 and P.CountOwned(ply) >= cap then
		return false, ("Vous possédez déjà %d imprimantes."):format(cap)
	end

	return true
end

function P.CanBuyRack(ply)
	if not IsValid(ply) or not P.RackEnabled() then return false, "Le rack n'est pas en vente." end

	 
	 
	if MRP.Jobs and isfunction(MRP.Jobs.Peut) and not MRP.Jobs.Peut(ply, "imprimer") then
		return false, "Votre métier ne peut pas acheter d'imprimante."
	end

	return true
end

 
 
 

local function spawn(ply, tr, item)
	local ent = ents.Create(P.Class)
	if not IsValid(ent) then error("classe " .. P.Class .. " introuvable") end

	 
	ent.TypeID = item.mrpPrinter

	if ent.Setowning_ent then ent:Setowning_ent(ply) end

	ent:SetPos(tr.HitPos)
	ent.SID = ply.SID
	ent.DarkRPItem = item
	ent:Spawn()
	ent:Activate()

	if ent.CPPISetOwner then ent:CPPISetOwner(ply) end

	DarkRP.placeEntity(ent, tr, ply)

	local phys = ent:GetPhysicsObject()
	if IsValid(phys) then phys:Wake() end

	hook.Run("MRP_Printer.Bought", ply, ent, item.mrpPrinter)

	return ent
end

local function spawnRack(ply, tr, item)
	local ent = ents.Create(P.RackClass)
	if not IsValid(ent) then error("classe " .. P.RackClass .. " introuvable") end

	if ent.Setowning_ent then ent:Setowning_ent(ply) end

	ent:SetPos(tr.HitPos)
	ent.SID = ply.SID
	ent.DarkRPItem = item
	ent:Spawn()
	ent:Activate()

	if ent.CPPISetOwner then ent:CPPISetOwner(ply) end

	DarkRP.placeEntity(ent, tr, ply)

	local phys = ent:GetPhysicsObject()
	if IsValid(phys) then phys:Wake() end

	hook.Run("MRP_Printer.RackBought", ply, ent)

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
		sortOrder = 40,
	})

	return true
end

local function fill(item, t)
	item.name = t.name
	item.model = t.rack and t.model or P.ModelOf(t)
	item.price = t.price
	item.max = t.max
	item.level = t.level > 0 and t.level or nil
	item.sortOrder = t.sort
	item.mrpPrinter = t.id
end

 
 
 
function P.SyncF4()
	if not P.DarkRPReady or not DarkRP or not DarkRP.createEntity or not DarkRPEntities then return end

	local category = P.CategoryName()

	if not ensureCategory(category) then return end

	local wanted = {}

	for _, t in ipairs(P.Catalog()) do
		if t.f4 then wanted[t.id] = t end
	end

	 
	 
	 
	if P.RackEnabled() and scripted_ents.GetStored(P.RackClass) then
		wanted[P.RackItem] = {
			id = P.RackItem, rack = true, name = "Rack d'imprimantes", model = P.RackModel,
			price = P.RackPrice(), max = 1, level = 0, sort = 0,
		}
	end

	local done = {}

	 
	for i, item in pairs(DarkRPEntities) do
		local id = istable(item) and item.mrpPrinter

		if id then
			local t = wanted[id]

			if not t or done[id] or item.category ~= category then
				DarkRP.removeEntity(i)
			else
				fill(item, t)
				done[id] = true
			end
		end
	end

	for id, t in pairs(wanted) do
		if not done[id] then
			local item = {
				ent = t.rack and P.RackClass or P.Class,
				cmd = t.rack and "buyprinterrack" or cmdOf(id),
				category = category,
				allowTools = false,
				customCheck = t.rack and function(ply) return P.CanBuyRack(ply) == true end or function(ply)
					return P.CanBuy(ply, P.Type(id)) == true
				end,
				CustomCheckFailMsg = t.rack and function(ply)
					local _, why = P.CanBuyRack(ply)
					return why or "Rack indisponible."
				end or function(ply)
					local _, why = P.CanBuy(ply, P.Type(id))
					return why or "Imprimante indisponible."
				end,
				spawn = t.rack and spawnRack or spawn,
			}

			fill(item, t)

			DarkRP.createEntity(t.name, item)
		end
	end

	hook.Run("MRP_Printer.F4Synced")
end







hook.Add("loadCustomDarkRPItems", "MRP_Printer.F4", function()
	P.DarkRPReady = true

	 
	timer.Simple(0, P.SyncF4)
end)

 
if not table.IsEmpty(RPExtraTeams or {}) then
	P.DarkRPReady = true
end

 
hook.Add("MRP.SettingChanged", "MRP_Printer.F4", function(addon, key)
	if addon == "mrp_printer" and (key == "category" or key == "rack" or key == "rack_price") then P.SyncF4() end
end)

 
if CLIENT then
	MRP.Sync.OnChange(P.SyncKey, "mrp_printer.f4", function() P.SyncF4() end)
end

