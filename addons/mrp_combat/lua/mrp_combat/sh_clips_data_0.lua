-- oink.industries
-- lua source: addons/mrp_combat/lua/mrp_combat/sh_clips_data.lua







MRP_Combat = MRP_Combat or {}
MRP_Combat.ClipFiles = {
	"sh_clips_01.lua",
	"sh_clips_02.lua",
	"sh_clips_03.lua",
	"sh_clips_04.lua",
	"sh_clips_05.lua",
}

 
if SERVER then
	MRP_Combat.ClipData = {}
	for _, f in ipairs(MRP_Combat.ClipFiles) do
		include("mrp_combat/clips/" .. f)
	end
end

if MRP_Combat.LoadClips then MRP_Combat.LoadClips() end

