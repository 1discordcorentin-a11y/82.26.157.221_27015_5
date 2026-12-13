-- oink.industries
-- lua source: addons/mrp_hangar/lua/entities/mrp_hangar_ecran/cl_init.lua
include("shared.lua")









local S = MRP.Screen
local Col = S.Col

 
 
 
 
 
local DOWN = Vector(0.7593, 0, -0.6508)
local SURF = {
	origin = Vector(-2.923, -9.0, 51.182) - Vector(0, 1, 0) * 0.4 - DOWN * 0.4,
	right = Vector(0, 1, 0),
	down = DOWN,
	width = 18.8, height = 11.3,
}
local W = 480
local H = math.floor(W * SURF.height / SURF.width)

local STATES = {
	[0] = { "Pas d'imprimante", "Elle se finance au digicode de l'entrée.", "Muted" },
	[1] = { "En marche", nil, "Success" },
	[2] = { "En attente", "Aucun membre actif en ligne.", "Warning" },
	[3] = { "À l'arrêt", "Personne n'est passé au hangar depuis trop longtemps.", "Danger" },
	[4] = { "Plafond du jour", "Elle a assez tourné pour aujourd'hui.", "Warning" },
	[5] = { "Hors service", "Les hangars sont fermés pour le moment.", "Muted" },
	[6] = { "Coffre plein", "Le coffre de l'organisation ne prend plus rien.", "Warning" },
}

local function stateColor(role)
	return MRP.Color[role] or Col("Muted")
end

local function hours(secs)
	secs = math.max(0, math.floor(secs))
	local h, m = math.floor(secs / 3600), math.floor(secs % 3600 / 60)
	if h > 0 then return ("%d h %02d"):format(h, m) end
	return ("%d min"):format(m)
end

local function send(ent, action)
	net.Start("mrp_hangar.Ecran")
		net.WriteEntity(ent)
		net.WriteString(action)
	net.SendToServer()
end

local function money(v)
	return MRP_Hangar.FormatMoney(v)
end

 
 
 
 
local PILL = {
	[0] = { "AUCUNE", "TextMuted" }, [1] = { "EN MARCHE", "Success" }, [2] = { "EN ATTENTE", "Warning" },
	[3] = { "À L'ARRÊT", "Danger" }, [4] = { "JOURNÉE FAITE", "Warning" }, [5] = { "HORS SERVICE", "TextMuted" },
	[6] = { "COFFRE PLEIN", "Warning" },
}

local function pill(text, col, right, cy)
	local font = MRP.Font.Micro
	local w = S.TextW(text, font) + 26
	S.Rect(right - w, cy - 11, w, 22, MRP.Radius.Pill, MRP.Alpha(col, 38))
	S.Circle(right - w + 10, cy, 3, col)
	S.Text(text, font, right - w + 18, cy, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	return w
end

local function tile(x, y, w, h, icon, label, value)
	S.Rect(x, y, w, h, MRP.Radius.MD, Col("Raise"))
	S.Icon(icon, x + 10, y + 10, 18, Col("Soft"))
	S.Text(MRP.Upper(label), MRP.Font.Micro, x + 34, y + 19, Col("Soft"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	S.Text(S.Fit(value, MRP.Font.BodyStrong, w - 20), MRP.Font.BodyStrong, x + 10, y + h - 20, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function paint(ent, cx, cy, tier)
	S.Begin(ent, cx, cy, tier)

	local state = ent:GetState()
	local st = STATES[state] or STATES[0]
	local pl = PILL[state] or PILL[0]
	local col = stateColor(st[3])
	local pad = 16

	S.Rect(0, 0, W, H, MRP.Radius.None, Col("Bg"))
	S.Rect(0, 0, W, 3, MRP.Radius.None, col)

	 
	local hy = 30
	local pw = pill(pl[1], col, W - pad, hy)
	local t = ent:GetTier()
	S.Rect(pad, hy - 13, 4, 26, MRP.Radius.Pill, MRP.Color.Primary or col)
	S.Text("Imprimante", MRP.Font.Title, pad + 14, hy - 4, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	local dx = pad + 14
	for i = 1, 3 do
		S.Rect(dx + (i - 1) * 22, hy + 13, 18, 5, MRP.Radius.Pill, i <= t and (MRP.Color.Primary or col) or Col("Track"))
	end
	S.Text(t > 0 and ("Palier %d sur 3"):format(t) or "", MRP.Font.Micro, dx + 72, hy + 16, Col("Muted"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	if t <= 0 then
		S.Text(st[1], MRP.Font.H2, W / 2, H / 2 + 6, Col("Muted"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		S.Text("Elle se finance ici, au pupitre.", MRP.Font.Small, W / 2, H / 2 + 36, Col("Soft"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		if S.Button("printer_ameliorer", pad, H - 50, W - pad * 2, 38, "Financer l'imprimante", { variant = "ghost", icon = "settings" }) then
			ent:EmitSound("modernlyrp/hangar/bip_01.ogg", 60)
			send(ent, "refresh")
		end
		S.End()
		return
	end

	 
	 
	local y = 62
	local cap = MRP_Hangar.Cfg and MRP_Hangar.Cfg.CapSeconds and MRP_Hangar.Cfg.CapSeconds() or 8 * 3600
	local left = ent:GetCapLeft()
	S.Text(MRP.Upper("Au coffre, par heure"), MRP.Font.Label, pad, y + 6, Col("Soft"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	S.Text(money(ent:GetRate()), MRP.Font.MoneyMedium or MRP.Font.H2, pad, y + 34, Col("Text"), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	S.Text(("encore %s aujourd'hui"):format(hours(left)), MRP.Font.SmallStrong, W - pad, y + 34, Col("Soft"), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	S.Bar(pad, y + 54, W - pad * 2, 10, left / math.max(1, cap), state == 3 and col or MRP.Grad.Ruban)
	if st[2] and state ~= 1 then
		S.Text(S.Fit(st[2], MRP.Font.Small, W - pad * 2), MRP.Font.Small, pad, y + 80, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	 
	local ty, th, gap = y + 96, 60, 8
	local tw = (W - pad * 2 - gap * 2) / 3
	tile(pad, ty, tw, th, "users", "Membres actifs", tostring(ent:GetActive()))
	tile(pad + tw + gap, ty, tw, th, "wallet", "Versé en 24 h", money(ent:GetDay()))
	tile(pad + (tw + gap) * 2, ty, tw, th, "clock", "Prochain versement",
		state == 1 and hours(math.max(0, ent:GetNextPay() - CurTime())) or "-")

	 
	 
	local bx, bw = pad, W - pad * 2
	if state == 3 then
		local rw = math.floor((W - pad * 2 - gap) * 0.55)
		if S.Button("restart", pad, H - 50, rw, 38, "Relancer", { variant = "primary", icon = "refresh" }) then
			ent:EmitSound("modernlyrp/hangar/bip_01.ogg", 60)
			send(ent, "restart")
		end
		bx, bw = pad + rw + gap, W - pad * 2 - rw - gap
	end
	if S.Button("printer_ameliorer", bx, H - 50, bw, 38, t >= 3 and "Paliers" or "Améliorer", { variant = "ghost", icon = "settings" }) then
		ent:EmitSound("modernlyrp/hangar/bip_01.ogg", 60)
		send(ent, "refresh")
	end

	S.End()
end

 
function ENT:Think()
	if self:GetState() == 3 and (self.MRPAlarm or 0) < CurTime()
		and EyePos():DistToSqr(self:GetPos()) < 700 * 700 then
		self.MRPAlarm = CurTime() + 20
		self:EmitSound("modernlyrp/hangar/alarme_01.ogg", 65, 100, 0.6)
	end
	self:SetNextClientThink(CurTime() + 1)
	return true
end

function ENT:Draw()
	self:DrawModel()

	local eye = EyePos()
	local dist = eye:DistToSqr(self:GetPos())
	if dist > MRP.Device.DrawDist ^ 2 then return end

	local o, ang, right, down, normal = S.Place(self, SURF)
	if (eye - o):Dot(normal) <= 0 then return end

	local cx, cy
	if dist < MRP.Device.FullDist ^ 2 then cx, cy = S.Aim(self, o, right, down, normal, SURF.width, W, H) end
	local tier = S.Resolution and S.Resolution(self, o, right, SURF.width, W) or 1

	cam.Start3D2D(o, ang, S.Scale(SURF.width, W, tier))
		paint(self, cx, cy, tier)
	cam.End3D2D()
end

