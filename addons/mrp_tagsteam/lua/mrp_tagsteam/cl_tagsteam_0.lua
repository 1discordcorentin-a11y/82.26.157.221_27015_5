-- oink.industries
-- lua source: addons/mrp_tagsteam/lua/mrp_tagsteam/cl_tagsteam.lua





local T = MRP_TagSteam

hook.Add("MRP.PlayerTags", "MRP_TagSteam.Badge", function(ply, add)
	if not T.Enabled() or MRP.Settings.Get(T.ID, "badge") == false then return end

	local porte, tag = T.Porte(ply)
	if porte then add(tag, "info", "heart", "porte le tag du serveur dans son pseudo Steam") end
end)

