-- oink.industries
-- lua source: addons/mrp_f4/lua/mrp_f4/sh_badges.lua

























MRP_F4.Badges = MRP_F4.Badges or {}

local B = MRP_F4.Badges
local ID = "mrp_f4"

B.SyncKey = "mrp_f4.badges"
B.Privilege = "mrp_f4_badges"
B.MaxItems = 24
B.MaxText = 14
B.MaxJobs = 64

 
B.StyleChoices = {
	{ value = "eclat",     label = "Éclat",     help = "une étoile qui pétille" },
	{ value = "pastille",  label = "Pastille",  help = "elle se dandine" },
	{ value = "tampon",    label = "Tampon",    help = "il claque à l'ouverture" },
	{ value = "banderole", label = "Banderole", help = "elle flotte au vent" },
}

local STYLES = {}
for _, s in ipairs(B.StyleChoices) do STYLES[s.value] = true end

 
B.Seed = {
	{ text = "Nouveau",    style = "eclat",     color = { r = 237, g = 107, b = 82 },  jobs = {} },
	{ text = "Tendance",   style = "pastille",  color = { r = 245, g = 162, b = 125 }, jobs = {} },
	{ text = "On recrute", style = "tampon",    color = { r = 63,  g = 191, b = 134 }, jobs = {} },
	{ text = "Événement",  style = "banderole", color = { r = 245, g = 193, b = 78 },  jobs = {} },
}

if MRP and MRP.RegisterPrivilege then
	MRP.RegisterPrivilege(B.Privilege, "admin", "Créer et modifier les badges des métiers du menu F4")
end

if MRP and MRP.Settings then
	MRP.Settings.Addon(ID, "Menu F4", "Ce que le joueur voit dans le menu F4", "users")

	MRP.Settings.Register(ID, {
		key = "badges", type = "action",
		label = "Catalogue des badges",
		help = "Les badges qui débordent du coin des cartes de métier : chacun a son texte, son style " ..
			"et sa couleur, et se pose sur les métiers de votre choix. Créer, modifier, supprimer, " ..
			"et monter un badge dans la liste pour qu'il passe devant les autres.",
		button = "Ouvrir le catalogue", icon = "star", variant = "primary",
		onClick = CLIENT and function() if B.OpenEditor then B.OpenEditor() end end or nil,
	})
end

 
 
 

local function byte(n)
	return math.Clamp(math.floor(tonumber(n) or 0), 0, 255)
end

 
 
 
function B.Clean(raw)
	if not istable(raw) then return nil, "badge illisible" end

	local text = string.Trim((tostring(raw.text or ""):gsub("[%c]", "")))

	if text == "" then return nil, "le texte est vide" end

	local len = utf8.len(text)

	if not len then return nil, "texte illisible" end

	if len > B.MaxText then
		text = string.sub(text, 1, (utf8.offset(text, B.MaxText + 1) or (#text + 1)) - 1)
	end

	local style = tostring(raw.style or "")
	if not STYLES[style] then return nil, "style inconnu" end

	local c = istable(raw.color) and raw.color or {}
	local jobs, seen = {}, {}

	for _, cmd in ipairs(istable(raw.jobs) and raw.jobs or {}) do
		cmd = string.lower(tostring(cmd)):gsub("[^%w_]", "")

		if cmd ~= "" and #cmd <= 48 and not seen[cmd] and #jobs < B.MaxJobs then
			seen[cmd] = true
			jobs[#jobs + 1] = cmd
		end
	end

	return {
		id = math.floor(tonumber(raw.id) or 0),
		text = text,
		style = style,
		color = { r = byte(c.r), g = byte(c.g), b = byte(c.b) },
		jobs = jobs,
	}
end

 
function B.StyleLabel(style)
	for _, s in ipairs(B.StyleChoices) do
		if s.value == style then return s.label end
	end

	return style
end

 
 
 

 
function B.List()
	if SERVER then return B.Catalog or {} end

	local set = MRP.Sync and MRP.Sync.Get(B.SyncKey)

	return set and set.list or {}
end






local index, indexOf = {}, nil

local function rebuild(list)
	index, indexOf = {}, list

	 
	for i = #list, 1, -1 do
		local b = list[i]
		local c = b.color or {}
		local col = Color(c.r or 255, c.g or 255, c.b or 255)

		local badge = {
			slot = i,
			text = (CLIENT and MRP.Upper) and MRP.Upper(b.text or "") or (b.text or ""),
			style = b.style,
			col = col,
			light = 0.299 * col.r + 0.587 * col.g + 0.114 * col.b > 140,
			id = ("%d|%s|%s|%d,%d,%d"):format(b.id or i, b.text or "", b.style or "", col.r, col.g, col.b),
		}

		for _, cmd in ipairs(b.jobs or {}) do index[cmd] = badge end
	end
end

 
function B.Drawable(b)
	local c = b.color or {}
	local col = Color(c.r or 255, c.g or 255, c.b or 255)

	return {
		text = (CLIENT and MRP.Upper) and MRP.Upper(b.text or "") or (b.text or ""),
		style = b.style,
		col = col,
		light = 0.299 * col.r + 0.587 * col.g + 0.114 * col.b > 140,
		id = ("%s|%s|%d,%d,%d"):format(b.text or "", b.style or "", col.r, col.g, col.b),
	}
end

 
function B.Of(job)
	if not job or not job.command then return nil end

	local list = B.List()
	if list ~= indexOf then rebuild(list) end

	return index[string.lower(job.command)]
end

