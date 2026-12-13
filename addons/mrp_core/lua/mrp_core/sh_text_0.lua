-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/sh_text.lua










 
 
 
 
 
 
 
 
 
 
do
	local find, sub, byte = string.find, string.sub, string.byte

	MRP.TrimOrig = MRP.TrimOrig or string.Trim
	MRP.TrimRightOrig = MRP.TrimRightOrig or string.TrimRight

	local trimOrig, trimRightOrig = MRP.TrimOrig, MRP.TrimRightOrig

	 
	 
	local function lastNonSpace(s, from, to)
		local b = to

		while b >= from do
			local c = byte(s, b)
			if c ~= 32 and (c < 9 or c > 13) then break end
			b = b - 1
		end

		return b
	end

	function string.Trim(s, char)
		if char ~= nil or type(s) ~= "string" then return trimOrig(s, char) end

		local a = find(s, "%S")
		if not a then return "" end

		return sub(s, a, lastNonSpace(s, a, #s))
	end

	function string.TrimRight(s, char)
		if char ~= nil or type(s) ~= "string" then return trimRightOrig(s, char) end

		return sub(s, 1, lastNonSpace(s, 1, #s))
	end
end

 
 
 
 
 
function MRP.Cut(text, maxChars)
	text = tostring(text or "")
	maxChars = math.max(0, math.floor(tonumber(maxChars) or 0))

	local length = utf8.len(text)

	if length and length <= maxChars then return text end

	 
	 
	 
	local cut = utf8.sub(text, 1, maxChars)

	if cut and cut ~= "" then return cut end

	 
	 
	cut = string.sub(text, 1, maxChars * 4)

	while #cut > 0 and bit.band(string.byte(cut, #cut), 0xC0) == 0x80 do
		cut = string.sub(cut, 1, #cut - 1)
	end

	return cut
end

 
function MRP.Length(text)
	text = tostring(text or "")

	return utf8.len(text) or #text
end

 
 
 
 
function MRP.Clean(text, maxChars)
	text = tostring(text or "")
	text = string.gsub(text, "\r\n", "\n")
	text = string.gsub(text, "[%z\1-\9\11-\31\127]", "")

	return MRP.Cut(text, maxChars or 200)
end

 
 
 
function MRP.CleanLine(text, maxChars)
	 
	 
	 
	text = (string.gsub(MRP.Clean(text, (maxChars or 200) + 32), "[\n\t]", " "))
	text = string.Trim((string.gsub(text, "%s%s+", " ")))

	return MRP.Cut(text, maxChars or 200)
end












 
 
 
 
 
function MRP.CleanModel(raw, max, libre)
	if not isstring(raw) then return nil end

	local v = string.lower(string.Trim(raw))
	v = (string.gsub(v, "\\", "/"))

	if v == "" or #v > (max or 128) then return nil end
	if string.find(v, "..", 1, true) then return nil end

	if libre then
		if not string.match(v, "^[%w_%-/%.]+%.mdl$") then return nil end
	elseif not string.match(v, "^models/[%w_%-/%.]+%.mdl$") then
		return nil
	end

	return v
end

 
 
 
function MRP.CleanClass(raw, max)
	if not isstring(raw) then return nil end

	local v = string.lower(string.Trim(string.sub(raw, 1, max or 64)))

	if v == "" or not string.match(v, "^[%w_]+$") then return nil end

	return v
end

 
 
 
 
 
function MRP.CleanID(raw, opts)
	if not isstring(raw) then return nil end

	opts = opts or {}

	local v = string.lower(string.Trim(raw))
	local motif = opts.tiret and "^[a-z0-9_%-]+$" or "^[a-z0-9_]+$"

	if #v < (opts.min or 1) or #v > (opts.max or 32) then return nil end
	if not string.match(v, motif) then return nil end
	if opts.lettre and not string.match(v, "^[a-z]") then return nil end

	return v
end

 
 
 
function MRP.Slug(text, max)
	local v = string.gsub(MRP.Fold(text), "[^a-z0-9]+", "_")
	v = string.gsub(v, "^_+", "")
	v = string.gsub(v, "_+$", "")

	return string.sub(v, 1, max or 32)
end

 
 
 
function MRP.CleanNumber(v, min, max, fallback, decimales)
	v = tonumber(v)

	if not v or v ~= v or v == math.huge or v == -math.huge then
		if fallback ~= nil then return fallback end
		return min
	end

	if decimales then v = math.Round(v, decimales) end
	if min then v = math.max(v, min) end
	if max then v = math.min(v, max) end

	return v
end

 
function MRP.CleanInt(v, min, max, fallback)
	v = tonumber(v)

	if not v or v ~= v or v == math.huge or v == -math.huge then
		if fallback ~= nil then return fallback end
		return min
	end

	return MRP.CleanNumber(math.floor(v), min, max, fallback)
end

 
 
 
function MRP.CleanJobs(raw, max)
	local parts = {}

	if isstring(raw) then
		for part in string.gmatch(raw, "[^,;]+") do parts[#parts + 1] = part end
	elseif istable(raw) then
		for _, x in ipairs(raw) do parts[#parts + 1] = x end
	end

	local out, seen = {}, {}

	for _, x in ipairs(parts) do
		if #out >= (max or 64) then break end

		if isstring(x) then
			local cmd = string.lower(string.Trim(string.sub(x, 1, 64)))

			if cmd ~= "" and string.match(cmd, "^[%w_%-]+$") and not seen[cmd] then
				seen[cmd] = true
				out[#out + 1] = cmd
			end
		end
	end

	return out
end

 
 
 
 
 
function MRP.ValidURL(url, maxLength, domains)
	if url == nil or url == "" then return true end
	if not isstring(url) then return false end
	if #url > (maxLength or 250) then return false end

	 
	 
	 
	 
	local authority = string.match(url, "^https?://([^/?#]+)")
	local host, port = string.match(authority or "", "^([%w%-%._]+)(.*)$")

	if not host or (port ~= "" and not string.match(port, "^:%d+$")) then return false end
	if not domains or #domains == 0 then return true end

	host = string.lower(host)

	for _, domain in ipairs(domains) do
		domain = string.lower(domain)

		if host == domain or string.EndsWith(host, "." .. domain) then return true end
	end

	return false
end

 
 
 
 
local FOLD = {
	["à"] = "a", ["â"] = "a", ["ä"] = "a", ["á"] = "a", ["ã"] = "a", ["å"] = "a",
	["ç"] = "c",
	["è"] = "e", ["é"] = "e", ["ê"] = "e", ["ë"] = "e",
	["ì"] = "i", ["í"] = "i", ["î"] = "i", ["ï"] = "i",
	["ñ"] = "n",
	["ò"] = "o", ["ó"] = "o", ["ô"] = "o", ["ö"] = "o", ["õ"] = "o",
	["ù"] = "u", ["ú"] = "u", ["û"] = "u", ["ü"] = "u",
	["ý"] = "y", ["ÿ"] = "y",
	["œ"] = "oe", ["æ"] = "ae", ["ß"] = "ss",

	 
	 
	["À"] = "a", ["Â"] = "a", ["Ä"] = "a", ["Á"] = "a", ["Ã"] = "a", ["Å"] = "a",
	["Ç"] = "c",
	["È"] = "e", ["É"] = "e", ["Ê"] = "e", ["Ë"] = "e",
	["Ì"] = "i", ["Í"] = "i", ["Î"] = "i", ["Ï"] = "i",
	["Ñ"] = "n",
	["Ò"] = "o", ["Ó"] = "o", ["Ô"] = "o", ["Ö"] = "o", ["Õ"] = "o",
	["Ù"] = "u", ["Ú"] = "u", ["Û"] = "u", ["Ü"] = "u",
	["Ý"] = "y", ["Ÿ"] = "y",
	["Œ"] = "oe", ["Æ"] = "ae",
}

function MRP.Fold(text)
	text = string.lower(tostring(text or ""))

	 
	 
	for accented, plain in pairs(FOLD) do
		text = string.gsub(text, accented, plain)
	end

	text = string.gsub(text, "%s+", " ")

	return string.Trim(text)
end

 
 
 
 
 
 
 
 
function MRP.FindPlayer(query, humansOnly)
	query = string.Trim(tostring(query or ""))

	if query == "" then return nil, "Précisez un joueur." end

	local userid = string.match(query, "^#(%d+)$")

	if userid then
		local ply = Player(tonumber(userid))

		if IsValid(ply) and not (humansOnly and ply:IsBot()) then return ply end

		return nil, "Aucun joueur ne correspond."
	end

	local steamid, folded = string.upper(query), MRP.Fold(query)
	local exact, partial = {}, {}

	for _, ply in player.Iterator() do
		local bot = ply:IsBot()

		if not (humansOnly and bot) then
			if not bot and (ply:SteamID() == steamid or ply:SteamID64() == query) then return ply end

			local name = MRP.Fold(ply:Nick())

			if name == folded then
				exact[#exact + 1] = ply
			elseif string.find(name, folded, 1, true) then
				partial[#partial + 1] = ply
			end
		end
	end

	local found = #exact > 0 and exact or partial

	if #found == 1 then return found[1] end
	if #found > 1 then return nil, ("%d joueurs correspondent, précisez le nom ou donnez le SteamID."):format(#found) end

	return nil, "Aucun joueur ne correspond."
end

