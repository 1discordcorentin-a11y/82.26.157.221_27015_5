-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/cl_repli.lua
























MRP.ModelRepli = MRP.ModelRepli or {}
local M = MRP.ModelRepli

M.Male   = "models/player/group01/male_07.mdl"
M.Female = "models/player/group01/female_02.mdl"

local known = {}

 
function M.Has(mdl)
	if not mdl or mdl == "" then return true end

	local v = known[mdl]
	if v == nil then
		v = util.IsValidModel(mdl)
			and file.Exists(string.StripExtension(mdl) .. ".vvd", "GAME")
			or false
		known[mdl] = v
	end

	return v
end

local function isFemale(mdl)
	mdl = string.lower(mdl)
	return string.find(mdl, "femme", 1, true) ~= nil
		or string.find(mdl, "female", 1, true) ~= nil
end

local function check(ply)
	local mdl = ply:GetModel()
	if M.Has(mdl) then return end

	local repli = isFemale(mdl) and M.Female or M.Male
	ply.mrpRepliFrom = mdl
	ply:SetModel(repli)
end

hook.Remove("PrePlayerDraw", "MRP.ModelRepli")

timer.Create("MRP.ModelRepli", 0.5, 0, function()
	if MRP_Char and MRP_Char.ModelMissing then return end

	for _, ply in player.Iterator() do
		check(ply)
	end
end)

