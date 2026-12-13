-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_banalise/sh_config.lua









local B = MRP_Banalise
local ID = "mrp_banalise"

B.NW = "MRPBanalise"

 
B.Kinds = { f = true, w = true, r = true }

MRP.Settings.Addon(ID, "Véhicules banalisés",
	"Les voitures personnelles des agents en civil : gyrophares cachés et sirène, posés automatiquement sur tout véhicule sorti du concessionnaire.", "shield")

local function reg(def) MRP.Settings.Register(ID, def) end

reg({ key = "enabled", type = "bool", default = true,
	label = "Gyrophares cachés",
	help = "Un véhicule sorti du concessionnaire par un des métiers ci-dessous reçoit des feux à éclats cachés et la sirène (touche Sirène de Glide)." })

reg({ key = "jobs", type = "jobs", default = "acu", maxlen = 200,
	label = "Métiers concernés",
	help = "Leurs véhicules personnels sont banalisés. Les véhicules de service gardent leurs propres gyrophares." })

reg({ key = "windshield", type = "bool", default = true,
	label = "Feux en haut du pare-brise",
	help = "En plus de ceux de la calandre." })

reg({ key = "rear", type = "bool", default = true,
	label = "Feux à l'arrière",
	help = "Visibles par le véhicule qu'on suit ou qu'on fait s'arrêter." })

function B.Get(key) return MRP.Settings.Get(ID, key) end

 
function B.JobAllowed(teamId)
	local job = RPExtraTeams and RPExtraTeams[teamId]
	if not job or not job.command then return false end

	local cmd = string.lower(job.command)

	for part in string.gmatch(B.Get("jobs") or "", "[^,;]+") do
		if string.lower(string.Trim(part)) == cmd then return true end
	end

	return false
end

 
function B.Decode(str)
	local out = {}

	for kind, x, y, z in string.gmatch(str or "", "(%a),(%-?[%d%.]+),(%-?[%d%.]+),(%-?[%d%.]+)") do
		if B.Kinds[kind] and #out < 12 then
			out[#out + 1] = { kind = kind, pos = Vector(tonumber(x), tonumber(y), tonumber(z)) }
		end
	end

	return out
end

function B.Encode(list)
	local parts = {}

	for _, l in ipairs(list) do
		parts[#parts + 1] = ("%s,%.1f,%.1f,%.1f"):format(l.kind, l.pos.x, l.pos.y, l.pos.z)
	end

	return table.concat(parts, ";")
end

