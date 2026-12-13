-- oink.industries
-- lua source: addons/mrp_phone/lua/mrp_phone/apps/fil.lua













local P = MRP_Phone
local S = P.Social

local app = P.RegisterApp("fil", {
	name = "Le Fil",
	icon = "fil",
	accent = "framboise",
	order = 16,
	folder = "social",
	desc = "Le réseau social de la ville, sous pseudonyme.",
	available = function() return MRP_ID ~= nil end,
	rates = { post = 2, like = 0.25, handle = 2, delete = 1, upload = 2, photo = 0.15, comment = 2, comments = 0.3, uncomment = 1,
		purge = 2, ban = 2 },
})

MRP.RegisterPrivilege("mrp_phone_moderate", "admin", "Modérer Le Fil (supprimer des publications, des comptes, bannir de l'application)")

MRP.Settings.Register("mrp_phone", {
	key = "fil_cooldown", type = "number", default = 60, min = 10, max = 3600,
	label = "Le Fil : délai entre deux publications (s)",
})









MRP.Settings.Register("mrp_phone", {
	key = "fil_ban_durees", type = "rows", maxrows = 12, maxkey = 32, allowfree = true,
	default = {
		{ key = "1 heure", heures = 1 },
		{ key = "1 jour", heures = 24 },
		{ key = "7 jours", heures = 168 },
		{ key = "30 jours", heures = 720 },
		{ key = "Définitif", heures = 0 },
	},
	label = "Le Fil : durées de bannissement",
	help = "Les durées proposées au modérateur quand il bannit un joueur du Fil, dans cet ordre. 0 heure = définitif.",
	addlabel = "Ajouter une durée…", emptylabel = "Nouvelle durée : saisir son nom ci-dessous",
	keylabel = "Nom de la durée (ex. « 3 jours »), puis Entrée",
	columns = {
		{ key = "heures", label = "Durée", type = "number", min = 0, max = 87600, decimals = 0, default = 24, suffix = " h" },
	},
	options = CLIENT and function() return {} end or nil,
})

MRP.Settings.Register("mrp_phone", {
	key = "fil_bans", type = "action",
	label = "Le Fil : joueurs bannis",
	help = "La liste des joueurs bannis du Fil, avec la durée et le motif. Choisir un joueur propose de lever son bannissement.",
	button = "Voir les bannis", icon = "menu", variant = "secondary",
	onClick = CLIENT and function()
		net.Start("mrp_phone.FilBans")
		net.SendToServer()
	end or nil,
})

 
function P.FilBanDurations()
	local out = {}
	for _, r in ipairs(MRP.Settings.Get("mrp_phone", "fil_ban_durees") or {}) do
		if isstring(r.key) and r.key ~= "" then
			out[#out + 1] = { label = r.key, hours = math.max(0, math.floor(tonumber(r.heures) or 0)) }
		end
	end
	return out
end

 
function P.FilBanUntil(ends)
	ends = tonumber(ends) or 0
	if ends <= 0 then return "définitivement" end
	return os.date("jusqu'au %d/%m à %H:%M", ends)
end

local POST_MAX = 200
local FEED = 50
local COMMENT_MAX = 140    
local COMMENTS = 50        








P.FilPhoto = { W = 540, H = 960, Max = 220000, Chunk = 15000, Keep = 300 }
local PH = P.FilPhoto

 
local RESERVED = {
	police = true, admin = true, staff = true, modo = true, moderateur = true, modernlyrp = true,
	mairie = true, maire = true, gouvernement = true, officiel = true, support = true, systeme = true,
}

 
function P.ValidHandle(h)
	if not isstring(h) or not string.match(h, "^[%w_]+$") then return false, "Lettres, chiffres et _ seulement." end
	if #h < 3 or #h > 16 then return false, "Entre 3 et 16 caractères." end
	if RESERVED[string.lower(h)] then return false, "Ce pseudo est réservé." end
	return true
end

 
 
 

 









local segCache, segCount = {}, 0

local function trimTag(t)
	while true do
		local cut = string.match(t, "^(.-)\226\128[\128-\191]$") or string.match(t, "^(.-)\194[\160\171\187]$")
		if not cut then return t end
		t = cut
	end
end

local function glued(line, st)
	local before = string.sub(line, math.max(st - 3, 1), st - 1)
	return string.match(before, "[%w_\128-\255]$") ~= nil
		and not string.match(before, "\226\128[\128-\191]$") and not string.match(before, "\194[\160\171\187]$")
end

 
function P.FilSegments(line)
	local hit = segCache[line]
	if hit then return hit end

	local out, pos = {}, 1
	local function plain(a, b) if b >= a then out[#out + 1] = { string.sub(line, a, b), false } end end

	while true do
		local st = string.find(line, "[#@]", pos)
		if not st then break end

		local kind, body
		if string.sub(line, st, st) == "#" then
			body = string.match(line, "^#[%w_\128-\255]+", st)
			body = body and trimTag(body)
			if body and #body >= 2 then kind = "tag" end
		else
			body = string.match(line, "^@[%w_]+", st)
			if body and #body >= 4 and #body <= 17 then kind = "mention" end
		end

		if kind and not glued(line, st) then
			plain(pos, st - 1)
			out[#out + 1] = { body, kind }
			pos = st + #body
		else
			plain(pos, st)
			pos = st + 1
		end
	end
	plain(pos, #line)

	if segCount > 400 then segCache, segCount = {}, 0 end
	segCache[line], segCount = out, segCount + 1
	return out
end

 
function P.FilHasMark(text)
	for _, seg in ipairs(P.FilSegments(text or "")) do
		if seg[2] then return true end
	end
	return false
end

 
function P.FilTagsOf(text)
	local set = {}
	for _, seg in ipairs(P.FilSegments(text or "")) do
		if seg[2] == "tag" then set[string.lower(string.sub(seg[1], 2))] = true end
	end
	return set
end

 
function P.FilCleanTag(t)
	if not isstring(t) then return nil end
	t = string.gsub(t, "^#", "")
	if t == "" or #t > 40 then return nil end
	local segs = P.FilSegments("#" .. t)
	if #segs ~= 1 or segs[1][2] ~= "tag" or segs[1][1] ~= "#" .. t then return nil end
	return t
end

 
app.POST_MAX, app.FEED = POST_MAX, FEED
app.COMMENT_MAX, app.COMMENTS = COMMENT_MAX, COMMENTS

if SERVER then
	 
	include("mrp_phone/apps_sv/fil.lua")
	return
end

 
 
 

local Draw = MRP.Draw
local T = MRP.Phone
local UI = P.UI

 







 






function P.FilMenu(pnl, it)
	local items = {
		{ label = "Supprimer", icon = "trash", variant = "danger", onClick = function()
			if pnl.OnDelete then pnl:OnDelete(it) end
		end },
	}

	if it.mod then
		items[#items + 1] = { label = "Supprimer le compte de @" .. it.handle, icon = "user", variant = "danger", onClick = function()
			if pnl.OnPurge then pnl:OnPurge(it) end
		end }
		items[#items + 1] = { label = "Bannir @" .. it.handle .. " du Fil", icon = "lock", variant = "danger", onClick = function()
			if pnl.OnBan then pnl:OnBan(it) end
		end }
	end

	return items
end

 
function P.FilPurgeFlow(A, ref, handle, done)
	MRP.Confirm("Supprimer le compte de @" .. handle .. " ?",
		"Son pseudo, ses publications, ses photos, ses commentaires et ses j'aime disparaissent. Il pourra recréer un compte, sauf s'il est banni.",
		function()
			A:Request("purge", ref, function(ok, msg)
				P.OS.Toast(msg or "", ok and "success" or "warning")
				if ok and done then done() end
			end)
		end, { confirmLabel = "Supprimer", variant = "danger" })
end

 
function P.FilBanFlow(A, ref, handle, done)
	local choices = {}
	for _, d in ipairs(P.FilBanDurations()) do choices[#choices + 1] = { label = d.label, data = d.label } end
	if #choices == 0 then return P.OS.Toast("Aucune durée de bannissement n'est configurée.", "warning") end

	MRP.Choose("Bannir @" .. handle .. " du Fil", choices, function(_, _, dur)
		MRP.Prompt("Motif du bannissement", "Le joueur le lit sur son téléphone.", function(reason)
			MRP.Choose("Et son compte ?", {
				{ label = "Bannir seulement", data = "garder", icon = "lock" },
				{ label = "Bannir et supprimer son compte", data = "effacer", icon = "trash" },
			}, function(_, _, what)
				local args = table.Copy(ref)
				args.dur, args.reason, args.purge = dur, reason, what == "effacer"

				A:Request("ban", args, function(ok, msg)
					P.OS.Toast(msg or "", ok and "success" or "warning")
					if ok and done then done() end
				end)
			end)
		end, { placeholder = "Ex. propos insultants", confirmLabel = "Suivant" })
	end, { subtitle = "Le joueur, avec tous ses personnages, ne peut plus ouvrir Le Fil." })
end

 
net.Receive("mrp_phone.FilBans", function()
	local list = MRP.Net.ReadTable() or {}
	if #list == 0 then return MRP.Notify("Aucun joueur n'est banni du Fil.", "info") end

	local choices = {}
	for _, b in ipairs(list) do
		local who = "@" .. tostring(b.handle or "?") .. ((b.nick or "") ~= "" and (" - " .. b.nick) or "")
		choices[#choices + 1] = { label = who .. ", " .. P.FilBanUntil(b.ends), data = b, icon = "lock" }
	end

	MRP.Choose("Bannis du Fil", choices, function(_, _, b)
		MRP.Confirm("Lever le bannissement de @" .. tostring(b.handle) .. " ?",
			("Motif : %s\nPar : %s, le %s."):format(b.reason ~= "" and b.reason or "aucun", b.staff or "?", os.date("%d/%m à %H:%M", b.at or 0)),
			function()
				net.Start("mrp_phone.FilUnban")
					MRP.Net.WriteString(b.sid, 48)
				net.SendToServer()
			end, { confirmLabel = "Lever" })
	end, { subtitle = "Choisir un joueur pour lever son bannissement." })
end)

local MARK = { tag = "framboise", mention = "azur" }

 
function P.FilDrawLine(line, font, x, y, col)
	local fh = draw.GetFontHeight(font)

	for _, seg in ipairs(P.FilSegments(line)) do
		local tw = MRP.TextWidth(seg[1], font)
		if seg[2] then
			local mc = P.AccentOf(MARK[seg[2]]).col
			Draw.RoundedBox(x - P.S(2), y + fh * 0.08, tw + P.S(4), fh * 0.9, P.S(MRP.Radius.XS), MRP.Alpha(mc, 38))
			Draw.Text(seg[1], font, x, y, mc)
		else
			Draw.Text(seg[1], font, x, y, col)
		end
		x = x + tw
	end
end

 






local CACHE = "mrp_phone/filcache"
file.CreateDir("mrp_phone")
file.CreateDir(CACHE)

local photoMats, pending, parts = {}, {}, {}

local function cachePath(p) return ("%s/%d_%d.jpg"):format(CACHE, p.id, p.at or 0) end

 
function P.FilPhotoMaterial(p)
	if not p.photo then return nil end

	local key = p.id .. "_" .. (p.at or 0)
	if photoMats[key] then return photoMats[key] end

	local path = cachePath(p)
	if file.Exists(path, "DATA") then
		local mat = Material("data/" .. path, "smooth")
		if mat and not mat:IsError() then photoMats[key] = mat return mat end
	end

	if not pending[p.id] then
		pending[p.id] = { at = p.at or 0, t = RealTime() }
		P.Request("fil", "photo", { id = p.id }, function(ok)
			if not ok then pending[p.id] = nil end
		end)
	elseif RealTime() - pending[p.id].t > 20 then
		pending[p.id] = nil    
	end
end

net.Receive(P.NET.Down, function()
	local id = net.ReadUInt(32)
	local i = net.ReadUInt(8)
	local n = net.ReadUInt(8)
	local len = net.ReadUInt(16)
	local data = net.ReadData(len)

	local job = pending[id]
	if not job or i < 1 or i > n then return end

	parts[id] = parts[id] or {}
	parts[id][i] = data

	for k = 1, n do if not parts[id][k] then return end end

	file.Write(cachePath({ id = id, at = job.at }), table.concat(parts[id], "", 1, n))
	parts[id], pending[id] = nil, nil
end)

 
local function uploadPhoto(A, name, cb)
	local data = P.ReadPhoto and P.ReadPhoto(name)
	if not data then return cb(false, "Photo introuvable.") end
	if #data > P.FilPhoto.Max then return cb(false, "Photo trop lourde.") end

	local done = false
	P.Listen("fil", "upload", function(d)
		if d.kind ~= "uploaded" or done then return end
		done = true
		cb(d.ok == true, d.ok and nil or "La photo a été refusée.")
	end)

	A:Request("upload", { size = #data, crc = tostring(util.CRC(data)) }, function(ok, msg, res)
		if not ok then done = true return cb(false, msg) end

		local chunk = res.chunk or P.FilPhoto.Chunk
		local n = math.ceil(#data / chunk)

		 
		for i = 1, n do
			timer.Simple((i - 1) * 0.06, function()
				local part = string.sub(data, (i - 1) * chunk + 1, i * chunk)
				net.Start(P.NET.Up)
					net.WriteUInt(i, 8)
					net.WriteUInt(#part, 16)
					net.WriteData(part, #part)
				net.SendToServer()
			end)
		end

		timer.Simple(n * 0.06 + 10, function()
			if not done then done = true cb(false, "L'envoi n'a pas abouti.") end
		end)
	end)
end





local POST = {}

function POST:Init()
	self:SetText("")
	self.pop = P.SpringAt(1)
	self:SetTall(P.S(90))
end

function POST:Setup(p)
	self.p = p
	self.lastW = nil
	self:InvalidateLayout(true)
	return self
end

function POST:Layout(w)
	local pad = P.S(12)
	local av = P.S(36)
	local tx = pad + av + P.S(10)
	local lines = (self.p.text or "") ~= "" and MRP.WrapText(self.p.text, P.F("body"), w - tx - pad) or {}
	local lh = draw.GetFontHeight(P.F("body"))
	local head = draw.GetFontHeight(P.F("title"))
	local h = pad + head + P.S(4) + #lines * lh + P.S(10) + P.S(26) + pad

	 
	local photoH = 0
	if self.p.photo then
		photoH = math.floor((w - tx - pad) * 1.25)
		h = h + photoH + P.S(8)
	end

	return pad, av, tx, lines, lh, head, h, photoH
end

 
function POST:PhotoRect(w)
	local pad, _, tx, lines, lh, head, _, photoH = self:Layout(w)
	if photoH <= 0 then return nil end
	return tx, pad + head + P.S(4) + #lines * lh + P.S(6), w - tx - pad, photoH
end

function POST:PerformLayout(w)
	if w <= 0 or self.lastW == w then return end
	self.lastW = w
	local _, _, _, _, _, _, h = self:Layout(w)
	self:SetTall(math.ceil(h))
	local parent = self:GetParent()
	if IsValid(parent) then parent:InvalidateLayout() end
end

function POST:HeartRect(w, h)
	local _, _, tx = self:Layout(w)
	local s = P.S(26)
	return tx - P.S(4), h - P.S(12) - s, P.S(90), s
end

 
function POST:CommentRect(w, h)
	local x, y, rw, rh = self:HeartRect(w, h)
	return x + rw, y, rw, rh
end

function POST:MoreRect(w, h)
	local s = P.S(26)
	return w - P.S(12) - s, P.S(10), s, s
end

 
function POST:TagAt(mx, my, w)
	local _, _, tx, lines, lh, head = self:Layout(w)
	local pad = P.S(12)
	local font = P.F("body")

	for i, l in ipairs(lines) do
		local y = pad + head + P.S(4) + (i - 1) * lh
		if my >= y and my < y + lh then
			local x = tx
			for _, seg in ipairs(P.FilSegments(l)) do
				local tw = MRP.TextWidth(seg[1], font)
				if seg[2] == "tag" and mx >= x - P.S(2) and mx <= x + tw + P.S(2) then return string.sub(seg[1], 2) end
				x = x + tw
			end
			return nil
		end
	end
end

function POST:Think()
	if not self.p or not self:IsHovered() then return end
	local mx, my = self:CursorPos()
	local w, h = self:GetSize()
	local cx, cy, cw, ch = self:CommentRect(w, h)
	local onCom = self.OnComments and mx >= cx and mx <= cx + cw and my >= cy and my <= cy + ch
	local cur = (onCom or (self.OnTag and self:TagAt(mx, my, w))) and "hand" or "arrow"
	if self.mrpCursor ~= cur then self.mrpCursor = cur self:SetCursor(cur) end
end

function POST:OnMousePressed(code)
	if code ~= MOUSE_LEFT or not self.p then return end

	local mx, my = self:CursorPos()
	local w, h = self:GetSize()

	local tag = self.OnTag and self:TagAt(mx, my, w)
	if tag then
		MRP.Play("Click")
		self:OnTag(tag)
		return
	end

	local x, y, rw, rh = self:HeartRect(w, h)
	if mx >= x and mx <= x + rw and my >= y and my <= y + rh then
		if self.OnLike then self:OnLike(self.p) end
		return
	end

	x, y, rw, rh = self:CommentRect(w, h)
	if self.OnComments and mx >= x and mx <= x + rw and my >= y and my <= y + rh then
		MRP.Play("Click")
		self:OnComments(self.p)
		return
	end

	local px, py, pw, ph = self:PhotoRect(w)
	if px and mx >= px and mx <= px + pw and my >= py and my <= py + ph then
		MRP.Play("Click")
		if self.OnPhoto then self:OnPhoto(self.p) end
		return
	end

	if self.p.del then
		x, y, rw, rh = self:MoreRect(w, h)
		if mx >= x and mx <= x + rw and my >= y and my <= y + rh then
			MRP.Play("Click")
			MRP.Menu(P.FilMenu(self, self.p))
		end
	end
end

function POST:Pop() self.pop = { x = 1.45, v = 0 } end

function POST:Paint(w, h)
	local p = self.p
	if not p then return end

	local pad, av, tx, lines, lh, head = self:Layout(w)

	Draw.RoundedBox(0, 0, w, h, P.S(T.Card), MRP.Color.Surface)
	S.DrawAvatar(pad, pad, av, "fil:" .. string.lower(p.handle), p.handle)

	local ago = P.Ago(p.at)
	local right = w - pad - (p.del and P.S(30) or 0)
	Draw.Text(ago, P.F("caption"), right, pad + P.S(2), MRP.Color.TextMuted, TEXT_ALIGN_RIGHT)
	local fh = draw.GetFontHeight(P.F("title"))
	local badge = p.vip and fh * 0.9 or 0
	local name = MRP.Truncate("@" .. p.handle, P.F("title"), right - tx - MRP.TextWidth(ago, P.F("caption")) - P.S(8) - (badge > 0 and badge + P.S(4) or 0))
	Draw.Text(name, P.F("title"), tx, pad, p.own and P.Accent().col or MRP.Color.Text)

	 
	if badge > 0 then
		MRP.Icon("success", tx + MRP.TextWidth(name, P.F("title")) + P.S(4), pad + (fh - badge) / 2, badge, P.AccentOf("azur").col)
	end

	for i, l in ipairs(lines) do
		P.FilDrawLine(l, P.F("body"), tx, pad + head + P.S(4) + (i - 1) * lh, MRP.Color.Text)
	end

	 
	local px, py, pw, ph = self:PhotoRect(w)
	if px then
		local mat = P.FilPhotoMaterial(p)
		local r = P.S(MRP.Radius.LG)

		if mat then
			local visible = (pw / ph) / (P.FilPhoto.W / P.FilPhoto.H)    
			local v0 = (1 - 1 / visible) / 2
			Draw.MaskStart()
				Draw.RoundedBox(px, py, pw, ph, r, color_white)
			Draw.MaskContent()
				surface.SetDrawColor(255, 255, 255, 255)
				surface.SetMaterial(mat)
				surface.DrawTexturedRectUV(px, py, pw, ph, 0, math.max(0, v0), 1, math.min(1, 1 - v0))
			Draw.MaskEnd()
		else
			Draw.RoundedBox(px, py, pw, ph, r, MRP.Color.Base)
			UI.Spinner(px + pw / 2, py + ph / 2, P.S(12), MRP.Color.TextMuted)
		end
	end

	 
	local hx, hy, _, hs = self:HeartRect(w, h)
	local k = P.Spring(self.pop, 1, T.Spring)
	local s = P.S(20) * k
	local col = p.liked and MRP.Color.Danger or MRP.Color.TextMuted
	MRP.Icon("like", hx + P.S(4) + (P.S(20) - s) / 2, hy + (hs - s) / 2, s, col)
	Draw.Text(p.likes > 0 and MRP.Number(p.likes) or "", P.F("sub"), hx + P.S(30), hy + hs / 2, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	 
	local cx, cy, _, cs = self:CommentRect(w, h)
	local ci = P.S(20)
	local ccol = MRP.Color.TextMuted
	MRP.Icon("message", cx + P.S(4), cy + (cs - ci) / 2, ci, ccol)
	local nc = p.comments or 0
	Draw.Text(nc > 0 and MRP.Number(nc) or "", P.F("sub"), cx + P.S(30), cy + cs / 2, ccol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	if p.del then
		local mx, my, ms = self:MoreRect(w, h)
		MRP.Icon("more", mx + ms * 0.15, my + ms * 0.15, ms * 0.7, MRP.Color.TextMuted)
	end
end

vgui.Register("MRPPhonePost", POST, "Panel")

 
local function handlePage(page, A, done)
	local head = page:Add("MRPPanel")
	head:SetTall(P.S(150))
	head.Paint = function(_, w, h)
		 
		 
		local accent = P.AccentOf("framboise")
		local s = P.S(64)
		Draw.GradientRounded((w - s) / 2, P.S(8), s, s, s * 0.3, accent.grad)
		MRP.Icon("fil", (w - s * 0.5) / 2, P.S(8) + s * 0.25, s * 0.5, accent.ink)
		Draw.Text("Bienvenue sur Le Fil", P.F("head"), w / 2, P.S(84), MRP.Color.Text, TEXT_ALIGN_CENTER)
		Draw.Text("Choisissez votre pseudonyme.", P.F("sub"), w / 2, P.S(84) + draw.GetFontHeight(P.F("head")), MRP.Color.TextMuted, TEXT_ALIGN_CENTER)
	end

	local entry = page:Add("MRPTextEntry", MRP.Space.XS)
	entry:SetPlaceholder("pseudo")
	entry:SetMaximumCharCount(16)

	local hint = page:Add("MRPPanel", MRP.Space.MD)
	hint:SetTall(P.S(44))
	hint.Paint = function(_, w)
		local ok, why = P.ValidHandle(entry:GetValue() or "")
		local text = (entry:GetValue() or "") == "" and "3 à 16 caractères : lettres, chiffres, _. Il ne se change pas."
			or ok and ("Vous serez @" .. entry:GetValue()) or why
		for i, l in ipairs(MRP.WrapText(text, P.F("caption"), w - P.S(12))) do
			Draw.Text(l, P.F("caption"), P.S(6), (i - 1) * draw.GetFontHeight(P.F("caption")),
				((entry:GetValue() or "") ~= "" and not ok) and MRP.Color.Danger or MRP.Color.TextMuted)
		end
	end

	local b = UI.Button(page, "C'est parti", "check", function(btn)
		local h = entry:GetValue() or ""
		local ok, why = P.ValidHandle(h)
		if not ok then return P.OS.Toast(why, "warning") end

		btn:SetLoading(true)
		A:Request("handle", { handle = h }, function(done_, msg)
			if IsValid(btn) then btn:SetLoading(false) end
			P.OS.Toast(msg or "", done_ and "success" or "warning")
			if done_ then done() end
		end)
	end)
	page:Add(b)
	b:SetTall(P.S(50))
end

 
local function composePage(page, A, me, done)
	local attached    

	local entry = page:Add("MRPTextEntry", MRP.Space.XS)
	local placeholder = "Quoi de neuf, @" .. me .. " ?"
	entry:SetPlaceholder(placeholder)
	entry:SetMaximumCharCount(POST_MAX)

	 
	 
	local preview = page:Add("MRPPanel", MRP.Space.XS)
	preview:SetTall(0)
	local function previewLines(w)
		local text = string.Trim(entry:GetValue() or "")
		if not P.FilHasMark(text) then return {} end
		return MRP.WrapText(text, P.F("body"), w - P.S(24))
	end
	preview.Think = function(pnl)
		local lines = previewLines(pnl:GetWide())
		local want = #lines > 0 and #lines * draw.GetFontHeight(P.F("body")) + P.S(20) or 0
		if pnl:GetTall() ~= want then pnl:SetTall(want) page:InvalidateLayout(true) end

		 
		local ph = attached and "Une légende pour la photo ?" or placeholder
		if entry.mrpPlaceholder ~= ph then entry.mrpPlaceholder = ph entry:SetPlaceholder(ph) end
	end
	preview.Paint = function(pnl, w, h)
		if h <= 0 then return end
		Draw.RoundedBox(0, 0, w, h, P.S(T.Card), MRP.Color.Surface)
		local lh = draw.GetFontHeight(P.F("body"))
		for i, l in ipairs(previewLines(w)) do
			P.FilDrawLine(l, P.F("body"), P.S(12), P.S(10) + (i - 1) * lh, MRP.Color.Text)
		end
	end

	local count = page:Add("MRPPanel", MRP.Space.SM)
	count:SetTall(P.S(20))
	count.Paint = function(_, w, h)
		local n = MRP.Length(entry:GetValue() or "")
		Draw.Text(n .. " / " .. POST_MAX, P.F("caption"), w - P.S(6), h / 2, n > POST_MAX * 0.9 and MRP.Color.Warning or MRP.Color.TextMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	 
	local photo = page:Add("DButton", MRP.Space.MD)
	photo:SetText("")
	photo:SetCursor("hand")
	photo.Think = function(pnl)
		local want = attached and P.S(200) or P.S(52)
		if pnl:GetTall() ~= want then pnl:SetTall(want) page:InvalidateLayout(true) end
	end
	photo.DoClick = function()
		MRP.Play("Click")

		if attached then
			attached = nil
			return
		end

		if not P.Photos or #P.Photos() == 0 then
			return P.OS.Toast("Aucune photo : prenez-en une avec l'appareil photo.", "info")
		end

		A:Push("Joindre une photo", function(pg)
			local grid = pg:Add("MRPPhonePhotoGrid")
			grid:SetFiles(P.Photos())
			grid.OnPick = function(_, name)
				attached = name
				A:Pop()
			end
		end)
	end
	photo.Paint = function(pnl, w, h)
		local hover = MRP.Motion(pnl, "h", pnl:IsHovered() and 1 or 0, MRP.Speed.Fast)
		Draw.RoundedBox(0, 0, w, h, P.S(T.Card), MRP.Color.Surface)
		if hover > 0.01 then Draw.RoundedBox(0, 0, w, h, P.S(T.Card), MRP.Alpha(MRP.Color.HoverWash, MRP.Color.HoverWash.a * hover)) end

		local mat = attached and P.PhotoMaterial and P.PhotoMaterial(attached)
		if mat then
			local ih = h - P.S(16)
			local iw = ih * P.FilPhoto.W / P.FilPhoto.H
			Draw.Image(mat, P.S(8), P.S(8), iw, ih, color_white)
			Draw.Text("Photo jointe", P.F("title"), P.S(8) + iw + P.S(12), h / 2 - P.S(10), MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			Draw.Text("Toucher pour la retirer", P.F("caption"), P.S(8) + iw + P.S(12), h / 2 + P.S(10), MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		else
			local s = P.S(22)
			MRP.Icon("camera", P.S(14), (h - s) / 2, s, P.AccentOf("framboise").col)
			Draw.Text("Joindre une photo", P.F("title"), P.S(14) + s + P.S(10), h / 2, MRP.Color.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end

	local b = UI.Button(page, "Publier", "arrowup", function(btn)
		local text = string.Trim(entry:GetValue() or "")
		if text == "" and not attached then return end

		local function send(withPhoto)
			A:Request("post", { text = text, photo = withPhoto or nil }, function(ok, msg)
				if IsValid(btn) then btn:SetLoading(false) end
				if ok then
					P.Sfx("post")
					done()
				else
					P.OS.Toast(msg or "Échec.", "warning")
				end
			end)
		end

		btn:SetLoading(true)

		if not attached then return send(false) end

		uploadPhoto(A, attached, function(ok, msg)
			if not ok then
				if IsValid(btn) then btn:SetLoading(false) end
				return P.OS.Toast(msg or "La photo n'est pas passée.", "warning")
			end
			send(true)
		end)
	end)
	b:SetGradient(P.AccentOf("framboise").grad)
	page:Add(b)
	b:SetTall(P.S(50))

	entry:RequestFocus()
end





local COMMENT = {}

function COMMENT:Init()
	self:SetText("")
	self:SetTall(P.S(60))
end

function COMMENT:Setup(c)
	self.c = c
	self.lastW = nil
	self:InvalidateLayout(true)
	return self
end

function COMMENT:Layout(w)
	local pad = P.S(10)
	local av = P.S(28)
	local tx = pad + av + P.S(8)
	local right = self.c.del and P.S(28) or 0
	local lines = MRP.WrapText(self.c.text or "", P.F("body"), w - tx - pad - right)
	local lh = draw.GetFontHeight(P.F("body"))
	local head = draw.GetFontHeight(P.F("sub"))
	return pad, av, tx, lines, lh, head, pad + head + P.S(2) + #lines * lh + pad
end

function COMMENT:PerformLayout(w)
	if w <= 0 or self.lastW == w or not self.c then return end
	self.lastW = w
	local _, _, _, _, _, _, h = self:Layout(w)
	self:SetTall(math.ceil(h))
	local parent = self:GetParent()
	if IsValid(parent) then parent:InvalidateLayout() end
end

function COMMENT:MoreRect(w)
	local s = P.S(24)
	return w - P.S(8) - s, P.S(8), s, s
end

function COMMENT:OnMousePressed(code)
	if code ~= MOUSE_LEFT or not self.c or not self.c.del then return end

	local mx, my = self:CursorPos()
	local x, y, rw, rh = self:MoreRect(self:GetWide())
	if mx >= x and mx <= x + rw and my >= y and my <= y + rh then
		MRP.Play("Click")
		MRP.Menu(P.FilMenu(self, self.c))
	end
end

function COMMENT:Paint(w, h)
	local c = self.c
	if not c then return end

	local pad, av, tx, lines, lh, head = self:Layout(w)

	Draw.RoundedBox(0, 0, w, h, P.S(T.Card), MRP.Color.Surface)
	S.DrawAvatar(pad, pad, av, "fil:" .. string.lower(c.handle), c.handle)

	local right = w - pad - (c.del and P.S(28) or 0)
	local ago = P.Ago(c.at)
	Draw.Text(ago, P.F("caption"), right, pad + P.S(1), MRP.Color.TextMuted, TEXT_ALIGN_RIGHT)
	local name = MRP.Truncate("@" .. c.handle, P.F("sub"), right - tx - MRP.TextWidth(ago, P.F("caption")) - P.S(8))
	Draw.Text(name, P.F("sub"), tx, pad, c.own and P.Accent().col or MRP.Color.Text)

	for i, l in ipairs(lines) do
		P.FilDrawLine(l, P.F("body"), tx, pad + head + P.S(2) + (i - 1) * lh, MRP.Color.Text)
	end

	if c.del then
		local mx, my, ms = self:MoreRect(w)
		MRP.Icon("more", mx + ms * 0.15, my + ms * 0.15, ms * 0.7, MRP.Color.TextMuted)
	end
end

vgui.Register("MRPPhoneFilComment", COMMENT, "Panel")

 
 
 
 
 
local function commentsPage(page, A, p)
	local head = page:Add("MRPPhonePost", MRP.Space.SM)
	head:Setup(p)
	head.OnLike = function(self, post)
		post.liked = not post.liked
		post.likes = math.max(0, post.likes + (post.liked and 1 or -1))
		if post.liked then self:Pop() MRP.Play("Select") end
		A:Request("like", { id = post.id }, function(ok, _, res)
			if ok then post.liked, post.likes = res.liked, res.likes end
		end)
	end

	local entry = page:Add("MRPTextEntry", MRP.Space.XS)
	entry:SetPlaceholder("Ajouter un commentaire")
	entry:SetMaximumCharCount(COMMENT_MAX)

	local items = {}
	local refresh

	local function send(btn)
		local text = string.Trim(entry:GetValue() or "")
		if text == "" then return end

		if IsValid(btn) then btn:SetLoading(true) end
		A:Request("comment", { id = p.id, text = text }, function(ok, msg)
			if IsValid(btn) then btn:SetLoading(false) end
			if not ok then return P.OS.Toast(msg or "Échec.", "warning") end
			P.Sfx("post")
			if IsValid(entry) then entry:SetValue("") end
			refresh()
		end)
	end

	local b = UI.Button(page, "Commenter", "arrowup", function(btn) send(btn) end)
	b:SetGradient(P.AccentOf("framboise").grad)
	page:Add(b, MRP.Space.MD)
	b:SetTall(P.S(44))
	entry.OnEnter = function() send(b) end

	local function render(list)
		for _, it in ipairs(items) do if IsValid(it) then it:Remove() end end
		items = {}

		if #list == 0 then
			local st = page:Add("MRPPhoneState")
			st:Setup("empty", "Aucun commentaire. Lancez la discussion.", "message")
			items[#items + 1] = st
		end

		for i = #list, 1, -1 do
			local row = page:Add("MRPPhoneFilComment", MRP.Space.XS)
			row:Setup(list[i])
			row.OnDelete = function(_, c)
				MRP.Confirm("Supprimer", "Supprimer ce commentaire ?", function()
					A:Request("uncomment", { id = c.id }, function(ok, msg)
						P.OS.Toast(msg or "", ok and "success" or "warning")
						if ok then refresh() end
					end)
				end)
			end
			row.OnPurge = function(_, c) P.FilPurgeFlow(A, { comment = c.id }, c.handle, refresh) end
			row.OnBan = function(_, c) P.FilBanFlow(A, { comment = c.id }, c.handle, refresh) end
			items[#items + 1] = row
		end

		page:InvalidateLayout(true)
	end

	refresh = function()
		A:Request("comments", { id = p.id }, function(ok, msg, d)
			if not IsValid(page) then return end
			if not ok then return P.OS.Toast(msg or "Échec.", "warning") end
			local list = d.comments or {}
			 
			if #list < COMMENTS or #list > (p.comments or 0) then p.comments = #list end
			render(list)
		end)
	end

	refresh()
	A:Every(15, refresh)
	P.Listen("fil", page, function(d) if d.kind == "comment" and d.post == p.id then refresh() end end)
end

 
local function photoPage(page, A, p)
	local img = page:Add("MRPPanel")
	img:SetTall(P.S(480))
	img.Paint = function(_, w, h)
		local mat = P.FilPhotoMaterial(p)
		Draw.RoundedBox(0, 0, w, h, P.S(T.Card), MRP.Color.Surface)
		if not mat then return UI.Spinner(w / 2, h / 2, P.S(14), MRP.Color.TextMuted) end

		local ratio = P.FilPhoto.W / P.FilPhoto.H
		local dh = h
		local dw = dh * ratio
		if dw > w then dw = w dh = w / ratio end
		Draw.Image(mat, (w - dw) / 2, (h - dh) / 2, dw, dh, color_white)
	end

	local g = page:Group()
	g:Row({ icon = "user", accent = "framboise", title = "@" .. p.handle, sub = P.Ago(p.at) })

	 
	if (p.text or "") ~= "" then
		local cap = page:Add("MRPPanel", MRP.Space.SM)
		local function capLines(w) return MRP.WrapText(p.text, P.F("body"), w - P.S(24)) end
		cap:SetTall(P.S(40))
		cap.PerformLayout = function(pnl, w)
			local want = #capLines(w) * draw.GetFontHeight(P.F("body")) + P.S(20)
			if pnl:GetTall() ~= want then pnl:SetTall(want) end
		end
		cap.Paint = function(_, w, h)
			Draw.RoundedBox(0, 0, w, h, P.S(T.Card), MRP.Color.Surface)
			local lh = draw.GetFontHeight(P.F("body"))
			for i, l in ipairs(capLines(w)) do
				P.FilDrawLine(l, P.F("body"), P.S(12), P.S(10) + (i - 1) * lh, MRP.Color.Text)
			end
		end
	end
end

 
 
 
local function feed(page, A, tag)
	local items = {}
	local data
	local lowTag = tag and string.lower(tag)

	local function clear()
		for _, p in ipairs(items) do if IsValid(p) then p:Remove() end end
		items = {}
	end

	local refresh

	local function render(d)
		data = d
		clear()

		if d.banned then
			local st = page:Add("MRPPhoneState")
			st:Setup("error", d.banned, "lock")
			items[#items + 1] = st
			page:InvalidateLayout(true)
			return
		end

		if not d.me then
			local st = page:Add("MRPPhoneState")
			st:Setup("empty", "Choisissez un pseudonyme pour lire et publier.", "fil")
			items[#items + 1] = st

			local b = UI.Button(page, "Choisir mon pseudo", "user", function()
				A:Push("Le Fil", function(pg) handlePage(pg, A, function() A:Pop() refresh() end) end)
			end)
			page:Add(b)
			b:SetTall(P.S(50))
			items[#items + 1] = b
			page:InvalidateLayout(true)
			return
		end

		 
		if tag then
			local headr = page:Add("MRPPanel", MRP.Space.SM)
			headr:SetTall(P.S(56))
			headr.Paint = function(_, w, h)
				local accent = P.AccentOf("framboise")
				Draw.RoundedBox(0, 0, w, h, P.S(T.Card), MRP.Color.Surface)
				Draw.RoundedBox(P.S(12), h / 2 - P.S(15), MRP.TextWidth("#" .. tag, P.F("title")) + P.S(20), P.S(30), P.S(15), MRP.Alpha(accent.col, 38))
				Draw.Text("#" .. tag, P.F("title"), P.S(22), h / 2, accent.col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				local n = #d.posts
				Draw.Text(n == 0 and "Aucune publication" or n >= FEED and ("%d dernières publications"):format(n) or n == 1 and "1 publication" or n .. " publications",
					P.F("caption"), w - P.S(14), h / 2, MRP.Color.TextMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			end
			items[#items + 1] = headr
		end

		 
		local compose = not tag and page:Add("DButton", MRP.Space.SM)
		if compose then
		compose:SetText("")
		compose:SetCursor("hand")
		compose:SetTall(P.S(56))
		compose.DoClick = function()
			MRP.Play("Click")
			if (data.cooldown or 0) > 0 then
				return P.OS.Toast(("Patientez %d s avant de publier."):format(data.cooldown), "warning")
			end
			A:Push("Publier", function(pg) composePage(pg, A, d.me, function() A:Pop() refresh() end) end)
		end
		compose.Paint = function(self, w, h)
			local hover = MRP.Motion(self, "h", self:IsHovered() and 1 or 0, MRP.Speed.Fast)
			Draw.RoundedBox(0, 0, w, h, P.S(T.Card), MRP.Color.Surface)
			if hover > 0.01 then Draw.RoundedBox(0, 0, w, h, P.S(T.Card), MRP.Alpha(MRP.Color.HoverWash, MRP.Color.HoverWash.a * hover)) end
			local s = P.S(32)
			S.DrawAvatar(P.S(12), (h - s) / 2, s, "fil:" .. string.lower(d.me), d.me)
			Draw.Text("Quoi de neuf, @" .. d.me .. " ?", P.F("sub"), P.S(12) + s + P.S(10), h / 2, MRP.Color.TextMuted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
		items[#items + 1] = compose
		end

		if #d.posts == 0 and not tag then
			local st = page:Add("MRPPhoneState")
			st:Setup("empty", "Rien encore. Soyez le premier.", "fil")
			items[#items + 1] = st
		end

		for _, p in ipairs(d.posts) do
			local card = page:Add("MRPPhonePost", MRP.Space.SM)
			card:Setup(p)

			card.OnLike = function(self, post)
				 
				post.liked = not post.liked
				post.likes = math.max(0, post.likes + (post.liked and 1 or -1))
				if post.liked then self:Pop() MRP.Play("Select") end

				A:Request("like", { id = post.id }, function(ok, _, res)
					if ok then post.liked, post.likes = res.liked, res.likes end
				end)
			end

			card.OnTag = function(_, t)
				if lowTag and string.lower(t) == lowTag then return end
				A:Push("#" .. t, function(pg) feed(pg, A, t) end)
			end

			card.OnPhoto = function(_, post)
				A:Push("Photo", function(pg) photoPage(pg, A, post) end)
			end

			card.OnComments = function(_, post)
				A:Push("Commentaires", function(pg) commentsPage(pg, A, post) end)
			end

			card.OnDelete = function(_, post)
				MRP.Confirm("Supprimer", "Supprimer cette publication ?", function()
					A:Request("delete", { id = post.id }, function(ok, msg)
						P.OS.Toast(msg or "", ok and "success" or "warning")
						if ok then refresh() end
					end)
				end)
			end

			card.OnPurge = function(_, post) P.FilPurgeFlow(A, { post = post.id }, post.handle, refresh) end
			card.OnBan = function(_, post) P.FilBanFlow(A, { post = post.id }, post.handle, refresh) end

			items[#items + 1] = card
		end

		page:InvalidateLayout(true)
	end

	local state = page:Add("MRPPhoneState")
	state:Setup("loading")

	refresh = function()
		A:Request("fetch", tag and { tag = tag } or nil, function(ok, msg, d)
			if not IsValid(page) then return end
			if IsValid(state) then state:Remove() end
			if ok then render(d) elseif tag and msg then P.OS.Toast(msg, "warning") end
		end)
	end

	refresh()
	A:Every(tag and 30 or 20, refresh)
	P.Listen("fil", page, function(d) if d.kind == "new" then refresh() end end)
end

function app.build(page, A)
	feed(page, A, nil)
end

