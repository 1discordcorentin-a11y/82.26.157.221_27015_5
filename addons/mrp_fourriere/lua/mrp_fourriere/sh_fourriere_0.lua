-- oink.industries
-- lua source: addons/mrp_fourriere/lua/mrp_fourriere/sh_fourriere.lua








local F = MRP_Fourriere
local ID = "mrp_fourriere"

F.Privilege = "mrp_fourriere_admin"
F.NW_CLAMP = "mrpSabot"           
F.NW_PRICE = "mrpSabotPrix"       
F.ModelName = "models/modernlyrp/fourriere/sabot.mdl"
F.ModelRadius = 15                

F.SYNC_ZONES = "mrp_fourriere.zones"

 
F.ZoneShape = { min = 64, max = 20000, hauteur = { min = 50, max = 2000, def = 300 } }

MRP.RegisterPrivilege(F.Privilege, "admin", "Fourrière : poser les fourrières, retirer n'importe quel sabot")

MRP.Settings.Addon(ID, "Fourrière", "Les fourrières et le sabot de roue", "lock")

local function reg(def) MRP.Settings.Register(ID, def) end

local function get(key, def)
	local v = MRP.Settings.Get(ID, key)
	if v == nil then return def end
	return v
end

 
 
 

MRP.Settings.Section(ID, "staff", "Fourrières et sabots",
	"Le sabot ne se pose que dans une fourrière. Autant de fourrières que voulu, chacune avec sa taille et son prix.")

local function staff(action)
	net.Start("mrp_fourriere.Staff")
		MRP.Net.WriteString(action, 12)
	net.SendToServer()
end

MRP.Settings.PoseButton(ID, "Les fourrières se posent, se déplacent, se règlent (taille, hauteur, prix, active) "
	.. "et se retirent dans l'éditeur de pose ({touche:@mrp_pose}).")

reg({
	key = "show", type = "action",
	label = "Voir les fourrières",
	help = "Affiche ou masque pour vous le contour au sol des fourrières actives.",
	button = "Afficher / masquer", icon = "eye",
	onClick = CLIENT and function() if F.ToggleZone then F.ToggleZone() end end or nil,
})

reg({
	key = "remove_aimed", type = "action",
	label = "Retirer le sabot visé",
	help = "Visez la voiture : son sabot part, sans paiement.",
	button = "Retirer", icon = "close",
	onClick = CLIENT and function() staff("remove") end or nil,
})

 
 
 

MRP.Settings.Section(ID, "general", "Sabot")

reg({
	key = "price", type = "number", default = 1000, min = 0, max = 100000,
	label = "Prix de sortie de fourrière ($)",
	help = "Payé au volant par celui qui veut repartir, versé à celui qui a posé le sabot (rien s'il est déconnecté).",
})

reg({
	key = "grace", type = "number", default = 5, min = 0, max = 60,
	label = "Délai après paiement (minutes)",
	help = "Une voiture qui vient de payer sa sortie ne peut pas recevoir de nouveau sabot pendant ce temps : elle a le temps de quitter la fourrière.",
})

reg({
	key = "jobs", type = "jobs", default = "depanneur, police, motard, chief", maxlen = 200,
	label = "Métiers qui posent et retirent le sabot",
	help = "Seulement dans la zone de la fourrière. Le staff (privilège mrp_fourriere_admin) retire partout depuis cet onglet.",
})

 
 
 
 
F.MotifsDepart = {
	{ key = "Stationnement gênant", actif = true },
	{ key = "Stationnement interdit", actif = true },
	{ key = "Véhicule abandonné", actif = true },
	{ key = "Véhicule impliqué dans un délit", actif = true },
	{ key = "Sur demande de la police", actif = true },
}

reg({
	key = "motifs", type = "rows", default = F.MotifsDepart, depart = true, maxrows = 24, maxkey = 60,
	label = "Motifs du sabot",
	help = "Celui qui pose le sabot choisit un motif dans cette liste ; le propriétaire le lit en voulant repartir, "
		.. "et il est noté dans les journaux. Liste vide : pas de motif demandé.",
	addlabel = "Ajouter un motif…",
	allowfree = true,
	keylabel = "Saisir le motif, puis Entrée",
	options = function()
		local out = {}
		for _, r in ipairs(F.MotifsDepart) do out[#out + 1] = { value = r.key, label = r.key } end
		return out
	end,
	columns = {
		{ key = "actif", label = "Actif", type = "bool", default = true },
	},
})

MRP.Settings.Section(ID, "portees", "Portées")

reg({
	key = "portee", type = "number", default = 160, min = 80, max = 400, suffix = " u",
	label = "Portée de la main",
	help = "Distance à laquelle on vise une voiture pour poser ou retirer le sabot.",
})

reg({
	key = "portee_paiement", type = "number", default = 300, min = 100, max = 1000, suffix = " u",
	label = "Payer à côté de sa voiture",
	help = "Sans être au volant, on paie la sortie jusqu'à cette distance de la voiture.",
})

reg({
	key = "rayon_effets", type = "number", default = 1000, min = 300, max = 4000, suffix = " u",
	label = "Rayon des effets",
	help = "Les joueurs dans ce rayon voient les étincelles et le « Clac ! » de la pose et de la sortie.",
})

 
 
 

 
function F.Motifs()
	local out = {}
	local rows = get("motifs", F.MotifsDepart)
	for _, r in ipairs(istable(rows) and rows or {}) do
		if istable(r) and r.actif ~= false and isstring(r.key) and r.key ~= "" then out[#out + 1] = r.key end
	end
	return out
end

function F.GraceSeconds() return math.Clamp(tonumber(get("grace", 5)) or 5, 0, 60) * 60 end

function F.Price() return math.Clamp(math.floor(tonumber(get("price", 1000)) or 1000), 0, 100000) end

function F.Reach() return math.Clamp(tonumber(get("portee", 160)) or 160, 80, 400) end
function F.PayReach() return math.Clamp(tonumber(get("portee_paiement", 300)) or 300, 100, 1000) end
function F.FxRadius() return math.Clamp(tonumber(get("rayon_effets", 1000)) or 1000, 300, 4000) end






if CLIENT then
	local cache

	MRP.Sync.OnChange(F.SYNC_ZONES, "mrp_fourriere", function() cache = nil end)

	function F.ZoneList()
		if cache then return cache end

		cache = {}
		for _, z in ipairs(MRP.Sync.Get(F.SYNC_ZONES) or {}) do
			if istable(z.mins) and istable(z.maxs) then
				cache[#cache + 1] = { nom = z.nom, prix = tonumber(z.prix) or 0,
					mins = Vector(z.mins[1], z.mins[2], z.mins[3]), maxs = Vector(z.maxs[1], z.maxs[2], z.maxs[3]) }
			end
		end

		return cache
	end
end

function F.HasZones() return #F.ZoneList() > 0 end

 
function F.ZoneAt(pos)
	if not isvector(pos) then return nil end

	for _, z in ipairs(F.ZoneList()) do
		if pos:WithinAABox(z.mins, z.maxs) then return z end
	end
end

function F.InZone(pos) return F.ZoneAt(pos) ~= nil end

 
function F.PriceAt(pos)
	local z = F.ZoneAt(pos)
	return (z and z.prix and z.prix > 0) and z.prix or F.Price()
end

 
 
function F.Zone()
	local z = F.ZoneList()[1]
	if z then return z.mins, z.maxs end
end

 
function F.Jobs()
	local out = {}

	for _, part in ipairs(string.Explode(",", tostring(get("jobs", "") or ""))) do
		local name = string.lower(string.Trim(part))
		if name ~= "" then out[#out + 1] = name end
	end

	return out
end

 
function F.CanClamp(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false end

	local teamName = string.lower(team.GetName(ply:Team() or 0) or "")
	local job = RPExtraTeams and RPExtraTeams[ply:Team()]
	local command = job and isstring(job.command) and string.lower(job.command) or ""

	for _, name in ipairs(F.Jobs()) do
		if name == teamName or (command ~= "" and name == command) then return true end
	end

	return false
end

 
function F.VehicleOf(ent)
	for _ = 1, 3 do
		if not IsValid(ent) then return nil end
		if ent.IsGlideVehicle then return ent end

		ent = ent:GetParent()
	end

	return nil
end

function F.IsClamped(car)
	return IsValid(car) and car:GetNW2Bool(F.NW_CLAMP, false)
end

