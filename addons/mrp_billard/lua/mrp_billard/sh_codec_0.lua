-- oink.industries
-- lua source: addons/mrp_billard/lua/mrp_billard/sh_codec.lua














local B = MRP_Billard
local Codec = B.Codec or {}
B.Codec = Codec

local Q = 50
local MAX_ENTRIES = 9000
local MAX_FRAMES = 4000

local function count(f)
	local n = 0
	for _ in pairs(f[2]) do n = n + 1 end
	return n
end

local function thin(frames)
	local out = {}
	local carry = {}
	for i, f in ipairs(frames) do
		if i % 2 == 0 and i < #frames then
			for n, p in pairs(f[2]) do carry[n] = p end
		else
			local merged = {}
			for n, p in pairs(carry) do merged[n] = p end
			for n, p in pairs(f[2]) do merged[n] = p end
			carry = {}
			out[#out + 1] = { f[1], merged }
		end
	end
	return out
end

local function round(v) return math.floor(v * Q + 0.5) end

 
function Codec.Write(res)
	local frames = res.frames
	for _ = 1, 6 do
		local total = 0
		for _, f in ipairs(frames) do total = total + count(f) end
		if total <= MAX_ENTRIES and #frames <= MAX_FRAMES then break end
		frames = thin(frames)
	end

	net.WriteUInt(#frames, 12)
	for _, f in ipairs(frames) do
		net.WriteUInt(math.min(65535, math.floor(f[1] * 1000 + 0.5)), 16)
		net.WriteUInt(math.min(16, count(f)), 5)
		local k = 0
		for n, p in pairs(f[2]) do
			k = k + 1
			if k > 16 then break end
			net.WriteUInt(n, 4)
			net.WriteInt(math.Clamp(round(p[1]), -32767, 32767), 16)
			net.WriteInt(math.Clamp(round(p[2]), -32767, 32767), 16)
		end
	end

	local ev = res.events
	local nev = math.min(#ev, 400)
	net.WriteUInt(nev, 9)
	for i = 1, nev do
		local e = ev[i]
		net.WriteUInt(math.min(65535, math.floor(e[1] * 1000 + 0.5)), 16)
		net.WriteUInt(e[2], 2)
		net.WriteUInt(e[3] or 0, 4)
		net.WriteUInt(math.Clamp(e[4] or 0, 0, 31), 5)
		net.WriteUInt(math.Clamp(math.floor((e[5] or 0) * 0.7), 0, 255), 8)
	end
end

 
function Codec.Read()
	local frames = {}
	local nf = net.ReadUInt(12)
	for i = 1, nf do
		local t = net.ReadUInt(16) / 1000
		local c = net.ReadUInt(5)
		local f = {}
		for _ = 1, c do
			local n = net.ReadUInt(4)
			local x = net.ReadInt(16) / Q
			local y = net.ReadInt(16) / Q
			f[n] = { x, y }
		end
		frames[i] = { t, f }
	end
	local events = {}
	local ne = net.ReadUInt(9)
	for i = 1, ne do
		local t = net.ReadUInt(16) / 1000
		local kind = net.ReadUInt(2)
		local a = net.ReadUInt(4)
		local b = net.ReadUInt(5)
		local force = net.ReadUInt(8) / 0.7
		events[i] = { t, kind, a, b, force }
	end
	return frames, events
end

 
function Codec.WriteBalls(pos, poches)
	for n = 0, 15 do
		local p = pos[n]
		net.WriteBool(p ~= nil)
		if p then
			net.WriteInt(math.Clamp(round(p[1]), -32767, 32767), 16)
			net.WriteInt(math.Clamp(round(p[2]), -32767, 32767), 16)
		else
			net.WriteUInt(math.Clamp(poches[n] or 0, 0, 7), 3)
		end
	end
end

function Codec.ReadBalls()
	local pos, poches = {}, {}
	for n = 0, 15 do
		if net.ReadBool() then
			pos[n] = { net.ReadInt(16) / Q, net.ReadInt(16) / Q }
		else
			local k = net.ReadUInt(3)
			if k > 0 then poches[n] = k end
		end
	end
	return pos, poches
end

