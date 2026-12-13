-- oink.industries
-- lua source: addons/mrp_shop/lua/mrp_shop/cl_shop.lua













local Shop = MRP_Shop

local STAR = "__star"    

Shop.STAR = STAR
Shop.CartMax = 12
Shop.Data = Shop.Data or nil    
Shop.Cart = Shop.Cart or {}     

 
 
 

function Shop.Ask()
	net.Start("mrp_shop.Ask")
	net.SendToServer()
end

function Shop.ItemByKey(key)
	for _, it in ipairs(Shop.Data and Shop.Data.items or {}) do
		if it.k == key then return it end
	end
end

function Shop.CartLine(key)
	for i, line in ipairs(Shop.Cart) do
		if line.k == key then return line, i end
	end
end

function Shop.CartRemove(key)
	local _, i = Shop.CartLine(key)
	if not i then return end

	table.remove(Shop.Cart, i)
	hook.Run("MRP_Shop.CartChanged")
end

net.Receive("mrp_shop.Catalog", function()
	local open = net.ReadBool()
	local admin = net.ReadBool()
	local items = MRP.Net.ReadTable(200000)

	 
	local vit = net.BytesLeft and net.BytesLeft() > 0 and MRP.Net.ReadTable(64000) or nil

	Shop.Data = { open = open, admin = admin, items = istable(items) and items or {}, vitrine = istable(vit) and vit or {} }

	 
	if not admin then Shop.AdminMode = false end

	 
	for i = #Shop.Cart, 1, -1 do
		local line = Shop.Cart[i]
		local it = Shop.ItemByKey(line.k)

		if not it or (it.o and #line.opts == 0) then table.remove(Shop.Cart, i) end
	end

	hook.Run("MRP_Shop.Catalog", Shop.Data)
end)

 
 
 

Shop.Vouchers = Shop.Vouchers or { skin = 0, half = 0 }
Shop.HalfVoucherMax = 500000

net.Receive("mrp_shop.Vouchers", function()
	Shop.Vouchers = { skin = net.ReadUInt(8), half = net.ReadUInt(8) }
	hook.Run("MRP_Shop.Vouchers", Shop.Vouchers)
end)

 
function Shop.VoucherFor(it)
	if not it or it.o or (it.w and it.w ~= "") then return nil end

	local v = Shop.Vouchers or {}

	if it.s == "skins" and (v.skin or 0) > 0 then return "skin" end

	local noBon = { vip = true, packs = true, organisation = true, org_weapons = true }
	local opts = it.x and it.x.opts and #it.x.opts > 0

	if (v.half or 0) > 0 and not noBon[it.s] and not opts and (it.p or 0) > 0 and it.p <= Shop.HalfVoucherMax then
		return "half"
	end
end

function Shop.RequestRedeem(key, kind)
	net.Start("mrp_shop.Redeem")
		MRP.Net.WriteString(key, 96)
		MRP.Net.WriteString(kind, 8)
	net.SendToServer()
end

net.Receive("mrp_shop.Result", function()
	local results = MRP.Net.ReadTable(16000) or {}
	local ok, ko = 0, {}

	for _, r in ipairs(results) do
		if r.ok then
			ok = ok + 1
			Shop.CartRemove(r.k)
		else
			ko[#ko + 1] = r
		end
	end

	Shop.Paying = false
	Shop.Result = { ok = ok, ko = ko, list = results, t = RealTime() }

	MRP.Play(#ko == 0 and "Success" or "Danger")

	 
	 
	 
	if not Shop.IsOpen() then
		if MRP.Notify then
			for _, r in ipairs(results) do MRP.Notify(r.m, r.ok and "success" or "danger") end
		end
	elseif not Shop.Screen:CartOpen() then
		for _, r in ipairs(results) do Shop.Notice(r.m, r.ok and "success" or "danger", r.ok and 5 or 8) end
	end

	hook.Run("MRP_Shop.Result", results)
end)

 
 
 
 
 
 
 
 
 

local NOTICE_MAX = 4
local notices = {}

local NOTICE_COLOR = { success = "Success", warning = "Warning", danger = "Danger", error = "Danger", info = "Info" }

 
function Shop.Notice(text, kind, life)
	text = tostring(text or "")
	if text == "" then return end

	local now = RealTime()
	local last = notices[#notices]

	if last and last.text == text and now < last.untilT then
		last.count = last.count + 1
		last.untilT = now + (tonumber(life) or 6)
		return
	end

	notices[#notices + 1] = { text = text, kind = kind, count = 1, born = now, untilT = now + (tonumber(life) or 6) }

	while #notices > NOTICE_MAX do table.remove(notices, 1) end
end

 
function Shop.PaintNotices(w)
	if #notices == 0 then return end

	local now = RealTime()
	local S = MRP.S
	local width = math.min(S(620), w - S(80))
	local pad, gap, radius = S(MRP.Space.MD), S(MRP.Space.SM), S(MRP.Radius.MD)
	local font = MRP.Font.BodyStrong
	local y = S(MRP.Space.XL)

	for i = #notices, 1, -1 do
		if now >= notices[i].untilT + MRP.Duration.Base then table.remove(notices, i) end
	end

	for _, n in ipairs(notices) do
		local fadeIn = math.Clamp((now - n.born) / MRP.Duration.Fast, 0, 1)
		local fadeOut = math.Clamp((n.untilT + MRP.Duration.Base - now) / MRP.Duration.Base, 0, 1)
		local alpha = math.min(fadeIn, fadeOut)

		local text = n.count > 1 and ("%s (x%d)"):format(n.text, n.count) or n.text
		local lines = MRP.WrapText(text, font, width - pad * 3 - S(6))
		surface.SetFont(font)
		local _, lh = surface.GetTextSize("Ag")
		local h = pad * 2 + lh * #lines
		local x = (w - width) / 2
		local accent = MRP.Color[NOTICE_COLOR[n.kind] or "Info"] or MRP.Color.Info

		MRP.Draw.RoundedBox(x, y, width, h, radius, MRP.Alpha(MRP.Color.Surface, 250 * alpha))
		MRP.Draw.Outline(x, y, width, h, radius, S(MRP.Stroke.Hair), MRP.Alpha(accent, 255 * alpha))
		MRP.Draw.RoundedBox(x + pad, y + pad, S(6), h - pad * 2, S(3), MRP.Alpha(accent, 255 * alpha))

		for li, line in ipairs(lines) do
			draw.SimpleText(line, font, x + pad * 2 + S(6), y + pad + (li - 1) * lh,
				MRP.Alpha(MRP.Color.Text, 255 * alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end

		y = y + h + gap
	end
end

hook.Add("MRP.NotifyOverlay", "mrp_shop", function(data)
	if not Shop.IsOpen() then return end

	local text = tostring(data.text or "")
	if text == "" then text = tostring(data.title or "") end
	if text == "" then return end

	Shop.Notice(text, data.kind, data.life)
	if MRP.Play then MRP.Play(data.kind == "success" and "Success" or (data.kind == "danger" or data.kind == "error") and "Danger" or "Warning") end

	return true
end)

 
 
 

 
 
function Shop.PriceOf(item, opts)
	if not item then return 0 end

	local x = item.x
	if not (x and x.opts) then return item.p end

	 
	local total = (item.o or x.from) and 0 or item.p

	for _, att in ipairs(opts or {}) do
		for _, o in ipairs(x.opts) do
			if o.a == att and not o.o then total = total + o.p end
		end
	end

	return total
end

 
 
function Shop.SkinsFor(class)
	local out = {}
	if not (Shop.Data and isstring(class)) then return out end

	local layout = Shop.Layout()

	for _, it in ipairs(Shop.Data.items or {}) do
		if it.s == "skins" and it.x and it.x.class == class and not it.r
			and not Shop.SectionOff(layout, "skins") and not Shop.Flags(layout, it.k).hide then
			out[#out + 1] = it
		end
	end

	return out
end

function Shop.CartAdd(key, opts)
	local line = Shop.CartLine(key)

	if line then
		line.opts = opts or {}
	else
		if #Shop.Cart >= Shop.CartMax then
			MRP.Play("Warning")
			return false, "Douze articles au plus par panier."
		end

		Shop.Cart[#Shop.Cart + 1] = { k = key, opts = opts or {} }
	end

	MRP.Play("Select")
	hook.Run("MRP_Shop.CartChanged")

	return true
end

function Shop.CartTotal()
	local total = 0

	for _, line in ipairs(Shop.Cart) do
		total = total + Shop.PriceOf(Shop.ItemByKey(line.k), line.opts)
	end

	return total
end

function Shop.Pay()
	if Shop.Paying or #Shop.Cart == 0 then return end

	Shop.Paying = true
	Shop.Result = nil

	local n = math.min(#Shop.Cart, Shop.CartMax)

	net.Start("mrp_shop.Buy")
		net.WriteUInt(n, 4)

		for i = 1, n do
			local line = Shop.Cart[i]
			local opts = line.opts or {}

			MRP.Net.WriteString(line.k, 96)
			net.WriteUInt(math.Clamp(Shop.PriceOf(Shop.ItemByKey(line.k), opts), 0, 4294967295), 32)
			net.WriteUInt(math.min(#opts, 31), 5)

			for j = 1, math.min(#opts, 31) do MRP.Net.WriteString(opts[j], 64) end
		end
	net.SendToServer()

	 
	timer.Create("mrp_shop.Paying", 30, 1, function() Shop.Paying = false end)
end

 
 
 

function Shop.Balance()
	local s = MRP_Gold and MRP_Gold.Mien and MRP_Gold.Mien()
	if not s or not s.ok then return nil end

	return tonumber(s.coffre) or 0, tonumber(s.poche) or 0
end

 
function Shop.LocalWhy(item, price)
	if item.w and not item.o then return item.w end

	local coffre, poche = Shop.Balance()
	price = price or item.p

	 
	if coffre and item.s == "vip" then
		if price > coffre then
			return ("Il vous manque %s au coffre : l'Ultra se paie depuis le coffre."):format(MRP_Gold.Format(price - coffre))
		end

		return nil
	end

	 
	if coffre and price > coffre and price > poche then
		return ("Il vous manque %s."):format(MRP_Gold.Format(price - math.max(coffre, poche)))
	end
end

local function visible(layout, item)
	 
	 
	if Shop.AdminMode then return true end

	if item.r then return false end
	if Shop.SectionOff(layout, item.s) then return false end
	return not Shop.Flags(layout, item.k).hide
end

 
 
 
function Shop.Groups(catId, search)
	local layout = Shop.Layout()
	local data = Shop.Data
	if not data then return {} end

	local needle = search and search ~= "" and MRP.Fold(search) or nil
	local bySection = {}

	for _, it in ipairs(data.items) do
		if visible(layout, it) then
			local keep

			if needle then
				keep = string.find(MRP.Fold((it.n or "") .. " " .. (it.u or "")), needle, 1, true) ~= nil
			elseif catId == STAR then
				keep = Shop.Flags(layout, it.k).star == true
			else
				keep = Shop.CatOf(layout, it.s) == catId
			end

			if keep then
				bySection[it.s] = bySection[it.s] or {}
				table.insert(bySection[it.s], it)
			end
		end
	end

	local out = {}

	 
	 
	if not needle and catId ~= STAR then
		for _, sh in ipairs(data.vitrine and data.vitrine.shelves or {}) do
			if sh.cat == catId then
				local list = {}
				for _, k in ipairs(sh.keys or {}) do
					local it = Shop.ItemByKey(k)
					if it and visible(layout, it) then list[#list + 1] = it end
				end

				if #list > 0 then
					out[#out + 1] = { section = { id = "shelf_" .. sh.id, label = sh.label, icon = sh.icon, shelf = true }, items = list }
				end
			end
		end
	end

	for _, sec in ipairs(Shop.Sections) do
		local list = bySection[sec.id]

		if list then
			 
			local ranked = false
			for _, it in ipairs(list) do if it.ord then ranked = true break end end

			if ranked then
				for i, it in ipairs(list) do it._i = i end
				table.sort(list, function(a, b)
					local ra, rb = a.ord or 1000 + a._i, b.ord or 1000 + b._i
					if ra ~= rb then return ra < rb end
					return a._i < b._i
				end)
			end

			out[#out + 1] = { section = sec, items = list }
		end
	end

	return out
end

 
function Shop.VisibleCats()
	local layout = Shop.Layout()
	local data = Shop.Data
	local count = {}

	for _, it in ipairs(data and data.items or {}) do
		if visible(layout, it) then
			local c = Shop.CatOf(layout, it.s)
			count[c] = (count[c] or 0) + 1
		end
	end

	 
	for _, sh in ipairs(data and data.vitrine and data.vitrine.shelves or {}) do
		count[sh.cat] = (count[sh.cat] or 0) + #(sh.keys or {})
	end

	 
	 
	local out = { { id = STAR, label = "À la une", icon = "sparkle" } }

	for _, c in ipairs(layout.cats) do
		if count[c.id] then out[#out + 1] = c end
	end

	return out
end

 
 
 

function Shop.IsOpen()
	return IsValid(Shop.Screen) and not Shop.Screen.m_closing
end

 
 
 
 
function Shop.CountPackView(key)
	local id = isstring(key) and key:match("^packs:([%w_]+)$")
	if not id or id == "premium_launch" then return end

	net.Start("mrp_shop.PackView")
		MRP.Net.WriteString(id, 32)
	net.SendToServer()
end

function Shop.Open(opts)
	opts = opts or {}

	if not Shop.IsOpen() then
		if IsValid(Shop.Screen) then Shop.Screen:Remove() end

		Shop.Screen = vgui.Create("MRPShopScreen")
	end

	Shop.Screen.m_fromPause = opts.fromPause == true

	 
	 
	if opts.key then
		if Shop.ItemByKey(opts.key) then Shop.Screen:ShowItem(opts.key) else Shop.PendingKey = opts.key end
	end

	 
	 
	 
	if opts.cat then
		Shop.PendingCat = opts.cat
		Shop.Screen:ShowCat(opts.cat)
	end

	Shop.Ask()
	if MRP_Gold and MRP_Gold.DemanderSiVide then MRP_Gold.DemanderSiVide() end

	return Shop.Screen
end

function Shop.Close()
	if IsValid(Shop.Screen) then Shop.Screen:Close() end
end








local lastEscape = 0

function Shop.Escape()
	if not Shop.IsOpen() then return nil end

	local now = RealTime()
	if now - lastEscape < 0.15 then return false end
	lastEscape = now

	Shop.Screen:Back()

	return false
end

hook.Add("OnPauseMenuShow", "mrp_shop", function()
	if Shop.IsOpen() then return Shop.Escape() end
end)

 
 
 

local function register()
	if not MRP_Pause then return end

	 
	 
	MRP_Pause.ShopOpen = function()
		if not Shop.Enabled() then
			return MRP.Notify and MRP.Notify("La boutique est fermée pour le moment.", "warning")
		end

		Shop.Open({ fromPause = true })
	end

	 
	local page = MRP_Pause.Pages and MRP_Pause.Pages.shop
	if page and page.bare then MRP_Pause.Pages.shop = nil end
end

register()
hook.Add("Initialize", "mrp_shop.pause", function() register() end)

concommand.Add("mrp_shop", function() Shop.Open() end, nil, "Ouvre la boutique en jeu")






if MRP.Sync and MRP.Sync.OnChange then
	MRP.Sync.OnChange(Shop.PriceSyncKey, "mrp_shop.prices", function()
		timer.Create("mrp_shop.PricesChanged", 0.6, 1, function()
			if Shop.IsOpen() then Shop.Ask() end
		end)
	end)
end













local CELEBRATE_HOLD = 8
local SPARKS = 36

local function sparkColors()
	return { MRP.Brand.Peach, MRP.Brand.Coral, MRP.Color.Rarity and MRP.Color.Rarity[5] or MRP.Brand.Peach,
		MRP.Color.OverlayText }
end

local function celebrateSize()
	return MRP.SH(460), MRP.SH(100)
end

local function celebratePaint(card, x, y, w, h, alpha)
	local d = card.data
	local age = card.age or 0
	local pad = MRP.SH(14)
	local radius = MRP.SH(MRP.Radius.LG)

	MRP.Draw.Shadow(x, y, w, h, radius, MRP.Elevation.World)
	MRP.Draw.RoundedBox(x, y, w, h, radius, MRP.Alpha(MRP.Color.OverlayBg, 250 * alpha))
	MRP.Draw.Outline(x, y, w, h, radius, MRP.SH(MRP.Stroke.Hair), MRP.Fade(MRP.Color.OverlayBorder, alpha))

	surface.SetAlphaMultiplier(alpha)

	MRP.Draw.Spark(x, y, MRP.Spark.Size)

	 
	local beat = 1 + 0.1 * math.sin(age * 7) * math.max(0, 1 - age / 4)
	local box = MRP.SH(68) * beat
	local bx, by = x + pad + (MRP.SH(68) - box) / 2, y + (h - box) / 2

	MRP.Draw.GradientRounded(bx, by, box, box, MRP.SH(MRP.Radius.LG), MRP.Grad.Brand)
	local is = box * 0.46
	MRP.Icon("bag", bx + (box - is) / 2, by + (box - is) / 2, is, MRP.Color.OverlayInk)

	surface.SetAlphaMultiplier(1)

	local tx = x + pad + MRP.SH(68) + MRP.SH(14)
	local tw = x + w - pad - tx
	local gold = MRP.Color.Rarity and MRP.Color.Rarity[5] or MRP.Brand.Peach

	draw.SimpleText("MERCI POUR VOTRE SOUTIEN", MRP.Font.HudMicro, tx, y + pad,
		MRP.Alpha(MRP.Brand.Peach, 255 * alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	draw.SimpleText(MRP.Truncate(d.nick, MRP.Font.HudNumber, tw), MRP.Font.HudNumber, tx, y + pad + MRP.SH(13),
		MRP.Alpha(MRP.Color.OverlayText, 255 * alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	local lead = "vient de s'offrir "
	surface.SetFont(MRP.Font.HudStrong)
	local lw = surface.GetTextSize(lead)
	local ly = y + h - pad

	draw.SimpleText(lead, MRP.Font.HudStrong, tx, ly, MRP.Alpha(MRP.Color.OverlaySoft, 255 * alpha),
		TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
	draw.SimpleText(MRP.Truncate(d.what .. " !", MRP.Font.HudStrong, tw - lw), MRP.Font.HudStrong, tx + lw, ly,
		MRP.Alpha(gold, 255 * alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)

	 
	 
	if not card.sparks then
		local cols = sparkColors()
		card.sparks = {}

		for i = 1, SPARKS do
			card.sparks[i] = {
				x = math.Rand(0, 1), y = math.Rand(0.2, 0.8),
				vx = math.Rand(-1, 1), vy = math.Rand(-1.6, -0.6),
				s = math.Rand(0.5, 1.2), delay = math.Rand(0, 2.5), life = math.Rand(1.2, 2.2),
				col = cols[math.random(#cols)],
			}
		end
	end

	for _, p in ipairs(card.sparks) do
		local t = age - p.delay

		if t > 0 and t < p.life then
			local px = x + p.x * w + p.vx * MRP.SH(70) * t
			local py = y + p.y * h + p.vy * MRP.SH(90) * t + MRP.SH(120) * t * t
			local s = MRP.SH(14) * p.s * (1 - 0.4 * t / p.life)

			MRP.Icon("sparkle", px - s / 2, py - s / 2, s, MRP.Alpha(p.col, 255 * (1 - t / p.life) * alpha))
		end
	end
end

function Shop.Celebrate(nick, what)
	if not MRP.Moment then return end

	MRP.Moment.Push({
		hold = CELEBRATE_HOLD,
		data = { nick = nick, what = what },
		size = celebrateSize,
		paint = celebratePaint,
		show = function()
			MRP.Play("Brand", true)
			timer.Simple(0.35, function() MRP.Play("Success", true) end)
		end,
	})
end

 
 
local function ribbon(text, reverse)
	local chars = {}
	for _, code in utf8.codes(text) do chars[#chars + 1] = utf8.char(code) end

	local out, n = {}, math.max(#chars - 1, 1)

	for i, ch in ipairs(chars) do
		local t = (i - 1) / n
		if reverse then t = 1 - t end

		out[#out + 1] = MRP.Mix(MRP.Brand.Peach, MRP.Brand.Coral, t)
		out[#out + 1] = ch
	end

	return out
end

net.Receive("mrp_shop.Announce", function()
	local nick = MRP.Net.ReadString(64)
	local names = {}

	for i = 1, net.ReadUInt(3) do names[i] = MRP.Net.ReadString(64) end

	local more = net.ReadUInt(8)
	if #names == 0 then return end

	local what = names[1]

	if #names > 1 or more > 0 then
		local head = table.concat(names, ", ", 1, more > 0 and #names or #names - 1)
		local tail = more > 0 and ("%d autre%s"):format(more, more > 1 and "s" or "") or names[#names]
		what = head .. " et " .. tail
	end

	 
	 
	local gold = MRP.Color.Rarity and MRP.Color.Rarity[5] or MRP.Brand.Peach

	local line1 = ribbon("[BOUTIQUE] ")
	table.Add(line1, { MRP.Color.OverlayText, nick, MRP.Color.OverlaySoft, " vient de s'offrir ", gold, what,
		MRP.Brand.Coral, " !" })
	chat.AddText(unpack(line1))

	local line2 = ribbon("Un immense merci à ")
	line2[#line2 + 1] = MRP.Color.OverlayText
	line2[#line2 + 1] = nick
	table.Add(line2, ribbon(" pour son soutien : c'est grâce à vous que ModernlyRP continue de grandir !", true))
	chat.AddText(unpack(line2))

	Shop.Celebrate(nick, what)
end)

