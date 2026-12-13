-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_cctv/sh_darkrp.lua












local C = MRP_CCTV

C.DarkRPReady = C.DarkRPReady or false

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

local function spawnCamera(ply, tr, item)
	local ent = ents.Create(C.CameraClass)
	if not IsValid(ent) then error("classe " .. C.CameraClass .. " introuvable") end

	ent:Setowning_ent(ply)
	ent:SetPos(tr.HitPos + tr.HitNormal * 8)
	ent.SID = ply.SID
	ent.DarkRPItem = item
	ent:Spawn()
	ent:Activate()

	if ent.CPPISetOwner then ent:CPPISetOwner(ply) end

	C.TakeInHand(ply, ent)

	return ent
end

local function spawnMonitor(ply, tr, item)
	local ent = ents.Create(C.MonitorClass)
	if not IsValid(ent) then error("classe " .. C.MonitorClass .. " introuvable") end

	ent:Setowning_ent(ply)
	ent:SetPos(tr.HitPos)
	ent.SID = ply.SID
	ent.DarkRPItem = item
	ent:Spawn()
	ent:Activate()

	if ent.CPPISetOwner then ent:CPPISetOwner(ply) end

	DarkRP.placeEntity(ent, tr, ply)

	 
	ent:SetAngles(Angle(0, ply:EyeAngles().y + 180, 0))

	local phys = ent:GetPhysicsObject()
	if IsValid(phys) then phys:Wake() end

	return ent
end

local ITEMS = {
	{
		key = "camera", name = "Caméra de surveillance", cmd = C.CameraCmd, ent = C.CameraClass,
		model = C.CameraModel, sort = 1,
		price = function() return C.CameraPrice() end,
		max = function() return C.MaxCameras() end,
		spawn = spawnCamera,
	},
	{
		key = "monitor", name = "Moniteur de surveillance", cmd = C.MonitorCmd, ent = C.MonitorClass,
		model = C.MonitorModel, sort = 2,
		price = function() return C.MonitorPrice() end,
		max = function() return C.MaxMonitors() end,
		spawn = spawnMonitor,
	},
}

local function fill(item, def, category)
	item.name = def.name
	item.model = def.model
	item.price = def.price()
	item.max = def.max()
	item.category = category
	item.sortOrder = def.sort
	item.mrpCCTV = def.key
end

 
 
 
function C.SyncF4()
	if not C.DarkRPReady or not DarkRP or not DarkRP.createEntity or not DarkRPEntities then return end

	local category = C.CategoryName()
	if not ensureCategory(category) then return end

	local done = {}

	 
	for i, item in pairs(DarkRPEntities) do
		local key = istable(item) and item.mrpCCTV

		if key then
			if done[key] or item.category ~= category then
				DarkRP.removeEntity(i)
			else
				for _, def in ipairs(ITEMS) do
					if def.key == key then fill(item, def, category) end
				end
				done[key] = true
			end
		end
	end

	for _, def in ipairs(ITEMS) do
		 
		 
		if not done[def.key] and scripted_ents.GetStored(def.ent) then
			local item = {
				ent = def.ent,
				cmd = def.cmd,
				allowTools = false,
				getMax = function() return def.max() end,
				spawn = def.spawn,
			}

			fill(item, def, category)
			DarkRP.createEntity(def.name, item)
		end
	end
end

hook.Add("loadCustomDarkRPItems", "MRP_CCTV.F4", function()
	C.DarkRPReady = true

	 
	timer.Simple(0, C.SyncF4)
end)

 
if not table.IsEmpty(RPExtraTeams or {}) then
	C.DarkRPReady = true
	timer.Simple(0, C.SyncF4)
end

 
 
hook.Add("InitPostEntity", "MRP_CCTV.F4", function()
	C.DarkRPReady = true
	C.SyncF4()
end)

hook.Add("MRP.SettingChanged", "MRP_CCTV.F4", function(addon)
	if addon == "mrp_cctv" then C.SyncF4() end
end)

