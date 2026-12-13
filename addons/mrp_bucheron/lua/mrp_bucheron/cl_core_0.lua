-- oink.industries
-- lua source: addons/mrp_bucheron/lua/mrp_bucheron/cl_core.lua






local B = MRP_Bucheron

function B.Send(ent, id)
	net.Start("mrp_bucheron.Act")
		net.WriteEntity(ent)
		MRP.Net.WriteString(id, 24)
	net.SendToServer()
end

net.Receive("mrp_bucheron.Gesture", function()
	local ply = net.ReadEntity()
	local act = net.ReadUInt(16)
	if IsValid(ply) and ply:IsPlayer() then
		ply:AnimRestartGesture(GESTURE_SLOT_CUSTOM, act, true)
	end
end)

 
function B.MyTaskOn(ent)
	local me = LocalPlayer()
	if not IsValid(me) or me:GetNW2Entity(B.NW_TASKENT) ~= ent then return nil end

	local label = me:GetNW2String(B.NW_TASK, "")
	local a, b = me:GetNW2Float(B.NW_TASKSTART, 0), me:GetNW2Float(B.NW_TASKEND, 0)
	if label == "" or b <= a then return nil end

	return math.Clamp((CurTime() - a) / (b - a), 0, 1), label
end

 
function B.HoldingSaw()
	local me = LocalPlayer()
	if not IsValid(me) then return false end
	local wep = me:GetActiveWeapon()
	if not IsValid(wep) then return false end
	local c = wep:GetClass()
	return c == B.ChainsawClass or c == B.HatchetClass or c == B.AxeClass
end

