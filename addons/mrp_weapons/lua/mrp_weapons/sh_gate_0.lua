-- oink.industries
-- lua source: addons/mrp_weapons/lua/mrp_weapons/sh_gate.lua























MRP_Weapons = MRP_Weapons or {}

local Cfg = MRP_Weapons.Config

 
 
 

 
 
 







MRP_Weapons.KitParts = 8

local function kitPart(i)
	return i == 1 and "MRPKit" or ("MRPKit" .. i)
end

MRP_Weapons.KitPartName = kitPart

function MRP_Weapons.KitOf(wep)
	if not IsValid(wep) then return {} end

	local out = {}

	for i = 1, MRP_Weapons.KitParts do
		local raw = wep:GetNW2String(kitPart(i), "")
		if raw == "" then break end

		for _, att in ipairs(string.Explode(",", raw)) do
			if att ~= "" then out[att] = true end
		end
	end

	return out
end

 
function MRP_Weapons.KitList(wep)
	local out = {}

	for att in pairs(MRP_Weapons.KitOf(wep)) do out[#out + 1] = att end

	table.sort(out)

	return out
end

 
 
 
 
 
 
 
 
 
 
 
function MRP_Weapons.Allows(wep, att)
	if not isstring(att) or att == "" then return false end

	 
	 
	if MRP_Weapons.Offered(att) then return true end

	if not IsValid(wep) then return false end

	if MRP_Weapons.KitOf(wep)[att] == true then return true end

	 
	 
	if MRP_Weapons.IsFree(wep) then return true end

	 
	local Skins = MRP_Weapons.Skins

	if Skins and Skins.HolderCanUse and Skins.IsSkinOf(wep:GetClass(), att) then
		return Skins.HolderCanUse(wep, att) == true
	end

	return false
end

 
 
 
 
 
 
 
 
MRP_Weapons.FreePrivilege = "mrp_weapons_atelier"

function MRP_Weapons.IsFree(wep)
	if not IsValid(wep) then return false end

	local sid = wep:GetNW2String("MRPLibre", "")
	if sid == "" then return false end

	local owner = wep:GetOwner()
	if not IsValid(owner) or not owner:IsPlayer() then return false end
	if owner:SteamID64() ~= sid then return false end

	return MRP.HasAccess(owner, MRP_Weapons.FreePrivilege) == true
end

 
function MRP_Weapons.IsMounted(wep, att)
	if not IsValid(wep) or not isstring(att) then return false end
	if not istable(wep.AttachmentCache) then return false end

	return isnumber(wep.AttachmentCache[att])
end

 
function MRP_Weapons.MountedOn(wep)
	local out = {}

	if not IsValid(wep) or not istable(wep.AttachmentCache) then return out end

	for att, cat in pairs(wep.AttachmentCache) do
		if isnumber(cat) then out[#out + 1] = att end
	end

	table.sort(out)

	return out
end

 
 
 

local function noop() end

hook.Add("TFA_PreInitAttachments", "MRP.Weapons.Strip", function(wep)
	if not IsValid(wep) then return end

	if MRP_Weapons.On("KillClientPersist") then
		 
		 
		 
		wep.SaveAttachments = noop
		wep.RestoreAttachments = noop
	end

	if not MRP_Weapons.On("StripDefaults") then return end
	if not istable(wep.Attachments) then return end

	for cat, data in pairs(wep.Attachments) do
		if cat ~= "BaseClass" and istable(data) then
			data.sel = nil       
			data.default = nil   
		end
	end
end)

 
 
 
 
 
 
 
 

hook.Add("TFA_PreCanAttach", "MRP.Weapons.Gate", function(wep, att)
	if not MRP_Weapons.On("Gate") then return end
	if not IsValid(wep) then return end

	if MRP_Weapons.Allows(wep, att) then return end

	return false
end)

 
 
 
hook.Add("TFA_PreCanDetach", "MRP.Weapons.Gate", function(wep, att)
	if not MRP_Weapons.On("Gate") then return end
	if not IsValid(wep) then return end

	if MRP_Weapons.Allows(wep, att) then return end

	return true
end)

 
 
 















hook.Add("TFA_InspectVGUI_AttachmentsStart", "MRP.Weapons.HideMenu", function()
	if MRP_Weapons.On("HideTFAMenu") then return false end
end)

