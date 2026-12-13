-- oink.industries
-- lua source: addons/mrp_quests/lua/mrp_quests/sh_schema.lua






























MRP_Quests = MRP_Quests or {}

local CFG = MRP_Quests.Config

 
 
 

 
 
 
 
 
 
 
function MRP_Quests.CleanReward(raw, allowGold, onlyVault)
	local out = { money = 0, xp = 0, gold = 0, items = {}, extra = {} }

	if not istable(raw) then return out end

	if onlyVault then
		for _, x in ipairs(istable(raw.extra) and raw.extra or {}) do
			if #out.extra >= CFG.MaxExtras then break end

			local clean = MRP_Quests.CleanExtra(x)
			local def = clean and MRP_Quests.RewardTypes[clean.t]

			if def and def.gang then out.extra[#out.extra + 1] = clean end
		end

		return out
	end

	out.money = MRP_Quests.Int(raw.money, 0, CFG.MaxMoney, 0)
	out.xp    = MRP_Quests.Int(raw.xp,    0, CFG.MaxXP,    0)

	 
	 
	if allowGold then
		local ug = MRP_Quests.Int(raw.gold, 0, CFG.MaxGold, 0)

		out.gold = math.floor(ug / CFG.GoldStep) * CFG.GoldStep
	end

	if istable(raw.items) then
		for _, class in ipairs(raw.items) do
			if #out.items >= CFG.MaxItems then break end

			if isstring(class) then
				local clean = string.lower(string.Trim(class))
				clean = string.gsub(clean, "[^%w_%-%.]", "")

				if clean ~= "" then out.items[#out.items + 1] = string.sub(clean, 1, 64) end
			end
		end
	end

	if istable(raw.extra) then
		for _, x in ipairs(raw.extra) do
			if #out.extra >= CFG.MaxExtras then break end

			local clean = MRP_Quests.CleanExtra(x)

			if clean then out.extra[#out.extra + 1] = clean end
		end
	end

	return out
end

 
function MRP_Quests.HasReward(r)
	if not istable(r) then return false end

	return (r.money or 0) > 0 or (r.xp or 0) > 0 or (r.gold or 0) > 0
		or (istable(r.items) and #r.items > 0)
		or (istable(r.extra) and #r.extra > 0)
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

MRP_Quests.FilterOps = {
	{ value = "eq",  label = "est" },
	{ value = "in",  label = "est l'un de" },
	{ value = "not", label = "n'est pas" },
	{ value = "ge",  label = "au moins" },
	{ value = "le",  label = "au plus" },
}

local OPS = { eq = true, ["in"] = true, ["not"] = true, ge = true, le = true }

local function cleanValue(v)
	local clean = string.lower(string.Trim(tostring(v)))

	return clean ~= "" and string.sub(clean, 1, 64) or nil
end

local function cleanOne(raw)
	if isstring(raw) or isnumber(raw) then
		local v = cleanValue(raw)

		return v and { op = "eq", v = v } or nil
	end

	if not istable(raw) or not OPS[raw.op] then return nil end

	if raw.op == "ge" or raw.op == "le" then
		local n = tonumber(raw.v)

		if not n or n ~= n then return nil end

		return { op = raw.op, v = math.Clamp(n, -1e9, 1e9) }
	end

	if raw.op == "eq" then
		local v = (isstring(raw.v) or isnumber(raw.v)) and cleanValue(raw.v)

		return v and { op = "eq", v = v } or nil
	end

	 
	local list = raw.v

	if isstring(list) then list = string.Explode(",", list) end
	if not istable(list) then return nil end

	local out, seen = {}, {}

	for _, item in ipairs(list) do
		if #out >= CFG.MaxInValues then break end

		local v = (isstring(item) or isnumber(item)) and cleanValue(item)

		if v and not seen[v] then
			seen[v] = true
			out[#out + 1] = v
		end
	end

	return #out > 0 and { op = raw.op, v = out } or nil
end

function MRP_Quests.CleanFilter(raw, verb)
	local out = {}

	if not istable(raw) then return out end

	local allowed = MRP_Quests.VerbTags(verb)
	local count = 0

	for key, value in pairs(raw) do
		if count >= CFG.MaxFilters then break end

		if isstring(key) and allowed[key] then
			local clean = cleanOne(value)

			if clean then
				out[key] = clean
				count = count + 1
			end
		end
	end

	return out
end

 
function MRP_Quests.FilterValue(f)
	if isstring(f) then return f end
	if istable(f) and f.op == "eq" then return f.v end
	if istable(f) and f.op == "in" and istable(f.v) then return f.v[1] end

	return nil
end

 
 
 
 
function MRP_Quests.FilterPass(f, got)
	if isstring(f) then f = { op = "eq", v = f } end

	if f.op == "not" then
		if got == nil then return true end

		local g = string.lower(tostring(got))

		for _, v in ipairs(f.v) do
			if v == g then return false end
		end

		return true
	end

	if got == nil then return false end

	if f.op == "ge" or f.op == "le" then
		local n = tonumber(got)

		if not n then return false end

		return (f.op == "ge" and n >= f.v) or (f.op == "le" and n <= f.v)
	end

	local g = string.lower(tostring(got))

	if f.op == "in" then
		for _, v in ipairs(f.v) do
			if v == g then return true end
		end

		return false
	end

	return g == f.v
end

 
function MRP_Quests.CleanJobs(raw)
	local out, seen = {}, {}

	if not istable(raw) then return out end

	for _, cmd in ipairs(raw) do
		if #out >= CFG.MaxJobs then break end

		if isstring(cmd) then
			local clean = string.lower(string.Trim(cmd))

			if clean ~= "" and not seen[clean] then
				seen[clean] = true
				out[#out + 1] = string.sub(clean, 1, 48)
			end
		end
	end

	return out
end

 
 
 

 
 
function MRP_Quests.CleanObjective(raw)
	if not istable(raw) then return nil, "objectif invalide" end

	local verb = isstring(raw.verb) and string.Trim(raw.verb) or ""

	if not MRP_Quests.ValidVerb(verb) then return nil, "verbe inconnu" end

	 
	 
	local goal = math.floor(tonumber(raw.goal) or 0)

	if goal < 1 or goal > CFG.MaxGoal then return nil, "objectif hors bornes" end

	local obj = {
		verb = verb,
		goal = goal,
		filter = MRP_Quests.CleanFilter(raw.filter, verb),
		ctx = MRP_Quests.CleanCtx(raw.ctx),
		label = MRP.CleanLine(tostring(raw.label or ""), CFG.MaxTitle),
	}

	 
	 
	for _, tag in ipairs(MRP_Quests.VerbDef(verb).tags) do
		if tag.required and not MRP_Quests.FilterValue(obj.filter[tag.key]) then
			return nil, "filtre « " .. tag.label .. " » manquant"
		end
	end

	return obj
end

 
 
 
function MRP_Quests.CleanSteps(raw, allowGold, onlyVault)
	local out = {}

	if not istable(raw) then return out end

	for _, step in ipairs(raw) do
		if #out >= CFG.MaxSteps then break end
		if not istable(step) then return nil, "étape invalide" end

		local objectives = {}

		for _, o in ipairs(istable(step.objectives) and step.objectives or {}) do
			if #objectives >= CFG.MaxObjectives then break end

			local obj, err = MRP_Quests.CleanObjective(o)

			if not obj then return nil, ("étape %d : %s"):format(#out + 1, err) end

			objectives[#objectives + 1] = obj
		end

		if #objectives == 0 then return nil, ("étape %d sans objectif"):format(#out + 1) end

		out[#out + 1] = {
			label = MRP.CleanLine(tostring(step.label or ""), CFG.MaxTitle),
			objectives = objectives,
			reward = MRP_Quests.CleanReward(step.reward, allowGold, onlyVault),
		}
	end

	return out
end

 
 
 
 
 
 
 
 

function MRP_Quests.CleanTiers(raw)
	local out = {}

	if not istable(raw) then return out end

	for _, tier in ipairs(raw) do
		if #out >= CFG.MaxTiers then break end

		if istable(tier) then
			local goal = math.floor(tonumber(tier.goal) or 0)

			if goal >= 1 and goal <= CFG.MaxGoal then
				out[#out + 1] = {
					goal = goal,
					label = MRP.CleanLine(tostring(tier.label or ""), 32),
					reward = MRP_Quests.CleanReward(tier.reward, true),
				}
			end
		end
	end

	 
	 
	table.sort(out, function(a, b) return a.goal < b.goal end)

	local last, tidy = nil, {}

	for _, tier in ipairs(out) do
		if tier.goal ~= last then
			tidy[#tidy + 1] = tier
			last = tier.goal
		end
	end

	return tidy
end

 
 
 

 
 
 
 
function MRP_Quests.CleanDef(raw)
	if not istable(raw) then return nil, "forme invalide" end

	local kind = MRP_Quests.Kind(raw.kind)
	local title = MRP.CleanLine(tostring(raw.title or ""), CFG.MaxTitle)

	if title == "" then return nil, "titre vide" end

	local isAch = MRP_Quests.Kinds[kind].tiers
	local shared = MRP_Quests.IsShared(kind)

	local def = {
		id       = MRP_Quests.Int(raw.id, 0, 1e9, 0),
		kind     = kind,
		title    = title,
		descr    = MRP.Clean(tostring(raw.descr or ""), CFG.MaxDescr),
		icon     = string.sub(string.lower(string.Trim(tostring(raw.icon or ""))), 1, 32),
		jobs     = MRP_Quests.CleanJobs(raw.jobs),
		rarity   = MRP_Quests.Rarity(raw.rarity),
		minlevel = MRP_Quests.Int(raw.minlevel, 0, 1000, 0),
		minrank  = MRP_Quests.Int(raw.minrank, 0, 50, 0),
		weight   = MRP_Quests.Int(raw.weight, 1, 1000, 100),
		enabled  = raw.enabled ~= false,
		hidden   = raw.hidden == true and isAch or false,
		 
		 
		draft    = raw.draft == true,
		 
		template = raw.template == true,
		 
		manual   = raw.manual == true and not MRP_Quests.HasCycles(kind) and not isAch,
		 
		 
		requires = MRP_Quests.Int(raw.requires, 0, 1e9, 0),
	}

	if def.requires == def.id then def.requires = 0 end

	 
	local steps, err

	if istable(raw.steps) and #raw.steps > 0 then
		steps, err = MRP_Quests.CleanSteps(raw.steps, isAch, shared)

		if not steps then return nil, err end
	else
		 
		local obj
		obj, err = MRP_Quests.CleanObjective({ verb = raw.verb, goal = raw.goal or (isAch and 1),
			filter = raw.filter, ctx = raw.ctx })

		if not obj then
			 
			if isAch and istable(raw.tiers) and raw.tiers[#raw.tiers] then
				obj, err = MRP_Quests.CleanObjective({ verb = raw.verb, goal = 1, filter = raw.filter, ctx = raw.ctx })
			end

			if not obj then return nil, err end
		end

		steps = { { label = "", objectives = { obj }, reward = MRP_Quests.CleanReward(nil) } }
	end

	if #steps == 0 then return nil, "aucune étape" end

	 
	if isAch and (#steps > 1 or #steps[1].objectives > 1) then
		return nil, "un succès ne compte qu'un seul objectif (les paliers font la progression)"
	end

	 
	if not isAch then
		for _, step in ipairs(steps) do
			for _, obj in ipairs(step.objectives) do
				if MRP_Quests.AllTimeOnly(obj.verb) then
					return nil, ("« %s » ne se compte qu'en succès : en quête, ça pousse au force RP")
						:format(MRP_Quests.Verbs[obj.verb].label)
				end
			end
		end
	end

	 
	if not shared then
		for _, step in ipairs(steps) do
			for _, obj in ipairs(step.objectives) do
				if MRP_Quests.SharedOnly(obj.verb) then
					return nil, ("« %s » ne se compte qu'en quête d'organisation")
						:format(MRP_Quests.Verbs[obj.verb].label)
				end
			end
		end
	end

	def.steps = steps

	local first = steps[1].objectives[1]

	def.verb = first.verb
	def.filter = first.filter
	def.ctx = first.ctx

	if isAch then
		def.tiers = MRP_Quests.CleanTiers(raw.tiers)

		if #def.tiers == 0 then
			 
			 
			def.tiers = { { goal = first.goal, label = "", reward = MRP_Quests.CleanReward(raw.reward, true) } }
		end

		first.goal = def.tiers[#def.tiers].goal
		def.goal = first.goal
		def.reward = MRP_Quests.CleanReward(nil)
	else
		def.tiers = {}
		def.goal = first.goal
		def.reward = MRP_Quests.CleanReward(raw.reward, false, shared)

		 
		if #steps == 1 then steps[1].reward = MRP_Quests.CleanReward(nil) end
	end

	 
	 
	if not shared then
		local function vault(reward)
			for _, x in ipairs(reward and reward.extra or {}) do
				if x.t == "gangvault" then return true end
			end

			return false
		end

		local needs = vault(def.reward)

		for _, step in ipairs(steps) do needs = needs or vault(step.reward) end
		for _, tier in ipairs(def.tiers) do needs = needs or vault(tier.reward) end

		def.needsGang = needs or nil
	end

	if def.icon == "" then
		def.icon = MRP_Quests.VerbDef(def.verb).icon or MRP_Quests.Kinds[kind].icon
	end

	return def
end

 
 
 
function MRP_Quests.ObjectiveText(obj)
	if obj.label and obj.label ~= "" then return obj.label end

	local verb = MRP_Quests.VerbDef(obj.verb)

	if not verb then return obj.verb end

	local parts = {}

	for _, tag in ipairs(verb.tags) do
		local f = obj.filter and obj.filter[tag.key]

		if f then
			if isstring(f) then f = { op = "eq", v = f } end

			local value

			if f.op == "eq" then value = tostring(f.v)
			elseif f.op == "in" then value = table.concat(f.v, " ou ")
			elseif f.op == "not" then value = "sauf " .. table.concat(f.v, ", ")
			elseif f.op == "ge" then value = "au moins " .. tostring(f.v)
			elseif f.op == "le" then value = "au plus " .. tostring(f.v) end

			 
			if tag.options == "zone" and f.op == "eq" then
				for _, z in pairs(MRP_Quests.Zones or MRP_Quests.ZoneList or {}) do
					if MRP.Fold(z.name or "") == f.v then value = z.name break end
				end
			end

			parts[#parts + 1] = string.lower(tag.label) .. " : " .. value
		end
	end

	if #parts == 0 then return verb.label end

	return verb.label .. " (" .. table.concat(parts, ", ") .. ")"
end

 
function MRP_Quests.IsMulti(def)
	return istable(def.steps) and (#def.steps > 1 or #def.steps[1].objectives > 1)
end

 
 
 

function MRP_Quests.CleanZone(raw)
	if not istable(raw) then return nil, "forme invalide" end

	local name = MRP.CleanLine(tostring(raw.name or ""), 48)

	if name == "" then return nil, "nom vide" end

	local pos = raw.pos

	if isvector(pos) then pos = { x = pos.x, y = pos.y, z = pos.z } end
	if not istable(pos) then return nil, "position manquante" end

	local function coord(v)
		v = tonumber(v)

		if not v or v ~= v then return nil end

		return math.Clamp(v, -32768, 32768)
	end

	local x, y, z = coord(pos.x), coord(pos.y), coord(pos.z)

	if not x or not y or not z then return nil, "position invalide" end

	return {
		id     = MRP_Quests.Int(raw.id, 0, 1e9, 0),
		name   = name,
		key    = MRP.Fold(name),
		map    = string.sub(tostring(raw.map or game.GetMap()), 1, 64),
		x = x, y = y, z = z,
		radius = MRP_Quests.Int(raw.radius, CFG.MinZoneRadius, CFG.MaxZoneRadius, 256),
		reveal = raw.reveal ~= false,
	}
end

