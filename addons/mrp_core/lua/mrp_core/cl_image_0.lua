-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/cl_image.lua



















local DIR = "mrp_core/img"
local MAX_BYTES = 4 * 1024 * 1024    
local MAX_URL = 512
local PARALLEL = 3                   
local RETRY = 2

file.CreateDir("mrp_core")
file.CreateDir(DIR)

local entries = {}    
local queue = {}
local active = 0

MRP.Img = MRP.Img or {}

 
 
 

 
 
 
local function allowedHosts()
	return MRP.ImgHosts and MRP.ImgHosts() or {}
end

 
 
 
 
 
local function validURL(url)
	if not isstring(url) then return false end
	if #url < 12 or #url > MAX_URL then return false end
	if not string.match(url, "^https?://[%w%-%.]+%.%w") then return false end

	local list = allowedHosts()

	return #list > 0 and MRP.ValidURL(url, MAX_URL, list)
end

MRP.Img.IsValidURL = validURL

 
 
 
 
 
local function extensionOf(body)
	local head = string.sub(body, 1, 4)

	if head == "\137PNG" then return "png" end
	if string.sub(body, 1, 3) == "\255\216\255" then return "jpg" end
	if head == "GIF8" then return "png" end

	return nil
end

 
local function pathOf(url, ext)
	return ("%s/%s_%d.%s"):format(DIR, util.CRC(url), #url, ext)
end

 
 
 

local function materialOf(path)
	 
	 
	 
	local mat = Material("data/" .. path, "noclamp smooth")

	if not mat or mat:IsError() then return nil end

	return mat
end

local pump

local function finish(entry, state)
	entry.state = state
	active = active - 1

	if entry.callbacks then
		for _, cb in ipairs(entry.callbacks) do cb(entry.mat, state) end

		entry.callbacks = nil
	end

	pump()
end

local function download(url)
	local entry = entries[url]

	active = active + 1
	entry.state = "loading"

	http.Fetch(url, function(body, size, _, code)
		if not entries[url] then return end

		if code and code >= 400 then return finish(entry, "error") end
		if not body or size <= 0 or size > MAX_BYTES then return finish(entry, "error") end

		local ext = extensionOf(body)
		if not ext then return finish(entry, "error") end

		local path = pathOf(url, ext)

		file.Write(path, body)

		local mat = materialOf(path)

		if not mat then
			file.Delete(path)
			return finish(entry, "error")
		end

		entry.mat = mat
		entry.path = path

		finish(entry, "ok")
	end, function()
		 
		if not entries[url] then return end

		entry.tries = (entry.tries or 0) + 1

		if entry.tries <= RETRY then
			active = active - 1
			entry.state = "queued"
			queue[#queue + 1] = url

			return pump()
		end

		finish(entry, "error")
	end)
end

pump = function()
	while active < PARALLEL and #queue > 0 do
		download(table.remove(queue, 1))
	end
end

 
 
 
function MRP.Image(url, onLoad)
	if not validURL(url) then return nil end

	local entry = entries[url]

	if entry then
		if entry.state == "ok" then
			if onLoad then onLoad(entry.mat, "ok") end

			return entry.mat
		end

		if onLoad and entry.state ~= "error" then
			entry.callbacks = entry.callbacks or {}
			entry.callbacks[#entry.callbacks + 1] = onLoad
		end

		return nil
	end

	entry = { state = "queued", tries = 0 }
	entries[url] = entry

	if onLoad then entry.callbacks = { onLoad } end

	 
	for _, ext in ipairs({ "png", "jpg" }) do
		local path = pathOf(url, ext)

		if file.Exists(path, "DATA") then
			local mat = materialOf(path)

			if mat then
				entry.mat = mat
				entry.path = path
				entry.state = "ok"

				if onLoad then onLoad(mat, "ok") end

				return mat
			end

			file.Delete(path)
		end
	end

	queue[#queue + 1] = url
	pump()

	return nil
end

 
 
 
function MRP.ImageState(url)
	local entry = entries[url]

	return entry and entry.state or nil
end

 
function MRP.ImagePreload(urls)
	for _, url in ipairs(urls or {}) do MRP.Image(url) end
end

 
 
 

concommand.Add("mrp_img_purge", function()
	local removed = 0

	for _, name in ipairs(select(1, file.Find(DIR .. "/*", "DATA"))) do
		file.Delete(DIR .. "/" .. name)
		removed = removed + 1
	end

	entries = {}
	queue = {}
	active = 0

	MsgC(MRP.Brand.Deep, "[mrp_core] ", color_white,
		removed .. " image(s) en cache supprimee(s). Elles seront retelechargees.\n")
end, nil, "Vide le cache local des images distantes")

concommand.Add("mrp_img_list", function()
	local n = 0

	for url, entry in pairs(entries) do
		n = n + 1
		MsgC(MRP.Brand.Sky, ("  [%s] "):format(entry.state), color_white, url .. "\n")
	end

	MsgC(MRP.Brand.Deep, "[mrp_core] ", color_white, n .. " image(s) suivie(s)\n")
end, nil, "Liste les images distantes connues du client")

