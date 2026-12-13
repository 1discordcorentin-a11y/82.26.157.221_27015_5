-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/cl_sync.lua













MRP.Sync = MRP.Sync or {}

local Sync = MRP.Sync
local store = {}
local pending = {}

 
local function listener(name, id)
	return "MRP.Sync." .. name .. "." .. id
end

 
function Sync.Get(name)
	return store[name]
end

 
function Sync.Has(name)
	return store[name] ~= nil
end

 
 
 
function Sync.OnChange(name, id, callback)
	hook.Add("MRP.SyncChanged", listener(name, id), function(setName, data)
		if setName ~= name then return end

		callback(data)
	end)
end

 
 
 
function Sync.StopListening(name, id)
	hook.Remove("MRP.SyncChanged", listener(name, id))
end

net.Receive("MRP.Sync", function()
	local name = net.ReadString()
	local rev = net.ReadUInt(16)
	local index = net.ReadUInt(8)
	local total = net.ReadUInt(8)
	local len = net.ReadUInt(32)

	if len <= 0 or len > MRP.Net.MaxChunk then return end

	local chunk = net.ReadData(len)
	local buffer = pending[name]

	if not buffer or buffer.rev ~= rev then
		buffer = { rev = rev, total = total, parts = {}, count = 0 }
		pending[name] = buffer
	end

	if not buffer.parts[index] then
		buffer.parts[index] = chunk
		buffer.count = buffer.count + 1
	end

	if buffer.count < buffer.total then return end

	pending[name] = nil

	local json = util.Decompress(table.concat(buffer.parts), 4 * 1024 * 1024)
	if not json then return end

	local data = util.JSONToTable(json)
	if not data then return end

	store[name] = data

	hook.Run("MRP.SyncChanged", name, data)
end)

 
 
net.Receive("MRP.SyncDelta", function()
	local name = net.ReadString()
	local len = net.ReadUInt(32)

	if len <= 0 or len > MRP.Net.MaxChunk then return end

	local json = util.Decompress(net.ReadData(len), 4 * 1024 * 1024)
	local data = json and util.JSONToTable(json)

	if istable(data) then hook.Run("MRP.SyncDelta", name, data) end
end)

 
 
 
local function announce()
	net.Start("MRP.Sync.Ready")
	net.SendToServer()
end









local started = false

local function startAnnounce()
	if started then return end
	started = true

	timer.Remove("MRP.Sync.WaitPlayer")
	timer.Simple(1, announce)

	 
	 
	timer.Simple(8, function()
		if next(store) == nil and next(pending) == nil then announce() end
	end)

	timer.Create("MRP.Sync.Retry", 15, 4, function()
		if next(store) ~= nil then
			timer.Remove("MRP.Sync.Retry")
			return
		end

		announce()
	end)
end

hook.Add("InitPostEntity", "MRP.Sync.Ready", startAnnounce)

timer.Create("MRP.Sync.WaitPlayer", 0.5, 0, function()
	if IsValid(LocalPlayer()) then startAnnounce() end
end)

















if LocalPlayer and IsValid(LocalPlayer()) then
	started = true
	timer.Remove("MRP.Sync.WaitPlayer")
	timer.Simple(0, announce)
end

