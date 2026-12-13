-- oink.industries
-- lua source: addons/mrp_weapons/lua/mrp_weapons/sh_sons.lua

























MRP_Weapons = MRP_Weapons or {}

local ADDON = "mrp_weapons"

local DEFAUTS = { tir_actif = true, tir_niveau = 85, tir_portee = 8000 }

local function reglage(cle)
	local v = MRP.Settings and MRP.Settings.Get and MRP.Settings.Get(ADDON, cle)
	if v == nil then return DEFAUTS[cle] end
	return v
end

if MRP.Settings and MRP.Settings.Section then
	MRP.Settings.Section(ADDON, "sons_tir", "Portée des tirs",
		"Pour toutes les armes (TFA, MW, chasse) : jusqu'où on entend un tir, et à quel niveau.")

	MRP.Settings.Register(ADDON, {
		key = "tir_actif", type = "bool", default = DEFAUTS.tir_actif,
		label = "Limiter la portée des tirs",
		help = "Désactivé : chaque arme garde le niveau de son pack (140 dB pour "
			.. "les armes MW, entendues de toute la carte).",
	})

	MRP.Settings.Register(ADDON, {
		key = "tir_niveau", type = "number", default = DEFAUTS.tir_niveau,
		min = 60, max = 140, step = 1, suffix = " dB",
		label = "Niveau sonore d'un tir",
		help = "Plafond du niveau d'un tir. Plus bas, le son baisse plus vite avec "
			.. "la distance. 85 dB : plein volume jusqu'à ~10 m, moitié vers 30 m, "
			.. "un dixième vers 120 m. Les armes plus discrètes que ce plafond ne changent pas.",
	})

	MRP.Settings.Register(ADDON, {
		key = "tir_portee", type = "number", default = DEFAUTS.tir_portee,
		min = 0, max = 40000, step = 500, suffix = " u",
		label = "Portée maximale d'un tir",
		help = "Au-delà de cette distance (unités du jeu, 1 m ≈ 52 u), un tir n'est "
			.. "plus entendu ; il s'éteint en douceur sur le dernier quart. 0 : pas de "
			.. "coupure, seul le niveau compte.",
	})
end

 
if SERVER then return end

local rejoue = false

hook.Remove("EntityEmitSound", "MRP_Weapons.PorteeTirs")
hook.Add("EntityEmitSound", "MRP_Weapons.PorteeTirs", function(data)
	if rejoue then return end

	 
	 
	 
	 
	local ent = data.Entity
	if not IsValid(ent) then return end

	local porteur

	if ent:IsWeapon() then
		porteur = ent:GetOwner()
	elseif ent:IsPlayer() or ent:IsNPC() then
		 
		 
		 
		if not IsValid(ent:GetActiveWeapon()) then return end
		if (data.SoundLevel or 75) < 100 then return end
		porteur = ent
	else
		return
	end

	if not reglage("tir_actif") then return end

	local niveau = math.Clamp(tonumber(reglage("tir_niveau")) or DEFAUTS.tir_niveau, 60, 140)
	local lv = data.SoundLevel or 75
	local portee = tonumber(reglage("tir_portee")) or 0

	 
	if lv <= niveau then return end

	local vol = data.Volume or 1

	if portee > 0 then
		local lp = LocalPlayer()
		if IsValid(lp) and porteur ~= lp then
			local d = lp:EyePos():Distance(data.Pos or ent:GetPos())
			if d >= portee then return false end

			local fondu = portee * 0.25
			if d > portee - fondu then vol = vol * (portee - d) / fondu end
			if vol < 0.01 then return false end
		end
	end

	rejoue = true
	local ok, err = pcall(ent.EmitSound, ent, data.SoundName, niveau, data.Pitch or 100, vol,
		data.Channel or CHAN_AUTO, data.Flags or 0, data.DSP or 0)
	rejoue = false
	 
	if not ok then
		ErrorNoHalt("[mrp_weapons] son de tir : " .. tostring(err) .. "\n")
		return
	end

	return false
end)

MRP_Weapons.SonsTir = { Reglage = reglage, Defauts = DEFAUTS }

