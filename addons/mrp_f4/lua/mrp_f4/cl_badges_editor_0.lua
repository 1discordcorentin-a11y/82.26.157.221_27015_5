-- oink.industries
-- lua source: addons/mrp_f4/lua/mrp_f4/cl_badges_editor.lua
















local B = MRP_F4.Badges

local NET_SAVE, NET_DELETE, NET_MOVE = "mrp_f4.BadgeSave", "mrp_f4.BadgeDelete", "mrp_f4.BadgeMove"

 
local M = {
	Row = 84, Preview = 200,
	Tile = 96, Swatch = 30,
	Stage = 124,
}

 
local function jobNames(cmds)
	local want, out = {}, {}

	for _, c in ipairs(cmds or {}) do want[c] = true end

	for _, job in SortedPairs(RPExtraTeams or {}) do
		if job.command and want[string.lower(job.command)] then out[#out + 1] = job.name end
	end

	return out
end

local function jobsLine(cmds, inline)
	local names = jobNames(cmds)

	if #names == 0 then return inline and "posé sur aucun métier" or "Posé sur aucun métier" end

	return ("%d métier%s : %s"):format(#names, #names > 1 and "s" or "", table.concat(names, ", "))
end

 
local function heading(parent, text)
	local p = vgui.Create("Panel", parent)
	p:Dock(TOP)
	p:SetTall(MRP.S(30))
	p:DockMargin(0, MRP.S(MRP.Space.MD), 0, MRP.S(MRP.Space.XS))
	p.Paint = function(_, w, h)
		MRP.Draw.Text(text, MRP.Font.SmallStrong, 0, h / 2, MRP.Color.TextSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	return p
end

local function send(name, fn)
	net.Start(name)
	fn()
	net.SendToServer()
end

 
 
 

 
 
function B.OpenForm(entry)
	local palette = (MRP.JobBadge and MRP.JobBadge.Palette) or { { r = 237, g = 107, b = 82 } }

	local draft = entry and table.Copy(entry) or {
		id = 0, text = "", style = "pastille", color = table.Copy(palette[1]), jobs = {},
	}

	local frame = vgui.Create("MRPFrame")
	frame:SetTitle(entry and ("Modifier « " .. entry.text .. " »") or "Nouveau badge")
	frame:SetSubtitle("Texte, style, couleur, puis les métiers qui le portent")
	frame:SetSize(MRP.S(760), MRP.S(840))
	frame:Open()

	local body = frame.Body

	local function drawable()
		local d = B.Drawable({
			text = draft.text ~= "" and draft.text or "Badge",
			style = draft.style, color = draft.color,
		})

		return d
	end

	 
	 
	 
	local stage = vgui.Create("Panel", body)
	stage:Dock(TOP)
	stage:SetTall(MRP.S(M.Stage))
	stage.Paint = function(self, w, h)
		local r = MRP.S(MRP.Radius.LG)

		MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Color.ControlBg)

		local cw, ch = MRP.S(150), MRP.S(96)
		local cx, cy = (w - cw) / 2, h - ch - MRP.S(14)

		MRP.Draw.RoundedBox(cx, cy, cw, ch, MRP.S(MRP.Radius.LG), MRP.Color.Surface)
		MRP.Draw.Outline(cx, cy, cw, ch, MRP.S(MRP.Radius.LG), MRP.S(MRP.Stroke.Hair), MRP.Color.Border)
		MRP.Draw.Circle(cx + cw / 2, cy + MRP.S(38), MRP.S(24), MRP.Color.SurfaceHover)
		MRP.Draw.RoundedBox(cx + cw / 2 - MRP.S(36), cy + MRP.S(70), MRP.S(72), MRP.S(9), MRP.S(4), MRP.Color.SurfaceHover)

		local d = drawable()
		local bw = B.SizeOf(d)
		local T = MRP.JobBadge or {}

		B.DrawAt(self, d, cx + cw - bw / 2 + MRP.S(T.Out or 6), cy + MRP.S(T.Down or 3), 1)
	end

	 
	heading(body, "Texte")

	local text = vgui.Create("MRPTextEntry", body)
	text:Dock(TOP)
	text:SetPlaceholder("Nouveau, Tendance, Double paie...")
	text:SetUpdateOnType(true)
	text:SetValue(draft.text or "")
	text:SetSuffix("14 max")
	text.OnValueChange = function(_, value)
		value = tostring(value or "")

		if (utf8.len(value) or 0) > B.MaxText then
			value = string.sub(value, 1, (utf8.offset(value, B.MaxText + 1) or (#value + 1)) - 1)
			text:SetText(value)
			text.Entry:SetCaretPos(#value)
		end

		draft.text = value
	end

	 
	heading(body, "Style")

	local styles = vgui.Create("Panel", body)
	styles:Dock(TOP)
	styles:SetTall(MRP.S(M.Tile))

	local tiles = {}

	for _, s in ipairs(B.StyleChoices) do
		local tile = vgui.Create("DButton", styles)
		tile:SetText("")
		tile:SetCursor("hand")
		tile.m_style = s
		tile.DoClick = function()
			MRP.Play("Tab")
			draft.style = s.value
		end
		tile.Paint = function(self, w, h)
			local on = MRP.Motion(self, "on", draft.style == s.value and 1 or 0, MRP.Speed.Fast)
			local hover = MRP.Motion(self, "hover", self:IsHovered() and 1 or 0, MRP.Speed.Fast)
			local r = MRP.S(MRP.Radius.MD)

			MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Mix(MRP.Color.ControlBg, MRP.Color.ControlBgHover, hover))
			MRP.Draw.Outline(0, 0, w, h, r, MRP.S(on > 0.5 and MRP.Stroke.Thin or MRP.Stroke.Hair),
				MRP.Mix(MRP.Color.Border, MRP.Color.Primary, on))

			local d = drawable()
			d.style = s.value

			B.DrawAt(self, d, w / 2, h * 0.42, 0.9)

			MRP.Draw.Text(s.label, MRP.Font.SmallStrong, w / 2, h - MRP.S(14), MRP.Mix(MRP.Color.TextSoft, MRP.Color.Text, on),
				TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end

		tiles[#tiles + 1] = tile
	end

	styles.PerformLayout = function(_, w, h)
		local gap = MRP.S(MRP.Space.SM)
		local tw = (w - gap * (#tiles - 1)) / #tiles

		for i, tile in ipairs(tiles) do
			tile:SetPos((i - 1) * (tw + gap), 0)
			tile:SetSize(tw, h)
		end
	end

	 
	heading(body, "Couleur")

	local colors = vgui.Create("Panel", body)
	colors:Dock(TOP)
	colors:SetTall(MRP.S(M.Swatch + 6))

	for i, c in ipairs(palette) do
		local sw = vgui.Create("DButton", colors)
		sw:SetText("")
		sw:SetCursor("hand")
		sw:SetSize(MRP.S(M.Swatch), MRP.S(M.Swatch))
		sw:SetPos((i - 1) * MRP.S(M.Swatch + 10) + MRP.S(3), MRP.S(3))
		sw.DoClick = function() draft.color = { r = c.r, g = c.g, b = c.b } end
		sw.Paint = function(self, w, h)
			local cur = draft.color or {}
			local on = MRP.Motion(self, "on", (cur.r == c.r and cur.g == c.g and cur.b == c.b) and 1 or 0, MRP.Speed.Fast)
			local hover = MRP.Motion(self, "hover", self:IsHovered() and 1 or 0, MRP.Speed.Fast)
			local inset = MRP.S(4) * on

			MRP.Draw.Circle(w / 2, h / 2, w / 2, MRP.Mix(MRP.Color.Border, MRP.Color.Text, math.max(on, hover * 0.4)))
			MRP.Draw.Circle(w / 2, h / 2, w / 2 - MRP.S(2) - inset, Color(c.r, c.g, c.b))
		end
	end

	 
	heading(body, "Métiers")

	local jobsRow = vgui.Create("Panel", body)
	jobsRow:Dock(TOP)
	jobsRow:SetTall(MRP.S(48))

	local pick = vgui.Create("MRPButton", jobsRow)
	pick:SetVariant("secondary")
	pick:SetIcon("users")
	pick:SetLabel("Choisir les métiers")
	pick:SizeToLabel()
	pick:Dock(LEFT)
	pick.DoClick = function()
		MRP.ChooseJobs("Métiers du badge", draft.jobs or {}, function(_, list)
			draft.jobs = {}
			for _, cmd in ipairs(list or {}) do draft.jobs[#draft.jobs + 1] = string.lower(cmd) end
		end, { subtitle = "Les métiers dont la carte porte ce badge.", confirmLabel = "Valider" })
	end

	local jobsText = vgui.Create("Panel", jobsRow)
	jobsText:Dock(FILL)
	jobsText:DockMargin(MRP.S(MRP.Space.MD), 0, 0, 0)
	jobsText.Paint = function(_, w, h)
		local line = MRP.Truncate(jobsLine(draft.jobs), MRP.Font.Small, w)
		MRP.Draw.Text(line, MRP.Font.Small, 0, h / 2, MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	 
	local foot = vgui.Create("Panel", body)
	foot:Dock(BOTTOM)
	foot:SetTall(MRP.S(52))

	local saveBtn = vgui.Create("MRPButton", foot)
	saveBtn:SetLabel(entry and "Enregistrer" or "Créer le badge")
	saveBtn:SetIcon("check")
	saveBtn:SizeToLabel()
	saveBtn:Dock(RIGHT)
	saveBtn.DoClick = function()
		local clean, why = B.Clean(draft)

		if not clean then
			return MRP.Notify({ title = "Badge incomplet", text = "Impossible d'enregistrer : " .. why .. ".", kind = "warning" })
		end

		clean.id = draft.id or 0

		send(NET_SAVE, function() MRP.Net.WriteTable(clean) end)
		frame:Close()
	end

	local cancel = vgui.Create("MRPButton", foot)
	cancel:SetVariant("ghost")
	cancel:SetLabel("Annuler")
	cancel:SizeToLabel()
	cancel:Dock(RIGHT)
	cancel:DockMargin(0, 0, MRP.S(MRP.Space.SM), 0)
	cancel.DoClick = function() frame:Close() end

	return frame
end

 
 
 

local function buildRow(list, b, index, count)
	local row = list:Add("DButton")
	row:SetText("")
	row:SetCursor("hand")
	row:SetTall(MRP.S(M.Row))
	row.DoClick = function() B.OpenForm(b) end

	row.Paint = function(self, w, h)
		local hover = MRP.Motion(self, "hover", self:IsHovered() and 1 or 0, MRP.Speed.Fast)
		local r = MRP.S(MRP.Radius.LG)
		local pw = MRP.S(M.Preview)

		MRP.Draw.RoundedBox(0, 0, w, h, r, MRP.Mix(MRP.Color.Surface, MRP.Color.SurfaceHover, hover * 0.6))
		MRP.Draw.Outline(0, 0, w, h, r, MRP.S(MRP.Stroke.Hair), MRP.Color.Border)

		B.DrawAt(self, B.Drawable(b), pw / 2, h / 2, 1.15)

		local x = pw + MRP.S(MRP.Space.SM)
		local room = w - x - self.m_btnW - MRP.S(MRP.Space.MD)

		MRP.Draw.Text(MRP.Truncate(b.text, MRP.Font.BodyStrong, room), MRP.Font.BodyStrong, x, h / 2 - MRP.S(12),
			MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		MRP.Draw.Text(MRP.Truncate(B.StyleLabel(b.style) .. ", " .. jobsLine(b.jobs, true), MRP.Font.Small, room),
			MRP.Font.Small, x, h / 2 + MRP.S(13), MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	local buttons = {}

	local function iconBtn(icon, tip, fn, enabled)
		local btn = vgui.Create("MRPIconButton", row)
		btn:SetIcon(icon)
		btn:SetButtonSize(38)
		btn:MRPTooltip(tip)
		btn:SetEnabled(enabled ~= false)
		btn.DoClick = fn
		buttons[#buttons + 1] = btn
	end

	iconBtn("arrowup", "Monter : passe devant les badges plus bas", function()
		send(NET_MOVE, function() net.WriteUInt(b.id, 16) net.WriteBool(true) end)
	end, index > 1)

	iconBtn("arrowdown", "Descendre", function()
		send(NET_MOVE, function() net.WriteUInt(b.id, 16) net.WriteBool(false) end)
	end, index < count)

	iconBtn("edit", "Modifier", function() B.OpenForm(b) end)

	iconBtn("trash", "Supprimer", function()
		MRP.Confirm("Supprimer le badge",
			"« " .. b.text .. " » disparaîtra de toutes les cartes de métier qui le portent.",
			function() send(NET_DELETE, function() net.WriteUInt(b.id, 16) end) end,
			{ confirmLabel = "Supprimer", variant = "danger" })
	end)

	local size, gap = MRP.S(38), MRP.S(MRP.Space.XS)

	row.m_btnW = #buttons * size + (#buttons - 1) * gap

	row.PerformLayout = function(self, w, h)
		local x = w - MRP.S(MRP.Space.MD) - self.m_btnW

		for _, btn in ipairs(buttons) do
			btn:SetPos(x, (h - size) / 2)
			x = x + size + gap
		end
	end

	return row
end

 
 
function B.OpenEditor()
	if IsValid(B.EditorFrame) then B.EditorFrame:MoveToFront() return end

	local frame = vgui.Create("MRPFrame")
	frame:SetTitle("Catalogue des badges")
	frame:SetSubtitle("Ils débordent du coin des cartes de métier du F4. Le plus haut passe devant.")
	frame:SetSize(MRP.S(820), MRP.S(700))
	frame:Open()

	B.EditorFrame = frame

	local head = vgui.Create("Panel", frame.Body)
	head:Dock(TOP)
	head:SetTall(MRP.S(52))
	head:DockMargin(0, 0, 0, MRP.S(MRP.Space.MD))

	local add = vgui.Create("MRPButton", head)
	add:SetLabel("Nouveau badge")
	add:SetIcon("plus")
	add:SizeToLabel()
	add:Dock(LEFT)
	add.DoClick = function()
		if #B.List() >= B.MaxItems then
			return MRP.Notify({ title = "Catalogue plein", text = B.MaxItems .. " badges au plus.", kind = "warning" })
		end

		B.OpenForm(nil)
	end

	local count = vgui.Create("Panel", head)
	count:Dock(FILL)
	count.Paint = function(_, w, h)
		local n = #B.List()
		MRP.Draw.Text(("%d badge%s sur %d"):format(n, n > 1 and "s" or "", B.MaxItems), MRP.Font.Small,
			w, h / 2, MRP.Color.TextMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	local list = vgui.Create("MRPScrollPanel", frame.Body)
	list:Dock(FILL)
	list:SetItemSpacing(MRP.Space.SM)

	local empty = vgui.Create("MRPEmptyState", frame.Body)
	empty:SetIcon("star")
	empty:SetTitle("Aucun badge")
	empty:SetDescription("Créez-en un avec « Nouveau badge ».")
	empty:SetVisible(false)

	local function fill()
		if not IsValid(list) then return end

		list:GetCanvas():Clear()

		local items = B.List()

		for i, b in ipairs(items) do buildRow(list, b, i, #items) end

		empty:SetVisible(#items == 0)
		list:SetVisible(#items > 0)
		if #items == 0 then empty:Dock(FILL) end
	end

	fill()

	MRP.Sync.OnChange(B.SyncKey, "mrp_f4.badges.editor", function()
		timer.Simple(0, fill)
	end)

	frame.OnRemove = function(self)
		MRP.Sync.StopListening(B.SyncKey, "mrp_f4.badges.editor")
		if IsValid(self.m_backdrop) then self.m_backdrop:Remove() end
	end

	return frame
end

concommand.Add("mrp_f4_badges", function() B.OpenEditor() end, nil, "Ouvre le catalogue des badges du menu F4")

