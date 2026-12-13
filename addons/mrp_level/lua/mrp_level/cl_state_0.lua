-- oink.industries
-- lua source: addons/mrp_level/lua/mrp_level/cl_state.lua


















MRP_Level = MRP_Level or {}

MRP_Level.My = MRP_Level.My or { level = 1, xp = 0, earned = {}, mult = 1 }

 
 
 

 
function MRP_Level.Level(ply)
	if not IsValid(ply) then return 1 end

	return math.max(1, ply:GetNWInt("mrp_level", 1))
end

 
function MRP_Level.FractionOf(ply)
	if not IsValid(ply) then return 0 end

	 
	 
	 
	if ply == LocalPlayer() then
		return MRP_Level.Fraction(MRP_Level.My.xp)
	end

	return math.Clamp(ply:GetNWFloat("mrp_level_frac", 0), 0, 1)
end

 
function MRP_Level.MyXP()
	return MRP_Level.My.xp or 0
end

 
function MRP_Level.ToNext()
	local level, into, need = MRP_Level.LevelAt(MRP_Level.My.xp)

	if level >= MRP_Level.Config.MaxLevel then return 0 end

	return math.max(0, need - into)
end

 
 
 
 
 
 
function MRP_Level.Preview(xp, mult)
	xp = math.floor((tonumber(xp) or 0) * (tonumber(mult) or 1))

	if xp <= 0 then return 0 end

	local CFG = MRP_Level.Config
	local level = MRP_Level.My.level or 1

	xp = math.min(xp, CFG.MaxGrant)
	xp = math.floor(xp * MRP_Level.LevelScale(level))
	xp = math.floor(xp * (MRP_Level.My.mult or 1))

	return math.min(xp, math.floor(CFG.MaxGrant * MRP_Level.CapScale(level)))
end

 
 
 

net.Receive("mrp_level.State", function()
	local level = net.ReadUInt(8)
	local xp = net.ReadUInt(24)
	local count = net.ReadUInt(5)

	local earned = {}

	for _ = 1, count do
		local source = net.ReadString()

		earned[source] = net.ReadUInt(24)
	end

	 
	local mult = net.ReadFloat()

	if not mult or mult ~= mult or mult <= 0 then mult = 1 end

	MRP_Level.My = { level = level, xp = xp, earned = earned, mult = mult }

	hook.Run("MRP_Level.StateChanged", level, xp)
end)

