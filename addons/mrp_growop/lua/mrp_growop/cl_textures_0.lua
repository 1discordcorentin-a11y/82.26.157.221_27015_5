-- oink.industries
-- lua source: addons/mrp_growop/lua/mrp_growop/cl_textures.lua
















MRP_GROWOP = MRP_GROWOP or {}

local PREFIXE = "mrp_"
local cache = {}

 
function MRP_GROWOP.ImageLocale(id)
	if not isstring(id) or string.sub(id, 1, #PREFIXE) ~= PREFIXE then return nil end

	 
	 
	if not cache[id] then
		local m = Material("modernlyrp/growop/" .. string.sub(id, #PREFIXE + 1) .. ".png", "smooth noclamp")
		if m and not m:IsError() then cache[id] = m end
	end

	return cache[id]
end

local function reconstruirePots()
	if not zgo2 or not zgo2.Pot or not isfunction(zgo2.Pot.RebuildMaterial) then return end
	for _, v in pairs(zgo2.config.Pots or {}) do
		pcall(zgo2.Pot.RebuildMaterial, v)
	end
end

function MRP_GROWOP.PoserTextures()
	if not zclib or not zclib.Imgur or not isfunction(zclib.Imgur.GetMaterial) then return false end

	if not zclib.Imgur.MRPOrigine then
		local origine = zclib.Imgur.GetMaterial
		zclib.Imgur.MRPOrigine = origine

		zclib.Imgur.GetMaterial = function(id, callback, ...)
			if isstring(id) and string.sub(id, 1, #PREFIXE) == PREFIXE then
				 
				callback(MRP_GROWOP.ImageLocale(id) or false)
				return
			end
			return origine(id, callback, ...)
		end

		 
		 
		reconstruirePots()
	end

	return true
end

