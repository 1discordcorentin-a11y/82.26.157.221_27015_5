-- oink.industries
-- lua source: addons/mrp_f4/lua/mrp_f4/cl_favorites.lua









MRP_F4 = MRP_F4 or {}
MRP_F4.Favorites = MRP_F4.Favorites or {}

local DIR = "mrp_f4"

file.CreateDir(DIR)

 
local function fileName()
	local ip = game.GetIPAddress() or "local"

	return DIR .. "/" .. string.Explode(":", ip:gsub("[%.:]", "_"))[1] .. ".json"
end

local function save()
	file.Write(fileName(), util.TableToJSON(MRP_F4.Favorites))
end

local function load()
	local content = file.Read(fileName(), "DATA")
	if not content then return end

	local ok, data = pcall(util.JSONToTable, content)

	if ok and istable(data) then
		MRP_F4.Favorites = data
	else
		MRP_F4.Favorites = {}
	end
end

hook.Add("InitPostEntity", "MRP_F4.LoadFavorites", load)

 
 
if LocalPlayer and IsValid(LocalPlayer()) then load() end

 
 
 
function MRP_F4.SetFavorite(id, state)
	if not id then return end

	MRP_F4.Favorites[id] = state or nil
	save()
end

function MRP_F4.IsFavorite(id)
	return id ~= nil and MRP_F4.Favorites[id] == true
end

function MRP_F4.ToggleFavorite(id)
	MRP_F4.SetFavorite(id, not MRP_F4.IsFavorite(id))

	return MRP_F4.IsFavorite(id)
end

