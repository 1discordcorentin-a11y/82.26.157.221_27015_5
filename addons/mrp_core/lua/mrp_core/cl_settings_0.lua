-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/cl_settings.lua















local S = MRP.Settings

local SET = "mrp_core.settings"

MRP.Net.Register("mrp_core.SettingsSet")

 
local function same(a, b)
	if a == b then return true end
	if not istable(a) or not istable(b) then return false end

	return util.TableToJSON(a) == util.TableToJSON(b)
end

local function adopt(values)
	if not istable(values) then return end

	 
	 
	for addon, keys in pairs(values) do
		if istable(keys) then
			S.Values[addon] = S.Values[addon] or {}

			local current = S.Values[addon]

			for key, value in pairs(keys) do
				local clean = S.Clean(addon, key, value)

				if clean ~= nil and not same(current[key], clean) then
					current[key] = clean
					hook.Run("MRP.SettingChanged", addon, key, clean)
				end
			end

			




			for key in pairs(current) do
				if keys[key] == nil then
					current[key] = nil

					local def = S.Def(addon, key)

					hook.Run("MRP.SettingChanged", addon, key, def and def.default)
				end
			end
		end
	end

	hook.Run("MRP.SettingsSynced")
end

MRP.Sync.OnChange(SET, "MRP.Settings", adopt)







hook.Add("MRP.SyncDelta", "MRP.Settings", function(name, data)
	if name ~= SET or not istable(data) then return end

	local full = MRP.Sync.Get(SET)

	for addon, keys in pairs(istable(data.s) and data.s or {}) do
		if istable(keys) then
			S.Values[addon] = S.Values[addon] or {}

			local current = S.Values[addon]

			for key, value in pairs(keys) do
				if istable(full) then
					full[addon] = istable(full[addon]) and full[addon] or {}
					full[addon][key] = value
				end

				local clean = S.Clean(addon, key, value)

				if clean ~= nil and not same(current[key], clean) then
					current[key] = clean
					hook.Run("MRP.SettingChanged", addon, key, clean)
				end
			end
		end
	end

	for addon, keys in pairs(istable(data.d) and data.d or {}) do
		if istable(keys) then
			local current = S.Values[addon]

			for _, key in ipairs(keys) do
				if istable(full) and istable(full[addon]) then full[addon][key] = nil end

				if current and current[key] ~= nil then
					current[key] = nil

					local def = S.Def(addon, key)

					hook.Run("MRP.SettingChanged", addon, key, def and def.default)
				end
			end
		end
	end

	hook.Run("MRP.SettingsSynced")
end)

 
if MRP.Sync.Has(SET) then adopt(MRP.Sync.Get(SET)) end

 
 
 
 
 
 
 
 
 
 
 

MRP.Net.Register("mrp_core.SettingsAck")

local PACE    = 0.07    
local RETRY   = 0.25    
local TIMEOUT = 3       

S.Outbox = S.Outbox or { seq = 0, inflight = {}, queue = {}, order = {}, nextAt = 0 }

local Out = S.Outbox

local function slot(addon, key) return addon .. "\0" .. key end

local function send(item)
	Out.seq = Out.seq % 65535 + 1

	item.seq = Out.seq
	item.sentAt = RealTime()

	Out.inflight[slot(item.addon, item.key)] = item
	Out.nextAt = RealTime() + PACE

	net.Start("mrp_core.SettingsSet")
		MRP.Net.WriteTable({ addon = item.addon, key = item.key, value = item.value, seq = item.seq })
	net.SendToServer()

	hook.Run("MRP.SettingPending", item.addon, item.key)
end

 
local function pump()
	local now = RealTime()

	 
	for id, item in pairs(Out.inflight) do
		if now - item.sentAt > TIMEOUT then
			Out.inflight[id] = nil

			if item.onAck then item.onAck(false, "timeout") end
			hook.Run("MRP.SettingAck", item.addon, item.key, false, "timeout")
		end
	end

	while #Out.order > 0 and now >= Out.nextAt do
		local found

		for i, id in ipairs(Out.order) do
			 
			if not Out.inflight[id] then
				local item = Out.queue[id]

				if item and now >= (item.notBefore or 0) then
					found = i
					break
				end
			end
		end

		if not found then break end

		local id = table.remove(Out.order, found)
		local item = Out.queue[id]

		Out.queue[id] = nil

		send(item)
	end
end

hook.Add("Think", "MRP.Settings.Outbox", function()
	if #Out.order == 0 and next(Out.inflight) == nil then return end

	pump()
end)

 
 
 
 
 
 
 
 
 
 
function MRP.Settings.Push(addon, key, value, onAck)
	local id = slot(addon, key)

	if not Out.queue[id] then Out.order[#Out.order + 1] = id end

	Out.queue[id] = { addon = addon, key = key, value = value, onAck = onAck }

	pump()
end

net.Receive("mrp_core.SettingsAck", function()
	local data = MRP.Net.ReadTable(20000)
	if not istable(data) then return end

	local addon, key = data.addon, data.key
	if not isstring(addon) or not isstring(key) then return end

	local id = slot(addon, key)
	local item = Out.inflight[id]

	 
	if not item or item.seq ~= data.seq then return end

	Out.inflight[id] = nil

	 
	 
	if data.reason == "busy" then
		if not Out.queue[id] then
			item.notBefore = RealTime() + RETRY
			Out.queue[id] = item
			table.insert(Out.order, 1, id)
		end

		return
	end

	local value = data.value

	if data.ok and value ~= nil then
		value = S.Clean(addon, key, value)
	end

	if item.onAck then item.onAck(data.ok == true, data.reason, value) end

	hook.Run("MRP.SettingAck", addon, key, data.ok == true, data.reason, value)
end)

 

local LOCK_SET = "mrp_core.settings_locks"

MRP.Net.Register("mrp_core.SettingsLock")

local function sameLock(a, b)
	if a == nil or b == nil then return a == b end

	return a.by == b.by and a.at == b.at
end

local function adoptLocks(locks)
	local incoming = {}

	for addon, keys in pairs(istable(locks) and locks or {}) do
		if istable(keys) then
			for key, entry in pairs(keys) do
				if istable(entry) then
					incoming[addon] = incoming[addon] or {}
					incoming[addon][key] = { by = tostring(entry.by or "?"), at = tonumber(entry.at) or 0 }
				end
			end
		end
	end

	 
	local changed = {}

	for addon, keys in pairs(incoming) do
		for key, entry in pairs(keys) do
			if not sameLock(S.Locks[addon] and S.Locks[addon][key], entry) then
				changed[#changed + 1] = { addon, key, entry }
			end
		end
	end

	for addon, keys in pairs(S.Locks) do
		for key in pairs(keys) do
			if not (incoming[addon] and incoming[addon][key]) then
				changed[#changed + 1] = { addon, key, nil }
			end
		end
	end

	table.Empty(S.Locks)

	for addon, keys in pairs(incoming) do S.Locks[addon] = keys end

	for _, c in ipairs(changed) do
		hook.Run("MRP.SettingLockChanged", c[1], c[2], c[3])
	end

	 
	hook.Run("MRP.SettingsSynced")
end

MRP.Sync.OnChange(LOCK_SET, "MRP.SettingsLocks", adoptLocks)

if MRP.Sync.Has(LOCK_SET) then adoptLocks(MRP.Sync.Get(LOCK_SET)) end

 
function MRP.Settings.PushLock(addon, key, locked)
	net.Start("mrp_core.SettingsLock")
		MRP.Net.WriteTable({ addon = addon, key = key, locked = locked == true })
	net.SendToServer()
end







function MRP.Settings.Run(addon, key, args)
	local def = MRP.Settings.Def(addon, key)
	if not def or def.type ~= "action" then return end

	args = istable(args) and table.Copy(args) or {}

	local asks = istable(def.ask) and def.ask or {}
	local title = def.label or "Action"

	local function send()
		local n = math.min(#args, 4)

		net.Start("mrp_core.SettingsRun")
			MRP.Net.WriteString(addon, 64)
			MRP.Net.WriteString(key, 64)
			net.WriteUInt(n, 3)
			for i = 1, n do MRP.Net.WriteString(tostring(args[i]), 64) end
		net.SendToServer()
	end

	local function step(i)
		local a = asks[i]

		if not a then
			if isstring(def.confirm) and def.confirm ~= "" then
				return MRP.Confirm(title, def.confirm, send)
			end

			return send()
		end

		local function take(v)
			args[#args + 1] = tostring(v)
			step(i + 1)
		end

		if a.type == "choice" and istable(a.choices) then
			 
			 
			MRP.Choose(a.label or title, a.choices, function(_, label, data)
				take(data ~= nil and data or label)
			end)
		else
			MRP.Prompt(title, a.label or "", take, {
				numeric = a.type == "number", min = a.min, max = a.max,
				default = a.default, placeholder = a.placeholder,
			})
		end
	end

	step(1)
end

