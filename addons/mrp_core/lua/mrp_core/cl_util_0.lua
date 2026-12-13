-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/cl_util.lua








local Clamp, floor, min, max = math.Clamp, math.floor, math.min, math.max

 
 
 

local alphaCache = {}

 
 
 
 
function MRP.Alpha(col, a)
	a = floor(a)

	local key = col.r + col.g * 256 + col.b * 65536 + a * 16777216
	local c = alphaCache[key]

	if not c then
		c = Color(col.r, col.g, col.b, a)
		alphaCache[key] = c
	end

	return c
end

 
function MRP.Fade(col, frac)
	return MRP.Alpha(col, col.a * Clamp(frac, 0, 1))
end

local mixCache = {}

 
 
 
 
 
 
 
 
 
 
function MRP.Mix(a, b, t)
	t = Clamp(t, 0, 1)

	local step = floor(t * 100 + 0.5)

	local ka = a.r + a.g * 256 + a.b * 65536 + a.a * 16777216
	local byA = mixCache[ka]
	if not byA then byA = {} mixCache[ka] = byA end

	local kb = b.r + b.g * 256 + b.b * 65536 + b.a * 16777216
	local byB = byA[kb]
	if not byB then byB = {} byA[kb] = byB end

	local c = byB[step]
	if c then return c end

	local f = step / 100

	c = Color(
		a.r + (b.r - a.r) * f,
		a.g + (b.g - a.g) * f,
		a.b + (b.b - a.b) * f,
		a.a + (b.a - a.a) * f
	)
	byB[step] = c

	return c
end

 
function MRP.Lighten(col, amount)
	return MRP.Mix(col, MRP.Color.White, amount)
end

 
function MRP.Darken(col, amount)
	return MRP.Mix(col, MRP.Color.Black, amount)
end

 
function MRP.Luminance(col)
	return (0.2126 * col.r + 0.7152 * col.g + 0.0722 * col.b) / 255
end

 
 
 
function MRP.OnColor(background)
	return MRP.Luminance(background) > 0.6 and MRP.Color.TextInverse or MRP.Color.Text
end

 
function MRP.Hex(hex, alpha)
	hex = hex:gsub("#", "")

	return Color(
		tonumber(hex:sub(1, 2), 16) or 0,
		tonumber(hex:sub(3, 4), 16) or 0,
		tonumber(hex:sub(5, 6), 16) or 0,
		alpha or 255
	)
end

 
function MRP.ToHex(col)
	return ("#%02X%02X%02X"):format(col.r, col.g, col.b)
end

 
 
 
 
 
function MRP.GradColor(grad, t)
	t = Clamp(t, 0, 1)

	local n = #grad
	if n == 0 then return MRP.Color.Primary end
	if n == 1 then return grad[1].col end

	for i = 1, n - 1 do
		local a, b = grad[i], grad[i + 1]

		if t <= b.pos then
			local span = b.pos - a.pos
			return MRP.Mix(a.col, b.col, span > 0 and (t - a.pos) / span or 0)
		end
	end

	return grad[n].col
end

 
 
 

 
 
 
 
local keyFind = string.find

local function keyFill(text)
	if isstring(text) and keyFind(text, "{touche:", 1, true) and MRP.Keys and MRP.Keys.Fill then
		return MRP.Keys.Fill(text)
	end

	return text
end

function MRP.TextWidth(text, font)
	text = keyFill(text)
	surface.SetFont(font)
	local w = surface.GetTextSize(text)
	return w
end

 
function MRP.TextSize(text, font)
	surface.SetFont(font)
	return surface.GetTextSize(text)
end

local ELLIPSIS = "..."

 
 
 
 
 










local function alignCut(text, i)
	while i > 0 do
		local b = text:byte(i + 1)

		if b == nil or b < 128 or b >= 192 then return i end

		i = i - 1
	end

	return 0
end








local truncCache, truncCount = {}, 0
local TRUNC_MAX = 4000

local function truncate(text, font, maxWidth)
	surface.SetFont(font)

	local full = surface.GetTextSize(text)
	if full <= maxWidth then return text end

	local ellipsisW = surface.GetTextSize(ELLIPSIS)
	local budget = maxWidth - ellipsisW

	if budget <= 0 then return ELLIPSIS end

	local lo, hi = 0, #text

	while lo < hi do
		local mid = floor((lo + hi + 1) / 2)

		if surface.GetTextSize(text:sub(1, mid)) <= budget then
			lo = mid
		else
			hi = mid - 1
		end
	end

	return text:sub(1, alignCut(text, lo)) .. ELLIPSIS
end

 
 
function MRP.Truncate(text, font, maxWidth)
	text = keyFill(text)

	if not isstring(text) or not font or not maxWidth then return truncate(text, font, maxWidth) end

	local byFont = truncCache[font]
	if not byFont then byFont = {} truncCache[font] = byFont end

	local byWidth = byFont[maxWidth]
	if not byWidth then byWidth = {} byFont[maxWidth] = byWidth end

	local done = byWidth[text]

	if done then
		 
		 
		surface.SetFont(font)
		return done
	end

	done = truncate(text, font, maxWidth)

	if truncCount >= TRUNC_MAX then
		truncCache, truncCount = {}, 0
		byFont = {} truncCache[font] = byFont
		byWidth = {} byFont[maxWidth] = byWidth
	end

	byWidth[text] = done
	truncCount = truncCount + 1

	return done
end

 
 
local function wrapParagraph(lines, text, maxWidth)
	local line = ""

	for _, word in ipairs(string.Explode(" ", text)) do
		local candidate = line == "" and word or (line .. " " .. word)

		if surface.GetTextSize(candidate) <= maxWidth then
			line = candidate
		else
			if line ~= "" then lines[#lines + 1] = line end

			 
			 
			while surface.GetTextSize(word) > maxWidth and #word > 1 do
				local cut = #word

				while cut > 1 and surface.GetTextSize(word:sub(1, cut)) > maxWidth do
					cut = cut - 1
				end

				cut = alignCut(word, cut)

				 
				 
				if cut < 1 then
					local b = word:byte(1)
					cut = b >= 240 and 4 or b >= 224 and 3 or b >= 192 and 2 or 1
				end

				lines[#lines + 1] = word:sub(1, cut)
				word = word:sub(cut + 1)
			end

			line = word
		end
	end

	 
	if line ~= "" or #text == 0 then lines[#lines + 1] = line end
end












local wrapCache, wrapCount = {}, 0
local WRAP_MAX = 4000

local function copyLines(src)
	local out = {}
	for i = 1, #src do out[i] = src[i] end
	return out
end

 
 
 
 
 
function MRP.WrapText(text, font, maxWidth)
	text = keyFill(text)
	 
	 
	 
	if not maxWidth or maxWidth <= 0 then
		return string.Explode("\n", (tostring(text):gsub("\r", "")))
	end

	 
	if text == "" then return {} end

	local str = tostring(text)
	local fkey = font or ""

	local byFont = wrapCache[fkey]
	if not byFont then byFont = {} wrapCache[fkey] = byFont end

	local byWidth = byFont[maxWidth]
	if not byWidth then byWidth = {} byFont[maxWidth] = byWidth end

	local cached = byWidth[str]
	if cached then return copyLines(cached) end

	surface.SetFont(font)

	local lines = {}

	for _, paragraph in ipairs(string.Explode("\n", (str:gsub("\r", "")))) do
		wrapParagraph(lines, paragraph, maxWidth)
	end

	if wrapCount >= WRAP_MAX then
		wrapCache, wrapCount = {}, 0
		byFont = {} wrapCache[fkey] = byFont
		byWidth = {} byFont[maxWidth] = byWidth
	end

	byWidth[str] = lines
	wrapCount = wrapCount + 1

	return copyLines(lines)
end

 
 
 
 
 
function MRP.WrapLines(text, font, maxWidth)
	local filled = keyFill(text)

	if maxWidth and maxWidth > 0 and filled ~= "" then
		local byFont = wrapCache[font or ""]
		local byWidth = byFont and byFont[maxWidth]
		local cached = byWidth and byWidth[tostring(filled)]

		if cached then return cached end
	end

	 
	return MRP.WrapText(text, font, maxWidth)
end













local UPPER = {}

do
	for b = 0xA0, 0xBE do
		 
		if b ~= 0xB7 then
			UPPER[string.char(0xC3, b)] = string.char(0xC3, b - 0x20)
		end
	end

	 
	UPPER[string.char(0xC3, 0xBF)] = string.char(0xC5, 0xB8)
	UPPER[string.char(0xC5, 0x93)] = string.char(0xC5, 0x92)
end









function MRP.Chars(text)
	local out = {}

	for char in tostring(text or ""):gmatch("[%z\1-\127\194-\244][\128-\191]*") do
		out[#out + 1] = char
	end

	return out
end

 
 
local upperCache, upperCount = {}, 0
local UPPER_MAX = 2000

 
function MRP.Upper(text)
	text = tostring(keyFill(text) or "")

	local done = upperCache[text]
	if done then return done end

	 
	 
	 
	done = text:gsub("[\194-\244][\128-\191]*", UPPER)
	done = done:gsub("[a-z]", string.upper)

	if upperCount >= UPPER_MAX then upperCache, upperCount = {}, 0 end

	upperCache[text] = done
	upperCount = upperCount + 1

	return done
end

 
 
 
 
 
 

 
 
 

 
function MRP.LerpClamped(t, a, b)
	return a + (b - a) * Clamp(t, 0, 1)
end

 
function MRP.Remap(value, inMin, inMax, outMin, outMax)
	if inMax == inMin then return outMin end
	return Clamp((value - inMin) / (inMax - inMin), 0, 1) * (outMax - outMin) + outMin
end

 
function MRP.JobColor(ply)
	if not IsValid(ply) then return MRP.Color.Primary end

	 
	 
	 
	local info = team.GetAllTeams()[ply:Team()]

	return info and info.Color or MRP.Color.Primary
end

 
 
local function clearCaches()
	alphaCache = {}
	mixCache = {}
	wrapCache, wrapCount = {}, 0
	truncCache, truncCount = {}, 0
end

hook.Add("MRP.ScreenChanged", "MRP.UtilCaches", clearCaches)








if not MRP.EntsRegistry then
	function MRP.EntsOfClass(class) return ents.FindByClass(class) end
	function MRP.EachOfClass(class) return ipairs(ents.FindByClass(class)) end
	function MRP.CountOfClass(class) return #ents.FindByClass(class) end

	 
	function MRP.EachWith(field)
		local it, list, i = ents.Iterator()

		return function()
			local ent

			repeat
				i, ent = it(list, i)
			until ent == nil or (ent[field] and IsValid(ent))

			if ent ~= nil then return i, ent end
		end
	end

end

 
 
 






















local streamerVar = CreateClientConVar("mrp_streamer", "0", true, false,
	"Mode streamer : cache a l'ecran ce que les spectateurs d'un live ne doivent pas lire (1 = actif).", 0, 1)

 
function MRP.Streamer()
	return streamerVar:GetBool()
end

function MRP.SetStreamer(on)
	RunConsoleCommand("mrp_streamer", on and "1" or "0")
end

function MRP.ToggleStreamer()
	MRP.SetStreamer(not MRP.Streamer())
end

 
 
function MRP.StreamerHide(text)
	if not MRP.Streamer() then return text end

	return "••••"
end

 
 
 
function MRP.PeutPayer(ply, montant)
	montant = tonumber(montant)
	if not montant or montant ~= montant or montant == math.huge or montant < 0 then return false end
	montant = math.floor(montant)
	if montant == 0 then return true end

	ply = IsValid(ply) and ply or LocalPlayer()
	if not IsValid(ply) then return false end

	local cash = ply.getDarkRPVar and tonumber(ply:getDarkRPVar("money")) or 0
	local bank = (ply == LocalPlayer() and istable(MRP_Bank)) and tonumber(MRP_Bank.MyBalance) or 0

	return math.max(0, cash) + math.max(0, bank) >= montant
end















local secondViewFrame = -1

 
function MRP.SecondViewFree() return secondViewFrame ~= FrameNumber() end

 
function MRP.SecondViewTake() secondViewFrame = FrameNumber() end

 
 
 
 
function MRP.VisibleRect(panel)
	local x, y = panel:LocalToScreen(0, 0)
	local x2, y2 = x + panel:GetWide(), y + panel:GetTall()
	local parent = panel:GetParent()

	while IsValid(parent) do
		local px, py = parent:LocalToScreen(0, 0)

		x, y = math.max(x, px), math.max(y, py)
		x2, y2 = math.min(x2, px + parent:GetWide()), math.min(y2, py + parent:GetTall())

		parent = parent:GetParent()
	end

	return x, y, x2, y2
end







MRP.UI = MRP.UI or {}

 
function MRP.UI.Placeholder(parent, icon, title, text)
	local slot = parent:Add("MRPPlaceholder")
	slot:SetIcon(icon)
	slot:SetTitle(title)
	slot:SetText(text)

	return slot
end

 
 
function MRP.UI.Note(parent, text, role, color)
	local l = parent:Add("MRPLabel")
	l:SetRole(role or "Small")
	l:SetColor(color or MRP.Color.TextMuted)
	l:SetWrap(true)
	l:SetAutoHeight(true)
	l:SetText(text)

	return l
end

