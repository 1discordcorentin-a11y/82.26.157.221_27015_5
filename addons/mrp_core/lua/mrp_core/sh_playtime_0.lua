-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/sh_playtime.lua
















MRP.Playtime = MRP.Playtime or {}

local Playtime = MRP.Playtime

 
 
 
 
local function utime(ply)
	return ply.GetUTimeTotalTime ~= nil and ply:GetUTimeStart() > 0
end

 
function Playtime.Source(ply)
	if IsValid(ply) and utime(ply) then return "utime" end

	return "mrp_core"
end

 
 
 
 
function Playtime.Get(ply)
	if not IsValid(ply) then return 0 end

	if utime(ply) then return math.floor(ply:GetUTimeTotalTime()) end

	if CLIENT then return ply:GetNWInt("MRP.Playtime", 0) end

	local base = ply.mrpPlaytimeBase or 0
	local since = ply.mrpPlaytimeStart and (CurTime() - ply.mrpPlaytimeStart) or 0

	return math.floor(base + math.max(0, since))
end

 
function Playtime.Hours(ply)
	return Playtime.Get(ply) / 3600
end

 
function Playtime.AtLeast(ply, hours)
	return Playtime.Hours(ply) >= (tonumber(hours) or 0)
end

 
 
 
if SERVER then include("mrp_core/sv_playtime.lua") end

 
 
 

if not MRP.Settings then return end

MRP.Settings.Section("mrp_core", "playtime", "Temps de jeu")

local function heures(h)
	return (("%.1f"):format(h):gsub("%.", ","))
end

local function corriger(sid, nom, actuel)
	MRP.Prompt("Temps de jeu de " .. nom, "Nouveau total, en heures : il remplace l'ancien.", function(h)
		local avant = actuel and (heures(actuel) .. " h") or "son total actuel"

		MRP.Confirm(("Porter %s à %s h ?"):format(nom, heures(h)),
			("Passe de %s à %s h, sur UTime comme sur le compteur de ModernlyRP."):format(avant, heures(h)),
			function()
				net.Start("mrp_core.PlaytimeSet")
					MRP.Net.WriteString(sid, 32)
					net.WriteUInt(math.floor(h * 3600), 32)
				net.SendToServer()
			end,
			{ confirmLabel = "Corriger" })
	end, { numeric = true, min = 0, max = 100000, default = actuel and math.Round(actuel, 1) or nil, suffix = " h" })
end

MRP.Settings.Register("mrp_core", {
	key = "playtime_set", type = "action",
	label = "Corriger le temps de jeu",
	help = "Le total d'un joueur connecté, ou d'un absent par son SteamID. Sert aux paliers "
		.. "d'ancienneté des métiers ; réservé à qui a le droit mrp_playtime_manage.",
	button = "Choisir…", icon = "user", variant = "secondary",
	onClick = CLIENT and function()
		local joueurs = player.GetHumans()
		table.sort(joueurs, function(a, b) return string.lower(MRP.NomStaff(a)) < string.lower(MRP.NomStaff(b)) end)

		local choix = { { label = "Saisir un SteamID", icon = "edit" } }

		for _, p in ipairs(joueurs) do
			choix[#choix + 1] = { label = ("%s - %s h"):format(MRP.NomStaff(p), heures(MRP.Playtime.Hours(p))), icon = "user" }
		end

		MRP.Choose("Corriger le temps de jeu", choix, function(index)
			if index == 1 then
				return MRP.Prompt("Corriger le temps de jeu", "SteamID du joueur : STEAM_0:… ou 7656119….",
					function(sid) sid = string.Trim(sid) corriger(sid, sid, nil) end, { placeholder = "STEAM_0:1:..." })
			end

			local p = joueurs[index - 1]
			if IsValid(p) then corriger(p:SteamID(), MRP.VraiNom(p), MRP.Playtime.Hours(p)) end
		end)
	end or nil,
})

