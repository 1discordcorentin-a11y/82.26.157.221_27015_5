-- oink.industries
-- lua source: addons/mrp_saut/lua/autorun/mrp_saut.lua

















local MARGE = 1.05  
local actif = true
local exempts = {}  






local ID = "mrp_saut"

local function relire()
	if not (MRP and MRP.Settings and MRP.Settings.Get) then return end

	actif = MRP.Settings.Get(ID, "actif") ~= false
	MARGE = 1 + math.Clamp(tonumber(MRP.Settings.Get(ID, "marge")) or 5, 0, 100) / 100

	exempts = {}
	for cmd in string.gmatch(tostring(MRP.Settings.Get(ID, "exempts") or ""), "[^,%s]+") do
		exempts[string.lower(cmd)] = true
	end
end

if MRP and MRP.Settings and MRP.Settings.Register then
	MRP.Settings.Addon(ID, "Déplacement", "Le saut : l'enchaînement de sauts pour aller plus vite (bunny hop).")

	MRP.Settings.Register(ID, {
		key = "actif", type = "bool", default = true,
		label = "Bloquer le bunny hop",
		help = "Au décollage, la vitesse est ramenée à la course permise : enchaîner les sauts ne fait plus "
			.. "accélérer. Un saut normal, en courant, n'est pas touché.",
	})

	MRP.Settings.Register(ID, {
		key = "marge", type = "number", default = 5, min = 0, max = 100, decimals = 0, suffix = " %",
		label = "Marge au-dessus de la course",
		help = "Vitesse tolérée au décollage, en plus de la vitesse de course du joueur.",
	})

	MRP.Settings.Register(ID, {
		key = "exempts", type = "jobs", default = "", maxlen = 300,
		label = "Métiers non concernés",
		help = "Ces métiers sautent sans limite.",
	})

	hook.Add("MRP.SettingChanged", "MRP_Saut.Reglages", function(addon)
		if addon == ID then relire() end
	end)

	hook.Add(SERVER and "MRP.SettingsLoaded" or "MRP.SettingsSynced", "MRP_Saut.Reglages", relire)

	relire()
end

local IN_JUMP, MOVETYPE_WALK = IN_JUMP, MOVETYPE_WALK

hook.Add("SetupMove", "MRP_Saut.AntiBhop", function(ply, mv)
	if not actif or not mv:KeyPressed(IN_JUMP) then return end
	if not ply:OnGround() or ply:GetMoveType() ~= MOVETYPE_WALK then return end

	if next(exempts) then
		local job = RPExtraTeams and RPExtraTeams[ply:Team()]
		if job and job.command and exempts[string.lower(job.command)] then return end
	end

	local limite = mv:GetMaxClientSpeed()
	if limite <= 0 then limite = ply:GetRunSpeed() end
	limite = limite * MARGE

	local vel = mv:GetVelocity()
	local x, y = vel.x, vel.y
	local v2 = x * x + y * y
	if v2 <= limite * limite then return end

	local k = limite / math.sqrt(v2)
	vel.x, vel.y = x * k, y * k
	mv:SetVelocity(vel)
end)

