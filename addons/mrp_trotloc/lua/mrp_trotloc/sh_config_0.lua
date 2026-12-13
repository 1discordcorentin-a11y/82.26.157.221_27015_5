-- oink.industries
-- lua source: addons/mrp_trotloc/lua/mrp_trotloc/sh_config.lua








local L = MRP_TrotLoc

L.ID = "mrp_trotloc"
L.Class = "mrp_trottinette"            
L.Privilege = "mrp_trotloc_manage"
L.SlotsPerStation = 4                  
L.SlotGap = 30                         
L.ScanRange = 130                      
L.UnitToMeter = 0.01905                

function L.Num(key) return tonumber(MRP.Settings.Get(L.ID, key)) or 0 end

L.ZoneHeight = 120                     
L.TrotHalfLength = 23                  

 
 
 
 
function L.SlotsOf(s)
	local n = s and tonumber(s.places) or 0
	if n < 1 then n = L.Num("places") end
	if n < 1 then n = L.SlotsPerStation end

	return math.Clamp(math.floor(n), 1, 8)
end

function L.ZoneHalf(s)
	local margin = L.Num("margin")
	return L.SlotsOf(s) * L.SlotGap / 2 + margin, L.TrotHalfLength + margin
end

 
 
function L.InZone(s, pos)
	local d = pos - s.pos
	if math.abs(d.z) > L.ZoneHeight then return false end

	local rad = math.rad(s.yaw)
	local c, si = math.cos(rad), math.sin(rad)
	local fwd = d.x * c + d.y * si
	local side = -d.x * si + d.y * c
	local hw, hd = L.ZoneHalf(s)

	return math.abs(fwd) <= hd and math.abs(side) <= hw
end

 
function L.Km(m)
	return (string.format("%.1f", (m or 0) / 1000):gsub("%.", ",")) .. " km"
end

 
 
 

MRP.Settings.Addon(L.ID, "Trottinettes", "Trottinettes électriques en libre-service : stations, flotte et tarifs", "dash_battery")
MRP.RegisterPrivilege(L.Privilege, "superadmin", "Poser les stations de trottinettes et rappeler la flotte")

local function reg(def) MRP.Settings.Register(L.ID, def) end

 
MRP.Settings.PoseButton(L.ID)

MRP.Settings.Section(L.ID, "flotte", "Flotte")

reg({
	key = "enabled", type = "bool", default = true,
	label = "Location active",
	help = "Coupée, les trottinettes libres disparaissent ; les courses en cours se terminent normalement.",
})

reg({
	key = "fleet", type = "number", default = 6, min = 0, max = 20,
	label = "Trottinettes sur le serveur",
	help = "Le total de trottinettes de location, réparties entre les stations ouvertes (autant que leurs places au plus).",
})

reg({
	key = "places", type = "number", default = 4, min = 1, max = 8,
	label = "Places par station",
	help = "Pour une station posée sans nombre de places. Chaque station peut avoir les siennes, et se fermer, "
		.. "dans l'éditeur de pose.",
})

reg({
	key = "margin", type = "number", default = 30, min = 10, max = 150,
	label = "Marge autour des places (u)",
	help = "La zone de dépôt marquée au sol entoure les places de cette marge : descendre dedans termine la course. 30 donne environ 3,4 m sur 2 m.",
})

reg({
	key = "return_min", type = "number", default = 10, min = 1, max = 60,
	label = "Retour en station (min)",
	help = "Une trottinette libre laissée hors station y retourne seule après ce délai, quand personne n'est à côté.",
})

reg({
	key = "abandon_min", type = "number", default = 5, min = 1, max = 60,
	label = "Course abandonnée (min)",
	help = "Une trottinette louée sans personne dessus, hors station, termine sa course après ce délai (avec le supplément).",
})

reg({
	key = "recall", type = "action",
	label = "Rappeler la flotte",
	help = "Toutes les trottinettes libres reviennent en station tout de suite, et la flotte est complétée.",
	button = "Rappeler", icon = "refresh", variant = "secondary",
	onClick = CLIENT and function()
		net.Start("mrp_trotloc.Recall")
		net.SendToServer()
	end or nil,
})

MRP.Settings.Section(L.ID, "tarifs", "Tarifs")

reg({
	key = "price_unlock", type = "number", default = 50, min = 0, max = 5000,
	label = "Déverrouillage ($)",
	help = "Payé au scan du QR code : la poche d'abord, le compte complète.",
})

reg({
	key = "price_km", type = "number", default = 100, min = 0, max = 5000,
	label = "Prix au kilomètre ($)",
	help = "Prélevé à la fin de la course, d'après la distance parcourue.",
})

reg({
	key = "caution", type = "number", default = 200, min = 0, max = 5000,
	label = "Caution ($)",
	help = "Prélevée au scan avec le déverrouillage. À la fin, elle paie la course et le reste est rendu : "
		.. "le kilométrage est payé même si le compte se vide pendant la course. 0 pour ne pas en prendre.",
})

reg({
	key = "price_outside", type = "number", default = 150, min = 0, max = 5000,
	label = "Supplément hors station ($)",
	help = "Ajouté quand la course se termine hors d'une station (depuis l'appli, ou trottinette abandonnée).",
})

 
 
 

if MRP_GPS and MRP_GPS.RegisterPOIType then
	MRP_GPS.RegisterPOIType("trottinette", { label = "Trottinettes", icon = "dash_battery", accent = "menthe", order = 45 })
end

 
 
 

if MRP_Phone and MRP_Phone.RegisterApp then
	L.App = MRP_Phone.RegisterApp("trottinettes", {
		name = "Trottinettes",
		icon = "dash_battery",
		accent = "menthe",
		order = 35,
		desc = "Louer une trottinette électrique en scannant son QR code, trouver les stations.",
		available = function() return MRP.Settings.Get(L.ID, "enabled") ~= false end,
		rates = { scan = 1, finish = 1 },
	})
end

