-- oink.industries
-- lua source: addons/mrp_weaponselect/lua/mrp_weaponselect/cl_state.lua



















local W = MRP_WeaponSelect





W.State = W.State or {
	open = false,      
	fast = false,      
	cur = 0,           
	slot = 0,          
	pos = 1,           
	time = 0,          
	opened = 0,        
	total = 0,         
	stamp = -1,        
	list = {},
	flat = {},
}

local S = W.State

 
local cl_drawhud = GetConVar("cl_drawhud")
local hud_fastswitch = GetConVar("hud_fastswitch")

 
 
 

 
 
function W.Opt(key, fallback)
	if not MRP or not MRP.Settings then return fallback end

	local v = MRP.Settings.Get("mrp_weaponselect", key)

	if v == nil then return fallback end

	return v
end

 
function W.Enabled()
	if not W.Opt("enabled", true) then return false end
	if cl_drawhud and not cl_drawhud:GetBool() then return false end

	return true
end

 
function W.Fast()
	return hud_fastswitch ~= nil and hud_fastswitch:GetBool()
end

 
 
 
 
 
function W.Play(key)
	if not W.Opt("sounds", true) then return end

	local name = W.Config.Sounds[key]
	if not name or name == "" then return end

	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	ply:EmitSound(name)
end

 
 
 

 
 
 
 
 
function W.Available()
	local ply = LocalPlayer()

	if not IsValid(ply) then return nil end
	if not ply:Alive() then return nil end
	if ply:InVehicle() and not ply:GetAllowWeaponsInVehicle() then return nil end

	return ply
end

 
 
 
 
 
 
 
function W.Grabbing(ply)
	if not W.Config.GuardPhysgun then return false end
	if not ply:KeyDown(IN_ATTACK) then return false end

	local wep = ply:GetActiveWeapon()

	return IsValid(wep) and wep:GetClass() == "weapon_physgun"
end

 
 
 








local function order(a, b)
	 
	 
	 
	local sa, sb = a:GetSlot(), b:GetSlot()

	if sa ~= sb then return sa < sb end

	local pa, pb = a:GetSlotPos(), b:GetSlotPos()

	if pa ~= pb then return pa < pb end

	return a:GetClass() < b:GetClass()
end

 
 
 
 
 
 
function W.Refresh()
	local slots = W.Config.Slots
	local list, flat = S.list, S.flat

	for i = 1, slots do
		local bucket = list[i]

		if bucket then
			for j = #bucket, 1, -1 do bucket[j] = nil end
		else
			list[i] = {}
		end
	end

	for i = #flat, 1, -1 do flat[i] = nil end

	S.stamp = RealTime()
	S.total = 0

	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	for _, wep in ipairs(ply:GetWeapons()) do
		 
		if IsValid(wep) and not (MRP.WeaponAside and MRP.WeaponAside(wep)) then
			









			local slot = math.Clamp(wep:GetSlot() + 1, 1, slots)

			local bucket = list[slot]
			bucket[#bucket + 1] = wep
			S.total = S.total + 1
		end
	end

	for i = 1, slots do
		local bucket = list[i]

		table.sort(bucket, order)

		for j = 1, #bucket do
			flat[#flat + 1] = { wep = bucket[j], slot = i, pos = j }
		end
	end

	 
	 
	 
	if S.cur > 0 then
		S.cur = math.Clamp(S.cur, 1, math.max(#flat, 0))

		local entry = flat[S.cur]

		if entry then
			S.slot, S.pos = entry.slot, entry.pos
		else
			W.Reset()
		end
	end
end

 
function W.RefreshSoon()
	if RealTime() - S.stamp < 0.25 then return end

	W.Refresh()
end










local names, namesFrom = {}, false

 
 
 
 
 
 
 
 
function W.Names()
	local list = W.Opt("names", nil)

	if list == namesFrom then return names end

	namesFrom = list
	names = {}

	for _, row in ipairs(istable(list) and list or {}) do
		 
		 
		if istable(row) and isstring(row.key) and isstring(row.value)
			and row.value ~= "" then

			names[row.key] = row.value
		end
	end

	return names
end

 
 
 
function W.Name(wep)
	if not IsValid(wep) then return "" end

	local class = wep:GetClass()
	local forced = W.Names()[class]

	if forced then return forced end

	return language.GetPhrase(wep.GetPrintName and wep:GetPrintName() or class)
end








 
 
 
 
 
 
local function answers(rule, wep, class)
	for _, motif in ipairs(rule.class or {}) do
		if string.find(class, motif, 1, true) then return true end
	end

	 
	 
	if rule.ammo then
		local kind = wep.GetPrimaryAmmoType and wep:GetPrimaryAmmoType()

		if kind and kind > 0 then return true end
	end

	return false
end

 
function W.Icon(wep)
	if not IsValid(wep) then return nil end

	local class = wep:GetClass()

	for _, rule in ipairs(W.Config.Icons or {}) do
		if rule.icon and answers(rule, wep, class) then return rule.icon end
	end

	 
	return W.Config.DefaultIcon
end

 
 
 
 
 
 
 
 
 
 
function W.AddIconRule(rule, position)
	if not istable(rule) or not rule.icon then return false end

	table.insert(W.Config.Icons, position or 1, rule)

	return true
end

 
function W.RemoveIconRule(motif)
	for i, rule in ipairs(W.Config.Icons or {}) do
		for _, m in ipairs(rule.class or {}) do
			if m == motif then
				table.remove(W.Config.Icons, i)
				return true
			end
		end
	end

	return false
end

 
 
 
 
 
 
 
 
function W.Catalog()
	local out, rest, seen = {}, {}, {}

	local function push(into, class, printName)
		class = string.lower(tostring(class or ""))

		if class == "" or seen[class] then return end
		seen[class] = true

		local name = language.GetPhrase(printName or class)

		into[#into + 1] = {
			value = class,
			label = name .. "  (" .. class .. ")",

			 
			 
			suggest = name,
		}
	end

	 
	 
	 
	local ply = LocalPlayer()

	if IsValid(ply) then
		for _, wep in ipairs(ply:GetWeapons()) do
			if IsValid(wep) then
				push(out, wep:GetClass(), wep.GetPrintName and wep:GetPrintName())
			end
		end
	end

	for _, swep in ipairs(weapons.GetList()) do
		push(rest, swep.ClassName, swep.PrintName)
	end

	table.sort(rest, function(a, b) return a.label < b.label end)

	for _, entry in ipairs(rest) do out[#out + 1] = entry end

	return out
end

 
function W.Weapon()
	local entry = S.flat[S.cur]

	return entry and IsValid(entry.wep) and entry.wep or nil
end

 
local function indexOf(wep)
	if not IsValid(wep) then return nil end

	for i = 1, #S.flat do
		if S.flat[i].wep == wep then return i end
	end

	return nil
end

 
 
 

 
function W.Reset()
	S.open, S.fast = false, false
	S.cur, S.slot, S.pos = 0, 0, 1
end

 
function W.Close(sound)
	if not S.open then return end

	W.Reset()
	S.time = RealTime()

	if sound then W.Play("Close") end
end

 
local function goTo(index)
	local entry = S.flat[index]
	if not entry then return false end

	if entry.slot ~= S.slot then
		 
		 
		S.opened = RealTime()
	end

	S.cur, S.slot, S.pos = index, entry.slot, entry.pos
	S.open = true
	S.time = RealTime()

	return true
end

 
 
 
 
 
 
function W.Move(dir)
	local ply = W.Available()
	if not ply then return false end

	W.Refresh()

	if #S.flat == 0 then
		W.Play("Deny")
		return true
	end

	local from = S.open and S.cur or indexOf(ply:GetActiveWeapon())
	local index

	if not from or from < 1 then
		 
		 
		index = dir > 0 and 1 or #S.flat
	else
		index = ((from - 1 + dir) % #S.flat) + 1
	end

	goTo(index)

	 
	 
	if W.Fast() then return W.Apply(true) end

	W.Play("Move")

	return true
end

 
 
 
 
 
function W.Pick(slot)
	local ply = W.Available()
	if not ply then return false end

	if slot < 1 or slot > W.Config.Slots then return false end

	W.Refresh()

	local bucket = S.list[slot]
	local count = bucket and #bucket or 0

	 
	 
	if count == 0 then
		W.Play("Deny")
		return true
	end

	local pos = 1

	if S.open and S.slot == slot then
		pos = S.pos % count + 1
	end

	for i = 1, #S.flat do
		local entry = S.flat[i]

		if entry.slot == slot and entry.pos == pos then
			goTo(i)
			break
		end
	end

	if W.Fast() then return W.Apply(true) end

	W.Play("Move")

	return true
end

 
 
 

 
 
 
 
 
 
 
 
 
function W.Apply(keepOpen)
	local wep = W.Weapon()
	local ply = LocalPlayer()

	if wep and IsValid(ply) and wep ~= ply:GetActiveWeapon() then
		input.SelectWeapon(wep)
	end

	W.Play("Select")

	S.time = RealTime()

	if keepOpen then
		 
		S.fast = true
		S.open = true
	else
		W.Reset()
	end

	return true
end

 
function W.Confirm()
	if not S.open then return false end
	if S.fast then W.Reset() return true end

	return W.Apply(false)
end

 
 
 
 
 
 
 
 
 
 
 
function W.Tick()
	if not S.open then return end

	local idle = RealTime() - S.time

	if S.fast then
		if idle > W.Config.FastHold then W.Reset() end
		return
	end

	if idle > math.max(0.2, W.Opt("timeout", W.Config.Timeout)) then
		W.Reset()
	end
end






function W.Guard()
	if not S.open then return end

	if not W.Available() or #S.flat == 0 then
		W.Reset()
	end
end

