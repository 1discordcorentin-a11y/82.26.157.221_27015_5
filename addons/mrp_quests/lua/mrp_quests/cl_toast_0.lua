-- oink.industries
-- lua source: addons/mrp_quests/lua/mrp_quests/cl_toast.lua


















MRP_Quests = MRP_Quests or {}

local cvSound = CreateClientConVar("mrp_quests_sound", "1", true, false,
	"Joue un son quand une quête se termine")

local HOLD = 5.5

local push

 
 
 

 
 
net.Receive("mrp_quests.Feat", function()
	local who = net.ReadEntity()
	local title = net.ReadString()
	local nick = IsValid(who) and who:Nick() or "Quelqu'un"

	chat.AddText(MRP.Brand.Peach, "[Succès] ", MRP.Color.OverlayText, nick,
		MRP.Color.OverlaySoft, " a décroché ", MRP.Brand.Peach, "« " .. title .. " »",
		MRP.Color.OverlaySoft, ".")
end)

net.Receive("mrp_quests.Done", function()
	local packet = MRP.Net.ReadTable(8000)

	if not istable(packet) then return end

	push(packet)

	hook.Run("MRP_Quests.Finished", packet)

	 
	 
	MRP_Quests.Ask()
end)

 
 
 

local function paint(card, x, y, w, h, alpha)
	local current = card.data
	local pad = MRP.SH(10)

	local radius = MRP.SH(MRP.Radius.LG)

	MRP.Draw.Shadow(x, y, w, h, radius, MRP.Elevation.World)
	MRP.Draw.RoundedBox(x, y, w, h, radius, MRP.Alpha(MRP.Color.OverlayBg, 250 * alpha))
	MRP.Draw.Outline(x, y, w, h, radius, MRP.SH(MRP.Stroke.Hair), MRP.Fade(MRP.Color.OverlayBorder, alpha))

	









	surface.SetAlphaMultiplier(alpha)

	MRP.Draw.Spark(x, y, MRP.Spark.Small)

	local box = MRP.SH(28)
	local ix = x + pad
	local iy = y + (h - box) * 0.5

	MRP.Draw.GradientRounded(ix, iy, box, box, MRP.SH(MRP.Radius.MD), MRP.Grad.Brand)
	MRP.Icon(current.icon or "star", ix + (box - MRP.SH(12)) * 0.5, iy + (box - MRP.SH(12)) * 0.5, MRP.SH(12),
		MRP.Color.OverlayInk)

	surface.SetAlphaMultiplier(1)

	local tx = ix + box + MRP.SH(9)
	local label = current.kind == "achievement" and "SUCCÈS DÉBLOQUÉ"
		or (current.kind == "gang" and "QUÊTE D'ORGANISATION" or "QUÊTE TERMINÉE")

	if current.tier and current.tier > 0 then
		label = ("PALIER %d"):format(current.tier)
	end

	 
	 
	if current.step then
		label = ("ÉTAPE %d/%d FRANCHIE"):format(current.step, current.steps or current.step)
	end

	draw.SimpleText(label, MRP.Font.HudMicro, tx, y + pad,
		MRP.Alpha(MRP.Brand.Peach, 255 * alpha),
		TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	draw.SimpleText(MRP.Truncate(current.title or "", MRP.Font.HudTitle, x + w - pad - MRP.SH(14) - tx),
		MRP.Font.HudTitle, tx, y + pad + MRP.SH(12),
		MRP.Alpha(MRP.Color.OverlayText, 255 * alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

	local gain = MRP_Quests.RewardText(current)

	if gain ~= "" then
		draw.SimpleText(gain, MRP.Font.HudText, tx, y + pad + MRP.SH(28),
			MRP.Alpha(MRP.Color.Success, 255 * alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	 
	 
	if current.rarity == "epic" or current.rarity == "legend" then
		local s = MRP.SH(12)
		MRP.Icon("star", x + w - pad - MRP.SH(4.5) - s / 2, y + pad + MRP.SH(3) - s / 2, s,
			MRP.Alpha(MRP.Brand.Peach, 220 * alpha))
	end
end

local function size()
	 
	return MRP.SH(237), MRP.SH(58)
end

function push(packet)
	if not MRP.Moment then return end

	MRP.Moment.Push({
		hold = packet.step and 3.5 or HOLD,
		data = packet,
		size = size,
		paint = paint,
		show = function()
			if cvSound:GetBool() then
				MRP.Play(packet.kind == "achievement" and "Brand" or "Success", true)
			end
		end,
	})
end

