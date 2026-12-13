-- oink.industries
-- lua source: addons/mrp_style/lua/mrp_style/cl_state.lua







local S = MRP_Style

S.Mine = S.Mine or {}
S.MineAll = S.MineAll or false

net.Receive("mrp_style.Mine", function()
	S.MineAll = net.ReadBool()

	table.Empty(S.Mine)

	for _ = 1, net.ReadUInt(10) do
		local id = MRP.Net.ReadString(S.MaxId)
		if S.ById[id] then S.Mine[id] = true end
	end

	hook.Run("MRP_Style.MineChanged")
end)

 
function S.IsMine(id)
	if id == "" then return true end

	return S.MineAll or S.Mine[id] == true
end

 
function S.MyWorn(kind)
	local lp = LocalPlayer()

	return IsValid(lp) and S.Worn(lp, kind) or ""
end

function S.SendBuy(item)
	local price = S.PriceFor(LocalPlayer(), item)
	if not price then return end

	net.Start("mrp_style.Buy")
		MRP.Net.WriteString(item.id, S.MaxId)
		net.WriteUInt(price, 32)
	net.SendToServer()
end

function S.SendWear(kind, id)
	net.Start("mrp_style.Wear")
		MRP.Net.WriteString(kind, 8)
		MRP.Net.WriteString(id or "", S.MaxId)
	net.SendToServer()
end

 
function S.RequestWardrobe()
	net.Start("mrp_style.Wardrobe")
	net.SendToServer()
end

concommand.Add("mrp_style", function() S.RequestWardrobe() end)

net.Receive("mrp_style.Open", function()
	local mode = MRP.Net.ReadString(12)
	local kinds = MRP.Net.ReadString(32)
	local title = MRP.Net.ReadString(S.MaxTitle)

	local set = {}
	for part in string.gmatch(kinds, "[^,]+") do set[part] = true end

	S.OpenShop(mode == "shop" and "shop" or "wardrobe", set, title)
end)

