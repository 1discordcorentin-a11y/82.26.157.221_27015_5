-- oink.industries
-- lua source: addons/mrp_identite/lua/mrp_identite/sh_config.lua








local I = MRP_Identite

I.Class = "mrp_identite_carte"

 
 
I.Range = 150

 
I.CasierLignes = 3

 
 
 
 
function I.Serial(charId)
	local n = tonumber(util.CRC("mrp_identite:" .. tostring(charId))) % 1000000000
	local s = ("%09d"):format(n)

	return ("%s %s %s"):format(s:sub(1, 3), s:sub(4, 6), s:sub(7, 9))
end

