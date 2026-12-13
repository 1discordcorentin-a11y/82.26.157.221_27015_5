-- oink.industries
-- lua source: addons/mrp_gang/lua/mrp_gang/sh_rules.lua












local Limits = MRP_Gang.Limits









function MRP_Gang.CheckName(name)
	name = MRP.CleanLine(name, Limits.NameMax)

	local length = MRP.Length(name)

	if length < Limits.NameMin then
		return nil, ("Le nom fait au moins %d caractères."):format(Limits.NameMin)
	end

	if length > Limits.NameMax then
		return nil, ("Le nom ne dépasse pas %d caractères."):format(Limits.NameMax)
	end

	 
	 
	 
	 
	 
	 
	if string.find(name, "[<>\"\\{}%[%]|`^~@#$%%]") then
		return nil, "Le nom contient un caractère interdit."
	end

	 
	if not string.find(name, "[%w\128-\255]") then
		return nil, "Le nom doit contenir des lettres."
	end

	return name
end










function MRP_Gang.CheckTag(tag)
	tag = string.upper(string.Trim(MRP.CleanLine(tag, Limits.TagMax + 4)))
	tag = string.gsub(tag, "%s", "")

	local length = MRP.Length(tag)

	if length < Limits.TagMin or length > Limits.TagMax then
		return nil, ("Le tag fait de %d à %d caractères.")
			:format(Limits.TagMin, Limits.TagMax)
	end

	if string.find(tag, "[^%u%d]") then
		return nil, "Le tag n'accepte que des lettres sans accent et des chiffres."
	end

	return tag
end

 
function MRP_Gang.CheckMotto(motto)
	return MRP.CleanLine(motto, Limits.MottoMax)
end

 
function MRP_Gang.CheckDesc(desc)
	return MRP.Clean(desc, Limits.DescMax)
end

 
function MRP_Gang.CheckRankName(name)
	name = MRP.CleanLine(name, Limits.RankMax)

	local length = MRP.Length(name)

	if length < Limits.RankMin then
		return nil, ("Un rang fait au moins %d caractères."):format(Limits.RankMin)
	end

	if not string.find(name, "[%w\128-\255]") then
		return nil, "Le rang doit contenir des lettres."
	end

	return name
end

 
function MRP_Gang.CheckEmblem(url)
	url = string.Trim(MRP.CleanLine(url, Limits.URLMax))

	if url == "" then return "" end

	if not MRP.ValidURL(url, Limits.URLMax) then
		return nil, "L'emblème doit être une adresse http(s) vers une image."
	end

	return url
end

 
function MRP_Gang.CheckMotive(text)
	return MRP.Clean(text, Limits.MotiveMax)
end

