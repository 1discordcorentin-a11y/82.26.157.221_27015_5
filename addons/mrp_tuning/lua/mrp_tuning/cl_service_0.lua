-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/cl_service.lua








MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning

T.Service = T.Service or {}

local S = T.Service
local Draw = MRP.Draw

S.Current = S.Current or nil    

net.Receive("mrp_tuning.Service", function()
	local car = net.ReadEntity()

	if not net.ReadBool() then
		S.Current = nil
		return
	end

	local from, dur = net.ReadFloat(), net.ReadFloat()
	net.ReadFloat()

	S.Current = { car = car, from = from, dur = math.max(dur, 0.1) }
end)

 
 
 
local card = { icon = "tool" }

hook.Add("HUDPaint", "mrp_tuning.Service", function()
	local job = S.Current
	if not job then return end

	local p = (CurTime() - job.from) / job.dur

	if p >= 1.05 or not IsValid(job.car) then
		S.Current = nil
		return
	end

	p = math.Clamp(p, 0, 1)

	local label = "Garage de service - réparation et plein"
	local left = math.max(0, math.ceil(job.dur * (1 - p)))
	local info = ("%d %% - %d s"):format(math.floor(p * 100), left)

	local font, small = MRP.Font.HudStrong, MRP.Font.HudMicro
	local lw, lh = MRP.TextSize(label, font)
	local iw = MRP.TextSize(info, small)

	local padX, padY = MRP.SH(14), MRP.SH(9)
	local barH = MRP.SH(6)
	local w = math.max(MRP.SH(360), lw + iw + padX * 3)
	local h = padY * 2 + lh + MRP.SH(8) + barH
	local x = math.floor((ScrW() - w) / 2)
	local y = math.floor(ScrH() * 0.78)

	if MRP.Sticker and MRP.Sticker.Card then
		card.tone, card.fracCol = MRP.Color.Primary, MRP.Color.Success
		card.title, card.sub, card.frac = label, info, p

		MRP.Sticker.Card("mrp_tuning.service", x, y, w, card)
		return
	end

	Draw.RoundedBox(x, y, w, h, MRP.SH(MRP.Radius.MD), MRP.Alpha(MRP.Color.Surface, 235))
	Draw.Text(label, font, x + padX, y + padY, MRP.Color.Text)
	Draw.Text(info, small, x + w - padX, y + padY + lh / 2, MRP.Color.TextMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

	local track = w - padX * 2
	local by = y + padY + lh + MRP.SH(8)

	Draw.RoundedBox(x + padX, by, track, barH, barH / 2, MRP.Color.ControlBgHover)
	Draw.GradientRounded(x + padX, by, math.max(barH, track * p), barH, barH / 2, MRP.Grad.Brand)
end)

