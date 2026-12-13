-- oink.industries
-- lua source: addons/mrp_bank/lua/mrp_bank/cl_terminal.lua














local NET = MRP_Bank.NET

local function merchantFrame(info)
	local f = vgui.Create("MRPFrame")
	f:SetTitle("Terminal de paiement")
	f:SetSubtitle("Le montant s'efface une fois réglé.")
	f:SetResponsiveSize(0.3, 0.4, 460, 360, 620, 460)
	f:Open()

	local amount = vgui.Create("MRPTextEntry", f.Body)
	amount:Dock(TOP)
	amount:SetPlaceholder("Montant à encaisser")
	amount:SetNumeric(true)
	amount:SetIcon("money")
	amount:SetSuffix("$")
	if info.price > 0 then amount:SetValue(tostring(info.price)) end

	local label = vgui.Create("MRPTextEntry", f.Body)
	label:Dock(TOP)
	label:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
	label:SetPlaceholder("Libellé affiché au client (facultatif)")
	label:SetIcon("edit")
	label:SetValue(info.label or "")

	local row = vgui.Create("MRPRow", f.Body)
	row:Dock(BOTTOM)
	row:SetAlign("right")

	local reset = row:Add("MRPButton")
	reset:SetLabel("Remettre à zéro")
	reset:SetVariant("ghost")
	reset:SizeToLabel()
	reset.DoClick = function()
		MRP_Bank.Send({ a = "term_set", ent = info.ent, price = 0, label = label:GetValue() })
		f:Close()
	end

	local ok = row:Add("MRPButton")
	ok:SetLabel("Afficher le montant")
	ok:SetIcon("check")
	ok:SizeToLabel()
	ok.DoClick = function()
		local price = math.floor(tonumber(amount:GetValue()) or 0)

		if price <= 0 then return MRP.Notify("Indiquez un montant.", "warning") end

		MRP_Bank.Send({ a = "term_set", ent = info.ent, price = price, label = label:GetValue() })
		f:Close()
	end
end

local function customerFrame(info)
	if info.price <= 0 then
		return MRP.Notify("Aucun montant n'est affiché sur ce terminal.", "info")
	end

	local f = vgui.Create("MRPFrame")
	f:SetTitle("Paiement par carte")
	f:SetSubtitle(info.label ~= "" and info.label or info.merchant)
	f:SetResponsiveSize(0.3, 0.42, 460, 380, 620, 500)
	f:Open()

	local total = vgui.Create("MRPLabel", f.Body)
	total:Dock(TOP)
	total:SetRole("MoneyLarge")
	total:SetText(MRP.Money(info.price))
	total:SetColor(MRP.Color.Text)

	local who = vgui.Create("MRPLabel", f.Body)
	who:Dock(TOP)
	who:SetRole("Body")
	who:SetColor(MRP.Color.TextSoft)
	who:SetText("Débité de votre compte courant, versé à " .. (info.merchant ~= "" and info.merchant or "ce commerçant") .. ".")
	who:SetWrap(true)

	local pin

	if info.pin then
		pin = vgui.Create("MRPTextEntry", f.Body)
		pin:Dock(TOP)
		pin:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)
		pin:SetPlaceholder("Code de la carte")
		pin:SetNumeric(true)
		pin:SetIcon("lock")
		pin:SetSecret(true)
	end

	local row = vgui.Create("MRPRow", f.Body)
	row:Dock(BOTTOM)
	row:SetAlign("right")

	local cancel = row:Add("MRPButton")
	cancel:SetLabel("Annuler")
	cancel:SetVariant("ghost")
	cancel:SizeToLabel()
	cancel.DoClick = function() f:Close() end

	local pay = row:Add("MRPButton")
	pay:SetLabel("Payer " .. MRP.Money(info.price))
	pay:SetVariant("success")
	pay:SetIcon("check")
	pay:SizeToLabel()
	pay.DoClick = function()
		MRP_Bank.Send({ a = "term_pay", ent = info.ent, version = info.version,
			pin = pin and string.sub(pin:GetValue(), 1, 4) or nil })
		f:Close()
	end
end







local requestFrame

local function payRequest(info)
	if IsValid(requestFrame) then requestFrame:Close() end
	if info.close then return end

	local f = vgui.Create("MRPFrame")
	f:SetTitle("Paiement par carte")
	f:SetSubtitle(info.merchant ~= "" and info.merchant or info.label)
	f:SetResponsiveSize(0.3, 0.42, 460, 380, 620, 520)
	f:Open()

	requestFrame = f

	local total = vgui.Create("MRPLabel", f.Body)
	total:Dock(TOP)
	total:SetRole("MoneyLarge")
	total:SetText(MRP.Money(info.price))
	total:SetColor(MRP.Color.Text)

	local what = vgui.Create("MRPLabel", f.Body)
	what:Dock(TOP)
	what:SetRole("Body")
	what:SetColor(MRP.Color.TextSoft)
	what:SetText(info.label .. " : débité de votre compte courant, avec votre carte.")
	what:SetWrap(true)

	if info.err and info.err ~= "" then
		local err = vgui.Create("MRPLabel", f.Body)
		err:Dock(TOP)
		err:DockMargin(0, MRP.S(MRP.Space.SM), 0, 0)
		err:SetRole("Body")
		err:SetColor(MRP.Color.Danger)
		err:SetText(info.err)
		err:SetWrap(true)
	end

	local pin

	if info.pin then
		pin = vgui.Create("MRPTextEntry", f.Body)
		pin:Dock(TOP)
		pin:DockMargin(0, MRP.S(MRP.Space.MD), 0, 0)
		pin:SetPlaceholder("Code de la carte")
		pin:SetNumeric(true)
		pin:SetIcon("lock")
		pin:SetSecret(true)
	end

	local row = vgui.Create("MRPRow", f.Body)
	row:Dock(BOTTOM)
	row:SetAlign("right")

	local cancel = row:Add("MRPButton")
	cancel:SetLabel("Annuler")
	cancel:SetVariant("ghost")
	cancel:SizeToLabel()
	cancel.DoClick = function()
		MRP_Bank.Send({ a = "term_req", req = info.req, accept = false })
		f:Close()
	end

	local pay = row:Add("MRPButton")
	pay:SetLabel("Payer " .. MRP.Money(info.price))
	pay:SetVariant("success")
	pay:SetIcon("check")
	pay:SizeToLabel()
	pay.DoClick = function()
		MRP_Bank.Send({ a = "term_req", req = info.req, accept = true,
			pin = pin and string.sub(pin:GetValue(), 1, 4) or nil })
		f:Close()
	end

	timer.Simple(info.ttl or 60, function() if IsValid(f) then f:Close() end end)
end

net.Receive(NET.Terminal, function()
	local info = MRP.Net.ReadTable(4096)
	if not istable(info) then return end

	if info.req then return payRequest(info) end

	if info.mine then merchantFrame(info) else customerFrame(info) end
end)

 
 
 
 
 
 
 
 

function MRP_Bank.DrawTerminal(ent)
	local eye = EyePos()
	local dist = eye:DistToSqr(ent:GetPos())

	if dist > 300 * 300 then return end

	local price = ent:GetPrice()
	if price <= 0 then return end

	local K = MRP.S(1)
	local surf = MRP_Bank.TerminalScreen
	local origin, ang, _, _, _, normal = MRP_Bank.Surface(ent, surf, surf.canvasW)

	 
	if (eye - origin):Dot(normal) > 0 then
		local w, h = surf.canvasW * K, surf.canvasH * K

		cam.Start3D2D(origin + normal * 0.004, ang, surf.width / surf.canvasW / K)
			MRP.Draw.Box(0, 0, w, h, MRP.Color.Base)
			MRP.Draw.Box(0, 0, w, 4 * K, MRP.Color.Primary)
			MRP.Draw.Text("À PAYER", MRP.Font.Label, 24 * K, 32 * K, MRP.Color.TextSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			MRP.Draw.Text(MRP.Money(price), MRP.Font.MoneyLarge, 24 * K, 88 * K, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

			local label = ent:GetLabel()
			if label ~= "" then
				MRP.Draw.Text(MRP.Truncate(label, MRP.Font.Caption, 180 * K), MRP.Font.Caption, w - 20 * K, 32 * K,
					MRP.Color.TextMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			end
		cam.End3D2D()
	end
end


 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 
local HOLO_W, HOLO_H = 270, 128        
local HOLO_SIZE = 11                   
local HOLO_LIFT = 7.5                  
local HOLO_RANGE = 380
local PAID_TIME = 3

local beamMat = Material("sprites/light_glow02_add")

function MRP_Bank.DrawTerminalHolo(ent)
	local eye = EyePos()
	local dist2 = eye:DistToSqr(ent:GetPos())

	if dist2 > HOLO_RANGE * HOLO_RANGE then return end

	local price = ent:GetPrice()
	 
	local paidAt = ent.GetPaidAt and ent:GetPaidAt() or 0
	local paid = paidAt > 0 and CurTime() - paidAt < PAID_TIME

	if price <= 0 and not paid then return end

	local t = RealTime()
	local K = MRP.S(1)

	 
	ent.mrpHolo = MRP.Approach(ent.mrpHolo or 0, 1, MRP.Speed.Slow)

	local flick = math.random() < 0.015 and 0.55 or 1
	local alpha = ent.mrpHolo * flick * (0.88 + 0.12 * math.sin(t * 7))

	local surf = MRP_Bank.TerminalScreen
	local screenCenter = MRP_Bank.ModelPoint(ent, surf.origin + surf.right * (surf.width / 2)
		+ surf.down * (surf.width * surf.canvasH / surf.canvasW / 2))

	local base = screenCenter + Vector(0, 0, HOLO_LIFT)
	local look = (eye - base):Angle()
	 
	 
	 
	local yawAng = Angle(0, look.y + 90, 90)
	local rightW = Angle(0, look.y + 90, 0):Forward()

	local scale = HOLO_SIZE / HOLO_W
	local height = HOLO_H * scale
	local topLeft = base + Vector(0, 0, height) - rightW * (HOLO_SIZE / 2)

	local col = paid and MRP.Color.Success or MRP.Brand.Peach

	 
	 
	 
	local q1, q2 = screenCenter - rightW * 0.9, screenCenter + rightW * 0.9
	local q3, q4 = base + rightW * (HOLO_SIZE / 2), base - rightW * (HOLO_SIZE / 2)
	local beam = MRP.Alpha(col, 26 * alpha)

	render.SetColorMaterial()
	render.DrawQuad(q1, q2, q3, q4, beam)
	render.DrawQuad(q4, q3, q2, q1, beam)

	render.SetMaterial(beamMat)
	render.DrawSprite(screenCenter + Vector(0, 0, 0.2), 3, 3, MRP.Alpha(col, 180 * alpha))

	cam.Start3D2D(topLeft, yawAng, scale / K)
		local w, h = HOLO_W * K, HOLO_H * K

		MRP.Draw.RoundedBox(0, 0, w, h, MRP.Radius.LG * K, MRP.Alpha(MRP.Brand.Ink, 150 * alpha))
		MRP.Draw.Outline(0, 0, w, h, MRP.Radius.LG * K, math.max(1, 1.5 * K), MRP.Alpha(col, 220 * alpha))

		 
		local gap = 5 * K
		local off = (t * 30 * K) % gap

		for y = off, h - 2 * K, gap do
			MRP.Draw.Box(4 * K, y, w - 8 * K, math.max(1, K), MRP.Alpha(MRP.Brand.Peach, 16 * alpha))
		end

		local ink = MRP.Alpha(MRP.Brand.Paper, 250 * alpha)
		local soft = MRP.Alpha(MRP.Brand.Peach, 230 * alpha)

		if paid then
			MRP.Icon("check", w / 2 - 24 * K, 14 * K, 48 * K, MRP.Alpha(MRP.Color.Success, 250 * alpha))
			MRP.Draw.Text("Paiement accepté", MRP.Font.H2, w / 2, 94 * K, ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		else
			local label = ent:GetLabel()

			MRP.Draw.Text(label ~= "" and MRP.Upper(MRP.Truncate(label, MRP.Font.SmallStrong, 240 * K)) or "PAIEMENT",
				MRP.Font.SmallStrong, w / 2, 20 * K, soft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			 
			 
			MRP.Draw.Text(MRP.Money(price), MRP.Font.Display, w / 2, 55 * K, ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			MRP.Draw.Text("{touche:+use} pour payer par carte", MRP.Font.BodyStrong, w / 2, 106 * K, soft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	cam.End3D2D()
end

