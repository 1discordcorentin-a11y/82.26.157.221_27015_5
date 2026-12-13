-- oink.industries
-- lua source: addons/mrp_miner/lua/mrp_miner/cl_core.lua






local M = MRP_Miner

M.Bag = M.Bag or { xp = 0 }
M.Bag.coal = M.Bag.coal or 0       
for _, kind in ipairs(M.Kinds) do
	M.Bag[kind] = M.Bag[kind] or {}
	for i = 1, M.ORES do M.Bag[kind][i] = M.Bag[kind][i] or 0 end
end

net.Receive("mrp_miner.Bag", function()
	local before = M.Bag.xp
	M.Bag.xp = net.ReadUInt(32)
	 
	if M.BagReceived and M.Bag.xp > before then hook.Run("MRP_Miner.XPGained", M.Bag.xp - before, before, M.Bag.xp) end
	M.BagReceived = true
	for i = 1, M.ORES do
		M.Bag.raw[i] = net.ReadUInt(16)
		M.Bag.crushed[i] = net.ReadUInt(16)
		M.Bag.ingot[i] = net.ReadUInt(16)
	end
	M.Bag.coal = net.ReadUInt(16)
	hook.Run("MRP_Miner.BagChanged")
end)

 
M.MyTalents = M.MyTalents or {}

net.Receive("mrp_miner.Talents", function()
	local n = net.ReadUInt(8)
	local ranks = {}
	for i = 1, n do
		local r = net.ReadUInt(4)
		local t = M.Talents[i]
		if t and r > 0 then ranks[t.id] = r end
	end
	M.MyTalents = ranks
	M.MyBonus = net.ReadUInt(8)
	hook.Run("MRP_Miner.TalentsChanged")
	hook.Run("MRP_Miner.BagChanged")
end)

function M.Send(ent, id)
	net.Start("mrp_miner.Act")
		net.WriteEntity(ent)
		MRP.Net.WriteString(id, 16)
	net.SendToServer()
end

 
local function counts(kind, k)
	if not kind then return true end
	if kind == "ore" then return k ~= "ingot" end
	return kind == k
end

function M.BagTotal(kind)
	local n = 0
	for _, k in ipairs(M.Kinds) do
		if counts(kind, k) then
			for i = 1, M.ORES do n = n + M.Bag[k][i] end
		end
	end
	 
	if not kind then n = n + (M.Bag.coal or 0) end
	return n
end

function M.MyLevel()
	return M.LevelFromXP(M.Bag.xp)
end

 
function M.BagValue(kind)
	local v = 0
	for _, k in ipairs(M.Kinds) do
		if counts(kind, k) then
			for i = 1, M.ORES do v = v + math.floor(M.SellPrice(LocalPlayer(), k, i) * M.Bag[k][i]) end
		end
	end
	return v
end

 
function M.BagLine(kind)
	local parts = {}
	for i, o in ipairs(M.Ores) do
		local n = M.Bag[kind][i]
		if n > 0 then parts[#parts + 1] = o.name .. " " .. n end
	end
	return #parts > 0 and table.concat(parts, ", ") or nil
end

