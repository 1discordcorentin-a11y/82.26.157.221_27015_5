-- oink.industries
-- lua source: addons/mrp_quests/lua/mrp_quests/cl_state.lua



















MRP_Quests = MRP_Quests or {}

MRP_Quests.Catalog = MRP_Quests.Catalog or {}
MRP_Quests.ZoneList = MRP_Quests.ZoneList or {}

MRP_Quests.Me = MRP_Quests.Me or {
	prog = {}, reveal = {}, streak = 0, best = 0, mult = 1, done = 0,
	daily = 0, weekly = 0, at = 0, drafts = {}, titles = {}, boosts = {},
}

 
 
 

local function adopt()
	local catalog = {}

	for _, def in ipairs(MRP.Sync.Get(MRP_Quests.SyncDefs) or {}) do catalog[#catalog + 1] = def end

	 
	 
	for _, def in ipairs(MRP_Quests.Me.drafts or {}) do catalog[#catalog + 1] = def end

	MRP_Quests.Catalog = catalog
	MRP_Quests.ZoneList = MRP.Sync.Get(MRP_Quests.SyncZones) or {}

	MRP_Quests.ByID = {}

	for _, def in ipairs(MRP_Quests.Catalog) do
		MRP_Quests.ByID[def.id] = def
	end

	hook.Run("MRP_Quests.CatalogChanged")
end

MRP.Sync.OnChange(MRP_Quests.SyncDefs, "mrp_quests", adopt)
MRP.Sync.OnChange(MRP_Quests.SyncZones, "mrp_quests", adopt)

adopt()

net.Receive("mrp_quests.State", function()
	local packet = MRP.Net.ReadTable(48000)

	if not istable(packet) then return end

	local me = MRP_Quests.Me

	 
	 
	 
	local function rekey(t)
		local out = {}

		for k, v in pairs(istable(t) and t or {}) do out[tostring(k)] = v end

		return out
	end

	me.prog = rekey(packet.prog)
	me.reveal = rekey(packet.reveal)
	me.streak = tonumber(packet.streak) or 0
	me.best = tonumber(packet.best) or 0
	me.mult = tonumber(packet.mult) or 1
	me.done = tonumber(packet.done) or 0
	me.daily = tonumber(packet.daily) or 0
	me.weekly = tonumber(packet.weekly) or 0
	me.at = RealTime()
	me.title = isstring(packet.title) and packet.title or nil
	me.titles = istable(packet.titles) and packet.titles or {}
	me.boosts = istable(packet.boosts) and packet.boosts or {}

	local drafts = istable(packet.drafts) and packet.drafts or {}
	local changed = #drafts ~= #(me.drafts or {}) or #drafts > 0

	me.drafts = drafts

	if changed then adopt() end

	hook.Run("MRP_Quests.StateChanged")
end)

 
function MRP_Quests.Ask()
	net.Start("mrp_quests.Refresh")
	net.SendToServer()
end

 
 
 

 
 
function MRP_Quests.Progress(id)
	local row = MRP_Quests.Me.prog[tostring(id)]

	if not row then return 0, MRP_Quests.State.Running, 0, {} end

	return row.c or 0, row.s or 0, row.t or 0, istable(row.o) and row.o or {}
end

 
 
 
 
 
function MRP_Quests.Title(def)
	if not def.hidden then return def.title, def.descr end

	local revealed = MRP_Quests.Me.reveal[tostring(def.id)]

	if revealed then return revealed.title, revealed.descr end

	return "Succès secret", "Il se révélera en tombant."
end

 
function MRP_Quests.Goal(def, tier)
	if not def.tiers or #def.tiers == 0 then return def.goal end

	local next = def.tiers[(tier or 0) + 1]

	return next and next.goal or def.tiers[#def.tiers].goal
end

 
 
function MRP_Quests.Reward(def, tier)
	if def.tiers and #def.tiers > 0 then
		local next = def.tiers[(tier or 0) + 1]

		return next and next.reward or nil
	end

	if def.steps and #def.steps > 1 then
		local step = def.steps[(tier or 0) + 1]

		if step and step.reward and (tier or 0) + 1 < #def.steps then return step.reward end
	end

	return def.reward
end

 
 
 

 
function MRP_Quests.Distance(m)
	m = math.max(0, math.floor(tonumber(m) or 0))

	if m < 1000 then return m .. " m" end

	return (string.format("%.1f km", m / 1000):gsub("%.", ","))
end

 
function MRP_Quests.Counter(def, count, goal)
	local verb = MRP_Quests.VerbDef(def.verb)
	local unit = verb and verb.unit or "count"

	count = math.min(count, goal)

	if unit == "money" then
		return MRP.Compact(count) .. " / " .. MRP.Compact(goal) .. " $"
	end

	if unit == "time" then
		return MRP.FormatDuration(count) .. " / " .. MRP.FormatDuration(goal)
	end

	if unit == "distance" then
		return MRP_Quests.Distance(count) .. " / " .. MRP_Quests.Distance(goal)
	end

	return MRP.Number(count) .. " / " .. MRP.Number(goal)
end

 
 
 
 
 
 
 
function MRP_Quests.RewardText(reward, long, preview)
	if not istable(reward) then return "" end

	local parts = {}

	local xp = reward.xp or 0

	if preview and xp > 0 and MRP_Level and MRP_Level.Preview then
		local mult = math.min(math.Clamp(MRP_Quests.Me.mult or 1, 1, MRP_Quests.Config.StreakMax),
			MRP_Quests.Config.StreakMaxXP)

		xp = MRP_Level.Preview(xp, mult)
	end

	if (reward.money or 0) > 0 then parts[#parts + 1] = MRP.Money(reward.money) end
	if xp > 0 then parts[#parts + 1] = MRP.Number(xp) .. " XP" end
	if (reward.gold or 0) > 0 then parts[#parts + 1] = MRP_Quests.GoldText(reward.gold) end

	local items = reward.items or {}

	if #items > 0 then
		parts[#parts + 1] = #items == 1 and "1 objet" or (#items .. " objets")
	end

	local extra = reward.extra or {}

	if long then
		for _, x in ipairs(extra) do parts[#parts + 1] = MRP_Quests.ExtraText(x) end
	elseif #extra == 1 then
		parts[#parts + 1] = MRP_Quests.ExtraText(extra[1])
	elseif #extra > 1 then
		parts[#parts + 1] = #extra .. " bonus"
	end

	return table.concat(parts, ", ")
end

 
 
 
 
 
 
 
function MRP_Quests.Countdown(seconds)
	seconds = math.max(0, math.floor(seconds))

	if seconds >= 3600 then
		return ("%d h %02d"):format(math.floor(seconds / 3600), math.floor(seconds % 3600 / 60))
	end

	if seconds >= 60 then
		return ("%d min"):format(math.floor(seconds / 60))
	end

	return "moins d'une minute"
end

 
function MRP_Quests.Left(kind)
	local me = MRP_Quests.Me
	local base = MRP_Quests.Period(kind) == "weekly" and me.weekly or me.daily

	return math.max(0, base - (RealTime() - me.at))
end

 
 
 

 
 
 
function MRP_Quests.View(def)
	local count, state, tier, objs = MRP_Quests.Progress(def.id)
	local done = state ~= MRP_Quests.State.Running
	local view = { def = def, count = count, state = state, tier = tier, done = done }

	if def.steps then
		 
		 
		local total = #def.steps
		local index = math.min(tier + 1, total)
		local step = def.steps[index]
		local list, have = {}, 0

		for i, obj in ipairs(step.objectives) do
			local raw = tonumber(objs[i]) or (#step.objectives == 1 and count or 0)
			local c = done and obj.goal or math.min(raw, obj.goal)

			list[i] = { verb = obj.verb, goal = obj.goal, count = c, label = obj.label,
				ctx = obj.ctx, where = obj.where, done = c >= obj.goal }

			have = have + c / obj.goal
		end

		local stepFrac = #list > 0 and have / #list or 0

		view.step = index
		view.steps = total
		view.objectives = list
		view.stepLabel = step.label
		view.goal = 1
		view.frac = done and 1 or math.Clamp((tier + stepFrac) / total, 0, 1)
	else
		local goal = MRP_Quests.Goal(def, tier)

		view.goal = goal
		view.frac = goal > 0 and math.Clamp(count / goal, 0, 1) or 0
	end

	return view
end

 
 
 
 
 
function MRP_Quests.List(kind, onlyRunning)
	local out = {}

	for _, def in ipairs(MRP_Quests.Catalog) do
		if not kind or def.kind == kind then
			local known = MRP_Quests.Me.prog[tostring(def.id)] ~= nil

			 
			 
			 
			 
			local assigned = MRP_Quests.HasCycles(def.kind) or def.kind == "story"

			if not assigned or known then
				local view = MRP_Quests.View(def)

				if not (onlyRunning and view.done) then out[#out + 1] = view end
			end
		end
	end

	table.sort(out, function(a, b)
		 
		 
		if a.done ~= b.done then return b.done end
		if a.frac ~= b.frac then return a.frac > b.frac end

		return a.def.id < b.def.id
	end)

	return out
end

 
function MRP_Quests.Tally(kind)
	local done, total = 0, 0

	for _, view in ipairs(MRP_Quests.List(kind)) do
		total = total + 1

		if view.done then done = done + 1 end
	end

	return done, total
end

 
 
 
function MRP_Quests.NextObjective(view)
	if view.objectives then
		for _, o in ipairs(view.objectives) do
			if not o.done then return o end
		end

		return view.objectives[#view.objectives]
	end

	return { verb = view.def.verb, goal = view.goal, count = view.count,
		label = view.def.text, where = view.def.where, done = view.done }
end

 
function MRP_Quests.ObjCounter(o)
	return MRP_Quests.Counter({ verb = o.verb }, o.count, o.goal)
end

local npcCache = {}

 
 
 
function MRP_Quests.WherePos(where)
	if not istable(where) then return nil end

	if where.x then return Vector(where.x, where.y, where.z) end

	if where.npc then
		 
		 
		local cached = npcCache[where.npc]

		if cached and cached.at > RealTime() then return cached.pos end

		local me = LocalPlayer()
		local best, bestD

		for _, ent in ipairs(ents.FindByClass(where.npc)) do
			local d = IsValid(me) and ent:GetPos():DistToSqr(me:GetPos()) or 0

			if not bestD or d < bestD then best, bestD = ent, d end
		end

		local pos = IsValid(best) and best:GetPos() or nil

		npcCache[where.npc] = { pos = pos, at = RealTime() + 1 }

		return pos
	end

	return nil
end

 
 
 
 
 
 
 

local unpinned

local function loadPins()
	if unpinned then return unpinned end

	unpinned = {}

	 
	 
	for k, v in pairs(util.JSONToTable(cookie.GetString("mrp_quests_unpinned", "") or "") or {}) do
		unpinned[tostring(k)] = v
	end

	return unpinned
end

function MRP_Quests.IsPinned(id)
	return not loadPins()[tostring(id)]
end

function MRP_Quests.SetPinned(id, on)
	local set = loadPins()

	set[tostring(id)] = (not on) or nil

	cookie.Set("mrp_quests_unpinned", util.TableToJSON(set))

	hook.Run("MRP_Quests.StateChanged")
end

 
 
 

 
function MRP_Quests.Wear(title)
	net.Start("mrp_quests.Title")
		MRP.Net.WriteString(title or "", MRP_Quests.Config.MaxTitleLen * 4)
	net.SendToServer()
end

