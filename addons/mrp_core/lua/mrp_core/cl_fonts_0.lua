-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/cl_fonts.lua













































local FACES = {
	display = { family = "Sora", cell = 1.540, ascent = 1.220, cap = 0.730 },
	text    = { family = "Sora", cell = 1.540, ascent = 1.220, cap = 0.730 },
}










MRP.TextCenterNudge = (FACES.text.ascent - FACES.text.cap / 2) / FACES.text.cell - 0.5








local REFERENCE_CELL = 1.652

 
local WEIGHTS = {
	light     = { " Light",     400 },
	regular   = { "",           400 },
	medium    = { " Medium",    400 },
	semibold  = { " SemiBold",  400 },
	bold      = { "",           700 },
	extrabold = { " ExtraBold", 400 },
}









local HUD = MRP.HudScale or 1

local SCALE = {
	Display     = { 48, "extrabold" },

	 
	 
	 
	Hero        = { 76, "extrabold" },
	H1          = { 37, "extrabold" },
	H2          = { 30, "bold"      },
	H3          = { 25, "semibold"  },
	Title       = { 22, "semibold"  },

	BodyLarge   = { 23, "medium",    "text" },
	Body        = { 20, "medium",    "text" },
	BodyStrong  = { 20, "semibold",  "text" },
	BodyLight   = { 20, "light",     "text" },

	




	Small       = { 18, "medium",    "text" },
	SmallStrong = { 18, "semibold",  "text" },

	Label       = { 17, "bold",      "text" },
	Caption     = { 18, "medium",    "text" },
	Micro       = { 17, "semibold",  "text" },

	 
	 
	 
	Money       = { 26, "extrabold" },
	MoneyMedium = { 34, "extrabold" },
	MoneyLarge  = { 44, "extrabold" },

	






	HudTitle    = { 15 * HUD, "bold",      "text" },
	HudText     = { 13 * HUD, "medium",    "text" },
	HudStrong   = { 13 * HUD, "semibold",  "text" },
	HudMicro    = { 12 * HUD, "bold",      "text" },
	HudValue    = { 20 * HUD, "bold"      },
	HudNumber   = { 28 * HUD, "extrabold" },

	





	WorldTitle  = { 16.5, "bold",    "text" },
	WorldText   = { 13, "medium",    "text" },
	WorldStrong = { 13, "semibold",  "text" },
	WorldMicro  = { 13, "bold",      "text" },
	WorldValue  = { 18, "bold"      },
	 
	 
	 
	 
	WorldBody   = { 16, "medium",  "text" },
	 
	WorldBodyStrong = { 16, "semibold", "text" },
	 
	 
	PlateTitle  = { 18, "bold",      "text" },
	 
	 
	NotifyTitle = { 17.5, "bold",    "text" },
	NotifyBody  = { 15.5, "medium",  "text" },

	 
	 
	Sticker     = { 13, "extrabold" },

	 
	Mono        = { 18, "regular", nil, { family = "Consolas" } },
	MonoSmall   = { 16, "regular", nil, { family = "Consolas" } },
}

 
MRP.Font = MRP.Font or {}

 
MRP.FontSize = MRP.FontSize or {}

local customCache = {}

local function build(name, size, weightKey, opts)
	opts = opts or {}

	local w = WEIGHTS[weightKey] or WEIGHTS.regular
	local face = FACES[opts.face or "display"] or FACES.display

	 
	 
	local scale = opts.family and 1 or face.cell / REFERENCE_CELL

	 
	 
	if opts.hud and MRP.HudFit then size = size * MRP.HudFit() end

	surface.CreateFont(name, {
		font      = opts.family or (face.family .. w[1]),
		size      = math.Round(MRP.S(size) * scale),
		weight    = opts.weight or w[2],
		italic    = opts.italic or false,
		extended  = true,            
		antialias = true,
		shadow    = false,
		outline   = opts.outline or false,
	})
end













MRP.FontRole = MRP.FontRole or {}    

local hiCache = {}

 
 
 
 
local hiNames = {}

function MRP.FontAt(role, factor)
	if not factor or factor <= 1 then return MRP.Font[role] end

	local def = SCALE[role]
	if not def then return MRP.Font[role] end

	local byRole = hiNames[role]
	if not byRole then byRole = {} hiNames[role] = byRole end

	local name = byRole[factor]
	if not name then
		name = ("MRP.%s@%g"):format(role, factor)
		byRole[factor] = name
	end

	if not hiCache[name] then
		local opts = def[4] and table.Copy(def[4]) or {}
		opts.face = def[3]

		build(name, def[1] * factor, def[2], opts)
		hiCache[name] = { role = role, factor = factor }
	end

	return name
end








local outlineCache = {}    

local function buildAll()
	for role, def in pairs(SCALE) do
		local name = "MRP." .. role

		local opts = def[4] and table.Copy(def[4]) or {}
		opts.face = def[3]
		opts.hud = role:sub(1, 3) == "Hud"

		build(name, def[1], def[2], opts)

		MRP.Font[role] = name
		MRP.FontSize[role] = def[1]
		MRP.FontRole[name] = role
	end

	 
	for name, hi in pairs(hiCache) do
		local def = SCALE[hi.role]
		local opts = def[4] and table.Copy(def[4]) or {}
		opts.face = def[3]

		build(name, def[1] * hi.factor, def[2], opts)
	end

	for name, role in pairs(outlineCache) do
		local def = SCALE[role]
		local opts = def[4] and table.Copy(def[4]) or {}
		opts.face = def[3]
		opts.outline = true
		opts.hud = role:sub(1, 3) == "Hud"

		build(name, def[1], def[2], opts)
	end

	 
	for key, def in pairs(customCache) do
		build(key, def.size, def.weight, def.opts)
	end
end

 
 
 
 
 
 
 
 
 
 
function MRP.FontCustom(size, weight, opts)
	weight = weight or "medium"

	local key = ("MRP.c%d.%s%s%s%s"):format(size, weight, opts and opts.italic and ".i" or "",
		opts and opts.face == "text" and ".t" or "", opts and opts.hud and ".h" or "")
	if customCache[key] then return key end

	customCache[key] = { size = size, weight = weight, opts = opts }
	build(key, size, weight, opts)

	return key
end

 
 
 
 
function MRP.LineHeight(role, multiplier)
	return MRP.S((MRP.FontSize[role] or 15) * (multiplier or 1.4))
end

 
 
 
 
 
local function probe()
	surface.CreateFont("MRP.Probe.Miss", { font = "MRP_Police_Inexistante", size = 48, extended = true })

	local sample = "Modernly 123 ecoute"

	surface.SetFont("MRP.Probe.Miss")
	local mw = surface.GetTextSize(sample)

	MRP.FontsAvailable = true
	MRP.FontsMissing = {}

	for face, def in SortedPairs(FACES) do
		local family = def.family
		local name = "MRP.Probe." .. face

		surface.CreateFont(name, { font = family, size = 48, extended = true })
		surface.SetFont(name)

		if surface.GetTextSize(sample) == mw then
			MRP.FontsAvailable = false
			MRP.FontsMissing[#MRP.FontsMissing + 1] = family

			MsgC(Color(255, 179, 64), "[mrp_core] ", color_white,
				family .. " introuvable : le contenu mrp_content n'a pas ete telecharge.\n")
		end
	end
end

buildAll()
probe()

hook.Add("MRP.ScreenChanged", "MRP.Fonts", buildAll)

