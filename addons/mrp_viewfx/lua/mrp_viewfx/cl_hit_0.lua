-- oink.industries
-- lua source: addons/mrp_viewfx/lua/mrp_viewfx/cl_hit.lua
















MRP_ViewFX = MRP_ViewFX or {}

local Get, Pref = MRP_ViewFX.Get, MRP_ViewFX.Pref

local Clamp, max, sqrt, exp = math.Clamp, math.max, math.sqrt, math.exp

 

 
local REF_DAMAGE = 25

 
 
local HIT_K, HIT_ZETA = 180, 0.85

 
local NEAR_K, NEAR_ZETA = 600, 0.9

 
local VIGNETTE_FADE = 1.6
local SUPPRESS_FADE = 0.5

 
local WHIZ = {
	"weapons/fx/nearmiss/bulletltor03.wav", "weapons/fx/nearmiss/bulletltor04.wav",
	"weapons/fx/nearmiss/bulletltor06.wav", "weapons/fx/nearmiss/bulletltor07.wav",
	"weapons/fx/nearmiss/bulletltor09.wav", "weapons/fx/nearmiss/bulletltor10.wav",
	"weapons/fx/nearmiss/bulletltor13.wav", "weapons/fx/nearmiss/bulletltor14.wav",
}

 

MRP_ViewFX.Hit = MRP_ViewFX.Hit or {}

local st = MRP_ViewFX.Hit

st.p = MRP_ViewFX.Spring(HIT_K, HIT_ZETA)
st.y = MRP_ViewFX.Spring(HIT_K, HIT_ZETA)
st.r = MRP_ViewFX.Spring(HIT_K, HIT_ZETA)
st.np = MRP_ViewFX.Spring(NEAR_K, NEAR_ZETA)
st.nr = MRP_ViewFX.Spring(NEAR_K, NEAR_ZETA)

 
st.edge = st.edge or { u = 0, d = 0, l = 0, r = 0 }
st.suppress = st.suppress or 0

 
local function relative(pos)
	local me = LocalPlayer()
	local dir = pos - me:EyePos()

	dir.z = 0
	if dir:IsZero() then return 0, 0 end

	dir:Normalize()

	local ang = Angle(0, me:EyeAngles().y, 0)

	return dir:Dot(ang:Forward()), dir:Dot(ang:Right())
end

 

 
 
 
 
function MRP_ViewFX.PlayHit(from, amount, blast, force)
	if not force and not Pref("hit") then return end

	local me = LocalPlayer()
	if not IsValid(me) or not me:Alive() then return end

	local power = Clamp(sqrt(amount / REF_DAMAGE), 0.4, 2.5) * (blast and 1.6 or 1)

	local fwd, right

	if from then
		fwd, right = relative(from)
	else
		 
		local a = math.Rand(0, math.pi * 2)
		fwd, right = math.cos(a), math.sin(a)
	end

	




	 
	local v = MRP_ViewFX.KickFor(st.r, math.min(Get("hit_kick") * power, 7))

	st.y:Kick(-right * v * 0.6)
	st.r:Kick(-right * v)
	st.p:Kick(-fwd * v * 0.7 - (blast and v * 0.3 or 0))

	 
	local e = st.edge
	local base = 0.25 * power

	e.u = Clamp(e.u + base + max(fwd, 0) * power, 0, 1)
	e.d = Clamp(e.d + base + max(-fwd, 0) * power, 0, 1)
	e.r = Clamp(e.r + base + max(right, 0) * power, 0, 1)
	e.l = Clamp(e.l + base + max(-right, 0) * power, 0, 1)
end

 
 
 
function MRP_ViewFX.PlayNear(pos, close, force)
	if not force and not Pref("near") then return end

	local me = LocalPlayer()
	if not IsValid(me) or not me:Alive() then return end

	 
	sound.Play(WHIZ[math.random(#WHIZ)], pos, 75, math.random(92, 108), 0.6 + 0.4 * close)

	local _, right = relative(pos)
	local v = MRP_ViewFX.KickFor(st.nr, Get("near_shake") * close)

	st.nr:Kick(-right * v)
	st.np:Kick(-v * 0.4)

	st.suppress = Clamp(st.suppress + 0.25 + 0.35 * close, 0, 1)
end

 
 
net.Receive("mrp_viewfx.Hit", function()
	local from = net.ReadBool() and net.ReadVector() or nil
	local amount = net.ReadUInt(8)
	local blast = net.ReadBool()

	MRP_ViewFX.PlayHit(from, amount, blast)
end)

net.Receive("mrp_viewfx.Near", function()
	local pos = net.ReadVector()
	local close = net.ReadUInt(8) / 255

	MRP_ViewFX.PlayNear(pos, close)
end)

 

MRP_ViewFX.Layer("hit", function(ply, off, dt, active)
	local e = st.edge
	local k = exp(-VIGNETTE_FADE * dt)

	e.u, e.d, e.l, e.r = e.u * k, e.d * k, e.l * k, e.r * k
	st.suppress = max(st.suppress - SUPPRESS_FADE * dt, 0)

	if not ply:Alive() then
		e.u, e.d, e.l, e.r = 0, 0, 0, 0
		st.suppress = 0
	end

	st.p:Step(dt) st.y:Step(dt) st.r:Step(dt)
	st.np:Step(dt) st.nr:Step(dt)

	if not active then return end

	off.p = off.p + st.p.x + st.np.x
	off.y = off.y + st.y.x
	off.r = off.r + st.r.x + st.nr.x
end)

 

local grad = {
	u = Material("vgui/gradient-u"), d = Material("vgui/gradient-d"),
	l = Material("vgui/gradient-l"), r = Material("vgui/gradient-r"),
}






hook.Add("HUDPaintBackground", "MRP_ViewFX.Hit", function()
	local e = st.edge
	if e.u + e.d + e.l + e.r < 0.01 then return end

	local strength = Get("hit_vignette")
	if strength <= 0 then return end

	local w, h = ScrW(), ScrH()
	local col = MRP.Color.Danger
	local bw, bh = w * 0.22, h * 0.26

	local function edge(mat, a, x, y, ew, eh)
		if a < 0.01 then return end

		surface.SetDrawColor(MRP.Alpha(col, 255 * a * strength))
		surface.SetMaterial(mat)
		surface.DrawTexturedRect(x, y, ew, eh)
	end

	edge(grad.u, e.u, 0, 0, w, bh)
	edge(grad.d, e.d, 0, h - bh, w, bh)
	edge(grad.l, e.l, 0, 0, bw, h)
	edge(grad.r, e.r, w - bw, 0, bw, h)
end)







local blurMat = Material("pp/blurscreen")

local function suppression()
	local s = st.suppress
	if s < 0.02 then return 0 end

	return s * Get("near_blur")
end

hook.Add("HUDPaintBackground", "MRP_ViewFX.Suppress", function()
	local a = suppression()
	if a <= 0 then return end

	surface.SetMaterial(blurMat)
	surface.SetDrawColor(255, 255, 255, 255 * math.min(a * 1.4, 1))

	 
	for i = 1, 2 do
		blurMat:SetFloat("$blur", i * 1.6 * a)
		blurMat:Recompute()
		render.UpdateScreenEffectTexture()
		surface.DrawTexturedRect(0, 0, ScrW(), ScrH())
	end
end)

hook.Add("RenderScreenspaceEffects", "MRP_ViewFX.Suppress", function()
	local a = suppression()
	if a <= 0 then return end

	DrawColorModify({
		["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
		["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
		["$pp_colour_brightness"] = -0.04 * a,
		["$pp_colour_contrast"] = 1 + 0.12 * a,
		["$pp_colour_colour"] = 1 - 0.25 * a,
	})
end)

 







local KILL_TONS = { ok = true, ko = true, record = true, rare = true }

 
 
 
function MRP_ViewFX.PlayKill(lines, force)
	if not force and not MRP_ViewFX.Pref("kills") then return end
	if not (MRP and MRP.Fx and MRP.Fx.Tag) then return end

	MRP.Fx.Tag(lines)
end

net.Receive("mrp_viewfx.Kill", function()
	local n = net.ReadUInt(3)
	local lines = {}

	for _ = 1, math.min(n, 4) do
		local texte = string.sub(net.ReadString(), 1, 40)
		local ton = net.ReadString()

		lines[#lines + 1] = { texte, KILL_TONS[ton] and ton or "record" }
	end

	if #lines > 0 then MRP_ViewFX.PlayKill(lines) end
end)

