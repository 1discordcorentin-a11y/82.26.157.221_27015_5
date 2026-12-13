-- oink.industries
-- lua source: addons/mrp_hud/lua/mrp_hud/cl_sources.lua









local CFG = MRP_HUD.Config

 
 
MRP_HUD.Source = MRP_HUD.Source or {}

local Source = MRP_HUD.Source





local function provided(key, ply)
	local fn = MRP_HUD.Providers[key]
	if not fn then return nil end

	local ok, value, maximum = pcall(fn, ply)
	if not ok then return nil end

	return value, maximum
end

 
 
 
 
function Source.Provided(ply, def)
	local value, maximum = provided(def and def.provider or "", ply)
	if value == nil then return nil end

	return value, maximum or 100
end

 
 
 

 
function Source.Name(ply)
	return ply:getDarkRPVar("rpname") or ply:Nick()
end

 
function Source.Job(ply)
	return ply:getDarkRPVar("job") or team.GetName(ply:Team())
end

 
 
 
 
 
 
 
 
 
 
 

 
function Source.Level(ply)
	if not CFG.ShowLevel then return nil end

	local given = provided("level", ply)
	if given ~= nil then return given end

	return ply:getDarkRPVar("level")
end

 
 
 
function Source.XPFraction(ply)
	local given = provided("xp", ply)
	if given ~= nil then return math.Clamp(given, 0, 1) end

	local level = Source.Level(ply)
	local xp = ply:getDarkRPVar("xp")

	if not level or not xp then return nil end

	local mult = LevelSystemConfiguration and LevelSystemConfiguration.XPMult or 1
	local needed = (10 + level * (level + 1) * 90) * mult

	if needed <= 0 then return nil end

	return math.Clamp(xp / needed, 0, 1)
end

 
 
 

 
 
 
 
 
 
function Source.Health(ply)
	local max = ply:GetMaxHealth()

	if max <= 0 then
		max = (GAMEMODE and GAMEMODE.Config and GAMEMODE.Config.startinghealth) or 100
	end

	local hp = math.max(0, ply:Health())

	return math.min(100, math.ceil(hp / max * 100)), 100
end

 
function Source.Armor(ply)
	 
	 
	local max = ply.GetMaxArmor and ply:GetMaxArmor() or 100

	return math.max(0, ply:Armor()), (max > 0) and max or 100
end

 
 
 
 
function Source.Hunger(ply)
	local given, max = provided("hunger", ply)
	if given ~= nil then return given, max or 100 end

	local energy = ply:getDarkRPVar("Energy")
	if not energy then return nil end

	 
	 
	return math.max(0, energy), 100
end










local REFILL = 2

local breath = { under = false, from = 1, at = 0, last = 1 }

 
function Source.Breath(ply)
	if not MRP_HUD.Opt("drown_enabled", true) then return nil end

	local airUntil = ply:GetNW2Float(MRP_HUD.AirVar, 0)
	local now = CurTime()
	local frac

	if airUntil > 0 and ply:Alive() then
		local air = math.max(tonumber(MRP_HUD.Opt("drown_air", 10)) or 10, 1)

		frac = math.Clamp((airUntil - now) / air, 0, 1)
		breath.under, breath.last = true, frac
	else
		if breath.under then
			breath.under, breath.from, breath.at = false, breath.last, now
		end

		frac = breath.from + (now - breath.at) / REFILL
		if frac >= 1 then return nil end
	end

	return frac * 100, 100
end

 
 
 

 
function Source.Wallet(ply)
	local given = provided("wallet", ply)
	if given ~= nil then return given end

	return ply:getDarkRPVar("money") or 0
end

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
function Source.Bank(ply)
	local given = provided("bank", ply)
	if given ~= nil then return given end

	if CH_ATM and CH_ATM.GetMoneyBankAccount and ply.CH_ATM_BankAccount then
		return CH_ATM.GetMoneyBankAccount(ply)
	end

	 
	return ply:getDarkRPVar("bank")
		or ply:getDarkRPVar("bankmoney")
		or nil
end

 
 
 
 
function Source.BankLevel(ply)
	if CH_ATM and CH_ATM.GetAccountLevel and ply.CH_ATM_BankAccountLevel then
		return CH_ATM.GetAccountLevel(ply)
	end

	return nil
end

 
 
 
 
 
 
 
 
 
local roleColors = setmetatable({}, { __mode = "k" })
local VIP_COLOR = Color(245, 190, 70)

 
function Source.Role(ply)
	if not MRP_HUD.Opt("role_tag", true) then return nil end

	local list = MRP_HUD.Opt("role_groups", nil)
	local group = ply.GetUserGroup and string.lower(ply:GetUserGroup() or "") or ""

	 
	 
	if istable(list) and group ~= "" then
		for _, row in ipairs(list) do
			if row.group == group then
				local col = roleColors[row]

				if not col then
					local c = row.color or {}
					col = Color(c.r or 255, c.g or 255, c.b or 255)
					roleColors[row] = col
				end

				return row.label or group, col
			end
		end
	end

	 
	 
	if MRP_HUD.Opt("vip_tag", true) and MRP.IsVIP and MRP.IsVIP(ply) then
		return MRP.UltraName and MRP.UltraName() or "Ultra", MRP.Color.Rarity and MRP.Color.Rarity[5] or VIP_COLOR
	end

	return nil
end







hook.Add("MRP_Chat.Badge", "MRP_HUD.Role", function(ply, info)
	if not IsValid(ply) or not ply:IsPlayer() then return end

	local hrp = istable(info) and info.hrp
	if not hrp and ply ~= LocalPlayer() and MRP_ID and MRP_ID.Knows and not MRP_ID.Knows(ply) then return end

	local label, col = Source.Role(ply)
	if label then return label, col end
end)

 
 
 
function Source.GunLicense(ply)
	return ply:getDarkRPVar("HasGunlicense") == true
end

 
 
 

 
 
 
 
 
 
 
 
function Source.Weapon(ply)
	local wep = ply:GetActiveWeapon()
	if not IsValid(wep) then return nil end

	local ammoType = wep:GetPrimaryAmmoType()
	if not ammoType or ammoType <= 0 then return nil end

	return wep, ammoType
end

 
 
 
 
 
 
 
function Source.Ammo(ply)
	local wep, ammoType = Source.Weapon(ply)
	if not wep then return nil end

	local clip = wep:Clip1()
	local clipMax = wep:GetMaxClip1() or -1
	local reserve = ply:GetAmmoCount(ammoType)

	 
	 
	if clip <= 0 and reserve <= 0 and clipMax <= 0 then return nil end

	return clip, clipMax, reserve
end

 
 
 
 
function Source.WeaponName(ply)
	local wep = Source.Weapon(ply)
	if not wep then return nil end

	local name = wep.GetPrintName and wep:GetPrintName() or wep:GetClass()

	return language.GetPhrase(name or "")
end







local FIRE_MODES = {
	auto = "AUTO", automatic = "AUTO",
	safe = "SURETE", holster = "SURETE",
}

function Source.FireMode(ply)
	local wep = Source.Weapon(ply)
	if not wep or not wep.IsTFAWeapon or not wep.GetFireMode or not wep.GetStatL then return nil end
	if (wep:GetMaxClip1() or 0) <= 0 then return nil end

	local modes = wep:GetStatL("FireModes")
	local raw = istable(modes) and modes[wep:GetFireMode()]
	if not isstring(raw) then return nil end

	 
	 
	raw = string.gsub(string.lower(raw), "_%d+$", "")
	if FIRE_MODES[raw] == "SURETE" then return "SÛRETÉ", true end

	 
	local own = wep:GetStatL("FireModeName")
	if own then return MRP.Upper(language.GetPhrase(own)), false end

	if FIRE_MODES[raw] then return FIRE_MODES[raw], false end

	local burst = string.match(raw, "^(%d+)burst")
	if burst then return "RAFALE " .. burst, false end

	if raw == "semi" or raw == "single" then
		if wep:GetStatL("Revolver") then return "SEMI", false end
		if wep:GetStatL("BoltAction") then return "VERROU", false end
		if wep:GetStatL("LoopedReload") and (wep:GetStatL("Primary.RPM") or 0) < 250 then
			return "POMPE", false
		end
		return "SEMI", false
	end

	local label = wep:GetFireModeName()
	if not isstring(label) or label == "" then label = raw end

	return MRP.Upper(label), false
end

 
 
 

 
function Source.ShouldDraw(ply)
	if not IsValid(ply) then return false end

	 
	 
	if not ply.getDarkRPVar then return false end
	if CFG.HideWhenDead and not ply:Alive() then return false end

	return true
end

