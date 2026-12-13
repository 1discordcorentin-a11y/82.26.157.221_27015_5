-- oink.industries
-- lua source: addons/mrp_police/lua/mrp_radar/sh_config.lua





local R = MRP_Radar
local ID = "mrp_radar"

R.Class = "mrp_police_radar"
R.Model = "models/modernlyrp/police/lidar.mdl"    

 
R.KMH = 3600 * 0.0000254 * 0.75
R.UNIT_M = 0.01905

R.MeasureDelay = 0.25    
R.Fresh = 0.6            

R.DefaultLimits = { 30, 50, 70, 90, 110, 130 }

 
local function snd(name, path, vol, level)
	sound.Add({ name = name, channel = CHAN_ITEM, volume = vol, level = level or 60, pitch = 100, sound = path })
end

snd("MRPRadar.Acquire", "modernlyrp/police/radar_accroche.ogg", 0.55)
snd("MRPRadar.Alert", "modernlyrp/police/radar_exces.ogg", 0.65, 65)
snd("MRPRadar.Lock", "modernlyrp/police/radar_verrou.ogg", 0.6)
snd("MRPRadar.Unlock", "modernlyrp/police/radar_deverrou.ogg", 0.5)
snd("MRPRadar.Limit", "modernlyrp/police/radar_limite.ogg", 0.45, 55)
snd("MRPRadar.Deny", "modernlyrp/police/radar_refus.ogg", 0.45, 55)
snd("MRPRadar.On", "modernlyrp/police/radar_allume.ogg", 0.45, 55)

 
 
 

MRP.Settings.Addon(ID, "Radar de vitesse",
	"Le pistolet laser de la patrouille et du Motard : portée, précision, limites proposées, lien avec le carnet d'amendes.", "gauge")

local function reg(def) MRP.Settings.Register(ID, def) end

MRP.Settings.Section(ID, "general", "Radar",
	"Le radar se prend à l'armurerie (article « Radar de vitesse », réglé dans l'onglet Armurerie : métiers, stock).")

reg({ key = "enabled", type = "bool", default = true,
	label = "Activer le radar",
	help = "Décoché, le radar ne mesure plus rien." })

reg({ key = "range_m", type = "number", default = 300, min = 30, max = 1000, decimals = 0,
	label = "Portée (mètres)",
	help = "Distance au-delà de laquelle le laser ne renvoie plus de mesure. 300 : un vrai lidar de police." })

reg({ key = "error_kmh", type = "number", default = 1, min = 0, max = 10, decimals = 0,
	label = "Précision (± km/h)",
	help = "Écart au hasard ajouté à chaque mesure. 0 : la vitesse exacte." })

reg({ key = "limits", type = "text", default = "30, 50, 70, 90, 110, 130", maxlen = 60,
	label = "Limites proposées (km/h)",
	help = "Les limites d'alerte que l'agent fait défiler avec la touche de rechargement, séparées par des virgules." })

reg({ key = "limit_default", type = "number", default = 50, min = 10, max = 300, decimals = 0,
	label = "Limite à la prise en main",
	help = "La limite réglée quand l'agent sort le radar (la plus proche des limites proposées)." })

reg({ key = "lock_minutes", type = "number", default = 10, min = 1, max = 60, decimals = 0,
	label = "Durée d'une mesure verrouillée (minutes)",
	help = "Le temps pendant lequel une mesure verrouillée reste valable pour le carnet d'amendes." })

 
function R.Get(key, def)
	local v = MRP.Settings.Get(ID, key)
	if v == nil then return def end
	return v
end

local function num(key, def, lo, hi)
	local v = tonumber(R.Get(key, def))
	if not v or v ~= v then return def end
	return math.Clamp(v, lo, hi)
end

function R.Enabled() return R.Get("enabled", true) ~= false end
function R.Range() return num("range_m", 300, 30, 1000) / R.UNIT_M end
function R.Error() return math.floor(num("error_kmh", 1, 0, 10)) end
function R.LockSeconds() return num("lock_minutes", 10, 1, 60) * 60 end

 
function R.Limits()
	local text = tostring(R.Get("limits", "") or "")

	if R.mrpLimitsText == text and R.mrpLimits then return R.mrpLimits end

	local list, seen = {}, {}

	for part in string.gmatch(text, "%d+") do
		local v = math.Clamp(math.floor(tonumber(part) or 0), 10, 300)

		if not seen[v] and #list < 12 then
			seen[v] = true
			list[#list + 1] = v
		end
	end

	table.sort(list)

	if #list == 0 then list = table.Copy(R.DefaultLimits) end

	R.mrpLimitsText, R.mrpLimits = text, list

	return list
end

 
function R.NearestLimit(v)
	local best, gap = nil, math.huge

	for _, l in ipairs(R.Limits()) do
		if math.abs(l - v) < gap then best, gap = l, math.abs(l - v) end
	end

	return best or 50
end

function R.DefaultLimit() return R.NearestLimit(num("limit_default", 50, 10, 300)) end

 
function R.NextLimit(cur)
	local list = R.Limits()

	for i, l in ipairs(list) do
		if l > cur then return l end
	end

	return list[1]
end

 
 
 

 
function R.IsAgent(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false end
	if MRP_Police and MRP_Police.EstAgent then return MRP_Police.EstAgent(ply) end
	return ply.isCP ~= nil and ply:isCP() == true
end

 
 
function R.VehicleOf(ent)
	if not IsValid(ent) then return nil end

	if ent:IsPlayer() then
		if not ent:InVehicle() then return nil end
		ent = ent:GetVehicle()
	end

	if MRP_Police and MRP_Police.VehiculeDe then return MRP_Police.VehiculeDe(ent) end
	if ent.IsGlideVehicle then return ent end

	local parent = ent:GetParent()
	if IsValid(parent) and parent.IsGlideVehicle then return parent end

	return nil
end

 
 
function R.DriverOf(veh)
	if not IsValid(veh) then return nil end

	local driver

	if SERVER and veh.GetSeatDriver then driver = veh:GetSeatDriver(1) end
	if not IsValid(driver) and veh.GetDriver then driver = veh:GetDriver() end

	return IsValid(driver) and driver:IsPlayer() and driver or nil
end

 
function R.Excess(speed, limit)
	if not speed or not limit or limit <= 0 then return 0 end
	return math.max(0, speed - limit)
end

 
 
 
 
 
function R.LockOf(agent)
	if not IsValid(agent) or not agent.GetWeapon then return nil end

	local wep = agent:GetWeapon(R.Class)
	if not IsValid(wep) or not wep.GetLockAt then return nil end

	local at = wep:GetLockAt()
	if at <= 0 or CurTime() - at > R.LockSeconds() then return nil end

	return {
		speed = wep:GetLockSpeed(), limit = wep:GetLockLimit(), dist = wep:GetLockDist(),
		driver = wep:GetLockDriver(), veh = wep:GetLockVeh(), at = at, wep = wep,
	}
end

 
function R.SpeedingChef()
	local list = MRP_Police and MRP_Police.Contraventions and MRP_Police.Contraventions() or {}

	for _, c in ipairs(list) do
		if isstring(c.label) and string.find(string.lower(c.label), "vitesse", 1, true) then return c end
	end

	return nil
end

 
 
 
function R.ExcessFor(agent, target)
	local lock = R.LockOf(agent)
	if not lock or not IsValid(target) or lock.driver ~= target then return nil end
	if R.Excess(lock.speed, lock.limit) <= 0 then return nil end

	local chef = R.SpeedingChef()
	if not chef then return nil end

	return lock, chef
end

