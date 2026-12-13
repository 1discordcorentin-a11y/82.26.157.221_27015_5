-- oink.industries
-- lua source: addons/mrp_voix/lua/mrp_talkie/sh_darkrp.lua















local T = MRP_Talkie

T.DarkRPReady = T.DarkRPReady or false

local CATEGORY = "Communication"

 
 
local ITEMS = {
	{
		key = "scanner", name = "Scanner de fréquences",
		class = T.SCANNER, model = "models/props_lab/reciever01b.mdl",
		price = function() return T.Opt("scanner_price") end,
		customCheck = function(ply) return T.CanBuyScanner(ply) end,
		CustomCheckFailMsg = "Ce matériel ne se trouve pas dans le commerce.",
	},
}

local function ensureCategory()
	local cats = DarkRP.getCategories and DarkRP.getCategories()
	if not cats or not cats.weapons then return false end

	for _, c in ipairs(cats.weapons) do
		if c.name == CATEGORY then return true end
	end

	DarkRP.createCategory({
		name = CATEGORY,
		categorises = "weapons",
		startExpanded = true,
		color = Color(237, 107, 82),    
		canSee = function() return true end,
		sortOrder = 70,
	})

	return true
end

function T.SyncF4()
	if not T.DarkRPReady or not DarkRP or not DarkRP.createShipment or not CustomShipments then return end
	if not ensureCategory() then return end

	local found = {}

	for i, item in pairs(CustomShipments) do
		if istable(item) and item.mrpTalkie then
			local def

			for _, d in ipairs(ITEMS) do
				if d.key == item.mrpTalkie then def = d end
			end

			if not def or found[def.key] or item.category ~= CATEGORY then
				DarkRP.removeShipment(i)
			else
				item.pricesep = math.max(0, math.floor(tonumber(def.price()) or 0))
				item.model = def.model
				found[def.key] = true
			end
		end
	end

	for _, def in ipairs(ITEMS) do
		if not found[def.key] and weapons.GetStored(def.class) then
			DarkRP.createShipment(def.name, {
				model = def.model,
				entity = def.class,
				price = 0,
				amount = 1,
				separate = true,
				pricesep = math.max(0, math.floor(tonumber(def.price()) or 0)),
				noship = true,
				category = CATEGORY,
				customCheck = def.customCheck,
				CustomCheckFailMsg = def.CustomCheckFailMsg,
				mrpTalkie = def.key,
			})
		end
	end
end

hook.Add("loadCustomDarkRPItems", "MRP_Talkie.F4", function()
	T.DarkRPReady = true
	timer.Simple(0, T.SyncF4)
end)

if not table.IsEmpty(RPExtraTeams or {}) then
	T.DarkRPReady = true
	timer.Simple(0, T.SyncF4)
end

hook.Add("MRP.SettingChanged", "MRP_Talkie.F4", function(addon, key)
	if addon == "mrp_talkie" and (key == "talkie_price" or key == "scanner_price") then T.SyncF4() end
end)

