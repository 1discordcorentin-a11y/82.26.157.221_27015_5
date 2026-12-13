-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/cl_recall.lua





















MRP = MRP or {}
MRP.Recall = MRP.Recall or {}

local R = MRP.Recall

 
 
local PREFIX = "mrp.recall."

 
 
local MAX_LEN = 128

 
 
 
local function cookieName(key)
	if not isstring(key) or key == "" then return end

	 
	 
	key = key:lower():gsub("[^%w%.%-_]", "_")

	if key == "" then return end

	return PREFIX .. key
end

 
 
 
 
 
function R.Set(key, value)
	local name = cookieName(key)
	if not name then return end

	if value == nil or value == "" then
		cookie.Delete(name)
		return
	end

	if isbool(value) then value = value and "1" or "0" end

	value = tostring(value)

	if #value > MAX_LEN then value = value:sub(1, MAX_LEN) end

	cookie.Set(name, value)
end

 
 
function R.Get(key, default)
	local name = cookieName(key)
	if not name then return default end

	local value = cookie.GetString(name, nil)

	 
	if value == nil or value == "" then return default end

	return value
end

 
function R.GetNumber(key, default)
	local value = tonumber(R.Get(key))

	 
	if not value or value ~= value then return default end

	return value
end

 
function R.GetBool(key, default)
	local value = R.Get(key)
	if value == nil then return default end

	return value ~= "0" and value ~= "false"
end

 
function R.Forget(key)
	local name = cookieName(key)
	if not name then return end

	cookie.Delete(name)
end

