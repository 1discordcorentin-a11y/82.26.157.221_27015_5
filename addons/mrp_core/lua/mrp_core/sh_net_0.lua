-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/sh_net.lua






















MRP.Net = MRP.Net or {}

local Net = MRP.Net

 
 
Net.MaxChunk = 48000

 
 
 
function Net.Register(name)
	if SERVER then util.AddNetworkString(name) end

	return name
end

 
 
 
 
 
 
function Net.Allow(ply, key, delay)
	if not IsValid(ply) then return false end

	local now = CurTime()
	local slots = ply.mrpNetSlots

	if not slots then
		slots = {}
		ply.mrpNetSlots = slots
	end

	if (slots[key] or 0) > now then return false end

	slots[key] = now + (delay or 0.5)

	return true
end

 
 
 

 
function Net.WriteString(text, max)
	net.WriteString(string.sub(tostring(text or ""), 1, max or 255))
end

 
 
 
function Net.ReadString(max)
	return string.sub(net.ReadString() or "", 1, max or 255)
end

 
 
 
 
 
 
 

 
 
 
 
 
function Net.Pack(tbl, cache)
	local json = util.TableToJSON(tbl or {})
	if not json then return nil end

	local data = cache and cache[json]

	if data == nil then
		data = util.Compress(json)
		if not data or #data > Net.MaxChunk then data = false end

		if cache then cache[json] = data end
	end

	return data or nil
end

 
 
 
 
Net.MaxUnpack = 1024 * 1024
Net.UnpackRatio = 32

 
 
function Net.Unpack(data, maxOut)
	if not data or data == "" then return nil end

	local json = util.Decompress(data, maxOut or Net.MaxUnpack)
	if not json then return nil end

	return util.JSONToTable(json)
end

 
 
 
 
function Net.WriteTable(tbl, cache)
	local data = Net.Pack(tbl, cache)

	if not data then
		net.WriteUInt(0, 32)
		return false
	end

	net.WriteUInt(#data, 32)
	net.WriteData(data, #data)

	return true
end

 
 
 
function Net.ReadTable(maxBytes)
	local cap = maxBytes or Net.MaxChunk
	local len = net.ReadUInt(32)

	if len <= 0 or len > cap then return nil end

	return Net.Unpack(net.ReadData(len), math.Clamp(cap * Net.UnpackRatio, 64 * 1024, Net.MaxUnpack))
end

