-- oink.industries
-- lua source: addons/mrp_fentanyl/lua/mrp_fentanyl/sh_access.lua












local F = MRP_Fentanyl

F.NW_CHARGE  = "mrp_fentanyl.c"     
F.NW_CHARGET = "mrp_fentanyl.ct"
F.NW_PPE     = "mrp_fentanyl.ppe"   
F.NW_OD      = "mrp_fentanyl.od"    
F.NW_RAG     = "mrp_fentanyl.rag"   
F.NW_TASK      = "mrp_fentanyl.task"    
F.NW_TASKSTART = "mrp_fentanyl.tasks"
F.NW_TASKEND   = "mrp_fentanyl.taske"
F.NW_TASKENT   = "mrp_fentanyl.taskent"  
 
 
F.NW_FOCUS     = "mrp_fentanyl.focus"     
F.NW_FOCUSNAME = "mrp_fentanyl.focusn"    
F.NW_FOCUSEND  = "mrp_fentanyl.focuse"    
 
 
 
F.NW_HOLDER    = "mrp_fentanyl.holder"

 
 
 
 
 
 
F.NW_MANUAL = "mrp_fentanyl.manual"
F.NW_MAN    = "mrp_fentanyl.man"
F.NW_MOP    = "mrp_fentanyl.mop"
F.NW_MSTEP  = "mrp_fentanyl.mstep"
F.NW_MSTEPT = "mrp_fentanyl.mstept"
F.NW_MA     = "mrp_fentanyl.ma"
F.NW_MB     = "mrp_fentanyl.mb"
F.NW_MC     = "mrp_fentanyl.mc"
F.NW_MAMT   = "mrp_fentanyl.mamt"
F.NW_MSPILL = "mrp_fentanyl.mspill"
F.NW_MPEND  = "mrp_fentanyl.mpend"
F.NW_FILL   = "mrp_fentanyl.fill"

local function jobCommand(ply)
	local job = RPExtraTeams and RPExtraTeams[ply:Team()]
	return job and job.command and string.lower(job.command) or ""
end

function F.IsRescue(ply)
	return IsValid(ply) and F.JobList("rescue_jobs")[jobCommand(ply)] == true
end

function F.IsPolice(ply)
	if not IsValid(ply) then return false end

	if isfunction(MRP.Peut) then
		return MRP.Peut(ply, "fentanyl.demanteler") == true
	end

	return ply.isCP and ply:isCP() or false
end

 
function F.CanProduce(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false, "" end
	if not F.Enabled() then return false, "Les laboratoires sont coupés." end

	if isfunction(MRP.Peut) then
		local ok, why = MRP.Peut(ply, "fentanyl.produire")
		if not ok then return false, why or "Votre métier ne le permet pas." end
	elseif MRP.Jobs and isfunction(MRP.Jobs.Peut) then
		 
		if not MRP.Jobs.Peut(ply, "illegal") then return false, "Votre métier ne le permet pas." end
	else
		if ply.isCP and ply:isCP() then return false, "Pas avec l'insigne." end
		if F.IsRescue(ply) then return false, "Pas en service de secours." end
	end

	if ply:GetNW2Float(F.NW_OD, 0) > 0 then return false, "" end

	local veto, why = hook.Run("MRP_Fentanyl.CanProduce", ply)
	if veto == false then return false, why or "Impossible pour l'instant." end

	return true
end











function F.Hindered(ply)
	if not IsValid(ply) then return false end

	if MRP_Police and MRP_Police.EstMenotte and MRP_Police.EstMenotte(ply) then return true, "Pas avec les menottes." end
	if MRP_Medic and MRP_Medic.IsDown and MRP_Medic.IsDown(ply) then return true, "Vous êtes à terre." end
	if ply.isArrested and ply:isArrested() then return true, "Pas en détention." end

	return false
end

function F.IsProtected(ply)
	return IsValid(ply) and ply:GetNW2Float(F.NW_PPE, 0) > CurTime()
end

function F.InOverdose(ply)
	return IsValid(ply) and ply:GetNW2Float(F.NW_OD, 0) > 0
end

 
 
 
 
 
hook.Add("MRP.Inventory.AllowClass", "MRP_Fentanyl", function(kind, class)
	if kind ~= "entity" then return end

	for _, def in pairs(F.Items or {}) do
		if def.class == class then return true end
	end
end)

 
 
 

 
 
local REACH_SLACK = 16

 
 
 
function F.Blocks(e)
	return not (e:IsPlayer() or e.MRPFentanylStation or e.MRPFentanylItem)
end

















function F.CanReach(ply, ent, range)
	local eye = ply:EyePos()
	local nearest = ent:NearestPoint(eye)
	local station = ent.MRPFentanylStation

	if eye:DistToSqr(nearest) > ((range or F.Reach(ent)) + REACH_SLACK) ^ 2 then
		return false, station and "Approchez-vous de l'appareil." or "Approchez-vous.", true
	end

	 
	local function blocks(e) return e ~= ent and F.Blocks(e) end
	local function sees(point)
		return not util.TraceLine({ start = eye, endpos = point, mask = MASK_SOLID, filter = blocks }).Hit
	end

	if sees(ent:WorldSpaceCenter()) or sees(ent:LocalToWorld(Vector(0, 0, ent:OBBMaxs().z))) or sees(nearest) then return true end

	return false, station and "Rien ne doit vous séparer de l'appareil." or "Rien ne doit vous séparer de l'objet.", false
end

 
 
 

 
function F.ChargeOf(ply)
	if not IsValid(ply) then return 0 end

	local c = ply:GetNW2Float(F.NW_CHARGE, 0)
	if c <= 0 then return 0 end

	local dt = math.max(0, CurTime() - ply:GetNW2Float(F.NW_CHARGET, 0))
	return c * 0.5 ^ (dt / F.Num("halflife"))
end






function F.SpeedScale(c)
	if c <= 50 then return 1 end
	return 1 - 0.35 * math.Clamp((c - 50) / 30, 0, 1)
end

hook.Add("SetupMove", "MRP_Fentanyl.Slow", function(ply, mv)
	local c = F.ChargeOf(ply)
	if c <= 50 then return end

	local cap = ply:GetWalkSpeed() * F.SpeedScale(c)
	if mv:GetMaxClientSpeed() > cap then mv:SetMaxClientSpeed(cap) end
end)

