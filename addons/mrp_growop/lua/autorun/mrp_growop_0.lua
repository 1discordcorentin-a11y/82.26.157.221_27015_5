-- oink.industries
-- lua source: addons/mrp_growop/lua/autorun/mrp_growop.lua























































AddCSLuaFile()

local PARTAGES = { "sh_textes", "sh_metiers", "sh_staff", "sh_ultra", "sh_cours", "sh_inventaire", "sh_pnj" }
local SERVEUR = { "sv_commun", "sv_culture", "sv_herbe", "sv_boutique", "sv_staff", "sv_arrosage", "sv_cours", "sv_inventaire", "sv_journal", "sv_pnj" }
local CLIENT_ = { "cl_commun", "cl_tablette", "cl_menus", "cl_carte", "cl_marche", "cl_plaques", "cl_ecrans", "cl_hud", "cl_textures", "cl_inventaire" }

MRP_GROWOP = MRP_GROWOP or {}
MRP_GROWOP.Version = "0.6.0"

for _, f in ipairs(PARTAGES) do
	 
	 
	local chemin = "mrp_growop/" .. f .. ".lua"
	if file.Exists(chemin, "LUA") then
		AddCSLuaFile(chemin)
		include(chemin)
	end
end

if SERVER then
	for _, f in ipairs(CLIENT_) do AddCSLuaFile("mrp_growop/" .. f .. ".lua") end
	for _, f in ipairs(SERVEUR) do include("mrp_growop/" .. f .. ".lua") end
else
	for _, f in ipairs(CLIENT_) do include("mrp_growop/" .. f .. ".lua") end
end

 
function MRP_GROWOP.Pret()
	if not zgo2 or not zclib or not zgo2.Shop or not zgo2.SeedLibary then return false end
	if SERVER then return isfunction(zgo2.SeedLibary.AddSeed) and isfunction(zgo2.Backpack and zgo2.Backpack.PrimaryAttack) end
	return isfunction(zgo2.SeedLibary.Open)
end

 
 
 
local POSES = SERVER
	and { "Textes", "Ultra", "Metiers", "Culture", "Herbe", "Boutique", "Staff", "StaffServeur", "Arrosage", "Cours", "Journal", "PNJ", "Poses" }
	or { "Textes", "Ultra", "Metiers", "PNJ", "Staff", "Textures", "Tablette", "Menus", "Marche", "Plaques", "Ecrans", "HUD" }

local HABILLAGE = { Staff = true, Tablette = true, Menus = true, Marche = true, Plaques = true, Ecrans = true, HUD = true }

 
function MRP_GROWOP.PoserTout()
	if not MRP_GROWOP.Pret() then return false end

	local habiller = SERVER or (MRP_GROWOP.UI and MRP_GROWOP.UI.Pret())

	 
	 
	if MRP_ZCLIB then
		for _, id in ipairs({ "Argent", "Notify", "Pointeur" }) do
			local fn = MRP_ZCLIB["Poser" .. id]
			if fn then pcall(fn) end
		end
	end

	for _, id in ipairs(POSES) do
		local fn = MRP_GROWOP["Poser" .. id]
		if fn and (habiller or not HABILLAGE[id] or SERVER) then
			local ok, err = pcall(fn)
			if not ok then
				ErrorNoHalt("[mrp_growop] pose « " .. id .. " » : " .. tostring(err) .. "\n")
			end
		end
	end

	MRP_GROWOP.Pose = CurTime()
	return true
end

local LIMITE = 120    
local debut

hook.Add("Think", "MRP_GROWOP.Sonde", function()
	 
	 
	 
	debut = debut or SysTime()

	if MRP_GROWOP.PoserTout() then
		hook.Remove("Think", "MRP_GROWOP.Sonde")
		 
		timer.Simple(6, function() MRP_GROWOP.PoserTout() end)
		if SERVER then print("[mrp_growop] reprises posees (v" .. MRP_GROWOP.Version .. ")") end
		return
	end

	if SysTime() - debut > LIMITE then
		hook.Remove("Think", "MRP_GROWOP.Sonde")
		if SERVER then print("[mrp_growop] zgo2 introuvable : reprises NON posees (addon zeros_growop2 monte ?)") end
	end
end)

