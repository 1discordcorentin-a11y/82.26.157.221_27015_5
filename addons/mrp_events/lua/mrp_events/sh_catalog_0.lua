-- oink.industries
-- lua source: addons/mrp_events/lua/mrp_events/sh_catalog.lua



















MRP_Events = MRP_Events or {}

local CFG = MRP_Events.Config

 
 
 

 
function MRP_Events.CleanText(value, max)
	return isstring(value) and MRP.CleanLine(value, max or 64) or ""
end

 
function MRP_Events.CleanInt(value, min, max, fallback)
	return MRP.CleanInt(value, min, max, fallback)
end

 
function MRP_Events.CleanFloat(value, min, max, fallback)
	return MRP.CleanNumber(value, min, max, fallback)
end

 
 
 
function MRP_Events.CleanClass(value)
	return MRP.CleanClass(value, CFG.MaxClass)
end

 
 
 
 
function MRP_Events.CleanTool(value)
	if not isstring(value) then return "" end

	local out = {}

	for part in string.gmatch(value, "[^,]+") do
		local class = MRP_Events.CleanClass(part)

		if class and #out < 4 then out[#out + 1] = class end
	end

	return table.concat(out, ",")
end

 
function MRP_Events.IsClassDenied(class)
	if not isstring(class) then return true end

	for _, pattern in ipairs(MRP_Events.ClassDeny) do
		if string.match(class, pattern) then return true end
	end

	return false
end

 
 
 
 
function MRP_Events.CleanModel(value)
	return MRP.CleanModel(value, CFG.MaxModel, true)
end

 
function MRP_Events.CleanPath(value)
	if not isstring(value) then return "" end

	value = string.lower(string.Trim(string.sub(value, 1, CFG.MaxPath)))

	if value == "" then return "" end
	if string.find(value, "%.%.", 1, false) then return "" end
	if not string.match(value, "^[%w_%-/%.]+%.[%a%d]+$") then return "" end

	return value
end

 
function MRP_Events.CleanGroup(value)
	value = MRP_Events.CleanText(value, CFG.MaxGroup)

	return value
end

 
function MRP_Events.CleanIcon(value, fallback)
	if not isstring(value) then return fallback end

	local name = string.match(value, "^[%w_]+$")

	if not name then return fallback end

	return string.sub(name, 1, 32)
end

 
function MRP_Events.CleanTone(value)
	for _, tone in ipairs(MRP_Events.Tones) do
		if value == tone then return tone end
	end

	return "default"
end

 
 
 

 
 
 
 
local function cleanField(field, raw)
	local kind = field.type

	if kind == "number" then
		local min = tonumber(field.min) or 0
		local max = tonumber(field.max) or 0
		local default = tonumber(field.default) or min
		local decimals = tonumber(field.decimals) or 0

		if decimals > 0 then
			return MRP_Events.CleanFloat(raw, min, max, default)
		end

		return MRP_Events.CleanInt(raw, min, max, default)
	end

	if kind == "bool" then
		if raw == nil then return field.default == true end

		return raw == true
	end

	if kind == "text" then
		local value = MRP_Events.CleanText(raw, tonumber(field.maxlen) or CFG.MaxText)

		if value == "" and isstring(field.default) then return field.default end

		return value
	end

	if kind == "choice" then
		for _, choice in ipairs(field.choices or {}) do
			if raw == choice.id then return choice.id end
		end

		return field.default
	end

	if kind == "class" then
		 
		 
		if raw == nil or raw == "" then
			local fallback = MRP_Events.CleanClass(field.default)

			if not fallback or MRP_Events.IsClassDenied(fallback) then return nil end

			return fallback
		end

		 
		 
		 
		local class = MRP_Events.CleanClass(raw)

		if not class or MRP_Events.IsClassDenied(class) then return nil end

		return class
	end

	if kind == "model" then
		return MRP_Events.CleanModel(raw) or MRP_Events.CleanModel(field.default)
	end

	if kind == "path" then
		local path = MRP_Events.CleanPath(raw)

		if path == "" then return MRP_Events.CleanPath(field.default) end

		return path
	end

	return nil
end

 
 
 
 
 
 
 
 
function MRP_Events.CleanEffect(raw)
	if not istable(raw) then return nil end

	local def = MRP_Events.Effect(raw.kind)
	if not def then return nil end

	local moment = MRP_Events.MomentByID[isstring(raw.on) and raw.on or ""]
	if not moment then return nil end
	if not def.moments[moment.id] then return nil end

	local out = { on = moment.id, kind = def.id }

	for _, field in ipairs(def.fields) do
		local value = cleanField(field, raw[field.key])

		if value == nil and field.type == "class" then return nil end

		out[field.key] = value
	end

	return out
end

 
 
 

 
 
 
 
 
 
 
function MRP_Events.CleanEvent(raw)
	if not istable(raw) then return nil end

	local name = MRP_Events.CleanText(raw.name, CFG.MaxName)
	if name == "" then return nil end

	local out = {
		id       = MRP_Events.CleanInt(raw.id, 0, 2147483647, 0),
		name     = name,
		desc     = MRP_Events.CleanText(raw.desc, CFG.MaxDesc),
		icon     = MRP_Events.CleanIcon(raw.icon, "star"),
		enabled  = raw.enabled ~= false,

		 
		model    = MRP_Events.CleanModel(raw.model) or CFG.FallbackModel,
		title    = MRP_Events.CleanText(raw.title, CFG.MaxName),
		subtitle = MRP_Events.CleanText(raw.subtitle, CFG.MaxName),
		tone     = MRP_Events.CleanTone(raw.tone),

		 
		grp      = MRP_Events.CleanGroup(raw.grp),

		 
		interval   = MRP_Events.CleanInt(raw.interval, CFG.MinInterval, CFG.MaxInterval, 900),
		jitter     = MRP_Events.CleanInt(raw.jitter, 0, CFG.MaxJitter, 0),
		lifetime   = MRP_Events.CleanInt(raw.lifetime, 0, CFG.MaxLifetime, 300),
		maxlive    = MRP_Events.CleanInt(raw.maxlive, 1, CFG.MaxLive, 1),
		minplayers = MRP_Events.CleanInt(raw.minplayers, 0, 128, 0),
		hour_from  = MRP_Events.CleanInt(raw.hour_from, 0, 23, 0),
		hour_to    = MRP_Events.CleanInt(raw.hour_to, 0, 23, 0),

		 
		 
		night      = raw.night == true,

		 
		use_enabled    = raw.use_enabled ~= false,
		use_time       = MRP_Events.CleanFloat(raw.use_time, 0, CFG.MaxSearch, 0),
		tool           = MRP_Events.CleanTool(raw.tool),
		damage_enabled = raw.damage_enabled == true,
		health         = MRP_Events.CleanInt(raw.health, 1, CFG.MaxHealth, 100),
		touch_enabled  = raw.touch_enabled == true,

		effects = {},
	}

	 
	 
	 
	if not out.use_enabled and not out.damage_enabled and not out.touch_enabled then
		out.use_enabled = true
	end

	for _, effect in ipairs(istable(raw.effects) and raw.effects or {}) do
		if #out.effects >= CFG.MaxEffects then break end

		local clean = MRP_Events.CleanEffect(effect)

		if clean then out.effects[#out.effects + 1] = clean end
	end

	return out
end

 
function MRP_Events.CleanCatalog(raw)
	local out = {}

	if not istable(raw) then return out end

	for _, event in ipairs(raw) do
		if #out >= CFG.MaxEvents then break end

		local clean = MRP_Events.CleanEvent(event)

		if clean then out[#out + 1] = clean end
	end

	return out
end

 
 
 

 
function MRP_Events.CleanSpot(raw)
	if not istable(raw) then return nil end

	local pos = raw.pos

	if not isvector(pos) then
		pos = Vector(tonumber(raw.px) or 0, tonumber(raw.py) or 0, tonumber(raw.pz) or 0)
	end

	 
	 
	if pos.x ~= pos.x or pos.y ~= pos.y or pos.z ~= pos.z then return nil end

	local limit = 32768

	if math.abs(pos.x) > limit or math.abs(pos.y) > limit or math.abs(pos.z) > limit then
		return nil
	end

	return {
		id  = MRP_Events.CleanInt(raw.id, 0, 2147483647, 0),
		grp = MRP_Events.CleanGroup(raw.grp),
		pos = pos,
		yaw = MRP_Events.CleanFloat(raw.yaw, -360, 360, 0),
	}
end

 
function MRP_Events.GroupNames(spots)
	local seen, out = {}, {}

	for _, spot in ipairs(spots or {}) do
		local name = spot.grp or ""

		if name ~= "" and not seen[name] then
			seen[name] = true
			out[#out + 1] = name
		end
	end

	table.sort(out)

	return out
end

 
function MRP_Events.SpotsIn(spots, group)
	local out = {}

	for _, spot in ipairs(spots or {}) do
		if group == "" or spot.grp == group then out[#out + 1] = spot end
	end

	return out
end

