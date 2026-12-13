-- oink.industries
-- lua source: addons/mrp_pass/lua/mrp_pass/cl_state.lua








MRP_Pass = MRP_Pass or {}

MRP_Pass.SYNC = "mrp_pass.catalog"

MRP_Pass.Me = MRP_Pass.Me or {
	season = 0, enabled = true, points = 0, free_tier = 0, vip_tier = 0,
	vip = false, vipNext = false, gift = false, direction = false, paidKnown = false,
	paye = 0, rendu = 0, price = 0, tierPoints = 3600, cap = 0,
	received = false,
}

local Me = MRP_Pass.Me

 
 
 

net.Receive("mrp_pass.State", function()
	local serverTime = net.ReadUInt(32)

	MRP_Pass.ClockOffset = serverTime - os.time()

	Me.season     = net.ReadUInt(16)
	Me.enabled    = net.ReadBool()
	Me.points     = net.ReadUInt(32)
	Me.free_tier  = net.ReadUInt(8)
	Me.vip_tier   = net.ReadUInt(8)
	Me.vip        = net.ReadBool()
	Me.vipNext    = net.ReadBool()
	Me.gift       = net.ReadBool()
	Me.direction  = net.ReadBool()
	Me.paidKnown  = net.ReadBool()
	Me.paye       = net.ReadUInt(32)
	Me.rendu      = net.ReadUInt(32)
	Me.price      = net.ReadUInt(32)
	Me.tierPoints = math.max(1, net.ReadUInt(32))
	Me.cap        = net.ReadUInt(32)
	Me.received   = true

	hook.Run("MRP_Pass.StateChanged")
end)

net.Receive("mrp_pass.Given", function()
	local list = {}

	for _ = 1, net.ReadUInt(8) do
		list[#list + 1] = { index = net.ReadUInt(8), track = net.ReadBool() and "vip" or "free" }
	end

	hook.Run("MRP_Pass.Given", list)
end)

if MRP.Sync and MRP.Sync.OnChange then
	MRP.Sync.OnChange(MRP_Pass.SYNC, "mrp_pass", function()
		hook.Run("MRP_Pass.CatalogChanged")
	end)
end

 
function MRP_Pass.Ask()
	net.Start("mrp_pass.Ask")
	net.SendToServer()
end

 
 
function MRP_Pass.Claim(track, index)
	net.Start("mrp_pass.Claim")
		net.WriteBool(track == "vip")
		net.WriteUInt(math.Clamp(index, 1, 255), 8)
	net.SendToServer()
end

 
function MRP_Pass.ClaimAll()
	net.Start("mrp_pass.Claim")
		net.WriteBool(false)
		net.WriteUInt(0, 8)
	net.SendToServer()
end







function MRP_Pass.GoUltra()
	if MRP_F4 and IsValid(MRP_F4.Frame) then MRP_F4.Frame:Close() end
	if IsValid(MRP_Pass.Window) then MRP_Pass.Window:Close() end

	local Shop = MRP_Shop

	if Shop and Shop.Open and (not Shop.Enabled or Shop.Enabled()) then
		Shop.Open({ fromPause = true, cat = "vip" })
	elseif MRP_Pause and MRP_Pause.Open then
		MRP_Pause.Open()
	end
end

 
 
 

function MRP_Pass.GetCatalog()
	local cat = MRP.Sync and MRP.Sync.Get(MRP_Pass.SYNC)

	return istable(cat) and istable(cat.tiers) and cat or nil
end

function MRP_Pass.TierCount()
	local cat = MRP_Pass.GetCatalog()

	return cat and #cat.tiers or 0
end

 
function MRP_Pass.Reached()
	return math.min(math.floor(Me.points / Me.tierPoints), MRP_Pass.TierCount())
end

 
function MRP_Pass.Progress()
	local count = MRP_Pass.TierCount()

	if MRP_Pass.Reached() >= count then return Me.tierPoints, Me.tierPoints end

	return Me.points % Me.tierPoints, Me.tierPoints
end

 
function MRP_Pass.Capped()
	return Me.cap > 0 and Me.points >= Me.cap and MRP_Pass.Reached() < MRP_Pass.TierCount()
end

 
 
function MRP_Pass.TierState(index, track)
	local reached = MRP_Pass.Reached()

	if track == "vip" then
		if index <= Me.vip_tier then return "claimed" end
		if index <= reached then return Me.vip and "ready" or "locked" end
	else
		if index <= Me.free_tier then return "claimed" end
		if index <= reached then return "ready" end
	end

	if index == reached + 1 then return "next" end

	return "future"
end

 
function MRP_Pass.ReadyCount()
	local cat = MRP_Pass.GetCatalog()

	if not cat then return 0 end

	local n = 0

	for i = 1, MRP_Pass.Reached() do
		local tier = cat.tiers[i] or {}

		if tier.free and MRP_Pass.TierState(i, "free") == "ready" then n = n + 1 end
		if tier.vip and MRP_Pass.TierState(i, "vip") == "ready" then n = n + 1 end
	end

	return n
end

function MRP_Pass.Gold(v)
	return MRP_Pass.Kinds.gold.text(v)
end

