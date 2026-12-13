-- oink.industries
-- lua source: addons/mrp_perf/lua/mrp_perf/cl_releve.lua
























local P = MRP_Perf

local WINDOW = 600      
local START = 60        
local CELLS = 400       
local SLOW_MAX = 2000   

local hist = {}
local slow = {}
local frames, secs, nSlow, g500, worst = 0, 0, 0, 0, 0
local win = 0
local last
local armed = false

 
 
local memMin, memMax, alloc, cycles, gGc, gcWorst, gcSum = math.huge, 0, 0, 0, 0, 0, 0
local lastHeap
local canary = setmetatable({}, { __mode = "v" })

canary[1] = {}

local function reset()
	for i = 0, CELLS - 1 do hist[i] = 0 end
	for i = #slow, 1, -1 do slow[i] = nil end
	frames, secs, nSlow, g500, worst = 0, 0, 0, 0, 0
	memMin, memMax, alloc, cycles, gGc, gcWorst, gcSum = math.huge, 0, 0, 0, 0, 0, 0
end

reset()

 
local function percentile(share)
	local want = math.max(1, math.ceil(frames * share))
	local seen = 0

	for i = 0, CELLS - 1 do
		seen = seen + hist[i]
		if seen >= want then return (i + 0.5) / 4 end
	end

	 
	table.sort(slow)

	return slow[math.min(#slow, want - seen)] or 100
end

local function quiet()
	local scr = MRP_Char and MRP_Char.Screen
	return scr and scr.IsOpen and scr.IsOpen()
end

local function send()
	win = win + 1

	local medMs = percentile(0.5)
	local lowMs = percentile(0.99)

	net.Start(P.Net.Releve)
		MRP.Net.WriteTable({
			arch = jit and jit.arch or "?",
			branch = BRANCH or "?",
			win = win,
			secs = math.floor(secs),
			med = 1000 / math.max(medMs, 0.25),
			low = 1000 / math.max(lowMs, 0.25),
			worst = math.floor(worst),
			g100 = nSlow,
			g500 = g500,
			mem = math.floor(collectgarbage("count") / 1024),
			mem_min = memMin < math.huge and math.floor(memMin / 1024) or nil,
			mem_max = math.floor(memMax / 1024),
			alloc = math.floor(alloc / math.max(secs, 1)),
			gc = cycles,
			gc_g100 = gGc,
			gc_pire = math.floor(gcWorst),
			gc_moy = cycles > 0 and math.floor(gcSum / cycles) or 0,
		})
	net.SendToServer()

	reset()
end

hook.Add("Think", "MRP_Perf.Releve", function()
	if not armed then return end

	local now = SysTime()
	local heap = collectgarbage("count")

	 
	local atomic = canary[1] == nil

	if atomic then canary[1] = {} end

	 
	 
	if not system.HasFocus() or quiet() then
		last = nil
		return
	end

	if not last then
		last = now
		lastHeap = heap
		return
	end

	local ms = (now - last) * 1000
	last = now

	if heap < memMin then memMin = heap end
	if heap > memMax then memMax = heap end
	if heap > lastHeap then alloc = alloc + (heap - lastHeap) end

	lastHeap = heap

	if atomic then
		cycles = cycles + 1
		gcSum = gcSum + ms

		if ms > gcWorst then gcWorst = ms end
		if ms >= 100 then gGc = gGc + 1 end
	end

	frames = frames + 1
	secs = secs + ms / 1000

	if ms < 100 then
		local i = math.floor(ms * 4)
		hist[i] = hist[i] + 1
	else
		nSlow = nSlow + 1
		if ms >= 500 then g500 = g500 + 1 end
		if ms > worst then worst = ms end
		if #slow < SLOW_MAX then slow[#slow + 1] = ms end
	end

	if secs >= WINDOW then
		if P.Setting("releve") ~= false then send() else reset() end
	end
end)

local function arm()
	timer.Simple(START, function() armed = true end)
end

hook.Add("InitPostEntity", "MRP_Perf.Releve", arm)

 
if IsValid(LocalPlayer()) then armed = true end

