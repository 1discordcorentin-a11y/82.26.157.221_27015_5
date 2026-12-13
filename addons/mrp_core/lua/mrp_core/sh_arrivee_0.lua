-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/sh_arrivee.lua






























MRP.Arrivee = MRP.Arrivee or {}

local A = MRP.Arrivee

A.ID = "mrp_core"

 
A.Panneaux = A.Panneaux or {}    
A.Demandes = A.Demandes or {}    

 
 
 

if MRP.Settings then
	local S = MRP.Settings

	S.Section(A.ID, "arrivee", "Fenêtres d'arrivée",
		"Ce qui s'ouvre seul à la connexion (nouveautés, compte Discord...) passe par une seule file : une fenêtre à la fois, "
		.. "jamais par-dessus la cinématique, l'écran de personnage ou un tutoriel. Si chaque fenêtre s'ouvre, et après combien "
		.. "de secondes, se règle dans l'onglet de son addon.")

	S.Register(A.ID, {
		key = "arrivee_ordre", type = "rows", depart = true, maxrows = 32, maxkey = 32,
		default = {
			{ key = "nouveautes_approbation", ordre = 10 },
			{ key = "nouveautes", ordre = 20 },
			{ key = "discord", ordre = 30 },
		},
		label = "Ordre d'apparition",
		help = "La plus petite valeur s'ouvre d'abord, la suivante attend que la précédente soit fermée. "
			.. "Une fenêtre absente de la liste garde le rang que son addon propose.",
		addlabel = "Ajouter une fenêtre…",
		options = CLIENT and function()
			local out = {}
			for id, def in SortedPairs(A.Panneaux) do out[#out + 1] = { value = id, label = def.label or id } end
			return out
		end or nil,
		columns = {
			{ key = "ordre", label = "Rang", type = "number", min = 1, max = 999, decimals = 0, default = 50 },
		},
	})

	S.Register(A.ID, {
		key = "arrivee_pause", type = "number", default = 2, min = 0, max = 60, decimals = 0, suffix = " s",
		label = "Pause entre deux fenêtres",
		help = "Après la fermeture d'une fenêtre d'arrivée, le temps laissé au joueur avant la suivante.",
	})
end

if SERVER then return end

 
 
 

 
function A.Register(id, def)
	if not isstring(id) or not istable(def) or not isfunction(def.open) then
		return ErrorNoHalt("[mrp_core] fenetre d'arrivee invalide : " .. tostring(id) .. "\n")
	end

	def.id = id
	A.Panneaux[id] = def
end

 
function A.Request(id)
	if A.Panneaux[id] then A.Demandes[id] = true end
end

 
function A.Cancel(id)
	A.Demandes[id] = nil
end

 
function A.Busy()
	return IsValid(A.Courante) or next(A.Demandes) ~= nil
end

local function rang(id)
	local rows = MRP.Settings and MRP.Settings.Get(A.ID, "arrivee_ordre")

	for _, row in ipairs(istable(rows) and rows or {}) do
		if istable(row) and row.key == id then return tonumber(row.ordre) or 50 end
	end

	local def = A.Panneaux[id]
	return def and tonumber(def.order) or 50
end

local function delai(def)
	local d = def.delay
	if isfunction(d) then
		local ok, v = pcall(d)
		d = ok and v or nil
	end
	return math.Clamp(tonumber(d) or 3, 0, 60)
end

 
 
 

 
function A.Free()
	local ply = LocalPlayer()

	if not IsValid(ply) or not ply:Alive() then return false end
	if MRP.Overlay and MRP.Overlay.Active and MRP.Overlay.Active() then return false end
	if MRP_Intro and MRP_Intro.Playing and MRP_Intro.Playing() then return false end
	if MRP_Char and MRP_Char.Screen and MRP_Char.Screen.IsOpen and MRP_Char.Screen.IsOpen() then return false end
	if IsValid(ACC2Container) then return false end
	 
	if MRP_Tuto and MRP_Tuto.Busy and MRP_Tuto.Busy() then return false end
	if gui.IsGameUIVisible() or gui.IsConsoleVisible() then return false end
	if vgui.CursorVisible() then return false end    
	if MRP_Shop and MRP_Shop.IsOpen and MRP_Shop.IsOpen() then return false end

	return true
end

 
 
 

local STEP = 0.5
local calm = 0           
local apres = 0          
local etaitOuverte = false

local function prochaine()
	local best, bestRang

	for id in pairs(A.Demandes) do
		local def = A.Panneaux[id]

		if not def then
			A.Demandes[id] = nil
		else
			local r = rang(id)
			if not best or r < bestRang or (r == bestRang and id < best) then best, bestRang = id, r end
		end
	end

	return best and A.Panneaux[best]
end

timer.Create("MRP.Arrivee", STEP, 0, function()
	if IsValid(A.Courante) then
		etaitOuverte = true
		calm = 0
		return
	end

	if etaitOuverte then
		etaitOuverte = false
		A.Courante = nil
		apres = CurTime() + math.max(0, tonumber(MRP.Settings and MRP.Settings.Get(A.ID, "arrivee_pause")) or 2)
	end

	if not next(A.Demandes) then calm = 0 return end

	if not A.Free() then calm = 0 return end
	calm = calm + STEP

	if CurTime() < apres then return end

	local def = prochaine()
	if not def or calm < delai(def) then return end

	A.Demandes[def.id] = nil
	calm = 0

	if isfunction(def.wanted) then
		local ok, v = pcall(def.wanted)
		if not ok or not v then return end
	end

	local ok, frame = pcall(def.open)
	if not ok then
		ErrorNoHalt("[mrp_core] fenetre d'arrivee " .. def.id .. " : " .. tostring(frame) .. "\n")
		return
	end

	if IsValid(frame) then A.Courante = frame end
end)

