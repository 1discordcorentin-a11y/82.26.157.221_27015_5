-- oink.industries
-- lua source: addons/mrp_pause/lua/mrp_pause/cl_registry.lua



























MRP_Pause = MRP_Pause or {}

MRP_Pause.Entries = MRP_Pause.Entries or {}
MRP_Pause.Pages   = MRP_Pause.Pages or {}
MRP_Pause.Options = MRP_Pause.Options or {}

local function upsert(list, def)
	for i, old in ipairs(list) do
		if old.id == def.id then
			list[i] = def
			return def
		end
	end

	list[#list + 1] = def

	return def
end

 
 
 

function MRP_Pause.AddEntry(def)
	if not istable(def) or not isstring(def.id) then return end

	def.group = def.group or "main"
	def.order = def.order or 50

	return upsert(MRP_Pause.Entries, def)
end

local function safe(fn, fallback)
	if not isfunction(fn) then return fallback end

	local ok, res = pcall(fn)

	if not ok then
		ErrorNoHalt("[mrp_pause] " .. tostring(res) .. "\n")
		return fallback
	end

	return res
end

MRP_Pause.Safe = safe

 
 
 
function MRP_Pause.EntriesOf(group)
	local out = {}

	for _, def in ipairs(MRP_Pause.Entries) do
		if def.group == group and safe(def.canSee, true) ~= false then
			out[#out + 1] = def
		end
	end

	table.sort(out, function(a, b)
		if a.order ~= b.order then return a.order < b.order end
		return a.id < b.id
	end)

	return out
end

function MRP_Pause.IsEnabled(def)
	return safe(def.enabled, true) ~= false
end

function MRP_Pause.BadgeOf(def)
	if isfunction(def.badge) then return safe(def.badge, nil) end

	return def.badge
end

 
 
 

 
 
function MRP_Pause.AddPage(id, def)
	if not isstring(id) or not istable(def) or not isfunction(def.build) then return end

	def.id = id
	MRP_Pause.Pages[id] = def

	return def
end

 
 
 
 
 
 
 
 
 
 
 
 
 

MRP_Pause.OptionSections = MRP_Pause.OptionSections or {}

function MRP_Pause.AddOptionSection(id, label, order)
	MRP_Pause.OptionSections[id] = { id = id, label = label, order = order or 50 }
end

function MRP_Pause.AddOption(def)
	if not istable(def) or not isstring(def.id) then return end

	def.section = def.section or "jeu"
	def.order = def.order or 50

	return upsert(MRP_Pause.Options, def)
end

 
function MRP_Pause.OptionTree()
	local bySection = {}

	for _, def in ipairs(MRP_Pause.Options) do
		local visible = (not def.convar or ConVarExists(def.convar))
			and safe(def.canSee, true) ~= false

		if visible then
			bySection[def.section] = bySection[def.section] or {}
			table.insert(bySection[def.section], def)
		end
	end

	local out = {}

	for id, list in pairs(bySection) do
		table.sort(list, function(a, b)
			if a.order ~= b.order then return a.order < b.order end
			return a.id < b.id
		end)

		local sec = MRP_Pause.OptionSections[id] or { id = id, label = id, order = 99 }
		out[#out + 1] = { section = sec, options = list }
	end

	table.sort(out, function(a, b) return a.section.order < b.section.order end)

	return out
end

 
 
 

function MRP_Pause.Setting(key, fallback)
	if not (MRP and MRP.Settings and MRP.Settings.Get) then return fallback end

	local v = MRP.Settings.Get("mrp_pause", key)

	if v == nil then return fallback end

	return v
end

 
 
 
local function cleanURL(raw)
	local url = string.Trim(tostring(raw or ""))

	if url == "" then return nil end
	if MRP.ValidURL and not MRP.ValidURL(url, 250) then return nil end
	if not url:match("^https?://") then return nil end

	return url
end

function MRP_Pause.URL(key)
	return cleanURL(MRP_Pause.Setting(key, ""))
end

 
 
 

 
 
for _, n in ipairs(MRP_Pause.NetworkKinds or {}) do
	if MRP.IconImage and MRP.IconFile then MRP.IconImage(n.icon, MRP.IconFile(n.icon, "external.png")) end
end

local KINDS = {}
for _, n in ipairs(MRP_Pause.NetworkKinds or {}) do KINDS[n.id] = n end

 
 
 
function MRP_Pause.Networks()
	local rows = MRP_Pause.Setting("networks", {})
	local out = {}

	if not istable(rows) then return out end

	for i, row in ipairs(rows) do
		local url = istable(row) and row.visible ~= false and cleanURL(row.url)

		if url and isstring(row.key) and row.key ~= "" then
			local kind = KINDS[row.key]
			local name = string.Trim(tostring(row.nom or ""))

			if name == "" then name = kind and kind.label or row.key end

			out[#out + 1] = {
				id = row.key, label = name, url = url,
				icon = kind and kind.icon or "net_site",
				order = tonumber(row.ordre) or 50, index = i,
			}
		end
	end

	table.sort(out, function(a, b)
		if a.order ~= b.order then return a.order < b.order end
		return a.index < b.index
	end)

	return out
end

 
function MRP_Pause.Network(id)
	for _, n in ipairs(MRP_Pause.Networks()) do
		if n.id == id then return n end
	end
end

