-- oink.industries
-- lua source: addons/mrp_weaponselect/lua/mrp_weaponselect/cl_input.lua





















local W = MRP_WeaponSelect
local S = W.State

 
 
 

hook.Add("HUDShouldDraw", "MRP_WeaponSelect.HideDefault", function(name)
	if not W.Enabled() then return end

	 
	if W.Config.Hide[name] then return false end
end)

 
 
 







local attackGrace = 0

local function handle(ply, bind)
	




	if bind == "invnext" or bind == "invprev" then
		if W.Grabbing(ply) then return true end

		W.Move(bind == "invnext" and 1 or -1)

		return true
	end

	 
	 
	if bind:sub(1, 4) == "slot" then
		local slot = tonumber(bind:sub(5))
		if not slot then return end

		W.Pick(slot)

		return true
	end

	




	if bind == "lastinv" then
		if S.open then W.Reset() end

		return
	end

	if bind == "cancelselect" then
		if not S.open then return end

		W.Close(true)

		return true
	end

	 
	 
	if not S.open or S.fast then return end

	if bind == "+attack" then
		W.Confirm()

		attackGrace = RealTime() + 0.15

		return true
	end

	if bind == "+attack2" then
		W.Close(true)

		return true
	end
end











local function onBind(ply, bind, pressed)
	if not W.Enabled() then return end
	if not IsValid(ply) then return end

	bind = string.lower(bind or "")

	 
	 
	if hook.Run("MRP.WeaponSelectBlocked", bind) then return end

	




	if pressed == false then
		if bind == "invnext" or bind == "invprev" or bind:sub(1, 4) == "slot" then
			return true
		end

		return
	end

	return handle(ply, bind)
end

 
hook.Remove("PlayerBindPress", "MRP_WeaponSelect")






local function wrap(gm)
	if not gm then return end

	 
	 
	if gm.PlayerBindPress ~= W.BindWrapper then
		W.OriginalBindPress = gm.PlayerBindPress or function() end
	end

	W.BindWrapper = function(self, ply, bind, pressed, code)
		local ret = onBind(ply, bind, pressed)
		if ret ~= nil then return ret end

		return W.OriginalBindPress(self, ply, bind, pressed, code)
	end

	gm.PlayerBindPress = W.BindWrapper
end

if GAMEMODE then wrap(GAMEMODE) end

hook.Add("PostGamemodeLoaded", "MRP_WeaponSelect.Bind", function()
	wrap(GAMEMODE)
end)













local function rewrap()
	if not GAMEMODE then return end

	local fn = GAMEMODE.PlayerBindPress
	if fn == W.BindWrapper then return end

	local info = isfunction(fn) and debug.getinfo(fn, "S")
	if fn and not (info and info.short_src:sub(1, 10) == "gamemodes/") then return end

	wrap(GAMEMODE)
end

hook.Add("OnReloaded", "MRP_WeaponSelect.Bind", function()
	timer.Simple(0, rewrap)
end)

timer.Create("MRP_WeaponSelect.Bind", 2, 0, rewrap)







hook.Add("StartCommand", "MRP_WeaponSelect.Attack", function(ply, cmd)
	if not W.Enabled() then return end
	if ply ~= LocalPlayer() then return end

	if S.open and not S.fast then
		cmd:RemoveKey(IN_ATTACK)
		cmd:RemoveKey(IN_ATTACK2)

		return
	end

	if RealTime() < attackGrace then
		cmd:RemoveKey(IN_ATTACK)
	end
end)

 
 
 






hook.Add("Think", "MRP_WeaponSelect.Tick", function()
	if not S.open then return end

	 
	 
	if not W.Enabled() then return W.Reset() end

	W.Guard()
	W.RefreshSoon()
	W.Tick()
end)

