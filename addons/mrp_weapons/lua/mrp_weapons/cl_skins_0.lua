-- oink.industries
-- lua source: addons/mrp_weapons/lua/mrp_weapons/cl_skins.lua

















MRP_Weapons = MRP_Weapons or {}
MRP_Weapons.Skins = MRP_Weapons.Skins or {}

local S = MRP_Weapons.Skins
local Cfg = MRP_Weapons.Config

S.Mine = S.Mine or { owned = {}, choice = {} }    

net.Receive("mrp_weapons.Skins", function()
	local data = MRP.Net.ReadTable(16000)
	if not istable(data) then return end

	local owned, choice = {}, {}

	for _, att in ipairs(istable(data.owned) and data.owned or {}) do
		if isstring(att) then owned[att] = true end
	end

	for class, att in pairs(istable(data.choice) and data.choice or {}) do
		if isstring(class) and isstring(att) then choice[class] = att end
	end

	S.Mine = { owned = owned, choice = choice }

	hook.Run("MRP_Weapons.SkinsChanged", owned, choice)
end)

 
function S.MyOwned()
	local out = {}

	for att in pairs(S.Mine.owned) do out[#out + 1] = att end

	table.sort(out)

	return out
end

 
function S.MyChoice(class)
	return S.Mine.choice[class]
end

 
function S.MyCanUse(att)
	if not S.IsSkin(att) then return false end

	return S.Mine.owned[att] == true
end

 
 
 
 
function S.HolderCanUse(wep, att)
	if not IsValid(wep) then return false end

	local owner = wep:GetOwner()

	if owner ~= LocalPlayer() then return true end

	return S.MyCanUse(att)
end

 
function S.RequestSelect(class, att)
	if not isstring(class) or class == "" then return end

	net.Start("mrp_weapons.SkinSelect")
		MRP.Net.WriteString(class, Cfg.MaxClassLength)
		MRP.Net.WriteString(isstring(att) and att or "", Cfg.MaxAttLength)
	net.SendToServer()
end

