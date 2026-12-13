-- oink.industries
-- lua source: addons/mrp_jobranks/lua/mrp_jobranks/cl_hud.lua

























local J = MRP_JobRanks
local Draw = MRP.Draw

local function cache() return MRP.Overlay and MRP.Overlay.Active() end

 
 
 
function J.Etat(ply)
	if not IsValid(ply) or not istable(JobRanks) or not ply.GetJobRankTableID then return end

	local job = ply:GetJobRankTableID()
	local tbl = job and JobRanks[job]
	if not tbl or (tbl.MaxJobRank or 1) <= 1 then return end

	local rang = ply:GetNWInt("jobrank", 0)
	if rang <= 0 then return end

	local nom = tbl.NameRanks and tbl.NameRanks[rang] or ("Grade " .. rang)

	if rang >= tbl.MaxJobRank then
		return { titre = nom, sous = "Grade le plus haut" }
	end

	local suivant = tbl.NameRanks and tbl.NameRanks[rang + 1] or ("grade " .. (rang + 1))

	if tbl.DisableProgression or tbl.DisableTimeProgression
		or (tbl.RankDisableProgression and tbl.RankDisableProgression[rang + 1]) then
		return { titre = nom, sous = suivant .. " sur décision" }
	end

	local depuis = tbl.ReqRanks[rang] or 0
	local vers = tbl.ReqRanks[rang + 1]
	if not vers then return { titre = nom } end

	local temps = (JBR_OwnData and JBR_OwnData[job]) or depuis
	local frac = math.Clamp((temps - depuis) / math.max(1, vers - depuis), 0, 1)
	local reste = math.max(0, vers - temps)

	return {
		titre = nom,
		sous = reste > 0 and (suivant .. " dans " .. MRP.FormatDuration(reste)) or (suivant .. " imminent"),
		frac = frac,
	}
end

 
 
 
local function ancre(w, h)
	local cfg = MRP_HUD and MRP_HUD.Config
	local m = MRP.SH(cfg and cfg.MarginX or 28)

	return ScrW() - m - w, m
end

 
MRP_HUD = MRP_HUD or {}
MRP_HUD.GradeRect = MRP_HUD.GradeRect or { x = 0, y = 0, w = 0, h = 0, visible = false }

 
 
 
hook.Add("MRP.NotifyTop", "MRP_JobRanks.Grade", function()
	if MRP_HUD.ColumnBottom then return end

	local gr = MRP_HUD.GradeRect
	if gr.visible then return gr.y + gr.h + MRP.SH(MRP.Space.SM) end
end)

 
local carte = {}

function J.DessinerGrade()
	MRP_HUD.GradeRect.visible = false

	if cache() then return end
	if JobRanksConfig and JobRanksConfig.HUD == false then return end

	local me = LocalPlayer()
	if not IsValid(me) or not me:Alive() then return end

	local etat = J.Etat(me)
	if not etat then return end

	





	local St = MRP.Sticker

	if St and St.Card then
		local w = MRP.SH(220)
		local x, y = ancre(w, 0)

		carte.icon, carte.tone = "shield", MRP.Color.Primary
		carte.title, carte.sub = etat.titre, etat.sous
		carte.frac, carte.fracCol = etat.frac, MRP.Color.Primary
		 
		 
		carte.fit = true

		local h, cx, cw = St.Card("mrp_jobranks", x, y, w, carte)

		local gr = MRP_HUD.GradeRect
		gr.x, gr.y, gr.w, gr.h, gr.visible = cx or x, y, cw or w, h, true

		return
	end

	 
	 
	local pad = MRP.SH(7)
	local box = MRP.SH(24)
	local w = MRP.SH(200)
	local barre = etat.frac and MRP.SH(9) or 0
	local h = pad * 2 + box + barre
	local x, y = ancre(w, h)
	local r = MRP.SH(MRP.Radius.LG)

	local gr = MRP_HUD.GradeRect
	gr.x, gr.y, gr.w, gr.h, gr.visible = x, y, w, h, true

	Draw.RoundedBox(x, y, w, h, r, MRP.Color.OverlayBg)
	Draw.Outline(x, y, w, h, r, MRP.SH(MRP.Stroke.Hair), MRP.Color.OverlayBorder)

	Draw.RoundedBox(x + pad, y + pad, box, box, MRP.SH(MRP.Radius.MD), MRP.Color.Primary)
	local ic = MRP.SH(13)
	MRP.Icon("shield", x + pad + (box - ic) / 2, y + pad + (box - ic) / 2, ic, MRP.Color.OverlayInk)

	local tx = x + pad + box + MRP.SH(MRP.Space.SM)
	local tw = w - (tx - x) - pad

	if etat.sous then
		draw.SimpleText(MRP.Truncate(etat.titre, MRP.Font.HudStrong, tw), MRP.Font.HudStrong, tx, y + pad - MRP.SH(1), MRP.Color.OverlayText)
		draw.SimpleText(MRP.Truncate(etat.sous, MRP.Font.HudText, tw), MRP.Font.HudText, tx, y + pad + MRP.SH(12), MRP.Color.OverlayMuted)
	else
		draw.SimpleText(MRP.Truncate(etat.titre, MRP.Font.HudStrong, tw), MRP.Font.HudStrong, tx, y + pad + box / 2,
			MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	if etat.frac then
		local by = y + pad + box + MRP.SH(5)
		local bw = w - pad * 2
		local bh = MRP.SH(4)

		Draw.RoundedBox(x + pad, by, bw, bh, bh / 2, MRP.Color.OverlayTrack)
		Draw.RoundedBox(x + pad, by, math.max(bh, bw * etat.frac), bh, bh / 2, MRP.Color.Primary)
	end
end

function J.PoserClient()
	hook.Remove("HUDPaint", "DrawRanksInfo")
	hook.Add("HUDPaint", "MRP_JobRanks.Grade", J.DessinerGrade)
end

function J.ClientEnPlace()
	local t = hook.GetTable().HUDPaint or {}
	return t.DrawRanksInfo == nil and t["MRP_JobRanks.Grade"] == J.DessinerGrade
end

