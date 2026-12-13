-- oink.industries
-- lua source: addons/mrp_phone/lua/mrp_phone/sh_settings.lua








local P = MRP_Phone
local ID = "mrp_phone"

MRP.Settings.Addon(ID, "Smartphone", "Le téléphone des joueurs : applications, personnalisation, VIP", "message")

local function reg(def) MRP.Settings.Register(ID, def) end

reg({
	key = "enabled", type = "bool", default = true,
	label = "Téléphone actif",
	help = "Coupé, le téléphone ne répond plus à rien et les alertes repartent en notifications ordinaires.",
})

reg({
	key = "give", type = "bool", default = true,
	label = "Donné à l'apparition",
	help = "Chaque joueur reçoit son téléphone en apparaissant, comme ses clés. Il ne se jette pas.",
})

reg({
	key = "staff_joignable", type = "bool", default = false,
	label = "Staff joignable en prise de poste",
	help = "Décoché, un membre du staff en prise de poste ne reçoit aucun appel : l'appelant entend que son correspondant ne répond pas, et un appel en cours coupe à la prise de poste. Les membres du staff en poste peuvent toujours s'appeler entre eux.",
})

reg({
	key = "vip_groups", type = "groups", default = {},
	label = "Rangs VIP",
	help = "Débloquent les fonds animés, le fond depuis une adresse, la coque à l'accent et la grille 5 × 6.",
})

 
 
 

local function get(key) return MRP.Settings.Get(ID, key) end

function P.Enabled() return get("enabled") ~= false end
function P.GiveOnSpawn() return get("give") ~= false end

 
 
function P.StaffUnreachable(caller, target)
	if get("staff_joignable") == true then return false end
	local A = MRP_Admin
	if not (A and A.IsOnDuty) or not A.IsOnDuty(target) then return false end
	return not A.IsOnDuty(caller)
end

function P.IsVIP(ply)
	if not IsValid(ply) then return false end

	 
	 
	if MRP.IsVIP and MRP.IsVIP(ply) then return true end

	local groups = get("vip_groups")
	if not istable(groups) or #groups == 0 then return false end

	local group = string.lower(ply:GetUserGroup() or "")

	for _, g in ipairs(groups) do
		if g == group then return true end
	end

	return false
end

 
 
 
function P.HasUltra(ply)
	return P.IsVIP(ply) or (IsValid(ply) and MRP.HasUltraAccess(ply))
end

function P.AppEnabled(id)
	return get("app_" .. id) ~= false
end

 
 
 
 
function P.RegisterAppSettings()
	for _, app in ipairs(P.AppList) do
		if not app.settingDone and not app.system then
			app.settingDone = true

			reg({
				key = "app_" .. app.id, type = "bool", default = true,
				label = "Application : " .. app.name,
				help = app.desc,
			})
		end
	end
end

