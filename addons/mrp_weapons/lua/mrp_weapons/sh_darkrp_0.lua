-- oink.industries
-- lua source: addons/mrp_weapons/lua/mrp_weapons/sh_darkrp.lua














































local Cfg = MRP_Weapons.Config

 
 
local DEFAULT_SHIPMENTS = {
	["AK47"] = true,
	["M4"] = true,
	["MP5"] = true,
	["Mac 10"] = true,
	["Pump shotgun"] = true,
	["Sniper rifle"] = true,
	["Desert eagle"] = true,
	["Fiveseven"] = true,
	["Glock"] = true,
	["P228"] = true,
}

 
 
 
 
 
 
 
 
 
function MRP_Weapons.StripDefaultShipments()
	if not istable(DarkRP) or not isfunction(DarkRP.removeShipment) then return 0 end
	if not istable(CustomShipments) then return 0 end

	 
	 
	 
	local targets = {}

	for i, ship in pairs(CustomShipments) do
		if istable(ship) and isstring(ship.name) and DEFAULT_SHIPMENTS[ship.name] then
			 
			 
			 
			if ship.default ~= false then targets[#targets + 1] = i end
		end
	end

	for _, i in ipairs(targets) do
		DarkRP.removeShipment(i)
	end

	return #targets
end

 
 
 














if SERVER then
	hook.Add("onDarkRPWeaponDropped", "MRP.Weapons.DropKit", function(_, spawned, wep)
		if not IsValid(spawned) or not IsValid(wep) or not wep.IsTFAWeapon then return end

		local list = MRP_Weapons.MountedOn(wep)
		local sig = table.concat(list, ",")

		 
		 
		if #sig <= 500 then spawned:SetNW2String("mrpAtts", sig) end
	end)
else
	local vitrines = {}

	local function vitrine(ent)
		local d = vitrines[ent]
		if d ~= nil then return d end

		d = false

		local class = ent.GetWeaponClass and ent:GetWeaponClass() or ""
		local info = class ~= "" and MRP.Weapon and MRP.Weapon.Info and MRP.Weapon.Info(class)

		if info and info.mw then
			d = MRP.Weapon.Display(class) or false

			 
			 
			if d then d.fix = nil end
		end

		vitrines[ent] = d

		return d
	end

	hook.Add("onDrawSpawnedWeapon", "MRP.Weapons.DropKit", function(ent)
		local d = vitrine(ent)
		if not d then return end

		local sig = ent:GetNW2String("mrpAtts", "")

		if sig ~= d.mrpDropSig then
			d.mrpDropSig = sig
			d:SetAttachments(sig ~= "" and string.Explode(",", sig) or {})
		end

		d:SetTransform(ent:GetPos(), ent:GetAngles(), ent:GetModelScale())
		d:Draw()

		 
		local amount = ent:Getamount()
		if amount ~= 1 then
			local pos, ang = ent:GetPos(), ent:GetAngles()
			local text = DarkRP.getPhrase("amount") .. amount

			surface.SetFont("HUDNumber5")
			local w = surface.GetTextSize(text)
			local red, white = Color(140, 0, 0, 100), color_white

			ang:RotateAroundAxis(ang:Forward(), 90)
			cam.Start3D2D(pos + ang:Up(), ang, 0.11)
				draw.WordBox(2, 0, -40, text, "HUDNumber5", red, white)
			cam.End3D2D()

			ang:RotateAroundAxis(ang:Right(), 180)
			cam.Start3D2D(pos + ang:Up() * 3, ang, 0.11)
				draw.WordBox(2, -w, -40, text, "HUDNumber5", red, white)
			cam.End3D2D()
		end

		return true
	end)

	hook.Add("EntityRemoved", "MRP.Weapons.DropKit", function(ent)
		local d = vitrines[ent]
		if d == nil then return end

		if d then d:Remove() end
		vitrines[ent] = nil
	end)
end

if not Cfg.StripDefaultShipments then return end

local done = false

local function strip()
	if done then return end

	local removed = MRP_Weapons.StripDefaultShipments()
	if removed == 0 then return end

	done = true

	if SERVER then
		print(("[mrp_weapons] %d cargaison(s) DarkRP par defaut retiree(s)"):format(removed))
	end
end

 
 
 
hook.Add("DarkRPFinishedLoading", "MRP.Weapons.StripShipments", strip)

 
 
 
hook.Add("InitPostEntity", "MRP.Weapons.StripShipments", strip)

strip()

