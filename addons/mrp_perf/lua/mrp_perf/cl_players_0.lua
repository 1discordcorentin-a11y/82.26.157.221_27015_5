-- oink.industries
-- lua source: addons/mrp_perf/lua/mrp_perf/cl_players.lua
























local P = MRP_Perf

 
 
local hidden = P.CullHidden or setmetatable({}, { __mode = "k" })       
local hiddenWep = P.CullHiddenWep or setmetatable({}, { __mode = "k" })    
P.CullHidden, P.CullHiddenWep = hidden, hiddenWep

local cullDist

 
 
 
local revelateurs = P.Revelateurs or {}
P.Revelateurs = revelateurs

local function aiming(me)
	 
	local fov = me:GetFOV()

	if fov > 0 and fov < 50 then return true end

	local wep = me:GetActiveWeapon()

	 
	if IsValid(wep) and wep.GetIronSights and wep:GetIronSights() then return true end

	for id, fn in pairs(revelateurs) do
		local ok, oui = pcall(fn, me)

		if not ok then
			revelateurs[id] = nil
			ErrorNoHalt("[mrp_perf] révélateur " .. tostring(id) .. " retiré : " .. tostring(oui) .. "\n")
		elseif oui then
			return true
		end
	end

	return false
end

 
 
 
 
 
 
function P.Reveler(id, fn)
	if id == nil then return end
	revelateurs[id] = isfunction(fn) and fn or nil
end

local function hideWeapon(ply)
	local wep = ply:GetActiveWeapon()
	local old = hiddenWep[ply]

	if old == wep then return end

	 
	 
	hiddenWep[ply] = nil

	if IsValid(wep) and not wep:GetNoDraw() then
		wep:SetNoDraw(true)
		hiddenWep[ply] = wep
	end
end

local function showWeapon(ply)
	local wep = hiddenWep[ply]

	hiddenWep[ply] = nil

	if not IsValid(wep) then return end

	 
	 
	 
	 
	local owner = wep:GetOwner()

	if not IsValid(ply) or owner ~= ply or ply:GetActiveWeapon() == wep then
		wep:SetNoDraw(false)
	end
end

local function revealAll()
	for ply in pairs(hidden) do
		hidden[ply] = nil
		showWeapon(ply)
	end
end

 
 
 
 
hook.Add("PrePlayerDraw", "MRP_Perf.Cull", function(ply)
	if hidden[ply] and render.GetRenderTarget() == nil then return true end
end)

local function update()
	if not cullDist then return end

	local me = LocalPlayer()
	if not IsValid(me) then return end

	if aiming(me) then
		revealAll()
		return
	end

	local eye = EyePos()
	local hideAt = cullDist * cullDist
	local showAt = (cullDist * 0.9) ^ 2

	for _, ply in ipairs(player.GetAll()) do
		if ply ~= me and ply:Alive() then
			local d = ply:GetPos():DistToSqr(eye)

			if hidden[ply] then
				if d < showAt then
					hidden[ply] = nil
					showWeapon(ply)
				else
					hideWeapon(ply)
				end
			elseif d > hideAt then
				hidden[ply] = true
				hideWeapon(ply)
			end
		elseif hidden[ply] then
			hidden[ply] = nil
			showWeapon(ply)
		end
	end
end

 
 
function P.SetCull(dist)
	cullDist = tonumber(dist)

	if cullDist then
		timer.Create("MRP_Perf.Cull", 0.25, 0, update)
	else
		timer.Remove("MRP_Perf.Cull")
		revealAll()
	end
end

 
 
 
function P.IsCulled(ply)
	return hidden[ply] == true
end

 
function P.CulledCount()
	return table.Count(hidden)
end

 
 
 

function P.SetDecalCleaning(minutes)
	minutes = tonumber(minutes)

	if not minutes then
		timer.Remove("MRP_Perf.Decals")
		return
	end

	timer.Create("MRP_Perf.Decals", minutes * 60, 0, function()
		RunConsoleCommand("r_cleardecals")
	end)
end

