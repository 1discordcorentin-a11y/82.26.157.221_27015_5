-- oink.industries
-- lua source: addons/mrp_intro/lua/mrp_intro/sh_config.lua













MRP_Intro = MRP_Intro or {}

 
MRP_Intro.SyncKey = "mrp_intro.shots"

MRP_Intro.Config = {
	 
	ChatCommands = { "intro" },
	EditCommands = { "introedit" },

	 
	EditPrivilege = "mrp_intro_edit",

	 
	 
	 
	 
	 
	 
	SoundURL = "https://modernlyrp.fr/intro/",
	SoundRoot = "sound/modernlyrp/intro/",

	 
	 
	 
	Music = "sound/modernlyrp/intro/theme_04_film.ogg",

	 
	 
	 
	MusicWait = "sound/modernlyrp/intro/theme_04_attente.ogg",

	 
	 
	 
	VoiceDir = "sound/modernlyrp/intro/voix/",

	 
	 
	VoiceDelay = 0.3,
	VoiceTail = 0.15,

	 
	Enabled = true,
	NewcomerMinutes = 60,    
	MusicVolume = 70,        
	VoiceVolume = 100,       
	MusicUnderVoice = 35,    

	 
	ReplayCooldown = 30,

	 
	 
	SkipTolerance = 0.35,

	 
	 
	Speaker = "Radio Rockford",

	 
	 
	ResumeDelay = 0.4,

	 
	MaxShots    = 24,
	MaxKeys     = 32,
	MinDuration = 2,
	MaxDuration = 60,
	MaxCaption  = 40,
	MaxTitle    = 70,
	MaxText     = 360,
	MaxLine     = 160,
	MaxLabel    = 40,
	MinFov      = 20,
	MaxFov      = 110,

	 
	WorldLimit = 32768,
}

 
 
 
 
 
 

 
MRP_Intro.Parts = {
	{ key = "show", label = "Présentation", help = "Ne se passe pas" },
	{ key = "tour", label = "Découverte", help = "Se passe en maintenant Espace" },
}

 
MRP_Intro.Layouts = {
	{ key = "title", label = "Titre", help = "Grand titre, en bas à gauche" },
	{ key = "logo",  label = "Logo", help = "Le logo du serveur, au centre" },
	{ key = "card",  label = "Carte", help = "Encart explicatif, avec icône" },
	{ key = "none",  label = "Rien", help = "L'image seule" },
}

 
MRP_Intro.Eases = {
	{ key = "smooth", label = "Doux", help = "Démarre et s'arrête en douceur" },
	{ key = "linear", label = "Constant", help = "Vitesse égale : pour enchaîner deux plans" },
	{ key = "in",     label = "Accélère", help = "Part lentement, file vers la fin" },
	{ key = "out",    label = "Ralentit", help = "Arrive vite et se pose" },
}

local function index(list)
	local out = {}

	for _, entry in ipairs(list) do out[entry.key] = entry end

	return out
end

MRP_Intro.PartSet = index(MRP_Intro.Parts)
MRP_Intro.LayoutSet = index(MRP_Intro.Layouts)
MRP_Intro.EaseSet = index(MRP_Intro.Eases)

 
 
 
 
 
 

 
local function finite(value)
	value = tonumber(value)

	if not value or value ~= value or value == math.huge or value == -math.huge then
		return nil
	end

	return value
end

MRP_Intro.Finite = finite

 
local function coord(value)
	value = finite(value)
	if not value then return nil end

	local limit = MRP_Intro.Config.WorldLimit

	if value < -limit or value > limit then return nil end

	return math.Round(value, 2)
end

 
local function angle(value)
	value = finite(value)
	if not value then return nil end

	return math.Round(math.NormalizeAngle(value), 3)
end

 
 
 
 
 
function MRP_Intro.CleanKey(raw)
	if not istable(raw) then return nil end

	local cfg = MRP_Intro.Config

	local x, y, z = coord(raw[1]), coord(raw[2]), coord(raw[3])
	local p, yaw, r = angle(raw[4]), angle(raw[5]), angle(raw[6])
	local fov = finite(raw[7]) or 70

	if not (x and y and z and p and yaw and r) then return nil end

	 
	 
	p = math.Clamp(p, -89, 89)

	return { x, y, z, p, yaw, r, math.Round(math.Clamp(fov, cfg.MinFov, cfg.MaxFov), 1) }
end

 
 
 
function MRP_Intro.CleanVoice(path)
	if not isstring(path) or #path > 120 then return nil end

	local dir = MRP_Intro.Config.VoiceDir

	if string.sub(path, 1, #dir) ~= dir then return nil end

	local name = string.sub(path, #dir + 1)
	local stem, ext = string.match(name, "^([%w_%-]+)%.(%w+)$")

	if not stem or not (ext == "ogg" or ext == "mp3" or ext == "wav") then return nil end

	return path
end

 
function MRP_Intro.CleanMarker(raw)
	if not istable(raw) then return nil end

	local x, y, z = coord(raw[1]), coord(raw[2]), coord(raw[3])

	if not (x and y and z) then return nil end

	local label = MRP.CleanLine(raw[4], MRP_Intro.Config.MaxLabel)

	if label == "" then return nil end

	return { x, y, z, label }
end

 
 
 
function MRP_Intro.CleanShot(raw)
	if not istable(raw) then return nil end

	local cfg = MRP_Intro.Config

	local keys = {}

	for _, key in ipairs(istable(raw.keys) and raw.keys or {}) do
		if #keys >= cfg.MaxKeys then break end

		local clean = MRP_Intro.CleanKey(key)

		if clean then keys[#keys + 1] = clean end
	end

	if #keys == 0 then return nil end

	local part = MRP_Intro.PartSet[raw.part] and raw.part or "show"
	local layout = MRP_Intro.LayoutSet[raw.layout] and raw.layout or "title"
	local ease = MRP_Intro.EaseSet[raw.ease] and raw.ease or "smooth"

	local icon = isstring(raw.icon) and string.match(raw.icon, "^[%w_]+$") or nil
	local bank = math.Clamp(finite(raw.bank) or 0, 0, 2)

	return {
		part     = part,
		layout   = layout,
		ease     = ease,
		duration = math.Round(math.Clamp(finite(raw.duration) or 8, cfg.MinDuration, cfg.MaxDuration), 1),
		fade     = raw.fade ~= false,
		caption  = MRP.CleanLine(raw.caption, cfg.MaxCaption),
		title    = MRP.CleanLine(raw.title, cfg.MaxTitle),
		text     = MRP.Clean(raw.text, cfg.MaxText),
		line     = MRP.CleanLine(raw.line, cfg.MaxLine),
		icon     = icon and string.sub(icon, 1, 32) or nil,
		keys     = keys,
		follow   = raw.follow == true or nil,
		hold     = raw.hold == true or nil,
		bank     = bank > 0 and math.Round(bank, 2) or nil,
		marker   = MRP_Intro.CleanMarker(raw.marker),
		voice    = MRP_Intro.CleanVoice(raw.voice),
	}
end

 
 
 
 
 
function MRP_Intro.CleanShots(raw)
	local show, tour = {}, {}

	for _, entry in ipairs(istable(raw) and raw or {}) do
		if #show + #tour >= MRP_Intro.Config.MaxShots then break end

		local shot = MRP_Intro.CleanShot(entry)

		if shot then
			local list = shot.part == "tour" and tour or show

			list[#list + 1] = shot
		end
	end

	for _, shot in ipairs(tour) do show[#show + 1] = shot end

	return show
end

