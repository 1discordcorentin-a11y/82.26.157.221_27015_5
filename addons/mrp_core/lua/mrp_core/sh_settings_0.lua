-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/sh_settings.lua






















MRP.Settings = MRP.Settings or {}

local S = MRP.Settings

 
 
S.Defs   = S.Defs or {}       
S.Order  = S.Order or {}      
S.Addons = S.Addons or {}     
S.List   = S.List or {}       
S.Values = S.Values or {}     







S.Locks  = S.Locks or {}      

 
 
 

 
 
 
 
 
 
 
 
function S.Addon(id, title, desc, icon, opts)
	local domaine = istable(opts) and isstring(opts.domaine) and opts.domaine or nil

	if S.Addons[id] then
		S.Addons[id].title = title or S.Addons[id].title
		S.Addons[id].desc = desc or S.Addons[id].desc
		S.Addons[id].icon = icon or S.Addons[id].icon
		S.Addons[id].domaine = domaine or S.Addons[id].domaine
		return
	end

	S.Addons[id] = { id = id, title = title or id, desc = desc, icon = icon, domaine = domaine }
	S.Order[id] = S.Order[id] or {}
	S.Defs[id] = S.Defs[id] or {}
	S.Values[id] = S.Values[id] or {}

	S.List[#S.List + 1] = id
end






S.Types = {
	bool = {
		clean = function(v) return tobool(v) end,
	},

	number = {
		clean = function(v, def)
			v = tonumber(v)
			if not v then return nil end

			 
			if v ~= v then return nil end

			return math.Clamp(v, def.min or -1e9, def.max or 1e9)
		end,
	},

	text = {
		clean = function(v, def)
			if not isstring(v) then return nil end

			return string.sub(v, 1, def.maxlen or 96)
		end,
	},

	choice = {
		clean = function(v, def)
			local choices = def.choices

			 
			 
			if isfunction(choices) then
				local ok, list = pcall(choices)
				choices = ok and istable(list) and list or {}

				if #choices == 0 then return isstring(v) and #v <= (def.maxlen or 64) and v or nil end
			end

			for _, c in ipairs(choices or {}) do
				if c == v or (istable(c) and c.value == v) then return v end
			end

			return nil
		end,
	},

	





































	action = {
		novalue = true,
		clean = function() return nil end,
	},

	




	section = {
		novalue = true,
		clean = function() return nil end,
	},

	color = {
		clean = function(v)
			if not istable(v) then return nil end

			local function byte(n)
				return math.Clamp(math.floor(tonumber(n) or 0), 0, 255)
			end

			return { r = byte(v.r), g = byte(v.g), b = byte(v.b) }
		end,
	},

	



	grouplist = {
		clean = function(v, def)
			if not istable(v) then return nil end

			local out, seen = {}, {}
			local max = def.maxrows or 24

			for _, row in ipairs(v) do
				if #out >= max then break end

				if istable(row) and isstring(row.group) and row.group ~= "" then
					local id = string.lower(string.sub(row.group, 1, 32))

					 
					 
					if not seen[id] then
						seen[id] = true

						local col = S.Types.color.clean(row.color or {}) or
							{ r = 255, g = 255, b = 255 }

						out[#out + 1] = {
							group = id,
							label = string.sub(tostring(row.label or id), 1, 24),
							color = col,
						}
					end
				end
			end

			return out
		end,
	},

	








	groups = {
		clean = function(v, def)
			if not istable(v) then return nil end

			local out, seen = {}, {}
			local max = def.maxrows or 24

			for _, name in ipairs(v) do
				if #out >= max then break end

				 
				 
				if istable(name) then name = name.group end

				if isstring(name) and name ~= "" then
					local id = string.lower(string.sub(name, 1, 32))

					if not seen[id] then
						seen[id] = true
						out[#out + 1] = id
					end
				end
			end

			return out
		end,
	},

	






	jobs = {
		clean = function(v, def)
			local parts = {}

			if isstring(v) then
				for part in string.gmatch(v, "[^,;]+") do parts[#parts + 1] = part end
			elseif istable(v) then
				for _, x in ipairs(v) do
					if isstring(x) then parts[#parts + 1] = x end
				end
			else
				return nil
			end

			local out, seen = {}, {}

			for _, cmd in ipairs(parts) do
				cmd = string.Trim(cmd)

				local id = string.lower(cmd)

				if cmd ~= "" and #cmd <= 32 and not seen[id] and #out < (def.maxrows or 64) then
					seen[id] = true
					out[#out + 1] = cmd
				end
			end

			return table.concat(out, ", ")
		end,
	},

	









	





	classes = {
		clean = function(v, def)
			local parts = {}

			if isstring(v) then
				for part in string.gmatch(v, "[^,;]+") do parts[#parts + 1] = part end
			elseif istable(v) then
				for _, x in ipairs(v) do
					if isstring(x) then parts[#parts + 1] = x end
				end
			else
				return nil
			end

			local out, seen = {}, {}

			for _, class in ipairs(parts) do
				class = string.Trim(class)

				if class ~= "" and #class <= 64 and not string.find(class, "[^%w_%-%./ ]")
					and not seen[class] and #out < (def.maxrows or 64) then
					seen[class] = true
					out[#out + 1] = class
				end
			end

			if def.single then return out[1] or "" end

			return table.concat(out, ", ")
		end,
	},

	pairlist = {
		clean = function(v, def)
			if not istable(v) then return nil end

			local out, seen = {}, {}
			local max = def.maxrows or 48

			for _, row in ipairs(v) do
				if #out >= max then break end

				if istable(row) and isstring(row.key) and row.key ~= "" then
					local key = string.sub(row.key, 1, def.maxkey or 64)

					 
					 
					 
					if def.lowerkey then key = string.lower(key) end

					 
					 
					if not seen[key] then
						seen[key] = true

						local value = isstring(row.value) and row.value or ""

						 
						 
						out[#out + 1] = {
							key = key,
							value = MRP.CleanLine and MRP.CleanLine(value, def.maxlen or 48)
								or string.sub(value, 1, def.maxlen or 48),
						}
					end
				end
			end

			return out
		end,
	},

	


















	rows = {
		clean = function(v, def)
			if not istable(v) then return nil end

			local out, seen = {}, {}
			local max = def.maxrows or 64

			for _, row in ipairs(v) do
				if #out >= max then break end

				if istable(row) and isstring(row.key) then
					local key = string.sub(string.Trim(row.key), 1, def.maxkey or 64)

					if def.lowerkey then key = string.lower(key) end

					if key ~= "" and not seen[key] then
						seen[key] = true

						local clean = { key = key }

						for _, col in ipairs(def.columns or {}) do
							local t = col.key ~= "key" and S.Types[col.type or ""]
							local val

							if t and row[col.key] ~= nil then val = t.clean(row[col.key], col) end
							if val == nil then val = col.default end

							if col.key ~= "key" then clean[col.key] = val end
						end

						out[#out + 1] = clean
					end
				end
			end

			return out
		end,
	},
}

 
 
 
function S.DoorGroupChoices(vide)
	local out = vide and { { value = "", label = "Aucun" } } or {}

	for name in SortedPairs(RPExtraTeamDoors or {}) do
		if isstring(name) then out[#out + 1] = { value = name, label = name } end
	end

	return out
end

 
 
 
 
 
 
 
 
 
 
 
 
function S.Register(addon, def)
	if not S.Addons[addon] then S.Addon(addon, addon) end
	if not def or not def.key or not S.Types[def.type or ""] then
		return ErrorNoHalt(("[mrp_core] reglage invalide pour %s\n"):format(addon))
	end

	local existing = S.Defs[addon][def.key]

	 
	 
	if def.type == "rows" and istable(def.columns) then
		local cols = {}
		for _, col in ipairs(def.columns) do
			if istable(col) and col.type == "jobs" and isstring(col.key) then cols[#cols + 1] = col.key end
		end
		def.jobcols = #cols > 0 and cols or nil
	end

	S.Defs[addon][def.key] = def

	if not existing then
		S.Order[addon][#S.Order[addon] + 1] = def.key

		 
		if SERVER and S.LateRegister then S.LateRegister(addon, def) end
	end
end

 
 
 
 
 
 
 
 
 
 
 
 
function S.Section(addon, id, label, help)
	S.Register(addon, { key = "_s." .. tostring(id), type = "section", label = label or id, help = help })
end

 
 
 
 
 
 
function S.PoseButton(addon, help)
	S.Register(addon, {
		key = "_pose", type = "action",
		label = "Placer sur la carte",
		help = help or "Les PNJ, machines et points de cet addon se posent, se déplacent, "
			.. "changent de modèle ou de nom et se retirent dans l'éditeur de pose ({touche:@mrp_pose}).",
		button = "Éditeur de pose", icon = "target", variant = "secondary",
		onClick = function(a)
			if MRP.Pose and MRP.Pose.Open then MRP.Pose.Open(a) end
		end,
	})
end

 
function S.Def(addon, key)
	return S.Defs[addon] and S.Defs[addon][key]
end

 
 
 

 
 
 
 
 
 
 
 
 
 
function S.GetRaw(addon, key)
	local def = S.Def(addon, key)

	 
	if def and S.Types[def.type] and S.Types[def.type].novalue then return nil end

	local vals = S.Values[addon]
	local v = vals and vals[key]

	if v ~= nil then return v end

	return def and def.default
end

function S.Get(addon, key)
	local v = S.GetRaw(addon, key)

	if v == nil or not MRP.ExpandJobs then return v end

	local def = S.Def(addon, key)

	if def then
		if def.type == "jobs" then return MRP.ExpandJobs(v) end
		if def.jobcols then return MRP.ExpandJobRows(v, def.jobcols) end
	end

	return v
end

 
function S.Locked(addon, key)
	return S.Locks[addon] and S.Locks[addon][key]
end

 
function S.On(addon, key)
	return S.Get(addon, key) == true
end
















local signales = {}

local function inconnu(addon, key)
	local id = tostring(addon) .. "." .. tostring(key)
	if signales[id] then return end

	signales[id] = true
	ErrorNoHalt("[mrp_core] réglage inconnu : " .. id .. "\n")
end

 
 
function S.Bound(v, default, min, max)
	v = tonumber(v)
	if not v or v ~= v then return default end
	if min and v < min then return min end
	if max and v > max then return max end

	return v
end

 
function S.Num(addon, key, fallback)
	local def = S.Def(addon, key)

	if not def then
		inconnu(addon, key)
		return tonumber(fallback) or 0
	end

	return S.Bound(S.Get(addon, key), tonumber(def.default) or tonumber(fallback) or 0, def.min, def.max)
end

function S.Int(addon, key, fallback)
	return math.floor(S.Num(addon, key, fallback))
end

 
function S.Bool(addon, key, fallback)
	local v = S.Get(addon, key)

	if v == nil then
		if not S.Def(addon, key) then inconnu(addon, key) end
		return fallback == true
	end

	return v == true
end

 
function S.Text(addon, key, fallback)
	local v = S.Get(addon, key)
	if isstring(v) and v ~= "" then return v end
	if fallback ~= nil then return fallback end

	local def = S.Def(addon, key)
	if not def then inconnu(addon, key) end

	return def and isstring(def.default) and def.default or ""
end

 
 
function S.Row(addon, listKey, rowKey)
	local rows = S.Get(addon, listKey)
	if not istable(rows) then return nil end

	for _, r in ipairs(rows) do
		if istable(r) and r.key == rowKey then return r end
	end

	return nil
end

 
 
function S.Jobs(addon, key)
	if not S.Def(addon, key) then inconnu(addon, key) end

	return MRP.JobSet(S.Get(addon, key))
end

 
 
 
 
function S.HasJob(addon, key, cible)
	local def = S.Def(addon, key)

	return MRP.JobIn(S.Jobs(addon, key), cible, def and def.empty == "none" and "none" or "all")
end

 
function S.Reader(addon)
	return {
		Get    = function(key) return S.Get(addon, key) end,
		Num    = function(key, fallback) return S.Num(addon, key, fallback) end,
		Int    = function(key, fallback) return S.Int(addon, key, fallback) end,
		Bool   = function(key, fallback) return S.Bool(addon, key, fallback) end,
		Text   = function(key, fallback) return S.Text(addon, key, fallback) end,
		Row    = function(listKey, rowKey) return S.Row(addon, listKey, rowKey) end,
		Jobs   = function(key) return S.Jobs(addon, key) end,
		HasJob = function(key, cible) return S.HasJob(addon, key, cible) end,
	}
end

 
 
 

 
 
 
function S.Clean(addon, key, value)
	local def = S.Def(addon, key)
	if not def then return nil end

	local t = S.Types[def.type]
	if not t then return nil end

	return t.clean(value, def)
end

 
 
 
function S.Apply(addon, key, value)
	S.Values[addon] = S.Values[addon] or {}
	S.Values[addon][key] = value

	hook.Run("MRP.SettingChanged", addon, key, value)
end

