-- oink.industries
-- lua source: addons/mrp_f4/lua/mrp_f4/cl_data.lua












MRP_F4 = MRP_F4 or {}

local CFG = MRP_F4.Config

 
 
 

 
 
function MRP_F4.ObjectID(member)
	if not istable(member) then return nil end

	return member.command or member.ent or member.entity or member.name
end

 
 
 
function MRP_F4.PlayerLevel(ply)
	if ply.getLevel then return ply:getLevel() end

	return ply:getDarkRPVar("level")
end

 
function MRP_F4.Money(amount)
	amount = tonumber(amount) or 0

	if DarkRP and DarkRP.formatMoney then
		return DarkRP.formatMoney(amount)
	end

	return MRP.Money(amount)
end

 
function MRP_F4.Wallet()
	return LocalPlayer():getDarkRPVar("money") or 0
end

 
 
 
function MRP_F4.WeaponClass(item)
	local class = item and item.entity
	if not isstring(class) or class == "" then return nil end

	local swep = weapons.Get(class)
	if not swep or not swep.IsTFAWeapon then return nil end
	if not vgui.GetControlTable("MRPWeaponView") then return nil end

	return class
end

 
function MRP_F4.FirstModel(member)
	local model = member and member.model

	if istable(model) then return model[1] end

	return model
end

 
 
 

 
local function textOf(v, ...)
	if isfunction(v) then v = v(...) end

	return isstring(v) and v ~= "" and v or nil
end

 
 
function MRP_F4.BetaLifted(member)
	return MRP.Jobs and MRP.Jobs.BetaOuverte and MRP.Jobs.BetaOuverte(member) == true or false
end

 
 
 
 
 
 
 
 
function MRP_F4.JobConditions(member, ply)
	local out = {}

	if not istable(member) then return out end

	if istable(member.mrpConditions) then
		for _, c in ipairs(member.mrpConditions) do
			local text = textOf(c.long) or textOf(c.court)

			if text and isfunction(c.test) then
				out[#out + 1] = { text = text, met = c.test(ply) == true }
			end
		end
	elseif member.customCheck and not member.customCheck(ply) then
		local text = textOf(member.CustomCheckFailMsg, ply, member.team)

		if text then out[#out + 1] = { text = string.TrimRight(text, "."), met = false } end
	end

	local level = tonumber(member.level)

	if level and level > 1 then
		local own = MRP_F4.PlayerLevel(ply)

		out[#out + 1] = {
			text = MRP_F4.T("RequiresLevel", { level = string.Comma(level) }),
			met = own ~= nil and own >= level,
		}
	end

	return out
end

 
 
local function shortReason(member, ply)
	for _, c in ipairs(istable(member.mrpConditions) and member.mrpConditions or {}) do
		if isfunction(c.test) and not c.test(ply) then
			local text = textOf(c.court)
			if text then return text end
		end
	end

	local text = textOf(member.CustomCheckFailMsg, ply, member.team)

	return text and string.TrimRight(text, ".") or MRP_F4.L.Unavailable
end

 
 
 
local playerBlock








local function jobBlock(member, ply)
	if MRP.Jobs and MRP.Jobs.PasseDroit and MRP.Jobs.PasseDroit(ply) then
		local reason = playerBlock(member, ply)
		return reason, false, reason ~= nil
	end

	return playerBlock(member, ply)
end

 
playerBlock = function(member, ply)
	 
	 
	local closed = hook.Run("MRP_F4.JobBlock", member, ply)

	if isstring(closed) then return closed, false end

	local current = member.team ~= nil and ply:Team() == member.team

	 
	if isstring(member.mrpF4Raison) and member.mrpF4Raison ~= "" and not current then
		return member.mrpF4Raison, false
	end

	 
	local beta = MRP_F4.BetaLifted(member)

	local check = member.customCheck
	local from = member.NeedToChangeFrom

	if not beta and check and not check(ply) then
		return shortReason(member, ply), not MRP_F4.Opt("metiers_indisponibles", true)
	end

	if from then
		local team = ply:Team()
		local ok = istable(from) and table.HasValue(from, team) or from == team

		if not ok then
			return MRP_F4.L.Unavailable, not MRP_F4.Opt("metiers_autre_origine", false)
		end
	end

	local level = member.level

	if level and not beta then
		local own = MRP_F4.PlayerLevel(ply)

		if own and own < level then
			return MRP_F4.T("RequiresLevel", { level = string.Comma(level) }),
				not MRP_F4.Opt("metiers_indisponibles", true)
		end
	end

	 
	local max = tonumber(member.max) or 0

	if max >= 1 and not current and member.team and #team.GetPlayers(member.team) >= max then
		return MRP_F4.L.Full or "Complet", false
	end

	return nil, false
end






local function sortMembers(list)
	table.sort(list, function(a, b)
		local sa = a.job.sortOrder or 100
		local sb = b.job.sortOrder or 100

		if sa == sb then return (a.job.team or 0) < (b.job.team or 0) end

		return sa < sb
	end)
end

 
 
 
function MRP_F4.JobCategories()
	local ply = LocalPlayer()
	local out = {}

	local categories = DarkRP.getCategories()["jobs"] or {}

	for _, category in ipairs(categories) do
		if not category.canSee or category.canSee(ply) then
			local members = {}

			for _, member in ipairs(category.members or {}) do
				local reason, hide, bypass = jobBlock(member, ply)

				if not hide then
					members[#members + 1] = { job = member, reason = reason, bypass = bypass }
				end
			end

			if #members > 0 then
				sortMembers(members)

				out[#out + 1] = {
					name = category.name,
					expanded = category.startExpanded ~= false,
					color = category.color,
					members = members,
				}
			end
		end
	end

	return out
end

 
function MRP_F4.FavoriteJobs()
	local ply = LocalPlayer()
	local out = {}

	for _, category in ipairs(DarkRP.getCategories()["jobs"] or {}) do
		if not category.canSee or category.canSee(ply) then
			for _, member in ipairs(category.members or {}) do
				if MRP_F4.IsFavorite(MRP_F4.ObjectID(member)) then
					local reason, hide, bypass = jobBlock(member, ply)

					if not hide then
						out[#out + 1] = { job = member, reason = reason, bypass = bypass }
					end
				end
			end
		end
	end

	sortMembers(out)

	return out
end

 
 
 
 
 
 
 

MRP_F4.Shop = {
	{
		id = "entities", label = MRP_F4.L.Entities, icon = "box",
		hook = "canBuyCustomEntity",
		buy = function(item) RunConsoleCommand("darkrp", item.cmd) end,
	},
	{
		id = "weapons", label = MRP_F4.L.Guns, icon = "weapon",
		hook = "canBuyPistol", priceKey = "pricesep",
		buy = function(item) RunConsoleCommand("darkrp", "buy", item.name) end,
	},
	 
	 
	 
	 
	 
	 
	 
	{
		id = "ammo", label = MRP_F4.L.Ammo, icon = "ammo",
		hook = "canBuyAmmo",
		buy = function(item) RunConsoleCommand("darkrp", "buyammo", item.id) end,
	},
	{
		id = "food", label = MRP_F4.L.Food, icon = "food",
		 
		 
		source = function() return DarkRP.getFoodItems and DarkRP.getFoodItems() or nil end,
		buy = function(item) RunConsoleCommand("darkrp", "buyfood", item.name) end,
	},
}

 
function MRP_F4.ShopSection(id)
	for _, section in ipairs(MRP_F4.Shop) do
		if section.id == id then return section end
	end
end

 
function MRP_F4.ItemPrice(item, section, override)
	if override then return override end

	local base = item[section.priceKey or "price"]

	if item.getPrice then
		local ok, value = pcall(item.getPrice, LocalPlayer(), base)
		if ok and value then return value end
	end

	return base or 0
end

 
 
 
 
local function itemBlock(item, section, ply)
	local check = item.customCheck

	 
	 
	 
	 
	if check and not check(ply) then
		return nil, true
	end

	local allowed = item.allowed

	 
	 
	if istable(allowed) and not table.IsEmpty(allowed)
		and not table.HasValue(allowed, ply:Team()) then
		return nil, true
	end

	 
	 
	 
	local canBuy, suppress, message, price

	if section.hook then
		canBuy, suppress, message, price = hook.Call(section.hook, nil, ply, item)

		if canBuy == false and suppress then return nil, true end
	end

	local level = item.level

	if level then
		local own = MRP_F4.PlayerLevel(ply)

		if own and own < level then
			return MRP_F4.T("RequiresLevel", { level = string.Comma(level) }),
				not MRP_F4.Opt("articles_indisponibles", true)
		end
	end

	if section.hook then
		if canBuy == false then
			return message or MRP_F4.L.Unavailable, not MRP_F4.Opt("articles_indisponibles", true), price
		end

		return nil, false, price
	end

	return nil, false
end

 
 
 
 
function MRP_F4.ItemCategories(id)
	local section = MRP_F4.ShopSection(id)
	if not section then return {} end

	local ply = LocalPlayer()
	local out = {}

	local categories

	if section.source then
		local items = section.source()
		if not items then return {} end

		categories = { { name = section.label, members = items } }
	else
		categories = DarkRP.getCategories()[id] or {}
	end

	for _, category in ipairs(categories) do
		if not category.canSee or category.canSee(ply) then
			local members = {}

			for _, item in ipairs(category.members or {}) do
				local reason, hide, price = itemBlock(item, section, ply)

				if not hide then
					members[#members + 1] = {
						item = item,
						reason = reason,
						price = MRP_F4.ItemPrice(item, section, price),
					}
				end
			end

			if #members > 0 then
				table.sort(members, function(a, b)
					local sa = a.item.sortOrder or 100
					local sb = b.item.sortOrder or 100

					if sa == sb then return (a.item.name or "") < (b.item.name or "") end

					return sa < sb
				end)

				out[#out + 1] = { name = category.name, members = members }
			end
		end
	end

	return MRP_F4.GroupCategories(out)
end

 
 
 
 
function MRP_F4.GroupCategories(categories)
	local groups, lastList = MRP_F4.ShopLayout()
	local merged, byName = {}, {}

	for _, cat in ipairs(categories) do
		local name = groups[cat.name] or cat.name
		local into = byName[name]

		if not into then
			into = { name = name, members = {} }
			byName[name] = into
			merged[#merged + 1] = into
		end

		for _, entry in ipairs(cat.members) do
			into.members[#into.members + 1] = entry
		end
	end

	local last = {}
	for i, name in ipairs(lastList) do last[name] = i end

	local out = {}

	for _, cat in ipairs(merged) do
		if not last[cat.name] then out[#out + 1] = cat end
	end

	for _, name in ipairs(lastList) do
		if byName[name] then out[#out + 1] = byName[name] end
	end

	return out
end

 
function MRP_F4.FavoriteItems(id)
	local out = {}

	for _, category in ipairs(MRP_F4.ItemCategories(id)) do
		for _, entry in ipairs(category.members) do
			if MRP_F4.IsFavorite(MRP_F4.ObjectID(entry.item)) then
				out[#out + 1] = entry
			end
		end
	end

	return out
end

 
 
 

 
 
function MRP_F4.StaffRank(ply)
	local rank = MRP_F4.StaffRanks()[string.lower(ply:GetUserGroup())]
	if not rank then return nil end

	 
	if hook.Run("MRP.HidePlayer", ply) == true then return nil end

	 
	 
	if MRP_F4.Opt("staff_service_seul", false) then
		local A = MRP_Admin
		if not (A and isfunction(A.IsOnDuty) and A.IsOnDuty(ply)) then return nil end
	end

	return rank
end

 
function MRP_F4.StaffOnline()
	local out = {}

	for _, ply in player.Iterator() do
		local rank = MRP_F4.StaffRank(ply)

		if rank then out[#out + 1] = { ply = ply, rank = rank } end
	end

	return out
end

