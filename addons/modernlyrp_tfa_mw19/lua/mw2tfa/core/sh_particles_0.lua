-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/mw2tfa/core/sh_particles.lua
 
 

MW2TFA.ParticlesFolder = "mw2tfa/particles"

local function includeDir(dir)
	dir = dir .. "/"
	local files = file.Find(dir .. "*.lua", "LUA")

	for _, f in ipairs(files) do
		AddCSLuaFile(dir .. f)
		include(dir .. f)
	end
end

includeDir(MW2TFA.ParticlesFolder)

 
function MW2TFA.TranslateShellEffect(name)
	if not isstring(name) then return name end
	local suffix = string.match(name, "^mwb_shelleject(.*)$")
	if suffix then
		return "mw2tfa_shelleject" .. suffix
	end
	return name
end

