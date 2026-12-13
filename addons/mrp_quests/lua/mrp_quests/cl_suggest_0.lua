-- oink.industries
-- lua source: addons/mrp_quests/lua/mrp_quests/cl_suggest.lua












MRP_Quests = MRP_Quests or {}
MRP_Quests.Suggesters = MRP_Quests.Suggesters or {}

local S = MRP_Quests.Suggesters

S.treetype = function()
	local out = {}
	local B = MRP_Bucheron

	for _, t in ipairs(B and B.TreeTypes or {}) do out[#out + 1] = { value = t.id, label = t.name } end

	return out
end

S.woodproduct = function()
	local out = { { value = "trunk", label = "Grume" } }
	local B = MRP_Bucheron

	for _, p in pairs(B and B.Products or {}) do out[#out + 1] = { value = p.key, label = p.name } end

	return out
end

 
 
S.gangzone = function()
	local out = {}

	for _, z in ipairs(MRP_Gang and MRP_Gang.ZoneList or {}) do
		if z.name and z.name ~= "" then out[#out + 1] = { value = string.lower(z.name), label = z.name } end
	end

	return out
end

S.coupsite = function()
	local out = {}
	local H = MRP_Hangar

	for _, s in ipairs(H and H.Sites or {}) do out[#out + 1] = { value = s.id, label = s.nom } end

	return out
end

S.trophy = function()
	local out = {}
	local H = MRP_Hangar

	for _, t in ipairs(H and H.Trophees or {}) do out[#out + 1] = { value = t.id, label = t.nom } end

	return out
end

S.ore = function()
	local out = {}
	local M = MRP_Miner

	for _, o in ipairs(M and M.Ores or {}) do out[#out + 1] = { value = o.id, label = o.name } end

	return out
end

S.dish = function()
	local out = {}
	local C = MRP_Cooking
	local ok, list = pcall(function() return C and C.Dishes and C.Dishes() end)

	for _, d in ipairs(ok and istable(list) and list or {}) do
		out[#out + 1] = { value = tostring(d.id), label = d.name or tostring(d.id) }
	end

	return out
end

S.stuntkind = function()
	local out = {}
	local B = MRP_Cascadeur

	for id, k in pairs(B and B.Kinds or {}) do out[#out + 1] = { value = id, label = k.name or id } end

	return out
end

S.btpkind = function()
	local out = {}
	local B = MRP_BTP

	for _, id in ipairs(B and B.KindOrder or {}) do
		local k = B.Kinds and B.Kinds[id]

		out[#out + 1] = { value = id, label = k and k.order or id }
	end

	return out
end

S.stylekind = function()
	local out = {}
	local St = MRP_Style

	for _, k in ipairs(St and St.Kinds or {}) do out[#out + 1] = { value = k.id, label = k.name } end

	return out
end

S.casinogame = function()
	return {
		{ value = "roulette", label = "Roulette" },
		{ value = "blackjack", label = "Blackjack" },
		{ value = "holdem", label = "Texas Hold'em" },
		{ value = "poker", label = "Poker" },
		{ value = "slot", label = "Machines à sous" },
	}
end

