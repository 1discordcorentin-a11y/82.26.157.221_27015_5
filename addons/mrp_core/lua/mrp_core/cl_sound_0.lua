-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/cl_sound.lua























local ROOT = "modernlyrp/ui/"








local SOUNDS = {
	 
	Hover      = { file = "hover_01.ogg",      fallback = "ui/buttonrollover.wav" },
	Click      = { file = "click_01.ogg",      fallback = "ui/buttonclickrelease.wav" },
	Select     = { file = "select_01.ogg",     fallback = "ui/buttonclickrelease.wav" },
	Tab        = { file = "tab_01.ogg",        fallback = "ui/buttonclickrelease.wav" },
	ToggleOn   = { file = "toggle_on_01.ogg",  fallback = "ui/buttonclickrelease.wav" },
	ToggleOff  = { file = "toggle_off_01.ogg", fallback = "ui/buttonclickrelease.wav" },
	Open       = { file = "open_02.ogg",       fallback = "ui/buttonclick.wav" },
	Close      = { file = "close_01.ogg",      fallback = "ui/buttonclick.wav" },

	 
	Info       = { file = "notify_info_01.ogg",    fallback = "ui/hint.wav" },
	Success    = { file = "notify_success_01.ogg", fallback = "buttons/button17.wav" },
	Warning    = { file = "notify_warning_01.ogg", fallback = "buttons/button19.wav" },
	Danger     = { file = "notify_error_01.ogg",   fallback = "buttons/button10.wav" },
	Brand      = { file = "notify_brand_01.ogg",   fallback = "buttons/button15.wav" },

	 
	 
	 
	ClothOff   = { path = "reloads/iw8_augolf/wfoly_sm_augolf_reload_empty_magoutcloth.ogg", fallback = "ui/buttonclickrelease.wav" },
	ClothOn    = { path = "reloads/iw8_augolf/wfoly_sm_augolf_reload_drum_magin_cloth.ogg", fallback = "ui/buttonclickrelease.wav" },
}

MRP.Sound = SOUNDS







local GUARD = { Hover = 0.06 }
local DEFAULT_GUARD = 0.02

local last = {}

local enabled = CreateClientConVar("mrp_ui_sounds", "1", true, false,
	"Sons de l'interface ModernlyRP (0 pour les couper)")






local resolved = {}

local function pathFor(def)
	local hit = resolved[def]

	if hit == nil then
		local custom = def.path or (ROOT .. def.file)

		hit = file.Exists("sound/" .. custom, "GAME") and custom or def.fallback
		resolved[def] = hit
	end

	return hit
end











local warned = {}

local function looksLikePath(value)
	return value:find("/", 1, true) ~= nil
		or value:lower():find("%.%a%a%a$") ~= nil
end

 
 
 
 
 
 
 
 
function MRP.Play(key, force)
	if not enabled:GetBool() then return end
	if not isstring(key) then return end

	local def = SOUNDS[key]
	local path

	if def then
		path = pathFor(def)
	elseif looksLikePath(key) then
		path = key
	elseif not warned[key] then
		warned[key] = true

		MsgC(MRP.Color.Warning, "[mrp_core] ", color_white,
			("MRP.Play(\"%s\") : geste inconnu, rien ne sortira. "):format(key) ..
			"Voir mrp_sounds pour la liste.\n")
	end

	if not path then return end

	if not force then
		local now = SysTime()
		local guard = GUARD[key] or DEFAULT_GUARD

		if now - (last[path] or 0) < guard then return end

		last[path] = now
	end

	surface.PlaySound(path)

	return path
end

 
 
 
function MRP.SoundPath(key)
	local def = SOUNDS[key]

	return def and pathFor(def) or nil
end

 
 
 
function MRP.SoundRefresh()
	resolved = {}
end







concommand.Add("mrp_sounds", function(_, _, args)
	local key = args and args[1]

	if key and SOUNDS[key] then
		MRP.Play(key, true)
		MsgC(MRP.Color.Primary, "[mrp_core] ", color_white, key .. " -> " ..
			pathFor(SOUNDS[key]) .. "\n")

		return
	end

	local names = {}

	for name in pairs(SOUNDS) do names[#names + 1] = name end
	table.sort(names)

	MsgC(MRP.Color.Primary, "[mrp_core] ", color_white, "sons de l'interface\n")

	for _, name in ipairs(names) do
		local def = SOUNDS[name]
		local path = pathFor(def)
		local maison = path ~= def.fallback

		MsgC(maison and MRP.Color.Success or MRP.Color.Warning,
			("  %-10s "):format(name), color_white,
			path, maison and "\n" or "   (repli moteur : contenu absent)\n")
	end
end, nil, "Liste les sons de l'interface, ou en joue un : mrp_sounds Click")

