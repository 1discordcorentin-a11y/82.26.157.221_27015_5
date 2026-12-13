-- oink.industries
-- lua source: addons/mrp_permis/lua/mrp_permis/sh_school.lua

















MRP_Permis = MRP_Permis or {}

local CFG = MRP_Permis.Config

 
 
 

 
local function int(value, fallback, min, max)
	value = tonumber(value)

	 
	if not value or value ~= value then return fallback end

	return math.Clamp(math.floor(value), min, max)
end

MRP_Permis.Int = int

 
 
local function line(text, max)
	if not isstring(text) then return "" end

	return MRP.CleanLine(text, max)
end

MRP_Permis.Line = line

 
function MRP_Permis.CleanId(id)
	id = line(id, 8):upper():gsub("[^A-Z0-9]", "")

	return id
end

 
 
local function url(value)
	if not isstring(value) or value == "" then return "" end

	return MRP.ValidURL(value, CFG.MaxURL) and value or ""
end

 
 
 

function MRP_Permis.CleanCategory(raw)
	if not istable(raw) then return nil end

	local id = MRP_Permis.CleanId(raw.id)

	if id == "" then return nil end

	local name = line(raw.name, CFG.MaxName)

	if name == "" then name = id end

	return {
		id      = id,
		name    = name,
		desc    = line(raw.desc, CFG.MaxDesc),
		icon    = line(raw.icon, 32),
		price   = int(raw.price, 0, 0, 10000000),
		enabled = raw.enabled ~= false,
	}
end

 
 
 
 
 
 
 

function MRP_Permis.CleanQuestion(raw)
	if not istable(raw) then return nil end

	local txt = line(raw.txt, CFG.MaxQuestion)

	if txt == "" then return nil end

	local answers = {}

	for _, answer in ipairs(istable(raw.answers) and raw.answers or {}) do
		local clean = line(answer, CFG.MaxAnswer)

		if clean ~= "" then
			answers[#answers + 1] = clean

			if #answers >= CFG.MaxAnswers then break end
		end
	end

	if #answers < CFG.MinAnswers then return nil end

	return {
		cat     = MRP_Permis.CleanId(raw.cat),
		txt     = txt,
		img     = url(raw.img),
		answers = answers,
		ok      = int(raw.ok, 1, 1, #answers),
		enabled = raw.enabled ~= false,
	}
end

 
 
 
 
 
 
 
 
 
 









MRP_Permis.Cues = { "faster", "slower", "stop" }

local CUE_TEXT = {
	faster = "Accélérez jusqu'à %d km/h",
	slower = "Ralentissez jusqu'à %d km/h",
	stop   = "Arrêt obligatoire",
}

local CUE_SHORT = { faster = "accélérer", slower = "ralentir", stop = "arrêt" }

 
function MRP_Permis.CueText(cue, limit)
	local text = CUE_TEXT[cue]

	if not text then return "" end

	return text:format(tonumber(limit) or 50)
end

 
function MRP_Permis.CueShort(cue)
	return CUE_SHORT[cue] or "aucune"
end

function MRP_Permis.CleanPoint(raw)
	if not istable(raw) then return nil end

	local x, y, z = tonumber(raw.px), tonumber(raw.py), tonumber(raw.pz)

	if not x or not y or not z then return nil end
	if x ~= x or y ~= y or z ~= z then return nil end

	 
	 
	local lim = 32768

	if math.abs(x) > lim or math.abs(y) > lim or math.abs(z) > lim then return nil end

	









	return {
		px     = x, py = y, pz = z,
		pitch  = int(raw.pitch, 0, -180, 180),
		yaw    = int(raw.yaw, 0, -180, 180),
		roll   = int(raw.roll, 0, -180, 180),
		radius = int(raw.radius, 160, CFG.MinRadius, CFG.MaxRadius),
		speed  = int(raw.speed, 50, CFG.MinSpeed, CFG.MaxSpeed),
		label  = line(raw.label, CFG.MaxLabel),
		 
		stop   = raw.stop == true or nil,
		 
		cue    = CUE_TEXT[raw.cue] and raw.cue or nil,
	}
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
function MRP_Permis.CapDirection(yaw)
	local dir = Angle(0, tonumber(yaw) or 0, 0):Forward()

	dir.z = 0

	 
	 
	if dir:LengthSqr() < 0.0001 then return Vector(1, 0, 0) end

	dir:Normalize()

	return dir
end

function MRP_Permis.GroundAngle(normal, dir)
	local right = dir:Cross(normal)

	 
	 
	if right:LengthSqr() < 0.0001 then right = Vector(1, 0, 0):Cross(normal) end

	right:Normalize()

	local forward = normal:Cross(right)

	forward:Normalize()

	return forward:AngleEx(normal)
end

 
 
function MRP_Permis.Duration(seconds)
	return MRP.FormatDuration(math.max(0, math.floor(tonumber(seconds) or 0)))
end

 
function MRP_Permis.Money(amount)
	return MRP.Money(amount)
end

 
 
 
 
 
function MRP_Permis.SpeedOf(ent)
	if not IsValid(ent) then return 0 end

	return ent:GetVelocity():Length() * CFG.SpeedToKmh
end

 
 
 
 
 
 
 
function MRP_Permis.OverSpeed(kmh, limit, tolerance)
	return (tonumber(kmh) or 0) > (tonumber(limit) or 0) + (tonumber(tolerance) or 0)
end

 
function MRP_Permis.ZoneAngle(point)
	if not istable(point) then return Angle(0, 0, 0) end

	return Angle(point.pitch or 0, point.yaw or 0, point.roll or 0)
end

 
 
 
 
 
 
 
function MRP_Permis.InZone(pos, point)
	if not istable(point) then return false end

	local center = Vector(point.px, point.py, point.pz)
	local inside = WorldToLocal(pos, angle_zero, center, MRP_Permis.ZoneAngle(point))

	local radius = point.radius or 160

	if inside.x * inside.x + inside.y * inside.y > radius * radius then return false end

	return math.abs(inside.z) <= CFG.ZoneHeight
end

 
 
 
 
 
 
 
 
 
 

MRP_Permis.Tints = {
	{ value = "info",    label = "Bleu (par défaut)" },
	{ value = "sky",     label = "Bleu ciel" },
	{ value = "violet",  label = "Violet" },
	{ value = "success", label = "Vert" },
	{ value = "warning", label = "Orange" },
	{ value = "danger",  label = "Rouge" },
	{ value = "white",   label = "Blanc" },
}

 
function MRP_Permis.CleanTint(name)
	name = string.lower(line(name, 16))

	for _, tint in ipairs(MRP_Permis.Tints) do
		if tint.value == name then return name end
	end

	return "info"
end

 
 
 
 
function MRP_Permis.TintColor(name)
	if not CLIENT then return nil end

	






	local map = {
		info    = MRP.Color.Info,
		sky     = MRP.Color.Rarity[3],
		violet  = MRP.Color.Rarity[4],
		success = MRP.Color.Success,
		warning = MRP.Color.Warning,
		danger  = MRP.Color.Danger,
		white   = MRP.Color.OverlayText,
	}

	return map[MRP_Permis.CleanTint(name)] or MRP.Color.Info
end

 
 
 
 
 
 
 

function MRP_Permis.CleanCourse(raw)
	if not istable(raw) then return nil end

	local name = line(raw.name, CFG.MaxName)

	if name == "" then name = "Parcours" end

	local points = {}

	for _, point in ipairs(istable(raw.points) and raw.points or {}) do
		local clean = MRP_Permis.CleanPoint(point)

		if clean then
			points[#points + 1] = clean

			if #points >= CFG.MaxPoints then break end
		end
	end

	local sx, sy, sz = tonumber(raw.sx), tonumber(raw.sy), tonumber(raw.sz)

	return {
		cat       = MRP_Permis.CleanId(raw.cat),
		name      = name,
		map       = line(raw.map, 64),
		vehicle   = line(raw.vehicle, CFG.MaxName),
		maxfaults = int(raw.maxfaults, 5, 1, CFG.MaxFaults),
		tint      = MRP_Permis.CleanTint(raw.tint),

		 
		 
		sx = sx or 0, sy = sy or 0, sz = sz or 0,
		syaw = int(raw.syaw, 0, -180, 180),
		hasstart = tobool(raw.hasstart),

		points  = points,
		enabled = raw.enabled ~= false,
	}
end

 
 
 
 
 
 
 

function MRP_Permis.CourseProblem(course)
	if not istable(course) then return "parcours introuvable" end
	if not course.enabled then return "parcours désactivé" end
	if not course.hasstart then return "aucun point de départ posé" end
	if #(course.points or {}) < 1 then return "aucune zone à franchir" end

	return nil
end

 
 
 
 
 
 
 
 
 

 
 
function MRP_Permis.IsGlideClass(name)
	if not isstring(name) or name == "" then return false end

	return (list.Get("GlideVehicles") or {})[name] ~= nil
end

 
function MRP_Permis.VehicleExists(name)
	if not isstring(name) or name == "" then return false end

	if MRP_Permis.IsGlideClass(name) then return true end

	return (list.Get("Vehicles") or {})[name] ~= nil
end

 
 
function MRP_Permis.VehicleTable(name)
	local all = list.Get("Vehicles") or {}

	return all[name] or all[CFG.FallbackVehicle]
end

 
 
 
 
 
 
function MRP_Permis.VehicleList()
	local out = {}

	for class, tbl in pairs(list.Get("GlideVehicles") or {}) do
		out[#out + 1] = {
			value = class,
			label = tostring(tbl.Name or class),
			class = class,
			glide = true,
		}
	end

	for name, tbl in pairs(list.Get("Vehicles") or {}) do
		local class = tostring(tbl.Class or "")

		 
		 
		if class ~= "prop_vehicle_prisoner_pod" then
			out[#out + 1] = {
				value = name,
				label = tostring(tbl.Name or name),
				class = class,
			}
		end
	end

	table.sort(out, function(a, b)
		if a.glide ~= b.glide then return a.glide == true end

		return a.label < b.label
	end)

	return out
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

local function glideTypeName(kind)
	if not (Glide and Glide.VEHICLE_TYPE) or not kind then return nil end

	for name, value in pairs(Glide.VEHICLE_TYPE) do
		if value == kind then return name end
	end
end

local GLIDE_KIND = {
	CAR = "car", MOTORCYCLE = "moto", BOAT = "boat", HELICOPTER = "heli",
	PLANE = "plane", TANK = "tank", UNDEFINED = "other",
}

 
 
 
 
 
 
 
 
 
 
 
function MRP_Permis.KindOf(class)
	if not isstring(class) or class == "" then return nil end

	 
	 
	 
	local member = scripted_ents.GetMember

	if member(class, "IsGlideVehicle") ~= nil or MRP_Permis.IsGlideClass(class) then
		local name = glideTypeName(member(class, "VehicleType")) or "UNDEFINED"

		if name == "MOTORCYCLE" and (member(class, "CanSwitchHeadlights") == false or member(class, "MRPNoLicense") == true) then
			return "bike"
		end

		return GLIDE_KIND[name] or "other"
	end

	if class == "prop_vehicle_prisoner_pod" then return nil end
	if class == "prop_vehicle_airboat" then return "boat" end
	if string.StartWith(class, "prop_vehicle_") then return "car" end

	 
	local listed = (list.Get("Vehicles") or {})[class]

	if listed and isstring(listed.Class) and listed.Class ~= class then return MRP_Permis.KindOf(listed.Class) end

	return nil
end

 
function MRP_Permis.KindLabel(kind)
	for _, k in ipairs((MRP_Permis.Config and MRP_Permis.Config.VehicleKinds or {})) do
		if k.id == kind then return k.label end
	end

	return kind or "?"
end

 
 
 
 
 
function MRP_Permis.ResolveClass(class, exists)
	if not isstring(class) or class == "" then return nil end

	 
	if scripted_ents.GetMember(class, "MRPNoLicense") == true then return nil, "addon" end

	local rule, from = MRP_Permis.ClassCategory(class), "vehicule"

	if rule == nil then
		local kind = MRP_Permis.KindOf(class)

		if not kind then return nil end

		rule, from = MRP_Permis.KindCategory(kind), "famille"
	end

	if not rule then return nil, from end
	if exists and not exists(rule) then return nil, from, rule end

	return rule, from, rule
end

local function typeExists(id)
	if SERVER and MRP_Permis.FindCategory then return MRP_Permis.FindCategory(id) ~= nil end

	return true
end

 
function MRP_Permis.CategoryForClass(class)
	return (MRP_Permis.ResolveClass(class, typeExists))
end

 
 
 
function MRP_Permis.CategoryFor(vehicle)
	if not IsValid(vehicle) then return nil end

	 
	local parent = vehicle:GetParent()

	if IsValid(parent) and parent.IsGlideVehicle then vehicle = parent end

	 
	 
	if vehicle.MRPNoLicense == true then return nil end

	return MRP_Permis.CategoryForClass(vehicle:GetClass())
end

if CLIENT then
	 
	function MRP_Permis.FineOptions()
		local out = {}

		if MRP_Police and MRP_Police.Contraventions then
			for _, c in ipairs(MRP_Police.Contraventions()) do
				out[#out + 1] = { value = tostring(c.id), label = c.label, suggest = "1" }
			end
		end

		return out
	end
end

