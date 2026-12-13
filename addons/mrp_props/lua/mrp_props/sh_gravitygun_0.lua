-- oink.industries
-- lua source: addons/mrp_props/lua/mrp_props/sh_gravitygun.lua
















local SCRIPTS = {
	"Weapon_PhysCannon.Launch",
	"Weapon_PhysCannon.Pickup",
	"Weapon_PhysCannon.Drop",
	"Weapon_PhysCannon.DryFire",
	"Weapon_PhysCannon.TooHeavy",
	"Weapon_PhysCannon.OpenClaws",
	"Weapon_PhysCannon.CloseClaws",
	"Weapon_PhysCannon.HoldSound",
	"Weapon_PhysCannon.Charge",
	"Weapon_MegaPhysCannon.Launch",
	"Weapon_MegaPhysCannon.Pickup",
	"Weapon_MegaPhysCannon.Drop",
	"Weapon_MegaPhysCannon.DryFire",
	"Weapon_MegaPhysCannon.HoldSound",
	"Weapon_MegaPhysCannon.ChargeZap",
	"Toolgun.Single",
}

for _, nom in ipairs(SCRIPTS) do
	sound.Add({
		name = nom,
		channel = CHAN_WEAPON,
		volume = 0,
		level = 0,
		sound = "common/null.wav",
	})
end

 
hook.Add("EntityEmitSound", "MRP_Props_GravityGunMuet", function(data)
	if string.find(string.lower(data.SoundName or ""), "weapons/physcannon/", 1, true) then return false end
	local ent = data.Entity
	if IsValid(ent) and ent:GetClass() == "gmod_tool" then return false end
end)

