-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/cl_stats.lua





























MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning

T.GarageStats = T.GarageStats or {
	ready = false, jour = "", gains = 0, interventions = 0,
	total = 0, totalInterventions = 0, historique = {}, decalage = 0,
}

local function int(v)
	return math.max(0, math.floor(tonumber(v) or 0))
end

net.Receive("mrp_tuning.Stats", function()
	local data = MRP.Net.ReadTable(16000)
	if not istable(data) then return end

	local log = {}

	for _, e in ipairs(istable(data.historique) and data.historique or {}) do
		if istable(e) and #log < 30 then
			log[#log + 1] = {
				quand = int(e.quand),
				client = tostring(e.client or ""),
				travail = tostring(e.travail or ""),
				montant = int(e.montant),
			}
		end
	end

	T.GarageStats = {
		ready = true,
		jour = tostring(data.jour or ""),
		gains = int(data.gains),
		interventions = int(data.interventions),
		total = int(data.total),
		totalInterventions = int(data.totalInterventions),
		historique = log,
		decalage = (tonumber(data.maintenant) or os.time()) - os.time(),
	}

	hook.Run("MRP_Tuning.Stats", T.GarageStats)
end)

local nextAsk = 0

 
function T.StatsRequest()
	if CurTime() < nextAsk then return end

	nextAsk = CurTime() + 2

	net.Start("mrp_tuning.StatsAsk")
	net.SendToServer()
end

 
function T.StatsAgo(entry)
	local quand = istable(entry) and tonumber(entry.quand)
	if not quand or quand <= 0 then return "" end

	local s = math.max(0, os.time() + (T.GarageStats.decalage or 0) - quand)

	if s < 60 then return "à l'instant" end
	if s < 3600 then return ("il y a %d min"):format(math.floor(s / 60)) end
	if s < 86400 then return ("il y a %d h"):format(math.floor(s / 3600)) end

	return ("il y a %d j"):format(math.floor(s / 86400))
end

 
 
function T.TariffSet(kind, amount)
	if not T.TariffByID or not T.TariffByID[kind] then return end

	net.Start("mrp_tuning.SetTariff")
		MRP.Net.WriteString(kind, 16)
		net.WriteUInt(math.Clamp(math.floor(tonumber(amount) or 0), 0, 100000000), 32)
	net.SendToServer()
end

