-- oink.industries
-- lua source: addons/mrp_gang/lua/mrp_gang/sh_config.lua












MRP_Gang = MRP_Gang or {}

MRP_Gang.Version = "1.7.0"








MRP_Gang.Perm = {
	INVITE       = 1,    
	KICK         = 2,    
	PROMOTE      = 4,    
	RANKS        = 8,    
	IDENTITY     = 16,   
	APPLICATIONS = 32,   
	VAULT_TAKE   = 64,   
	TERRITORY    = 128,  
	DIPLOMACY    = 256,  
	OUTFIT       = 512,  
}

 
 
 
 
 
 
 
 
MRP_Gang.PermList = {
	{ key = "INVITE",       label = "Inviter",              help = "Envoyer une invitation à un joueur" },
	{ key = "KICK",         label = "Exclure",              help = "Renvoyer un membre de rang inférieur" },
	{ key = "PROMOTE",      label = "Attribuer les rangs",  help = "Promouvoir ou rétrograder sous son propre rang" },
	{ key = "APPLICATIONS", label = "Traiter les candidatures", help = "Accepter ou refuser ceux qui postulent" },
	{ key = "VAULT_TAKE",   label = "Retirer du coffre",     help = "Dans la limite du plafond fixé pour ce rang" },
	{ key = "TERRITORY",    label = "Lancer une prise",      help = "Démarrer la prise d'un territoire, sur place",
		default = true },
	{ key = "OUTFIT",       label = "Gérer les couleurs",    help = "Définir la tenue et les couleurs des véhicules, lancer un appel en tenue" },
	{ key = "RANKS",        label = "Gérer les rangs",      help = "Créer, renommer et réordonner la hiérarchie" },
	{ key = "IDENTITY",     label = "Modifier l'identité",  help = "Nom, couleur, emblème, devise, visibilité" },
}








MRP_Gang.Limits = {
	NameMin = 3,   NameMax = 28,
	TagMin  = 2,   TagMax  = 4,
	MottoMax = 64,
	DescMax  = 280,
	RankMin = 2,   RankMax = 18,
	MotiveMax = 200,  
	URLMax = 250,
	ChatMax = 250,    
	ChatDelay = 1,    
}












MRP_Gang.Palette = {
	{ name = "Sang",      hex = "#E03131" },
	{ name = "Brique",    hex = "#C2410C" },
	{ name = "Ambre",     hex = "#D97706" },
	{ name = "Or",        hex = "#CA8A04" },
	{ name = "Olive",     hex = "#65A30D" },
	{ name = "Jade",      hex = "#16A34A" },
	{ name = "Menthe",    hex = "#0D9488" },
	{ name = "Lagune",    hex = "#0891B2" },
	{ name = "Acier",     hex = "#0284C7" },
	{ name = "Nuit",      hex = "#4338CA" },
	{ name = "Améthyste", hex = "#7C3AED" },
	{ name = "Orchidée",  hex = "#A21CAF" },
	{ name = "Fuchsia",   hex = "#DB2777" },
	{ name = "Rouille",   hex = "#9A3412" },
	{ name = "Cendre",    hex = "#525252" },
	{ name = "Ivoire",    hex = "#D4D4D8" },
}

 
 
 
 
local cache = {}

function MRP_Gang.Color(index)
	index = tonumber(index) or 1

	if cache[index] then return cache[index] end

	local entry = MRP_Gang.Palette[index] or MRP_Gang.Palette[1]
	local hex = entry.hex

	cache[index] = Color(
		tonumber(string.sub(hex, 2, 3), 16) or 255,
		tonumber(string.sub(hex, 4, 5), 16) or 255,
		tonumber(string.sub(hex, 6, 7), 16) or 255)

	return cache[index]
end

 
function MRP_Gang.ValidColor(index)
	index = tonumber(index)

	return index ~= nil and index == math.floor(index)
		and index >= 1 and index <= #MRP_Gang.Palette
end







MRP_Gang.DefaultRanks = {
	{ name = "Parrain",    perms = "ALL" },
	{ name = "Lieutenant", perms = { "INVITE", "KICK", "PROMOTE", "APPLICATIONS", "TERRITORY" } },
	{ name = "Membre",     perms = { "TERRITORY" } },
}















MRP_Gang.VaultWindow = 24 * 60 * 60

 
function MRP_Gang.RankTakeLimit(rank)
	if not rank then return 0 end
	if rank.order == 0 then return -1 end

	return math.max(0, math.floor(tonumber(rank.takeLimit) or 0))
end

 
function MRP_Gang.RankSalary(rank)
	if not rank then return 0 end

	return math.max(0, math.floor(tonumber(rank.salary) or 0))
end

 
function MRP_Gang.AllPerms()
	local mask = 0

	for _, v in pairs(MRP_Gang.Perm) do mask = mask + v end

	return mask
end

 
function MRP_Gang.MaskOf(list)
	if list == "ALL" then return MRP_Gang.AllPerms() end

	local mask = 0

	for _, key in ipairs(list or {}) do
		mask = bit.bor(mask, MRP_Gang.Perm[key] or 0)
	end

	return mask
end

 
function MRP_Gang.HasPerm(mask, key)
	local bitValue = MRP_Gang.Perm[key]

	if not bitValue then return false end

	return bit.band(tonumber(mask) or 0, bitValue) ~= 0
end














function MRP_Gang.IsLawEnforcement(ply)
	if not IsValid(ply) then return false end

	if MRP.Jobs and MRP.Jobs.Peut then return not MRP.Jobs.Peut(ply, "illegal") end

	return ply.isCP ~= nil and ply:isCP() == true
end










function MRP_Gang.KeyOf(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return nil end

	if istable(MRP_Char) and isfunction(MRP_Char.GetId) then
		local id = MRP_Char.GetId(ply)

		return id and ("p" .. id) or nil
	end

	return ply:SteamID()
end

 
function MRP_Gang.CanAct(ply)
	return IsValid(ply) and MRP_Gang.KeyOf(ply) ~= nil
		and not MRP_Gang.IsLawEnforcement(ply)
end











local ENGINE_WEAPONS = {
	weapon_pistol = true, weapon_357 = true, weapon_smg1 = true, weapon_ar2 = true,
	weapon_shotgun = true, weapon_crossbow = true, weapon_rpg = true,
	weapon_frag = true, weapon_crowbar = true, weapon_annabelle = true,
}

 
function MRP_Gang.IsWeapon(wep)
	if not IsValid(wep) then return false end

	local class = wep:GetClass()

	if ENGINE_WEAPONS[class] then return true end
	if string.find(class, "fists", 1, true) or string.find(class, "hands", 1, true) then return false end
	if wep.IsTFAWeapon then return true end

	local p = wep.Primary

	return istable(p) and (tonumber(p.ClipSize) or 0) > 0 and isstring(p.Ammo)
		and p.Ammo ~= "" and p.Ammo ~= "none" and (tonumber(p.Damage) or 0) > 1
end

 
function MRP_Gang.IsArmed(ply)
	return IsValid(ply) and MRP_Gang.IsWeapon(ply:GetActiveWeapon())
end










MRP_Gang.ChatCommand = "o"

function MRP_Gang.DeclareChatCommand()
	if not (DarkRP and DarkRP.declareChatCommand) then return end

	DarkRP.declareChatCommand({
		command = MRP_Gang.ChatCommand,
		description = "Parler à votre organisation, où que soient ses membres",
		delay = 0,
	})
end

hook.Add("loadCustomDarkRPItems", "mrp_gang.ChatCommand", function()
	MRP_Gang.DeclareChatCommand()
end)

 
if DarkRP and DarkRP.declareChatCommand then MRP_Gang.DeclareChatCommand() end

