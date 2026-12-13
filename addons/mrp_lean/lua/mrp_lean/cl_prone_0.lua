-- oink.industries
-- lua source: addons/mrp_lean/lua/mrp_lean/cl_prone.lua



















MRP_Prone = MRP_Prone or {}

local P = MRP_Prone
local C = P.Config

 
C.DoubleTap = 0.35

local GROUP = "Déplacement"

local cvKey = CreateClientConVar("mrp_prone_key", "0", true, false,
	"Code de la touche pour s'allonger et se relever (BUTTON_CODE, 0 = aucune)")
local cvDouble = CreateClientConVar("mrp_prone_doubletap", "0", true, false,
	"1 : il faut presser la touche deux fois de suite pour s'allonger ou se relever")
local cvJump = CreateClientConVar("mrp_prone_jump", "1", true, false,
	"1 : sauter releve un joueur allongé")
local cvHint = CreateClientConVar("mrp_prone_hint", "0", true, false,
	"1 une fois l'astuce de la touche affichée")

 
 
 

local function register()
	if not MRP.Keys then return end

	MRP.Keys.Register({
		id = "prone", group = GROUP, order = 10,
		label = "S'allonger, se relever", help = "À terre, on rampe et on passe sous les obstacles bas",
		convar = "mrp_prone_key",
	})

	MRP.Keys.Option({
		id = "prone_doubletap", group = GROUP, order = 20,
		label = "S'allonger : double appui",
		help = "Deux pressions rapprochées, pour partager la touche avec s'accroupir",
		convar = "mrp_prone_doubletap",
	})

	MRP.Keys.Option({
		id = "prone_jump", group = GROUP, order = 30,
		label = "Sauter relève",
		help = "Allongé, la touche de saut remet debout",
		convar = "mrp_prone_jump",
	})
end

register()

 
function P.GetKey()
	if MRP.Keys and MRP.Keys.Entries.prone then return MRP.Keys.Get("prone") end

	local code = cvKey:GetInt()

	return code > 0 and code or 0
end

 
 
 

local pulse = false
local wasDown, wasJump = false, false
local lastTap = 0

concommand.Add("mrp_prone", function() pulse = true end, nil,
	"S'allonger ou se relever")











hook.Add("CreateMove", "MRP_Prone.Input", function(cmd)
	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	local code = P.GetKey()
	local down = code > 0 and not MRP_Lean.Busy() and input.IsButtonDown(code)

	if down and not wasDown then
		if cvDouble:GetBool() then
			local now = RealTime()

			if now - lastTap <= C.DoubleTap then
				pulse, lastTap = true, 0
			else
				lastTap = now
			end
		else
			pulse = true
		end
	end

	wasDown = down

	 
	local jump = cmd:KeyDown(IN_JUMP)

	if jump and not wasJump and cvJump:GetBool() and P.State(ply, CurTime()) == P.PRONE then
		pulse = true
	end

	wasJump = jump

	if cmd:CommandNumber() == 0 or not pulse then return end

	pulse = false
	cmd:AddKey(C.In)
end)

 
 
 

local REASONS = {
	room  = "Pas assez de place pour se relever ici.",
	model = "Ce personnage ne peut pas s'allonger.",
}

local nextWarn = 0

 
 
function P.Refused(ply, why)
	local text = REASONS[why]
	if not text or ply ~= LocalPlayer() then return end

	local now = RealTime()
	if now < nextWarn then return end

	nextWarn = now + 2

	MRP.Notify(text, "warning", 3)
end






net.Receive("mrp_prone.sync", function()
	local at = net.ReadInt(32)
	local ply = LocalPlayer()

	if IsValid(ply) then ply:SetNW2Int("mrp_prone.at", at) end
end)






timer.Create("MRP_Prone.Hint", 180, 0, function()
	if cvHint:GetBool() or P.GetKey() > 0 then return timer.Remove("MRP_Prone.Hint") end

	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() or not P.Enabled() then return end

	MRP.Notify({
		title = "S'allonger",
		text = "Vous pouvez vous allonger et ramper. Choisissez votre touche : {touche:gm_showspare2}, puis « Touches » (ou le menu {touche:+menu_context}).",
		kind = "info", icon = "keyboard", life = 10,
	})

	RunConsoleCommand("mrp_prone_hint", "1")
	timer.Remove("MRP_Prone.Hint")
end)








local function headHeight(ply)
	local b = ply:LookupBone("ValveBiped.Bip01_Head1")
	if not b then return nil end

	ply:SetupBones()

	local m = ply:GetBoneMatrix(b)

	return m and (m:GetTranslation().z - ply:GetPos().z) / math.max(ply:GetModelScale(), 0.1)
end

local pending = {}

local function check(ply, at, late)
	if not (IsValid(ply) and ply:IsPlayer()) or ply == LocalPlayer() then return end

	 
	 
	if ply:IsDormant() then
		if not late then pending[ply] = at end
		return
	end

	local mine = ply:GetNW2Int("mrp_prone.at", 0)
	local why

	if mine ~= at then
		 
		 
		if not late then ply:SetNW2Int("mrp_prone.at", at) end
		why = ("etat %d au lieu de %d, %s"):format(mine, at, late and "au retour dans le champ, non repris" or "repris")
	elseif at == 0 and ply:Alive() and not ply:GetNoDraw()
		and not ply:InVehicle() and not ply:Crouching() then
		local h = headHeight(ply)

		if h and h < 40 then
			why = ("corps bas (tete a %d), etat juste, sequence %s"):format(h, ply:GetSequenceName(ply:GetSequence()))
		end
	end

	if not why then return end

	net.Start("mrp_prone.report")
		net.WriteEntity(ply)
		net.WriteString(why)
	net.SendToServer()
end

net.Receive("mrp_prone.confirm", function()
	local ply = net.ReadEntity()
	check(ply, net.ReadInt(32))
end)






hook.Add("NotifyShouldTransmit", "MRP_Prone.Confirm", function(ent, should)
	local at = pending[ent]
	if not should or at == nil then return end

	pending[ent] = nil

	timer.Simple(1, function() check(ent, at, true) end)
end)








net.Receive("mrp_prone.state", function()
	local sent = net.ReadUInt(32)
	local want = {}

	for _ = 1, net.ReadUInt(8) do
		local idx = net.ReadUInt(8)

		want[idx] = net.ReadInt(32)
	end

	local margin = math.ceil(1 / engine.TickInterval())
	local me = LocalPlayer()

	for _, ply in player.Iterator() do
		if ply ~= me and not ply:IsDormant() then
			local mine = ply:GetNW2Int("mrp_prone.at", 0)
			local at = want[ply:EntIndex()] or 0

			if mine ~= at and math.abs(mine) < sent - margin then
				ply:SetNW2Int("mrp_prone.at", at)
			end
		end
	end
end)

hook.Add("EntityRemoved", "MRP_Prone.Confirm", function(ent)
	pending[ent] = nil
end)

