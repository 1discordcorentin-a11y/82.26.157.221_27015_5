-- oink.industries
-- lua source: addons/mrp_gps/lua/mrp_gps/cl_gps.lua





















local Geo = MRP_GPS.Geo

local C = MRP_GPS.Client or {}

MRP_GPS.Client = C

C.List = C.List or {}
C.Index = C.Index or Geo.Index({})
C.Here = C.Here or {}

 
 
 

local function receive(data)
	if not istable(data) then return end

	 
	if data.map and data.map ~= game.GetMap() then return end

	C.List = istable(data.shapes) and data.shapes or {}
	C.Index = Geo.Index(C.List)
	C.Calib = istable(data.calib) and data.calib or nil
	C.POICache = nil

	hook.Run("MRP_GPS.Changed", C.List)
end

MRP.Sync.OnChange(MRP_GPS.SyncName, "mrp_gps", receive)

 
if MRP.Sync.Has(MRP_GPS.SyncName) then receive(MRP.Sync.Get(MRP_GPS.SyncName)) end

function MRP_GPS.Shapes() return C.List end

 
function MRP_GPS.Calib() return C.Calib end

 
C.Provided = C.Provided or {}

local function receivePOI(data)
	if not istable(data) then return end
	if data.map and data.map ~= game.GetMap() then return end

	C.Provided = istable(data.list) and data.list or {}
	C.POICache = nil

	hook.Run("MRP_GPS.POIChanged")
end

MRP.Sync.OnChange("mrp_gps.poi", "mrp_gps", receivePOI)

if MRP.Sync.Has("mrp_gps.poi") then receivePOI(MRP.Sync.Get("mrp_gps.poi")) end

 
 
 
 
local function myJob()
	local me = LocalPlayer()
	local job = IsValid(me) and me.getJobTable and me:getJobTable()

	return istable(job) and isstring(job.command) and string.lower(job.command) or ""
end

 
local function forMe(p, job)
	if not istable(p.jobs) then return true end

	for _, cmd in ipairs(p.jobs) do
		if cmd == job then return true end
	end

	return false
end

function MRP_GPS.POIs()
	 
	local job = myJob()
	if C.POICache and C.POIJob == job then return C.POICache end

	C.POIJob = job

	local out = {}

	for _, s in ipairs(C.List) do
		if s.kind == "poi" and s.pts[1] then
			local p = s.pts[1]

			out[#out + 1] = { id = s.id, ptype = s.ptype or "autre", name = s.name,
				pos = Vector(p[1], p[2], p[3] or 0) }
		end
	end

	for _, p in ipairs(C.Provided) do
		if istable(p.pos) and forMe(p, job) then
			out[#out + 1] = { ptype = p.ptype or "autre", name = p.name or "",
				pos = Vector(p.pos[1] or 0, p.pos[2] or 0, p.pos[3] or 0), src = p.src, zone = p.zone, town = p.town,
				forJob = istable(p.jobs) and #p.jobs > 0 or nil }
		end
	end

	C.POICache = out

	return out
end

 
function MRP_GPS.JobPOIs()
	local out = {}
	local me = LocalPlayer()
	local from = IsValid(me) and me:GetPos() or vector_origin

	for _, p in ipairs(MRP_GPS.POIs()) do
		if p.ptype == "metier" then out[#out + 1] = p end
	end

	table.sort(out, function(a, b) return a.pos:DistToSqr(from) < b.pos:DistToSqr(from) end)

	return out
end





function MRP_GPS.PromptJobPlace()
	MRP.ChooseJobs("Pour quels métiers ?", "", function(value, list)
		if not list or #list == 0 then return end

		MRP.Prompt("Nom du lieu", "Ce que lira le joueur sur sa carte", function(name)
			net.Start("mrp_gps.JobPlace")
				MRP.Net.WriteString(value or "", 240)
				MRP.Net.WriteString(name or "", 64)
			net.SendToServer()
		end, { placeholder = "Zone de récolte" })
	end)
end

function MRP_GPS.OpenJobPlaces()
	 
	local byJob = {}

	for _, p in ipairs(C.Provided) do
		if istable(p.jobs) and istable(p.pos) then
			for _, cmd in ipairs(p.jobs) do
				byJob[cmd] = byJob[cmd] or {}
				table.insert(byJob[cmd], p)
			end
		end
	end

	local jobs = {}

	for cmd, list in pairs(byJob) do
		local job = DarkRP and DarkRP.getJobByCommand and DarkRP.getJobByCommand(cmd)
		jobs[#jobs + 1] = { label = ("%s (%d)"):format(job and job.name or cmd, #list), data = cmd, icon = "briefcase" }
	end

	if #jobs == 0 then return MRP.Notify("Aucun lieu de métier pour l'instant.", "info") end

	table.sort(jobs, function(a, b) return a.label < b.label end)

	MRP.Choose("Lieux d'un métier", jobs, function(_, _, cmd)
		local rows = {}

		for _, p in ipairs(byJob[cmd] or {}) do
			rows[#rows + 1] = { label = p.name or "?", data = p, icon = "pin" }
		end

		table.sort(rows, function(a, b) return a.label < b.label end)

		MRP.Choose("Lieux vus par ce métier", rows, function(_, _, p)
			if not isstring(p.src) then return end

			MRP.Confirm(("Retirer « %s » de la carte ?"):format(p.name or "?"),
				"Pour tous les métiers qui le voient. Il revient en cochant « Montrer » dans les réglages des lieux.",
				function()
					local current = MRP.Settings.Get("mrp_gps", "job_places")
					local copy = istable(current) and table.Copy(current) or {}
					local done = false

					for _, row in ipairs(copy) do
						if row.key == p.src then row.montrer = false done = true end
					end

					if not done then copy[#copy + 1] = { key = p.src, metiers = "", nom = "", montrer = false } end

					MRP.Settings.Push("mrp_gps", "job_places", copy)
				end, { confirmLabel = "Retirer", variant = "danger" })
		end, { subtitle = "Cliquez sur un lieu pour le retirer." })
	end, { subtitle = "Ce que chaque métier voit sur sa carte." })
end

function MRP_GPS.Shape(id) return C.Index.byId[id] end

function MRP_GPS.Where(pos) return Geo.Locate(C.Index, pos) end

function MRP_GPS.Describe(pos)
	local street, zone = MRP_GPS.Where(pos)

	if street and zone then return street.name .. ", " .. zone.name end

	return (street and street.name) or (zone and zone.name) or MRP_GPS.City()
end

function MRP_GPS.Color(shape)
	local accent = shape and MRP.AccentById and MRP.AccentById[shape.accent]

	return accent and accent.col or MRP.Color.TextSoft
end

 
 
 

 
function MRP_GPS.Here()
	return C.Here.street, C.Here.zone
end

local function refresh()
	local me = LocalPlayer()

	if not IsValid(me) then return end

	 
	 
	local street, zone = Geo.Locate(C.Index, me:GetPos())
	local here = C.Here

	 
	 
	local function key(s) return s and (s.id or 0) .. ":" .. s.name or "" end

	local moved = key(street) ~= key(here.street) or key(zone) ~= key(here.zone)
	local old = { street = here.street, zone = here.zone }

	here.street, here.zone = street, zone

	if moved then hook.Run("MRP_GPS.Moved", street, zone, old) end
end

timer.Create("mrp_gps.Here", 0.25, 0, refresh)

 
hook.Add("MRP_GPS.Changed", "mrp_gps.Here", refresh)

 
 
 
if file.Exists("mrp_gps/cl_balise.lua", "LUA") then include("mrp_gps/cl_balise.lua") end
if file.Exists("mrp_gps/cl_metier.lua", "LUA") then include("mrp_gps/cl_metier.lua") end

