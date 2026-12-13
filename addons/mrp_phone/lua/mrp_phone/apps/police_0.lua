-- oink.industries
-- lua source: addons/mrp_phone/lua/mrp_phone/apps/police.lua



















local P = MRP_Phone

local app = P.RegisterApp("police", {
	name = "Central",
	icon = "shield",
	accent = "azur",
	order = 16,
	folder = "travail",
	desc = "Forces de l'ordre : braquages en cours, signalements du drone, avis de recherche, collègues.",
	check = function(ply) return ply.isCP ~= nil and ply:isCP() == true end,
	rates = { fetch = 1, locate = 1 },
})

 
 
 

if SERVER then
	 
	include("mrp_phone/apps_sv/police.lua")
	return
end

 
 
 

local Draw = MRP.Draw
local T = MRP.Phone
local UI = P.UI

local function clock(sec)
	sec = math.max(0, math.floor(sec))
	return ("%d:%02d"):format(math.floor(sec / 60), sec % 60)
end

local function locate(A, id)
	A:Request("locate", { id = tostring(id) }, function(ok, msg, res)
		if not ok then return P.OS.Toast(msg or "Introuvable.", "warning") end
		if P.SetWaypoint then P.SetWaypoint(Vector(res.pos.x, res.pos.y, res.pos.z), res.label, nil, { job = true }) end
		P.OS.Toast("Balise posée : " .. (res.label or "lieu") .. ".", "success")
	end)
end

 
 
local OP = {}

function OP:Init()
	self:SetText("")
	self:SetCursor("hand")
	self:SetTall(P.S(104))
end

function OP:DoClick()
	MRP.Play("Click")
	if self.OnLocate then self:OnLocate(self.op) end
end

function OP:Paint(w, h)
	local op = self.op
	if not op then return end

	local hover = MRP.Motion(self, "h", self:IsHovered() and 1 or 0, MRP.Speed.Fast)
	local lift = hover * P.S(2)
	local r = P.S(T.Card)

	Draw.RoundedBox(0, -lift, w, h, r, MRP.Color.Surface)
	if hover > 0.01 then Draw.RoundedBox(0, -lift, w, h, r, MRP.Alpha(MRP.Color.HoverWash, MRP.Color.HoverWash.a * hover)) end

	 
	local k = 0.5 + 0.5 * math.sin(RealTime() * 6)
	surface.SetAlphaMultiplier(0.45 + 0.55 * k)
	UI.Edge(0, -lift, w, h, r, MRP.S(4), MRP.Color.Danger)
	surface.SetAlphaMultiplier(1)

	local pad = P.S(T.Pad)
	local s = P.S(40)
	UI.IconChip(pad, P.S(14) - lift, s, op.id == "bank" and "bank" or "star", P.AccentOf("corail"))

	local x = pad + s + P.S(12)
	local fh = draw.GetFontHeight(P.F("title"))
	Draw.Text(MRP.Truncate(op.title, P.F("title"), w - x - pad), P.F("title"), x, P.S(14) - lift, MRP.Color.Text)
	Draw.Text(op.step .. (op.crew and op.crew > 0 and (", " .. op.crew .. " braqueur(s)") or ""), P.F("sub"), x, P.S(14) + fh - lift, MRP.Color.Danger)

	local left = (self.endsAt or 0) - CurTime()
	local by = h - P.S(20) - lift
	Draw.Text(left > 0 and ("Temps restant " .. clock(left)) or "Temps écoulé", P.F("caption"), pad, by, MRP.Color.TextSoft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	Draw.Text("Toucher pour la balise", P.F("caption"), w - pad, by, MRP.Color.TextMuted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

vgui.Register("MRPPhonePoliceOp", OP, "DButton")

function app.build(page, A)
	local state = page:Add("MRPPhoneState")
	state:Setup("loading")

	local shown  
	local built = {}

	local function clear()
		for _, p in ipairs(built) do if IsValid(p) then p:Remove() end end
		built = {}
	end

	local function keep(p) built[#built + 1] = p return p end

	local function section(text) keep(page:Section(text)) end

	local function render(d)
		clear()
		state:SetVisible(false)

		 
		section("En cours")
		if #d.ops == 0 then
			keep(page:Add("MRPPhoneState")):Setup("empty", "Aucun braquage signalé.", "shield")
		else
			for _, op in ipairs(d.ops) do
				local c = keep(page:Add("MRPPhonePoliceOp", MRP.Space.SM))
				c.op = op
				c.endsAt = CurTime() + (op.left or 0)
				c.OnLocate = function(_, o) locate(A, o.id) end
			end
		end

		 
		section("Signalements du drone")
		if #d.marks == 0 then
			keep(page:Add("MRPPhoneState")):Setup("empty", "Aucun signalement récent.", "eye")
		else
			local g = keep(page:Group())
			for _, m in ipairs(d.marks) do
				g:Row({
					icon = m.person and "user" or "pin",
					accent = m.label == "Individu recherché" and "corail" or "azur",
					title = m.label,
					sub = m.by .. ", " .. P.Ago(m.at),
					chevron = true,
					onClick = function() locate(A, m.id) end,
				})
			end
		end

		 
		section("Avis de recherche")
		if #d.wanted == 0 then
			keep(page:Add("MRPPhoneState")):Setup("empty", "Personne n'est recherché.", "search")
		else
			local g = keep(page:Group())
			for _, w in ipairs(d.wanted) do
				g:Row({ icon = "warning", accent = "corail", title = w.name, sub = w.reason ~= "" and w.reason or "Motif non précisé" })
			end
		end

		 
		section("En service (" .. #d.crew .. ")")
		local g = keep(page:Group())
		for _, c in ipairs(d.crew) do
			g:Row({ icon = "user", accent = c.me and "menthe" or "azur", title = c.name .. (c.me and " (vous)" or ""), sub = c.job })
		end

		page:InvalidateLayout(true)
	end

	local function refresh()
		A:Request("fetch", nil, function(ok, msg, d)
			if not IsValid(page) then return end
			if not ok then
				clear()
				shown = nil
				state:SetVisible(true)
				return state:Setup("error", msg or "Pas de réseau.")
			end

			 
			 
			local sig = {}
			for _, op in ipairs(d.ops) do sig[#sig + 1] = op.id .. op.step .. (op.crew or "") end
			for _, m in ipairs(d.marks) do sig[#sig + 1] = "m" .. m.id end
			for _, w in ipairs(d.wanted) do sig[#sig + 1] = "w" .. w.name .. w.reason end
			for _, c in ipairs(d.crew) do sig[#sig + 1] = "c" .. c.name .. c.job end
			sig = table.concat(sig, "|")

			if sig ~= shown then
				shown = sig
				render(d)
			end
		end)
	end

	refresh()
	A:Every(3, refresh)

	 
	if A.Ref == "bank" or A.Ref == "jewelry" then locate(A, A.Ref) end
end

