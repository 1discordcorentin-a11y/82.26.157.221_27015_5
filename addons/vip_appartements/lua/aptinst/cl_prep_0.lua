-- oink.industries
-- lua source: addons/vip_appartements/lua/aptinst/cl_prep.lua








 
MRP.IconImage("plan", MRP.IconFile("plan", "heist_plan.png"))

local UI = AptInst.UI
local send = AptInst.Send

local frame

local function priceText(p)
	if p.price <= 0 then return "Gratuite" end
	if p.currency == "gold" then return AptInst.FormatPrice(p.price) end
	return MRP.Money(p.price)
end

local function card(column, p, buying)
	local c = column:Add("MRPPanel")
	c:SetVariant("surface")
	c:SetRadius(MRP.Radius.MD)
	c:SetTall(MRP.S(112))

	local desc = vgui.Create("MRPLabel", c)
	desc:SetRole("Small")
	desc:SetColor(MRP.Color.TextMuted)
	desc:SetWrap(true)
	desc:SetText(p.desc)

	 
	 
	local btn
	if not p.ready and not p.off then
		btn = vgui.Create("MRPButton", c)
		btn:SetButtonSize("sm")
		btn:SetVariant("primary")
		btn:SetLabel("Acheter " .. priceText(p))
		btn:SetIcon(p.currency == "gold" and "gold" or "wallet")
		btn:SizeToLabel()
		btn:SetEnabled(not buying)
		btn.DoClick = function()
			MRP.Confirm("Préparer le prochain coup",
				("%s, pour %s.\n\n%s\n\nElle servira à votre prochain braquage, banque ou bijouterie, et à toute votre équipe ; elle s'use alors.")
					:format(p.name, priceText(p), p.desc),
				function() send("prep_buy", { id = p.id, price = p.price }) end,
				{ confirmLabel = "Payer " .. priceText(p) })
		end
	end

	c.PerformLayout = function(_, w, h)
		local pad = MRP.S(MRP.Space.MD)
		local top = pad + MRP.S(26)
		local right = IsValid(btn) and (btn:GetWide() + MRP.S(MRP.Space.MD)) or 0
		desc:SetPos(pad + MRP.S(30), top)
		desc:SetSize(w - pad * 2 - MRP.S(30) - right, h - top - pad)
		if IsValid(btn) then btn:SetPos(w - pad - btn:GetWide(), (h - btn:GetTall()) / 2) end
	end

	c.PaintOver = function(_, w)
		local pad = MRP.S(MRP.Space.MD)
		local s = MRP.S(22)
		MRP.Icon(p.icon, pad, pad, s, p.ready and MRP.Color.Success or MRP.Color.TextSoft)
		MRP.Draw.Text(p.name, MRP.Font.BodyStrong, pad + MRP.S(30), pad + s / 2, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		if p.ready then
			MRP.Draw.Text("Prête", MRP.Font.SmallStrong, w - pad, pad + s / 2, MRP.Color.Success, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		elseif p.off then
			MRP.Draw.Text("Plus en vente", MRP.Font.SmallStrong, w - pad, pad + s / 2, MRP.Color.TextMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
	end
end

local function build(data)
	local first = not IsValid(frame)
	if first then
		frame = vgui.Create("MRPFrame")
		frame:SetIcon("plan")
		frame:SetTitle("Préparation des coups")
		frame:SetResponsiveSize(0.42, 0.74, 620, 560, 880, 900)
	end
	frame:SetSubtitle("Pour votre prochain braquage, et toute votre équipe")

	if IsValid(frame.AptBody) then frame.AptBody:Remove() end
	local body = vgui.Create("Panel", frame.Body)
	body:Dock(FILL)
	frame.AptBody = body

	local column = UI.scroller(body)
	UI.balances(column)
	UI.hint(column, "Chaque préparation donne un avantage à la banque comme à la bijouterie, jamais la réussite. Au départ du coup, un braqueur qui la détient la met en jeu pour toute l'équipe, et elle s'use. Une de chaque au plus.")

	for _, p in ipairs(data.preps or {}) do card(column, p, data.buying) end

	if first then frame:Open() end
end

net.Receive("AptInst.Prep", function()
	local data = MRP.Net.ReadTable()
	if istable(data) then build(data) end
end)

hook.Add("AptInst.ShellChanged", "AptInst.Prep", function()
	if IsValid(frame) then frame:Close() end
end)

