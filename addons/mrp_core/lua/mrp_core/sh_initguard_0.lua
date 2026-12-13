-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/sh_initguard.lua































MRP = MRP or {}

local G = MRP.InitGuard or {}
MRP.InitGuard = G

 
 
if G.Installed then return end

G.Installed = true
G.Events = G.Events or { Initialize = true, InitPostEntity = true }
G.Done = {}
G.Deferred = 0

local origCall, origAdd, origRemove = hook.Call, hook.Add, hook.Remove
local active    
local pending = {}

G.Errors = 0

local function report(err)
	G.Errors = G.Errors + 1
	ErrorNoHaltWithStack(err)
end

 
local function pcallHook(fn, ...)
	local res = { xpcall(fn, report, ...) }
	if not res[1] then return end

	return unpack(res, 2, 7)
end

 
 
 
local function stopped(name, k, a)
	G.Stops = (G.Stops or 0) + 1
	MsgC(Color(255, 90, 90), ("[mrp_core] ATTENTION : le hook %s « %s » a rendu %s ; valeur ignoree, les hooks suivants tournent quand meme\n")
		:format(name, tostring(k), tostring(a)))
end

 
local function protectedCall(name, gm, ...)
	local getULib = hook.GetULibTable

	if getULib then
		local events = getULib()[name]

		if events then
			for i = -2, 2 do
				for k, v in pairs(events[i] or {}) do
					local a, b, c, d, e, f
					 
					 
					 
					 
					 
					 
					local fn, isstr

					if isfunction(v) then
						fn, isstr = v, isstring(k)
					elseif istable(v) then
						fn, isstr = v.fn, v.isstring
					end

					if not isfunction(fn) then
						 
					elseif isstr then
						a, b, c, d, e, f = pcallHook(fn, ...)
					elseif IsValid(k) then
						a, b, c, d, e, f = pcallHook(fn, k, ...)
					elseif istable(v) then
						 
						events[i][k] = nil
						local back = hook.GetTable()[name]
						if back then back[k] = nil end
					else
						 
						origRemove(name, k)
					end

					if a ~= nil and i > -2 and i < 2 then stopped(name, k, a) end
				end
			end
		end
	else
		local events = hook.GetTable()[name]

		if events then
			for k, fn in pairs(events) do
				local a, b, c, d, e, f

				if isstring(k) then
					a, b, c, d, e, f = pcallHook(fn, ...)
				elseif IsValid(k) then
					a, b, c, d, e, f = pcallHook(fn, k, ...)
				else
					events[k] = nil
				end

				if a ~= nil then stopped(name, k, a) end
			end
		end
	end

	if not gm then return end

	local fn = gm[name]
	if fn == nil then return end

	return pcallHook(fn, gm, ...)
end

local function guardedAdd(event, name, fn, ...)
	if active ~= nil and event == active and name ~= nil and isfunction(fn) then
		pending[#pending + 1] = { name = name, fn = fn, n = select("#", ...), ... }
		G.Deferred = G.Deferred + 1
		return
	end

	return origAdd(event, name, fn, ...)
end

local function guardedRemove(event, name)
	if active ~= nil and event == active then
		for i = #pending, 1, -1 do
			if pending[i].name == name then table.remove(pending, i) end
		end
	end

	return origRemove(event, name)
end

local guardedCall

local function restore()
	if hook.Call == guardedCall then hook.Call = origCall end
	if hook.Add == guardedAdd then hook.Add = origAdd end
	if hook.Remove == guardedRemove then hook.Remove = origRemove end

	G.Restored = true
end

 
local function flush(event, ...)
	while pending[1] do
		local p = table.remove(pending, 1)

		origAdd(event, p.name, p.fn, unpack(p, 1, p.n))

		if isstring(p.name) then
			xpcall(p.fn, report, ...)
		elseif IsValid(p.name) then
			xpcall(p.fn, report, p.name, ...)
		end
	end
end

guardedCall = function(name, gm, ...)
	if active ~= nil or not G.Events[name] or G.Done[name] then
		return origCall(name, gm, ...)
	end

	active = name

	local errors = G.Errors
	local res = { protectedCall(name, gm, ...) }

	flush(name, ...)

	active = nil
	G.Done[name] = true

	local allDone = true
	for event in pairs(G.Events) do
		if not G.Done[event] then allDone = false break end
	end

	if allDone then restore() end

	if G.Deferred > 0 then
		print(("[mrp_core] %s : %d hook(s) ajoute(s) pendant le parcours, executes apres lui")
			:format(name, G.Deferred))
		G.Deferred = 0
	end

	if G.Errors > errors then
		MsgC(Color(255, 179, 64), ("[mrp_core] %s : %d hook(s) en erreur, les autres ont tourne\n")
			:format(name, G.Errors - errors))
	end

	return unpack(res, 1, table.maxn(res))
end

hook.Call = guardedCall
hook.Add = guardedAdd
hook.Remove = guardedRemove

print(("[mrp_core] garde des evenements de demarrage posee (ULib : %s)")
	:format(hook.GetULibTable and "oui" or "non"))

 
 
 
function G.Selftest(count)
	count = count or 60

	local event = "MRP.InitGuard.Selftest"
	local calls = {}

	 
	local wasCall, wasAdd, wasRemove = hook.Call, hook.Add, hook.Remove
	hook.Call, hook.Add, hook.Remove = guardedCall, guardedAdd, guardedRemove
	G.Events[event] = true
	G.Done[event] = nil

	for i = 1, count do
		local id = "t" .. i

		origAdd(event, id, function()
			calls[id] = (calls[id] or 0) + 1

			 
			hook.Add(event, id .. ".child", function()
				calls[id .. ".child"] = (calls[id .. ".child"] or 0) + 1
			end)
		end)
	end

	hook.Call(event, nil)

	G.Events[event] = nil
	for i = 1, count do
		origRemove(event, "t" .. i)
		origRemove(event, "t" .. i .. ".child")
	end

	hook.Call, hook.Add, hook.Remove = wasCall, wasAdd, wasRemove

	return calls
end

