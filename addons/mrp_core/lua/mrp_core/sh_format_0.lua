-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/sh_format.lua









local floor, max = math.floor, math.max

 
 
function MRP.Number(n)
	local s = tostring(floor(math.abs(n)))
	local out = ""

	while #s > 3 do
		out = " " .. s:sub(-3) .. out
		s = s:sub(1, -4)
	end

	return (n < 0 and "-" or "") .. s .. out
end

 
 
 
function MRP.Money(n)
	if DarkRP and DarkRP.formatMoney then
		return DarkRP.formatMoney(n)
	end

	return MRP.Number(n) .. " EUR"
end

 
 
function MRP.Compact(n)
	local abs = math.abs(n)

	if abs >= 1e9 then return (("%.1f Md"):format(n / 1e9):gsub("%.", ",")) end
	if abs >= 1e6 then return (("%.1f M"):format(n / 1e6):gsub("%.", ",")) end
	if abs >= 1e4 then return (("%.1f k"):format(n / 1e3):gsub("%.", ",")) end

	return MRP.Number(n)
end

 
 
 
function MRP.FormatDuration(seconds)
	seconds = floor(seconds)

	if seconds < 60 then return seconds .. " s" end

	if seconds < 3600 then
		local m, s = floor(seconds / 60), seconds % 60
		return s > 0 and ("%d min %02d"):format(m, s) or (m .. " min")
	end

	local h, m = floor(seconds / 3600), floor(seconds % 3600 / 60)

	return ("%d h %02d"):format(h, m)
end

 
function MRP.Clock(seconds)
	seconds = max(0, floor(seconds))
	return ("%02d:%02d"):format(floor(seconds / 60), seconds % 60)
end
















 
function MRP.VraiNom(ply)
	if not IsValid(ply) then return "?" end
	if not ply:IsPlayer() then return tostring(ply) end

	if CLIENT then
		local nom = hook.Run("MRP.VraiNom", ply)

		if isstring(nom) and nom ~= "" then return nom end
	end

	return ply:Nick()
end

 
function MRP.NomStaff(ply)
	local nom = MRP.VraiNom(ply)

	if not IsValid(ply) or not ply:IsPlayer() then return nom end

	local steam = ply.SteamName and ply:SteamName() or ""

	if steam ~= "" and steam ~= nom then return ("%s (%s)"):format(nom, steam) end

	return nom
end

