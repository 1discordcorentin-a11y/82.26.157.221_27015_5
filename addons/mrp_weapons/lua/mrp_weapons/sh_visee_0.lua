-- oink.industries
-- lua source: addons/mrp_weapons/lua/mrp_weapons/sh_visee.lua




















MRP_Weapons = MRP_Weapons or {}

local IMPOSE = {
	cl_tfa_ironsights_toggle     = 0,
	cl_tfa_ironsights_responsive = 0,
}
MRP_Weapons.ViseeImposee = IMPOSE

local PLAYER = FindMetaTable("Player")

 
MRP_Weapons._GetInfoNum = MRP_Weapons._GetInfoNum or PLAYER.GetInfoNum
local GetInfoNum = MRP_Weapons._GetInfoNum

function PLAYER:GetInfoNum(name, default)
	local v = IMPOSE[name]
	if v ~= nil then return v end
	return GetInfoNum(self, name, default)
end

if SERVER then return end

 
 
local function aligner(name)
	local cv = GetConVar(name)
	if cv and cv:GetInt() ~= IMPOSE[name] then
		RunConsoleCommand(name, tostring(IMPOSE[name]))
	end
end

for name in pairs(IMPOSE) do
	cvars.RemoveChangeCallback(name, "mrp_weapons_visee")
	cvars.AddChangeCallback(name, function() timer.Simple(0, function() aligner(name) end) end, "mrp_weapons_visee")
end

hook.Add("InitPostEntity", "mrp_weapons_visee", function()
	for name in pairs(IMPOSE) do aligner(name) end
end)
for name in pairs(IMPOSE) do aligner(name) end

