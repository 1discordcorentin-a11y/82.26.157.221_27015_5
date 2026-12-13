-- oink.industries
-- lua source: addons/mrp_quests/lua/mrp_quests/cl_gps.lua










MRP_Quests = MRP_Quests or {}

hook.Add("MRP_GPS.MapMarkers", "MRP_Quests.GPS", function(add)
	for _, kind in ipairs({ "story", "daily", "weekly" }) do
		for _, view in ipairs(MRP_Quests.List(kind, true)) do
			if MRP_Quests.IsPinned(view.def.id) then
				local obj = MRP_Quests.NextObjective(view)
				local pos = obj and MRP_Quests.WherePos(obj.where)

				if pos then
					add({
						pos = pos,
						label = MRP_Quests.Title(view.def),
						icon = "flag",
						col = MRP.Color.Accent,
						showLabel = true,
						ptypeLabel = "Quête",
					})
				end
			end
		end
	end
end)

