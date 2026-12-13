-- oink.industries
-- lua source: addons/mrp_pass/lua/mrp_pass/sh_config.lua











MRP_Pass = MRP_Pass or {}

MRP_Pass.Version = "0.2.1"

MRP_Pass.Config = MRP_Pass.Config or {}

local CFG = MRP_Pass.Config

 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
CFG.Origin = 1795215600

 
CFG.SeasonWeeks = 8

 
 
CFG.ExtendWindow = 7 * 86400

 
CFG.RemindAt = { 7 * 86400, 2 * 86400, 12 * 3600 }

 
 
 

CFG.MaxTiers     = 100
CFG.DefaultTiers = 50
CFG.MaxName      = 40
CFG.MaxLabel     = 40

 
 
CFG.MaxCatalogBytes = 32000

 
 
 
CFG.FreeGoldSeason = 500000

 
 
 
 
 
 
 
 
 
 

local function gold(v)
	if MRP_Gold and MRP_Gold.Format then return MRP_Gold.Format(v) end

	local s = ("%.4f G"):format((tonumber(v) or 0) / 1000000)

	return (s:gsub("%.", ","))
end

MRP_Pass.Kinds = {
	money = {
		label = "Argent", icon = "money", number = true, min = 1, max = 1000000,
		text = function(v) return MRP.Money and MRP.Money(v) or (tostring(v) .. " $") end,
	},
	xp = {
		label = "Expérience", icon = "gauge", number = true, min = 1, max = 50000,
		text = function(v) return "+" .. (MRP.Number and MRP.Number(v) or tostring(v)) .. " XP" end,
	},
	gold = {
		 
		 
		 
		label = "Gold", icon = "gold", number = true, min = 1, max = 10000000,
		text = gold,
	},
	item = {
		label = "Arme ou objet", icon = "weapon", free_only = true,
		text = function(v) return tostring(v) end,
	},
	dance = {
		label = "Danse", icon = "smiley",
		text = function() return "Danse" end,
	},
	accessory = {
		label = "Accessoire", icon = "palette",
		text = function() return "Accessoire" end,
	},
	 
	 
	clothing = {
		label = "Vêtement", icon = "bag",
		text = function(v)
			local it = MRP_Char and MRP_Char.Item and MRP_Char.Item(tonumber(v))
			return it and it.name or "Vêtement"
		end,
	},
}

MRP_Pass.KindOrder = { "money", "xp", "gold", "item", "dance", "accessory", "clothing" }

MRP_Pass.Tracks = { "free", "vip" }

 
 
 

 
function MRP_Pass.RewardText(reward)
	if not istable(reward) then return "" end

	if isstring(reward.label) and reward.label ~= "" then return reward.label end

	local kind = MRP_Pass.Kinds[reward.kind]

	return kind and kind.text(reward.value) or ""
end

 
function MRP_Pass.RewardIcon(reward)
	local kind = istable(reward) and MRP_Pass.Kinds[reward.kind]

	return kind and kind.icon or "star"
end

