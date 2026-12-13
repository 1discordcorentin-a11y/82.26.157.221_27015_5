-- oink.industries
-- lua source: addons/mrp_pass/lua/mrp_pass/sh_schema.lua




























MRP_Pass = MRP_Pass or {}

local CFG = MRP_Pass.Config

local function cleanLine(s, max)
	if not isstring(s) then return "" end

	if MRP.CleanLine then return MRP.CleanLine(s, max) end

	s = s:gsub("[%c]", " "):Trim()

	return string.sub(s, 1, max)
end

 
 
local function cleanID(v)
	if not isstring(v) then return nil end

	v = v:Trim()

	if v == "" or #v > 64 or not v:match("^[%w_%.%-]+$") then return nil end

	return v
end

 
 
 
local function cleanReward(raw, track)
	if not istable(raw) then return nil end

	local kind = MRP_Pass.Kinds[raw.kind]

	if not kind then return nil, "nature de récompense inconnue" end

	if kind.free_only and track == "vip" then
		return nil, "« " .. kind.label .. " » ne va que sur la piste gratuite : la piste Ultra ne vend pas de puissance"
	end

	local value

	if kind.number then
		value = tonumber(raw.value)

		if not value or value ~= value or value == math.huge then
			return nil, kind.label .. " : montant invalide"
		end

		value = math.floor(value)

		if value < kind.min or value > kind.max then
			return nil, ("%s : entre %s et %s"):format(kind.label, kind.text(kind.min), kind.text(kind.max))
		end
	else
		value = cleanID(raw.value)

		if not value then return nil, kind.label .. " : identifiant invalide" end
	end

	local out = { kind = raw.kind, value = value }
	local label = cleanLine(raw.label, CFG.MaxLabel)

	if label ~= "" then out.label = label end

	return out
end

 
 
 
 
 
function MRP_Pass.CleanCatalog(raw, priceUG)
	if not istable(raw) then return nil, "catalogue illisible" end

	local out = { name = cleanLine(raw.name, CFG.MaxName), tiers = {} }

	if out.name == "" then out.name = "Saison" end

	if not istable(raw.tiers) or #raw.tiers < 1 then
		return nil, "il faut au moins un palier"
	end

	if #raw.tiers > CFG.MaxTiers then
		return nil, ("%d paliers au plus"):format(CFG.MaxTiers)
	end

	local freeGold, vipGold = 0, 0

	for i = 1, #raw.tiers do
		local row = raw.tiers[i]
		local tier = {}

		if istable(row) then
			for _, track in ipairs(MRP_Pass.Tracks) do
				if row[track] ~= nil then
					local reward, err = cleanReward(row[track], track)

					if err then return nil, ("palier %d, piste %s : %s"):format(i,
						track == "vip" and "Ultra" or "gratuite", err) end

					tier[track] = reward
				end
			end
		end

		if tier.free and tier.free.kind == "gold" then freeGold = freeGold + tier.free.value end
		if tier.vip and tier.vip.kind == "gold" then vipGold = vipGold + tier.vip.value end

		out.tiers[i] = tier
	end

	if freeGold > CFG.FreeGoldSeason then
		return nil, ("la piste gratuite donne %s de Gold, %s au plus sur une saison"):format(
			MRP_Pass.Kinds.gold.text(freeGold), MRP_Pass.Kinds.gold.text(CFG.FreeGoldSeason))
	end

	priceUG = math.max(0, math.floor(tonumber(priceUG) or 0))

	if vipGold > priceUG then
		return nil, ("la piste Ultra rend %s de Gold, plus que le prix de l'Ultra (%s)"):format(
			MRP_Pass.Kinds.gold.text(vipGold), MRP_Pass.Kinds.gold.text(priceUG))
	end

	return out
end

 
function MRP_Pass.VIPGoldUpTo(catalog, n)
	local sum = 0

	if not istable(catalog) or not istable(catalog.tiers) then return 0 end

	for i = 1, math.min(n or #catalog.tiers, #catalog.tiers) do
		local r = catalog.tiers[i] and catalog.tiers[i].vip

		if r and r.kind == "gold" then sum = sum + r.value end
	end

	return sum
end

