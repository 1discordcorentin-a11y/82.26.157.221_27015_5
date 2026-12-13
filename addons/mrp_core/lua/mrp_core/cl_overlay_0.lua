-- oink.industries
-- lua source: addons/mrp_core/lua/mrp_core/cl_overlay.lua






























MRP = MRP or {}
MRP.Overlay = MRP.Overlay or {}

local Overlay = MRP.Overlay

 
local ACTIVE = {}

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
local KEEP = {
	CHudGMod = true,
}

 
 
 

 
 
 
 
 
function Overlay.Enter(name, opts)
	if not isstring(name) or name == "" then return end

	local was = Overlay.Active()

	ACTIVE[name] = istable(opts) and istable(opts.keep) and opts.keep or true

	if not was then hook.Run("MRP.OverlayChanged", true) end
end

 
function Overlay.Leave(name)
	if not isstring(name) or not ACTIVE[name] then return end

	ACTIVE[name] = nil

	if not Overlay.Active() then hook.Run("MRP.OverlayChanged", false) end
end

 
function Overlay.Active()
	return next(ACTIVE) ~= nil
end

 
function Overlay.Has(name)
	return ACTIVE[name] ~= nil
end

 
 
 
function Overlay.Keeps(what)
	for _, keep in pairs(ACTIVE) do
		if keep == true or not keep[what] then return false end
	end
	return true
end

 
function Overlay.List()
	local out = {}

	for name in pairs(ACTIVE) do out[#out + 1] = name end

	table.sort(out)

	return out
end

 
 
 
function Overlay.Clear()
	if not Overlay.Active() then return end

	ACTIVE = {}

	hook.Run("MRP.OverlayChanged", false)
end

 
 
 

hook.Add("HUDShouldDraw", "MRP.Overlay", function(name)
	if not Overlay.Active() then return end
	if KEEP[name] then return end

	return false
end)

 
 
 

 
 
hook.Add("PlayerDeath", "MRP.Overlay.Clear", function(ply)
	if ply == LocalPlayer() then Overlay.Clear() end
end)

 
 
concommand.Add("mrp_overlay_clear", function()
	local names = Overlay.List()

	Overlay.Clear()

	MsgC(MRP.Brand.Coral, "[mrp_core] ", color_white,
		#names > 0 and ("surimpression relachee : " .. table.concat(names, ", ") .. "\n")
		or "aucune surimpression en cours\n")
end)

