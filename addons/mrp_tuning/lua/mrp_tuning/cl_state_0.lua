-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/cl_state.lua









MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning

T.Client = T.Client or { parts = {}, fitted = {}, vehicles = {}, extra = {}, nitro = {} }

 
 
local function normFitted(raw)
	local out = {}

	for vid, slots in pairs(istable(raw) and raw or {}) do
		local id = tonumber(vid)

		if id and istable(slots) then
			local clean = {}

			for slotID, option in pairs(slots) do
				local slot = T.SlotByID[slotID]
				local norm = slot and T.NormOption(slot, option)

				if norm ~= nil then clean[slotID] = norm end
			end

			out[id] = clean
		end
	end

	return out
end

net.Receive("mrp_tuning.State", function()
	local data = MRP.Net.ReadTable(60000)
	if not istable(data) then return end

	local parts = {}

	for key, qty in pairs(istable(data.parts) and data.parts or {}) do
		qty = tonumber(qty)

		if qty and qty > 0 and T.ParsePart(key) then parts[key] = qty end
	end

	local vehicles = {}

	for _, v in ipairs(istable(data.vehicles) and data.vehicles or {}) do
		if istable(v) and tonumber(v.id) then
			vehicles[#vehicles + 1] = { id = tonumber(v.id), class = v.class, name = tostring(v.name or v.class or "?"),
				skin = tonumber(v.skin), groups = isstring(v.groups) and v.groups or nil }
		end
	end

	 
	local conditions = {}

	for vid, c in pairs(istable(data.conditions) and data.conditions or {}) do
		if tonumber(vid) and istable(c) then conditions[tonumber(vid)] = c end
	end

	 
	local nitro = {}

	for _, vid in ipairs(istable(data.nitro) and data.nitro or {}) do
		if tonumber(vid) then nitro[tonumber(vid)] = true end
	end

	T.Client = {
		nitro = nitro,
		vip = data.vip == true,
		parts = parts,
		fitted = normFitted(data.fitted),
		vehicles = vehicles,
		conditions = conditions,
		extra = istable(data.extra) and data.extra or {},
	}

	hook.Run("MRP_Tuning.State", T.Client)

	if T.Client.extra.open then T.OpenAtelierUI() end
end)

 
function T.Stock(slotID, option)
	return T.Client.parts[T.PartKey(slotID, option)] or 0
end

 
function T.ClientFitted(vehicleId)
	return T.Client.fitted[vehicleId] or {}
end

 
 
 

local function onCatalog(data)
	T.Catalog = istable(data) and data or { slots = {} }
	T.Catalog.slots = istable(T.Catalog.slots) and T.Catalog.slots or {}

	hook.Run("MRP_Tuning.Catalog", T.Catalog)
end

MRP.Sync.OnChange("mrp_tuning.catalog", "mrp_tuning", onCatalog)

if MRP.Sync.Has and MRP.Sync.Has("mrp_tuning.catalog") then
	onCatalog(MRP.Sync.Get("mrp_tuning.catalog"))
end

 
 
 










for _, slot in ipairs(T.Slots) do
	MRP.IconImage(slot.icon, MRP.IconFile(slot.icon, slot.icon .. ".png"))
end

local usable = {}

 
 
function T.SlotIcon(slot)
	if isstring(slot) then slot = T.SlotByID[slot] end
	if not slot then return "tool" end

	local ok = usable[slot.icon]

	if ok == nil then
		local mat = MRP.Icons and MRP.Icons[slot.icon]
		ok = mat ~= nil and not mat:IsError()
		usable[slot.icon] = ok
	end

	if ok then return slot.icon end

	local fam = T.FamilyByID[slot.family]

	return fam and fam.icon or "tool"
end






function T.VehicleKeptSkin(vehicle)
	if not istable(vehicle) then return nil end

	local id = tonumber(vehicle.id)

	if id and T.NW_SKIN and isstring(vehicle.class) then
		for _, ent in ipairs(ents.FindByClass(vehicle.class)) do
			if ent:GetNW2Int("MRPConcessionId", -1) == id then
				local n = ent:GetNW2Int(T.NW_SKIN, -1)
				if n >= 0 then return n end
			end
		end
	end

	return tonumber(vehicle.skin)
end






function T.VehicleKeptGroups(vehicle)
	if not istable(vehicle) then return {} end

	local id = tonumber(vehicle.id)

	if id and T.NW_KIT_KEPT and isstring(vehicle.class) then
		for _, ent in ipairs(ents.FindByClass(vehicle.class)) do
			if ent:GetNW2Int("MRPConcessionId", -1) == id then
				local text = ent:GetNW2String(T.NW_KIT_KEPT, "")
				if text ~= "" then return T.BodyKitDecode(text) end
			end
		end
	end

	return T.BodyKitDecode(vehicle.groups)
end

