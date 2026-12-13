-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/sh_ents.lua









































MRP = MRP or {}

 
MRP.EntsRegistry = true

local IsValid = IsValid
local lower = string.lower

 
local buckets = {}       
local classOf = {}       
local pending = {}       
local npending = 0
local lowerOf = {}       
local families = {}      

local function bucketOf(class)
	local b = buckets[class]

	if not b then
		b = { set = {} }
		buckets[class] = b
	end

	return b
end

 
 
local function touched(b)
	b.list = nil

	for field, fam in pairs(families) do
		if fam.list and not (b.has and b.has[field] == false) then fam.list = nil end
	end
end

local function add(ent)
	if classOf[ent] then return true end

	local class = ent:GetClass()
	if not class or class == "" then return false end

	class = lower(class)
	classOf[ent] = class

	local b = bucketOf(class)
	b.set[ent] = true
	touched(b)

	return true
end

local function drop(ent)
	local class = classOf[ent]
	if not class then return end

	classOf[ent] = nil

	local b = buckets[class]

	if b then
		b.set[ent] = nil
		touched(b)
	end
end

 
 
 
local function flush()
	local n, keep = npending, 0
	npending = 0

	for i = 1, n do
		local ent = pending[i]
		pending[i] = nil

		if IsValid(ent) and not ent:IsMarkedForDeletion() and not add(ent) then
			keep = keep + 1
			pending[keep] = ent
		end
	end

	npending = keep
end

 
 
local function snapshot(class)
	if npending > 0 then flush() end

	local key = lowerOf[class]

	if not key then
		key = lower(class)
		lowerOf[class] = key
	end

	local b = buckets[key]
	if not b then return nil end

	local list = b.list

	if not list then
		list = {}

		for ent in pairs(b.set) do
			if IsValid(ent) then
				list[#list + 1] = ent
			else
				b.set[ent] = nil
				classOf[ent] = nil
			end
		end

		b.list = list
	end

	return list
end

 
local function nextAlive(list, i)
	i = i + 1
	local ent = list[i]

	while ent ~= nil do
		if IsValid(ent) and not ent:IsMarkedForDeletion() then return i, ent end

		i = i + 1
		ent = list[i]
	end
end

local EMPTY = {}

 
 
 
function MRP.EachOfClass(class)
	return nextAlive, snapshot(class) or EMPTY, 0
end

 
 
 
function MRP.EntsOfClass(class)
	local out, n = {}, 0

	for _, ent in nextAlive, snapshot(class) or EMPTY, 0 do
		n = n + 1
		out[n] = ent
	end

	return out
end

 
 
function MRP.CountOfClass(class)
	local n = 0

	for _ in nextAlive, snapshot(class) or EMPTY, 0 do n = n + 1 end

	return n
end

 
 
local function classHas(b, field)
	local has = b.has and b.has[field]
	if has ~= nil then return has end

	for ent in pairs(b.set) do
		if IsValid(ent) then
			has = ent[field] and true or false
			b.has = b.has or {}
			b.has[field] = has

			return has
		end
	end
end

local function familySnapshot(field)
	if npending > 0 then flush() end

	local fam = families[field]

	if not fam then
		fam = {}
		families[field] = fam
	end

	local list = fam.list

	if not list then
		list = {}

		for _, b in pairs(buckets) do
			if classHas(b, field) then
				for ent in pairs(b.set) do
					if IsValid(ent) then list[#list + 1] = ent end
				end
			end
		end

		fam.list = list
	end

	return list
end

 
 
 
 
function MRP.EachWith(field)
	return nextAlive, familySnapshot(field), 0
end

 
 
 
function MRP.EntsCheck()
	if npending > 0 then flush() end

	local real = {}

	for _, ent in ents.Iterator() do
		if IsValid(ent) and not ent:IsMarkedForDeletion() then
			local class = lower(ent:GetClass())
			real[class] = (real[class] or 0) + 1
		end
	end

	local gaps, classes = {}, 0

	for class, n in pairs(real) do
		classes = classes + 1
		local mine = MRP.CountOfClass(class)
		if mine ~= n then gaps[#gaps + 1] = ("%s : registre %d, carte %d"):format(class, mine, n) end
	end

	for class in pairs(buckets) do
		if not real[class] and MRP.CountOfClass(class) > 0 then
			gaps[#gaps + 1] = ("%s : registre %d, carte 0"):format(class, MRP.CountOfClass(class))
		end
	end

	 
	for field in pairs(families) do
		local n, mine = 0, 0

		for _, ent in ents.Iterator() do
			if IsValid(ent) and not ent:IsMarkedForDeletion() and ent[field] then n = n + 1 end
		end

		for _ in MRP.EachWith(field) do mine = mine + 1 end

		if mine ~= n then gaps[#gaps + 1] = ("famille %s : registre %d, carte %d"):format(field, mine, n) end
	end

	return classes, gaps
end

hook.Add("OnEntityCreated", "MRP.Ents", function(ent)
	npending = npending + 1
	pending[npending] = ent
end)












local REVISIT = 2
local revisit = setmetatable({}, { __mode = "k" })    
local nrevisit = 0

hook.Add("EntityRemoved", "MRP.Ents", function(ent, fullUpdate)
	drop(ent)

	if fullUpdate and CLIENT then
		if not revisit[ent] then nrevisit = nrevisit + 1 end
		revisit[ent] = RealTime() + REVISIT
	end
end)

local function revisitTick()
	local now = RealTime()

	for ent, untilT in pairs(revisit) do
		if IsValid(ent) and not ent:IsMarkedForDeletion() and add(ent) then
			revisit[ent] = nil
			nrevisit = nrevisit - 1
		elseif now > untilT then
			revisit[ent] = nil
			nrevisit = nrevisit - 1
		end
	end

	if next(revisit) == nil then nrevisit = 0 end
end

 
hook.Add("Tick", "MRP.Ents", function()
	if npending > 0 then flush() end
	if nrevisit > 0 then revisitTick() end
end)

 
for _, ent in ents.Iterator() do
	if IsValid(ent) then
		npending = npending + 1
		pending[npending] = ent
	end
end

flush()


















MRP.SpawnCategory = "ModernlyRP"

 
MRP.SpawnGroups = MRP.SpawnGroups or {}

for key, label in pairs({
	heist = "Braquage", jewelry = "Bijouterie", bank = "Banque", btp = "Chantier",
	bucheron = "Bûcheron", casino = "Casino", cctv = "Vidéosurveillance", chasse = "Chasse",
	cooking = "Cuisine", deratiseur = "Dératiseur", eboueur = "Éboueur", egouts = "Égouts",
	fentanyl = "Laboratoire", glide = "Véhicules", glideforge = "Véhicules", trottinette = "Véhicules",
	gps = "GPS", hangar = "Hangar", incendie = "Incendie", legiste = "Légiste",
	livreur = "Livreur", medic = "Secours", miner = "Mine", npcstore = "Épicerie", npc = "Épicerie",
	police = "Police", armory = "Police", balise = "Police", balisage = "Police", herse = "Police",
	sabot = "Police", alcootest = "Police", tuning = "Garage", tabac = "Tabac", tresors = "Trésors",
	boisson = "Boissons", gunshop = "Armurerie", printer = "Imprimantes", peche = "Pêche",
	mairie = "Mairie", property = "Immobilier", inventory = "Inventaire", permis = "Auto-école",
	vendor = "PNJ", client = "PNJ", pet = "Animaux", rappel = "Rappel", cascadeur = "Cascadeur",
	basket = "Loisirs", billard = "Loisirs", flechettes = "Loisirs", octogone = "Loisirs",
	classement = "Loisirs", radio = "Loisirs", combat = "Combat", spray = "Graffiti",
	masque = "Équipement", phone = "Équipement", identite = "Équipement", outil = "Équipement",
	concession = "Véhicules", event = "Événements", gold = "Gold", doorgroup = "Outils d'équipe",
}) do
	if MRP.SpawnGroups[key] == nil then MRP.SpawnGroups[key] = label end
end

local function spawnGroup(class)
	local key = string.match(class, "^mrp_([^_]+)")
	local label = key and MRP.SpawnGroups[key]

	if label then return label end

	return key and (string.upper(string.sub(key, 1, 1)) .. string.sub(key, 2)) or "Divers"
end

local function spawnable(t, class)
	return istable(t) and isstring(class) and string.StartWith(class, "mrp_")
		and not string.EndsWith(class, "_base") and not t.MRPNoSpawn
end

local function adjust(t, class)
	if not spawnable(t, class) then return false end

	t.Spawnable = true
	t.AdminOnly = true
	t.Category = MRP.SpawnCategory
	t.SubCategory = spawnGroup(class)

	return true
end

hook.Add("PreRegisterSWEP", "MRP.SpawnMenu", function(t, class) adjust(t, class) end)
hook.Add("PreRegisterSENT", "MRP.SpawnMenu", function(t, class) adjust(t, class) end)

 
local function refreshSpawnMenu()
	for _, w in ipairs(weapons.GetList()) do
		local class = w.ClassName
		local stored = class and weapons.GetStored(class)

		if stored and adjust(stored, class) then
			local row = list.GetForEdit("Weapon")[class]

			if row then
				row.Spawnable, row.AdminOnly = true, true
				row.Category, row.SubCategory = stored.Category, stored.SubCategory
			end
		end
	end

	for class, entry in pairs(scripted_ents.GetList()) do
		local t = entry.t

		if adjust(t, class) and t.Type ~= "brush" and t.Type ~= "point" then
			list.Set("SpawnableEntities", class, {
				PrintName = t.PrintName, ClassName = class, Category = t.Category,
				NormalOffset = t.NormalOffset, DropToFloor = t.DropToFloor, Author = t.Author,
				AdminOnly = t.AdminOnly, Information = t.Information,
				ScriptedEntityType = t.ScriptedEntityType, IconOverride = t.IconOverride,
				SubCategory = t.SubCategory,
			})
		end
	end
end

refreshSpawnMenu()

 
 
if CLIENT and IsValid(g_SpawnMenu) then
	timer.Simple(1, function() RunConsoleCommand("spawnmenu_reload") end)
end

