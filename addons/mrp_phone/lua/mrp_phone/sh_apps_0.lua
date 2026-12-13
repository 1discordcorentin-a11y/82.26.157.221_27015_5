-- oink.industries
-- lua source: addons/mrp_phone/lua/mrp_phone/sh_apps.lua
































local P = MRP_Phone

P.Apps = P.Apps or {}

 
 
 
P.Social = P.Social or {}
P.AppList = P.AppList or {}
P.Widgets = P.Widgets or {}
P.WidgetList = P.WidgetList or {}

local function sortList(map)
	local list = {}
	for _, def in pairs(map) do list[#list + 1] = def end
	table.sort(list, function(a, b)
		if a.order ~= b.order then return a.order < b.order end
		return a.id < b.id
	end)
	return list
end

function P.RegisterApp(id, def)
	assert(isstring(id) and #id <= P.Limits.Id and string.match(id, "^[%w_]+$"), "identifiant d'application invalide")

	def.id = id
	def.order = def.order or 100
	def.name = def.name or id
	def.icon = def.icon or "home"
	def.accent = def.accent or "brand"
	def.actions = def.actions or {}

	 
	local old = P.Apps[id]
	if old then def.settingDone = old.settingDone end

	P.Apps[id] = def
	P.AppList = sortList(P.Apps)

	if P.RegisterAppSettings then P.RegisterAppSettings() end

	return def
end









function P.RegisterWidget(id, def)
	def.id = id
	def.order = def.order or 100
	def.name = def.name or id
	def.sizes = def.sizes or { { 2, 2 } }

	P.Widgets[id] = def
	P.WidgetList = sortList(P.Widgets)

	return def
end

function P.WidgetFits(id, w, h)
	local def = P.Widgets[id]
	if not def then return false end

	for _, s in ipairs(def.sizes) do
		if s[1] == w and s[2] == h then return true end
	end

	return false
end









P.FolderDefs = {
	patrimoine = { name = "Patrimoine", order = 1 },
	social     = { name = "Social",     order = 2 },
	travail    = { name = "Travail",    order = 3 },
}

 
function P.CleanFolderName(name)
	if not isstring(name) then return "Dossier" end

	name = string.gsub(name, "[%c]", "")
	name = string.Trim(name)
	local n = utf8.len(name)
	if not n then return "Dossier" end
	if n > P.Limits.FolderName then
		 
		local out = {}
		for _, code in utf8.codes(name) do
			if #out >= P.Limits.FolderName then break end
			out[#out + 1] = utf8.char(code)
		end
		name = string.Trim(table.concat(out))
	end

	return name ~= "" and name or "Dossier"
end

 
 
 

function P.JobCommand(ply)
	local t = RPExtraTeams and RPExtraTeams[ply:Team()]
	return t and t.command
end

 
 
 
 
 
function P.CanUseApp(ply, id)
	local app = P.Apps[id]
	if not app then return false, "absent" end
	if app.available and not app.available() then return false, "absent" end
	if not app.system and not P.AppEnabled(id) then return false, "off" end
	if not IsValid(ply) then return false, "denied" end

	if app.vip and not P.HasUltra(ply) then return false, "vip" end

	if app.jobs then
		local cmd = P.JobCommand(ply)
		local ok = false

		for _, j in ipairs(app.jobs) do
			if j == cmd then ok = true break end
		end

		if not ok then return false, "job" end
	end

	if app.privilege and not MRP.HasAccess(ply, app.privilege) then return false, "denied" end
	if app.check and app.check(ply) == false then return false, "denied" end

	return true
end

 
function P.AppsFor(ply)
	local out = {}

	for _, app in ipairs(P.AppList) do
		if P.CanUseApp(ply, app.id) then out[#out + 1] = app end
	end

	return out
end

