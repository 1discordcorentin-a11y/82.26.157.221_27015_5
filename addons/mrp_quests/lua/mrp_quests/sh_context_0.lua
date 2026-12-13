-- oink.industries
-- lua source: addons/mrp_quests/lua/mrp_quests/sh_context.lua

















MRP_Quests = MRP_Quests or {}

MRP_Quests.TimeChoices = {
	{ value = "", label = "Peu importe" },
	{ value = "day", label = "De jour" },
	{ value = "night", label = "De nuit" },
}

 
MRP_Quests.Flags = {
	{ id = "duty",    label = "En service" },
	{ id = "masked",  label = "Masqué" },
	{ id = "wanted",  label = "Recherché" },
	{ id = "vehicle", label = "En véhicule" },
	{ id = "gang",    label = "Dans une organisation" },
	{ id = "license", label = "Permis de port d'arme" },
}

MRP_Quests.FlagByID = {}

for _, f in ipairs(MRP_Quests.Flags) do MRP_Quests.FlagByID[f.id] = f end

 
 
function MRP_Quests.CleanCtx(raw)
	local out = {}

	if not istable(raw) then return out end

	if raw.time == "day" or raw.time == "night" then out.time = raw.time end

	if isstring(raw.zone) then
		local z = MRP.Fold(string.Trim(raw.zone))

		if z ~= "" then out.zone = string.sub(z, 1, 64) end
	end

	if istable(raw.flags) then
		local flags = {}

		for id, want in pairs(raw.flags) do
			if MRP_Quests.FlagByID[id] and isbool(want) then flags[id] = want end
		end

		if not table.IsEmpty(flags) then out.flags = flags end
	end

	return out
end

 
function MRP_Quests.CtxText(ctx)
	if not istable(ctx) then return "" end

	local parts = {}

	if ctx.time == "night" then parts[#parts + 1] = "de nuit" end
	if ctx.time == "day" then parts[#parts + 1] = "de jour" end

	if ctx.zone then
		local name = ctx.zone

		for _, z in ipairs(MRP_Quests.ZoneList or {}) do
			if MRP.Fold(z.name or "") == ctx.zone then name = z.name break end
		end

		parts[#parts + 1] = "à " .. name
	end

	for _, f in ipairs(MRP_Quests.Flags) do
		local want = ctx.flags and ctx.flags[f.id]

		if want == true then parts[#parts + 1] = string.lower(f.label) end
		if want == false then parts[#parts + 1] = "pas " .. string.lower(f.label) end
	end

	return table.concat(parts, ", ")
end

