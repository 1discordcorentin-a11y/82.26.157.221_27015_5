-- oink.industries
-- lua source: addons/mrp_time/lua/mrp_time/cl_time.lua













local T = MRP.Time

local baseTime, baseAt = nil, 0

 
function T.Hours()
	 
	 
	local C = T.Cycle()
	if C then return C.GetTime() end

	local sent = GetGlobalFloat(T.VarTime, -1)

	if sent < 0 then return nil end

	 
	if sent ~= baseTime then
		baseTime = sent
		baseAt = RealTime()
	end

	local rate = GetGlobalFloat(T.VarRate, 0)
	local elapsed = RealTime() - baseAt

	 
	 
	if elapsed > 5 then elapsed = 5 end

	return (baseTime + rate * elapsed) % 24
end

