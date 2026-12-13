-- oink.industries
-- lua source: addons/mrp_concession/lua/mrp_concession/cl_fence.lua









MRP_Concession = MRP_Concession or {}

local NOTIFY_ID = "mrp_concession.fence"

local function duration(seconds)
	seconds = math.max(0, math.floor(seconds))

	local m, s = math.floor(seconds / 60), seconds % 60
	if m == 0 then return s .. " s" end
	if s == 0 then return m .. " min" end

	return ("%d min %02d s"):format(m, s)
end

net.Receive("mrp_concession.Fence", function()
	local ent = net.ReadEntity()
	local data = MRP.Net.ReadTable() or {}

	local lo, hi = tonumber(data.lo) or 0, tonumber(data.hi) or 0
	local amount = lo == hi and MRP.Money(lo) or ("entre %s et %s"):format(MRP.Money(lo), MRP.Money(hi))

	MRP.Confirm("Receleur auto",
		("%s : %s.\nLe rachat prend %s. Restez près du véhicule jusqu'au bout, et que personne ne reprenne le volant.")
			:format(tostring(data.name or "Ce véhicule"), amount, duration(tonumber(data.duration) or 60)),
		function()
			if not IsValid(ent) then return end

			net.Start("mrp_concession.FenceStart")
				net.WriteEntity(ent)
			net.SendToServer()
		end, { confirmLabel = "Vendre" })
end)

 
local current

net.Receive("mrp_concession.FenceState", function()
	if not net.ReadBool() then
		current = nil
		MRP.NotifyKill(NOTIFY_ID)

		return
	end

	current = { start = net.ReadFloat(), finish = net.ReadFloat(), name = MRP.Net.ReadString(96) }
end)

timer.Create("mrp_concession.FenceBar", 0.25, 0, function()
	if not current then return end

	local now = CurTime()

	 
	 
	if now > current.finish + 5 then
		current = nil
		MRP.NotifyKill(NOTIFY_ID)

		return
	end

	local span = math.max(0.1, current.finish - current.start)

	MRP.NotifyProgress(NOTIFY_ID,
		("%s - encore %s"):format(current.name, duration(math.ceil(current.finish - now))),
		(now - current.start) / span,
		{ title = "Receleur auto", icon = "tool", silent = true })
end)

