-- oink.industries
-- lua source: addons/mrp_sreport/lua/mrp_sreport/cl_messages.lua




















local T = MRP_SReport

local function phrase(id, ...) return slib.getLang("sreport", sReport.config.language, id, ...) end

 
 
 

 
T.TypesMessages = {
	created_report = "success",
	report_been_claimed = "info",
	reached_max_reports_limit = "danger",
	min_comment_reached = "danger",
	max_comment_reached = "danger",
	select_a_player = "danger",
	the_reporter_left = "info",
	added_to_a_sit = "info",
	you_removed_from_sit = "info",
	the_sit_now_finished = "info",
	closed_sit_no_staff = "warning",
	closed_sit_afk_staff = "warning",
	person_already_in_a_sit = "warning",
	person_invited_to_sit = "success",
	sit_cooldown = "warning",
	no_sit_targets = "warning",
	havent_set_sitpos = "warning",
}

 
function T.TypeMessage(texte)
	for id, kind in pairs(T.TypesMessages) do
		local modele = phrase(id)

		if modele and modele ~= id then
			local motif = "^" .. string.PatternSafe(modele):gsub("%%%%s", "(.-)") .. "$"
			if texte:find(motif) then return kind end
		end
	end

	return "info"
end

function T.Annoncer(texte)
	texte = string.Trim(tostring(texte or ""))
	if texte == "" then return end

	MRP.Notify({ title = "Signalement", text = texte, kind = T.TypeMessage(texte), icon = "flag" })
end

local function recepteur(len, ply)
	local orig = T.RecepteurOrigine
	if not orig then return end

	local prefixe = sReport.config.chat_prefix
	local addText = chat.AddText

	chat.AddText = function(...)
		local a = { ... }

		if istable(prefixe) and a[2] == prefixe[2] then
			T.Annoncer(a[4])
			return
		end

		return addText(...)
	end

	local ok, err = xpcall(orig, debug.traceback, len, ply)
	chat.AddText = addText

	if not ok then ErrorNoHalt("[mrp_sreport] " .. tostring(err) .. "\n") end
end

T.Recepteur = recepteur

 
 
 

local function touche(role)
	local k = sReport.config.sit_invite_keys and sReport.config.sit_invite_keys[role]
	if not k then return nil, nil end

	return string.gsub(tostring(k[1] or ""), "[%[%]]", ""), k[2]
end

local function repondre(sit, oui)
	net.Start("sReport:Networking")
		net.WriteUInt(2, 3)
		net.WriteUInt(3, 2)
		net.WriteUInt(sit, 16)
		net.WriteBool(oui)
	net.SendToServer()
end

T.Repondre = repondre

 
local function largeurPastille(cle, label)
	local font = MRP.Font.HudStrong
	local pad = MRP.SH(10)

	return MRP.TextWidth(cle, font) + MRP.TextWidth(label, font) + pad * 3
end

 
local function pastille(x, cy, cle, label, fond, encre)
	local font = MRP.Font.HudStrong
	local pad = MRP.SH(10)
	local kw = MRP.TextWidth(cle, font) + pad
	local w = largeurPastille(cle, label)
	local h = MRP.SH(24)

	MRP.Draw.RoundedBox(x - w, cy - h / 2, w, h, MRP.SH(MRP.Radius.SM), fond)
	MRP.Draw.Text(cle, font, x - w + pad / 2 + kw / 2, cy, encre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	MRP.Draw.Text(label, font, x - w + kw + pad / 2, cy, encre, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

function T.Inviter(ply, sit)
	if IsValid(sitsinviteframe) then sitsinviteframe:Remove() end
	if not IsValid(ply) then return end

	local oui, ouiKey = touche("accept")
	local non, nonKey = touche("decline")
	local texte = phrase("person_seeks_assistance", MRP_SReport.Nom(ply))

	local p = vgui.Create("Panel")
	p:SetSize(MRP.SH(460), MRP.SH(64))
	p:SetPos(ScrW() / 2 - p:GetWide() / 2, ScrH() - p:GetTall() - MRP.SH(120))
	p:SetMouseInputEnabled(false)
	p:SetKeyboardInputEnabled(false)
	p.mrpSit = sit

	local fini = false

	local function clore(reponse)
		if fini then return end
		fini = true

		repondre(sit, reponse)
		if IsValid(p) then p:Remove() end
	end

	p.Repondre = clore

	p.Think = function()
		if ouiKey and input.IsKeyDown(ouiKey) then clore(true) end
		if nonKey and input.IsKeyDown(nonKey) then clore(false) end
	end

	p.Paint = function(_, w, h)
		local r = MRP.SH(MRP.Radius.LG)
		local pad = MRP.SH(12)
		local box = MRP.SH(40)

		MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.OverlayBg)
		MRP.Draw.Outline(0, 0, w, h, r, MRP.SH(MRP.Stroke.Hair), MRP.Color.OverlayBorder)

		MRP.Draw.RoundedBox(pad, (h - box) / 2, box, box, MRP.SH(MRP.Radius.MD), MRP.Color.OverlayRaise)
		local ic = MRP.SH(20)
		MRP.Icon("users", pad + (box - ic) / 2, (h - ic) / 2, ic, MRP.Color.OverlayText)

		local cy = h / 2
		local pw = math.max(oui and largeurPastille(oui, "Rejoindre") or 0, non and largeurPastille(non, "Refuser") or 0)

		 
		 
		if oui then pastille(w - pad, cy - MRP.SH(13), oui, "Rejoindre", MRP.Color.Primary, MRP.Color.TextOnBrand) end
		if non then pastille(w - pad, cy + MRP.SH(13), non, "Refuser", MRP.Color.OverlayRaise, MRP.Color.OverlayText) end

		local tx = pad + box + MRP.SH(10)
		local tw = w - pad - pw - tx - MRP.SH(10)

		MRP.Draw.Text(MRP.Truncate(phrase("sit_invite"), MRP.Font.HudMicro, tw), MRP.Font.HudMicro, tx, cy - MRP.SH(2),
			MRP.Color.OverlayMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		MRP.Draw.Text(MRP.Truncate(texte, MRP.Font.HudTitle, tw), MRP.Font.HudTitle, tx, cy + MRP.SH(1),
			MRP.Color.OverlayText, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	sitsinviteframe = p
	surface.PlaySound("ui/hint.wav")

	return p
end

 
 
 

function T.PoserMessages()
	local actuel = net.Receivers and net.Receivers["sreport:networking"]

	if actuel and actuel ~= recepteur then
		T.RecepteurOrigine = actuel
		net.Receive("sReport:Networking", recepteur)
	end

	if sReport.sits then sReport.sits.InvitePopup = T.Inviter end
end

