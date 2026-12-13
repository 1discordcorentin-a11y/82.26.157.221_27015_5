-- oink.industries
-- lua source: addons/mrp_pass/lua/mrp_pass/cl_toast.lua

















MRP_Pass = MRP_Pass or {}

local cvSound = CreateClientConVar("mrp_pass_sound", "1", true, false,
	"Joue un son quand un palier du passe tombe")

local HOLD = 5.5

local push

hook.Add("MRP_Pass.Given", "mrp_pass.toast", function(list)
	local cat = MRP_Pass.GetCatalog()

	if not cat or #list == 0 then return end

	if #list > 3 then
		local vip, top = 0, 0

		for _, g in ipairs(list) do
			if g.track == "vip" then vip = vip + 1 end
			top = math.max(top, g.index)
		end

		push({
			track = vip > 0 and "vip" or "free",
			head = ("PALIER %d"):format(top),
			title = ("%d récompenses du passe"):format(#list),
			gain = vip > 0 and ("dont %d de la piste Ultra"):format(vip) or "piste gratuite",
			icon = "sparkle",
		})

		return
	end

	for _, g in ipairs(list) do
		local reward = cat.tiers[g.index] and cat.tiers[g.index][g.track]

		if reward then
			push({
				track = g.track,
				head = ("PALIER %d%s"):format(g.index, g.track == "vip" and ", Ultra" or ""),
				title = MRP_Pass.RewardName(reward, g.track),
				gain = MRP_Pass.RewardKind({ kind = reward.kind, track = g.track }),
				icon = MRP_Pass.RewardIcon(reward),
			})
		end
	end
end)

local function paint(card, x, y, w, h, alpha)
	local current = card.data
	local pad = MRP.SH(10)
	local radius = MRP.SH(MRP.Radius.LG)
	local grad = current.track == "vip" and MRP.Grad.Rarity[5] or MRP.Grad.Brand

	MRP.Draw.Shadow(x, y, w, h, radius, MRP.Elevation.World)
	MRP.Draw.RoundedBox(x, y, w, h, radius, MRP.Alpha(MRP.Color.OverlayBg, 250 * alpha))
	MRP.Draw.Outline(x, y, w, h, radius, MRP.SH(MRP.Stroke.Hair), MRP.Fade(MRP.Color.OverlayBorder, alpha))

	




	surface.SetAlphaMultiplier(alpha)

	MRP.Draw.Spark(x, y, MRP.Spark.Small)

	local box = MRP.SH(28)
	local ix, iy = x + pad, y + (h - box) * 0.5

	MRP.Draw.GradientRounded(ix, iy, box, box, MRP.SH(MRP.Radius.MD), grad)
	MRP.Icon(current.icon or "star", ix + (box - MRP.SH(12)) * 0.5, iy + (box - MRP.SH(12)) * 0.5, MRP.SH(12),
		MRP.Color.OverlayInk)

	surface.SetAlphaMultiplier(1)

	local tx = ix + box + MRP.SH(9)
	local headCol = current.track == "vip" and MRP.Color.Rarity[5] or MRP.Brand.Peach

	draw.SimpleText(current.head, MRP.Font.HudMicro, tx, y + pad,
		MRP.Alpha(headCol, 255 * alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	draw.SimpleText(MRP.Truncate(current.title or "", MRP.Font.HudTitle, x + w - pad - tx),
		MRP.Font.HudTitle, tx, y + pad + MRP.SH(12),
		MRP.Alpha(MRP.Color.OverlayText, 255 * alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	if current.gain and current.gain ~= "" then
		draw.SimpleText(current.gain, MRP.Font.HudText, tx, y + pad + MRP.SH(28),
			MRP.Alpha(MRP.Color.OverlaySoft, 255 * alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end
end

local function size()
	 
	return MRP.SH(252), MRP.SH(58)
end

function push(data)
	if not MRP.Moment then return end

	MRP.Moment.Push({
		hold = HOLD,
		data = data,
		size = size,
		paint = paint,
		show = function()
			if cvSound:GetBool() then MRP.Play(data.track == "vip" and "Brand" or "Success", true) end
		end,
	})
end

