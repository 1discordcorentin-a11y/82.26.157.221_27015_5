-- oink.industries
-- lua source: addons/mrp_tabac/lua/mrp_tabac/cl_vape_bras.lua











local T = MRP_Tabac
local V = MRP_Tabac.Vape

local cache={}
function V.CorrectiveRules(model)
	if cache[model]~=nil then return cache[model] end
	local result={};cache[model]=result
	local f=file.Open(model,"rb","GAME");if not f then return result end
	local size=f:Size()
	if size<164 or f:Read(4)~="IDST" then f:Close();return result end
	local version=f:ReadLong()
	if version<44 or version>49 then f:Close();return result end
	f:Seek(156);local count,offset=f:ReadLong(),f:ReadLong()
	if count<1 or count>512 or offset<164 or offset+count*216>size then f:Close();return result end
	local function floats(n) local t={};for i=1,n do t[i]=f:ReadFloat() end;return t end
	for id=0,count-1 do
		local base=offset+id*216
		f:Seek(base+4);local parent=f:ReadLong()
		f:Seek(base+164);local kind,relative=f:ReadLong(),f:ReadLong()
		local proc=base+relative
		if kind==2 and relative>0 and proc+12<=size then
			f:Seek(proc);local control,n,trigger=f:ReadLong(),f:ReadLong(),f:ReadLong()
			if control>=0 and control<count and n>0 and n<=32 and trigger>=12 and proc+trigger+n*48<=size then
				f:Seek(offset+control*216+4);local controlParent=f:ReadLong()
				local rule={parent=parent,control=control,controlParent=controlParent,triggers={}}
				for i=0,n-1 do
					f:Seek(proc+trigger+i*48);local tolerance=f:ReadFloat();local target=floats(4)
					local pos=Vector(f:ReadFloat(),f:ReadFloat(),f:ReadFloat());local rotation=floats(4)
					rule.triggers[#rule.triggers+1]={tolerance=tolerance,target=target,pos=pos,rotation=rotation}
				end
				result[id]=rule
			end
		end
	end
	f:Close();return result
end
local function quaternion(m)
	local a=m:GetAngles();local r,p,y=math.rad(a.r)*.5,math.rad(a.p)*.5,math.rad(a.y)*.5
	local sr,cr,sp,cp,sy,cy=math.sin(r),math.cos(r),math.sin(p),math.cos(p),math.sin(y),math.cos(y)
	return {sr*cp*cy-cr*sp*sy,cr*sp*cy+sr*cp*sy,cr*cp*sy-sr*sp*cy,cr*cp*cy+sr*sp*sy}
end
local function dot(a,b) return a[1]*b[1]+a[2]*b[2]+a[3]*b[3]+a[4]*b[4] end
local function transform(q,pos)
	local length=math.sqrt(dot(q,q));if length<.000001 then return end
	local x,y,z,w=q[1]/length,q[2]/length,q[3]/length,q[4]/length
	local forward=Vector(1-2*(y*y+z*z),2*(x*y+z*w),2*(x*z-y*w))
	local up=Vector(2*(x*z+y*w),2*(y*z-x*w),1-2*(x*x+y*y))
	local m=Matrix();m:SetAngles(forward:AngleEx(up));m:SetTranslation(pos);return m
end
function V.EvaluateCorrective(rule,before,changed)
	local parent=changed[rule.parent] or before[rule.parent]
	local control=changed[rule.control] or before[rule.control]
	local controlParent=changed[rule.controlParent] or before[rule.controlParent]
	if not parent or not control or not controlParent then return end
	local q=quaternion(controlParent:GetInverse()*control)
	local sum,weights=0,{}
	for i,t in ipairs(rule.triggers) do
		local weight=math.max(0,1-2*math.acos(math.Clamp(math.abs(dot(q,t.target)),0,1))*t.tolerance)
		weights[i]=weight;sum=sum+weight
	end
	if sum<=.001 then local t=rule.triggers[1];return parent*transform(t.rotation,t.pos) end
	local rotation,pos={0,0,0,0},Vector(0,0,0)
	for i,t in ipairs(rule.triggers) do
		if weights[i]>0 then
			 
			 
			if dot(rotation,t.rotation)<0 then for j=1,4 do rotation[j]=-rotation[j] end end
			local weight=weights[i]/sum
			for j=1,4 do rotation[j]=rotation[j]+t.rotation[j]*weight end
			pos=pos+t.pos*weight
		end
	end
	local localMatrix=transform(rotation,pos)
	if localMatrix then return parent*localMatrix end
end

local bindCache={}
local function mdlBindPose(model)
	 
	 
	local f=file.Open(model,"rb","GAME");if not f then return end
	local size=f:Size()
	if size<164 or f:Read(4)~="IDST" then f:Close();return end
	local version=f:ReadLong()
	if version<44 or version>49 then f:Close();return end
	f:Seek(156);local count,offset=f:ReadLong(),f:ReadLong()
	if count<1 or count>512 or offset<164 or offset+count*216>size then f:Close();return end
	local bones={}
	for id=0,count-1 do
		f:Seek(offset+id*216+96)
		local matrix=Matrix()
		for row=1,3 do for col=1,4 do matrix:SetField(row,col,f:ReadFloat()) end end
		bones[id]={matrix=matrix}
	end
	f:Close();return bones
end
local function bindPose(p)
	if not p.GetModel then return false end
	local model=p:GetModel()
	if bindCache[model]==nil then
		local _,bones=util.GetModelMeshes(model)
		local raw=mdlBindPose(model)
		if raw then
			bones=bones or {}
			for id,value in pairs(raw) do if not bones[id] then bones[id]=value end end
		end
		bindCache[model]=bones or false
	end
	return bindCache[model]
end
V.ThirdPersonBindPose=bindPose

local function setBone(p,id,matrix)
	local name=p:GetBoneName(id)
	if name and name~="__INVALIDBONE__" then p:SetBoneMatrix(id,matrix) end
end
local function copyAt(original,pos,ang,scale)
	local m=Matrix(original);m:SetTranslation(pos);m:SetAngles(ang)
	if scale then m:SetScale(scale) end
	return m
end
function V.SolveWorldArm(shoulder,target,pole,l1,l2)
	local delta=target-shoulder;local distance=delta:Length()
	if distance<.001 or l1<.001 or l2<.001 then return end
	local axis=delta*(1/distance)
	local d=math.Clamp(distance,math.abs(l1-l2)+.001,l1+l2-.001)
	target=shoulder+axis*d
	local along=(l1*l1-l2*l2+d*d)/(2*d)
	local perpendicular=pole-shoulder-axis*((pole-shoulder):Dot(axis))
	if perpendicular:LengthSqr()<.000001 then
		perpendicular=axis:Cross(Vector(0,0,1))
		if perpendicular:LengthSqr()<.000001 then perpendicular=axis:Cross(Vector(0,1,0)) end
	end
	local elbow=shoulder+axis*along+perpendicular:GetNormalized()*math.sqrt(math.max(0,l1*l1-along*along))
	return elbow,target
end
local function fingerDirection(from,to,maximum)
	from=from:GetNormalized();to=to:GetNormalized()
	local angle=math.acos(math.Clamp(from:Dot(to),-1,1))
	local limit=math.rad(maximum)
	if angle<=limit then return to end
	local sideways=to-from*from:Dot(to)
	if sideways:LengthSqr()<.000001 then return from end
	return from*math.cos(limit)+sideways:GetNormalized()*math.sin(limit)
end
local function fingerAngle(matrix,direction)
	local forward=matrix:GetForward():GetNormalized()
	local target=direction:GetNormalized()
	local axis=forward:Cross(target)
	local angle=matrix:GetAngles()
	if axis:LengthSqr()>.000001 then
		angle:RotateAroundAxis(axis:GetNormalized(),math.deg(math.acos(math.Clamp(forward:Dot(target),-1,1))))
	end
	return angle
end
function V.SolveWorldFinger(base,goal,pole,l1,l2,digit)
	local delta=goal-base
	if delta:LengthSqr()<.000001 then return end
	local maxFlex=digit==0 and 85 or 110
	local minimum=math.sqrt(l1*l1+l2*l2+2*l1*l2*math.cos(math.rad(maxFlex)))
	if delta:Length()<minimum then goal=base+delta:GetNormalized()*minimum end
	return V.SolveWorldArm(base,goal,pole,l1,l2)
end
function V.ThirdPersonSequence(w,button,lift)
	if w:GetInserting() then
		return "insert",math.Clamp((CurTime()-w:GetInsertAt())/V.InsertSeconds,0,1)
	end
	lift=lift or w:GetMouthLift() or 0;button=button or w:GetButtonAmount() or 0
	if lift>0 then return "raise",lift end
	if button>0 then return "press",button end
	return "idle",0
end
V.NativeCSSModels={
	["models/player/ct_gign.mdl"]=true,["models/player/ct_gsg9.mdl"]=true,
	["models/player/ct_sas.mdl"]=true,["models/player/ct_urban.mdl"]=true,
	["models/player/t_arctic.mdl"]=true,["models/player/t_guerilla.mdl"]=true,
	["models/player/t_leet.mdl"]=true,["models/player/t_phoenix.mdl"]=true,
}
 
 
function V.WorldArmPole(shoulder,body,side)
	return shoulder+body:Forward()*2+body:Right()*(side=="R" and 2 or -2)-Vector(0,0,24)
end
 
 
function V.WorldShoulderUp(upper,desired,body)
	local axis=upper:GetNormalized()
	local reference=body:Right()*-1
	reference=reference-axis*reference:Dot(axis)
	if reference:LengthSqr()<.001 then
		reference=body:Forward()-axis*body:Forward():Dot(axis)
	end
	reference=reference:GetNormalized()
	local target=desired-axis*desired:Dot(axis)
	if target:LengthSqr()<.001 then return reference end
	target=target:GetNormalized()
	local roll=math.deg(math.atan2(axis:Dot(reference:Cross(target)),reference:Dot(target)))
	local limited=math.rad(22)*math.sin(math.rad(roll))
	return reference*math.cos(limited)+axis:Cross(reference)*math.sin(limited)
end
local function relaxedArm(p,before,write,side,force,bind)
	if not force and not V.NativeCSSModels[string.lower(p:GetModel() or "")] then return end
	 
	 
	local prefix="ValveBiped.Bip01_"..side.."_"
	local sign=side=="R" and 1 or -1
	local upper=p:LookupBone(prefix.."UpperArm");local fore=p:LookupBone(prefix.."Forearm");local hand=p:LookupBone(prefix.."Hand")
	if not before[upper] or not before[fore] or not before[hand] then return end
	local u,f,h=before[upper],before[fore],before[hand]
	local shoulder=u:GetTranslation()
	local l1=(f:GetTranslation()-shoulder):Length();local l2=(h:GetTranslation()-f:GetTranslation()):Length()
	local _,body=V.WorldHandsFrame(p)
	local direction=(Vector(0,0,-1)+body:Right()*(sign*.035)+body:Forward()*.015):GetNormalized()
	local goal=shoulder+direction*((l1+l2)*.999)
	local pole=V.WorldArmPole(shoulder,body,side)
	local elbow,wrist=V.SolveWorldArm(shoulder,goal,pole,l1,l2)
	if not elbow then return end
	local a,b=elbow-shoulder,wrist-elbow
	local up=a:Cross(b):GetNormalized()*-1
	local restUpper=copyAt(u,shoulder,a:AngleEx(up))
	local restFore=copyAt(f,elbow,b:AngleEx(up))
	 
	local handLocal=bind and bind[fore] and bind[hand] and bind[fore].matrix*bind[hand].matrix:GetInverse()
	local restHand=restFore*(handLocal or f:GetInverse()*h)
	restHand:SetTranslation(wrist)
	local delta=restHand*h:GetInverse()
	local rest={[upper]=restUpper,[fore]=restFore,[hand]=restHand}
	for id,m in pairs(before) do
		local name=p:GetBoneName(id)
		if name and name:find(prefix.."Finger",1,true)==1 then
			local relative=bind and bind[hand] and bind[id] and bind[hand].matrix*bind[id].matrix:GetInverse()
			rest[id]=relative and restHand*relative or delta*m
		end
	end
	for id,m in pairs(rest) do write(id,m) end
end
function V.PrepareThirdPerson(p,w)
	if not IsValid(p) or not IsValid(w) or not p:Alive() then return end
	 
	if not T.BrasCalcules(p) then return end
	local frame=FrameNumber()
	if w.IVWorldFrame==frame and IsValid(w.IVWorldHands) then return w.IVWorldHands end
	for _,side in ipairs({"R","L"}) do
		for _,part in ipairs({"UpperArm","Forearm","Hand"}) do
			if not p:LookupBone("ValveBiped.Bip01_"..side.."_"..part) then return end
		end
	end
	if not IsValid(w.IVWorldHands) then
		w.IVWorldHands=ClientsideModel("models/interactive_vape/c_vape_hands_v22.mdl",RENDERGROUP_BOTH)
		if not IsValid(w.IVWorldHands) then return end
		w.IVWorldHands:SetNoDraw(true)
	end
	local hands=w.IVWorldHands
	local blend=math.Clamp(FrameTime()*20,0,1)
	w.IVWorldButton=Lerp(blend,w.IVWorldButton or w:GetButtonAmount() or 0,w:GetButtonAmount() or 0)
	w.IVWorldLift=Lerp(blend,w.IVWorldLift or w:GetMouthLift() or 0,w:GetMouthLift() or 0)
	local name,cycle=V.ThirdPersonSequence(w,w.IVWorldButton,w.IVWorldLift)
	local sequence=hands:LookupSequence(name)
	if hands:GetSequence()~=sequence then hands:ResetSequence(sequence) end
	hands:SetCycle(cycle);hands:SetPlaybackRate(0)
	local pos,ang=V.WorldHandsFrame(p)
	local lift=name=="raise" and cycle or 0
	local eased=lift*lift*lift*(lift*(lift*6-15)+10)
	ang:RotateAroundAxis(ang:Right(),-25*eased)
	hands:SetPos(pos);hands:SetAngles(ang)
	hands:InvalidateBoneCache();hands:SetupBones()
	local deviceID=hands:LookupBone("IV.Device")
	local device=deviceID and hands:GetBoneMatrix(deviceID)
	if device and eased>0 then
		local lips=V.MouthSocket(p)
		local tip=device:GetTranslation()+device:GetUp()*(5.01*V.HandScale)
		 
		 
		local arc=math.sin(math.pi*eased)
		local _,body=V.WorldHandsFrame(p)
		hands:SetPos(pos+(lips-tip)*eased+body:Forward()*(3.5*arc)+body:Right()*(1.2*arc))
		hands:InvalidateBoneCache();hands:SetupBones()
	end
	hands.IVOffsets={};hands.IVCartTransform=nil
	w.IVWorldFrame=frame
	if not p.IVVapeBoneCallback then
		p.IVVapeBoneCallback=p:AddCallback("BuildBonePositions",function(actor) V.ApplyThirdPersonPose(actor) end)
	end
	p:InvalidateBoneCache();p:SetupBones()
	return hands
end
 
 
local housingOutline={
	{0.1186920,-0.4317562},
	{0.1537182,-0.4139094},
	{0.1815152,-0.3861124},
	{0.1993619,-0.3510861},
	{0.2055115,-0.3122593},
	{0.2164452,-0.1319136},
	{0.2164451,0.1312144},
	{0.2055113,0.3115601},
	{0.1993617,0.3503870},
	{0.1815150,0.3854132},
	{0.1537180,0.4132102},
	{0.1186918,0.4310569},
	{0.0798649,0.4372065},
	{-0.0798688,0.4372064},
	{-0.1186957,0.4310569},
	{-0.1537219,0.4132100},
	{-0.1815189,0.3854130},
	{-0.1993656,0.3503868},
	{-0.2055153,0.3115599},
	{-0.2123967,0.1560987},
	{-0.2055150,-0.3122594},
	{-0.1993654,-0.3510863},
	{-0.1815187,-0.3861125},
	{-0.1537217,-0.4139095},
	{-0.1186953,-0.4317562},
	{-0.0798685,-0.4379058},
	{0.0798651,-0.4379057}
}
function V.HousingContact(q)
	if q.z<=0 or q.z>=3.993 or math.abs(q.x)>.217 or math.abs(q.y)>.439 then return end
	local nearest,normal=math.huge,nil
	for i,a in ipairs(housingOutline) do
		local b=housingOutline[i%#housingOutline+1]
		local x,y=b[1]-a[1],b[2]-a[2]
		local length=math.sqrt(x*x+y*y)
		if length>.000001 then
			local depth=((q.x-a[1])*(-y)+(q.y-a[2])*x)/length
			if depth<0 then return end
			if depth<nearest then nearest=depth;normal=Vector(y/length,-x/length,0) end
		end
	end
	return normal,nearest
end
local gripSkinCache={}
local function gripSkin(p)
	if not p.GetModel then return false end
	local model=p:GetModel()
	if gripSkinCache[model] then return gripSkinCache[model] end
	local meshes,bind=util.GetModelMeshes(model)
	 
	 
	 
	local samples,byDigit,seen={},{},{}
	for _,mesh in ipairs(meshes or {}) do
		for _,vertex in ipairs(mesh.verticies or {}) do
			local digit,amount=nil,0
			for _,bw in ipairs(vertex.weights or {}) do
				local name=p:GetBoneName(bw.bone)
				local d=name and name:match("^ValveBiped%.Bip01_R_Finger(%d)")
				if d then digit=tonumber(d);amount=amount+bw.weight end
			end
			if digit and amount>.75 and bind then
				local v=vertex.pos
				local key=string.format("%d %.2f %.2f %.2f",digit,v.x,v.y,v.z)
				if not seen[key] then
					seen[key]=true
					local weights={}
					for _,bw in ipairs(vertex.weights) do
						local b=bind[bw.bone]
						if b then weights[#weights+1]={bone=bw.bone,weight=bw.weight,pos=b.matrix*v} end
					end
					local sample={digit=digit,weights=weights}
					samples[#samples+1]=sample
					byDigit[digit]=byDigit[digit] or {};table.insert(byDigit[digit],sample)
				end
			end
		end
	end
	local result={samples=samples,byDigit=byDigit,bind=bind};gripSkinCache[model]=result;return result
end
local function clearGrip(p,source,before,changed,write)
	local skin=gripSkin(p);if not skin.bind or #skin.samples==0 then return end
	local id=source:LookupBone("IV.Device");local body=id and source:GetBoneMatrix(id)
	if not body then return end
	local frame=Matrix(body);frame:SetTranslation(frame:GetTranslation()+(source.IVOffsets.R or Vector()))
	local inverse=frame:GetInverse()
	local spent=source.IVFingerBudget or {};source.IVFingerBudget=spent
	 
	local pending={[0]=true,true,true,true,true}
	for pass=1,8 do
		local contacts={}
		for digit in pairs(pending) do
			for _,sample in ipairs(skin.byDigit[digit] or {}) do
				local pos=Vector()
				for _,bw in ipairs(sample.weights) do
					local m=changed[bw.bone] or before[bw.bone]
					if m then pos=pos+(m*bw.pos)*bw.weight end
				end
				local q=(inverse*pos)*(1/V.HandScale)
				local normal,depth=V.HousingContact(q)
				if normal then
					local root=p:LookupBone("ValveBiped.Bip01_R_Finger"..digit)
					if root and changed[root] then
						local rootX=(inverse*changed[root]:GetTranslation()).x
						local sign=rootX<0 and -1 or 1
						local distance=(.235-sign*q.x)*V.HandScale
						if not contacts[digit] or distance>contacts[digit].depth then
							contacts[digit]={pos=pos,depth=distance,normal=Vector(sign,0,0),root=root}
						end
					end
				end
			end
		end
		pending={}
		for digit,hit in pairs(contacts) do
			local pivot=changed[hit.root]:GetTranslation()
			local radial=hit.pos-pivot
			local outward=(frame*hit.normal-frame:GetTranslation()):GetNormalized()
			local axis=radial:Cross(outward)
			local radius=axis:Length()
			local allowance=math.max(0,18-(spent[digit] or 0))
			if radius>.15 and allowance>0 then
				local degrees=math.min(4,allowance,math.deg(math.asin(math.Clamp(hit.depth/radius,0,1))))
				local angle=Angle();angle:RotateAroundAxis(axis:GetNormalized(),degrees)
				local turn=Matrix();turn:SetAngles(angle)
				turn:SetTranslation(pivot-turn*pivot)
				for _,suffix in ipairs({"","1","2"}) do
					local bone=p:LookupBone("ValveBiped.Bip01_R_Finger"..digit..suffix)
					if bone and changed[bone] then write(bone,turn*changed[bone]) end
				end
				spent[digit]=(spent[digit] or 0)+degrees;pending[digit]=true
			end
		end
		if not next(pending) then break end
	end
end
function V.ThirdPersonGripFit(p,source,side)
	local model=p:GetModel() or ""
	if side~="R" then return Vector() end
	local fit
	if (model:find("^models/player/group0[123]") and model:find("/male_",1,true)) or model=="models/player/odessa.mdl" or model=="models/player/soldier_stripped.mdl" then
		fit=Vector(0,.25,0)
		if model:find("/male_0[378]%.mdl$") then fit.y=.30 end
	elseif model=="models/player/zombie_soldier.mdl" then
		fit=Vector(.18,0,0)
	else return Vector() end
	local id=source:LookupBone("IV.Device");local frame=id and source:GetBoneMatrix(id)
	if not frame then return Vector() end
	 
	 
	return frame*(fit*V.HandScale)-frame:GetTranslation()
end
 
 
function V.MainsPortees(w)
	return V.IsWeapon(w) or (IsValid(w) and w.MRPPaquet == true)
end
function V.ApplyThirdPersonPose(p)
	local w=p:GetActiveWeapon()
	if not V.MainsPortees(w) or not p:Alive() or w.IVWorldFrame~=FrameNumber() then return end
	local source=w.IVWorldHands;if not IsValid(source) then return end
	 
	 
	 
	local frameNumber=FrameNumber()
	if p.IVPoseFrame==frameNumber and p.IVPoseCache then
		for id,m in pairs(p.IVPoseCache) do setBone(p,id,m) end
		return
	end
	 
	 
	local before,changed={},{}
	local bind=bindPose(p)
	local rules=V.CorrectiveRules(p:GetModel())
	for id=0,p:GetBoneCount()-1 do
		local m=p:GetBoneMatrix(id)
		if m then before[id]=Matrix(m) end
	end
	local function write(id,m) changed[id]=m;setBone(p,id,m) end
	source.IVFingerBudget={}
	local _,mouthAttached,mouthHandsVisible=V.MouthState(w)
	 
	 
	 
	 
	 
	relaxedArm(p,before,write,"L",false,bind)
	if mouthAttached then relaxedArm(p,before,write,"R",false,bind) end
	for _,side in ipairs({"R","L"}) do
		local inserting=w:GetInserting()
		local elapsed=CurTime()-(w:GetInsertAt() or 0)
		local weight=1
		local _,attached,handVisible,withdraw=V.MouthState(w)
		if side=="R" and attached then weight=handVisible==false and 0 or 1-(withdraw or 0) end
		if side=="L" then
			weight=inserting and math.min(math.Clamp(elapsed/.4,0,1),math.Clamp((V.InsertSeconds-elapsed)/.4,0,1)) or 0
			weight=weight*weight*(3-2*weight)
		end
		local prefix="ValveBiped.Bip01_"..side.."_"
		local ids,original,authored={},{},{}
		for _,part in ipairs({"UpperArm","Forearm","Hand","Wrist","Ulna"}) do
			local id=p:LookupBone(prefix..part);local from=source:LookupBone(prefix..part)
			if id and from then ids[part]=id;original[part]=p:GetBoneMatrix(id);authored[part]=source:GetBoneMatrix(from) end
		end
		if weight>0 and original.UpperArm and original.Forearm and original.Hand and authored.Hand and authored.Forearm then
			local shoulder=original.UpperArm:GetTranslation()
			local oldElbow=original.Forearm:GetTranslation();local oldHand=original.Hand:GetTranslation()
			local gripFit=w.MRPPaquet and Vector() or V.ThirdPersonGripFit(p,source,side)
			local goal=LerpVector(weight,oldHand,authored.Hand:GetTranslation()+gripFit)
			local l1=(oldElbow-shoulder):Length();local l2=(oldHand-oldElbow):Length()
			local _,body=V.WorldHandsFrame(p)
			local pole=V.WorldArmPole(shoulder,body,side)
			local elbow,hand=V.SolveWorldArm(shoulder,goal,pole,l1,l2)
			if elbow then
				local offset=hand-authored.Hand:GetTranslation();source.IVOffsets[side]=offset-gripFit
				local upper=elbow-shoulder;local fore=hand-elbow
				local normal=upper:Cross(fore):GetNormalized()
				local shoulderUp=V.WorldShoulderUp(upper,normal*-1,body)
				local upperUp=LerpVector(weight,original.UpperArm:GetUp(),shoulderUp)
				local foreUp=LerpVector(weight,original.Forearm:GetUp(),normal*-1)
				write(ids.UpperArm,copyAt(original.UpperArm,shoulder,upper:AngleEx(upperUp)))
				 
				 
				write(ids.Forearm,copyAt(original.Forearm,elbow,fore:AngleEx(foreUp)))
				local scale=LerpVector(weight,original.Hand:GetScale(),authored.Hand:GetScale()*.82)
				write(ids.Hand,copyAt(authored.Hand,hand,LerpAngle(weight,original.Hand:GetAngles(),authored.Hand:GetAngles()),scale))
				if side=="L" then
					local cartID=source:LookupBone("IV.Cartridge")
					local cart=cartID and source:GetBoneMatrix(cartID)
					if cart then
						local actual=Matrix(changed[ids.Hand]);actual:SetScale(Vector(1,1,1))
						source.IVCartTransform=actual*authored.Hand:GetInverse()*cart
					end
				end
				 
				 
				local nativeHinges=side=="L" and (p:GetModel()=="models/player/dod_american.mdl" or p:GetModel()=="models/player/dod_german.mdl")
				for digit=0,4 do
					local chain,donor,rest,donorRest={},{},{},{}
					local sourceBind=bindPose(source)
					for n,suffix in ipairs({"","1","2"}) do
						local name=prefix.."Finger"..digit..suffix
						chain[n]=p:LookupBone(name)
						local from=source:LookupBone(name)
						donor[n]=from and source:GetBoneMatrix(from)
						local id=chain[n];local parent=id and p:GetBoneParent(id)
						local fromParent=from and source.GetBoneParent and source:GetBoneParent(from)
						donorRest[n]=sourceBind and fromParent and sourceBind[from] and sourceBind[fromParent] and sourceBind[fromParent].matrix*sourceBind[from].matrix:GetInverse()
						rest[n]=bind and parent and bind[id] and bind[parent] and bind[parent].matrix*bind[id].matrix:GetInverse()
					end
					local root,mid,tip=chain[1],chain[2],chain[3]
					if nativeHinges and root and mid and tip and rest[1] and rest[2] and rest[3] then
						 
						 
						local grasp=math.Clamp((V.SeatSeconds+.15-elapsed)/.3,0,1)
						grasp=grasp*grasp*(3-2*grasp)
						for n,id in ipairs(chain) do
							local parent=p:GetBoneParent(id)
							local old=before[parent]:GetInverse()*before[id]
							local angle=rest[n]:GetAngles()
							if digit==0 then angle.y=angle.y+Lerp(grasp,n==1 and 5 or 3,n==1 and 20 or (n==2 and 25 or 8))
							elseif digit==1 then angle.y=angle.y-Lerp(grasp,n==1 and 10 or 15,n==1 and 22 or (n==2 and 45 or 20))
							else angle.y=angle.y-(n==1 and 20 or (n==2 and 35 or 15)) end
							local localPose=Matrix(rest[n]);localPose:SetAngles(LerpAngle(weight,old:GetAngles(),angle));localPose:SetScale(Vector(1,1,1))
							write(id,changed[parent]*localPose)
						end
					elseif root and mid and tip and rest[1] and rest[2] and rest[3] and donor[1] and donor[2] and donor[3] and before[tip] and before[mid] then
						local base=changed[ids.Hand]*rest[1]:GetTranslation()
						local goal=LerpVector(weight,before[tip]:GetTranslation(),donor[3]:GetTranslation()+offset)
						local pole=LerpVector(weight,before[mid]:GetTranslation(),donor[2]:GetTranslation()+offset)
						local l1=scale.x*rest[2]:GetTranslation():Length()
						local l2=scale.x*rest[3]:GetTranslation():Length()
						local joint,endPoint=V.SolveWorldFinger(base,goal,pole,l1,l2,digit)
						if joint then
							local donorHand=authored.Hand
							local baseFrame=changed[ids.Hand]*rest[1]*(donorRest[1] and donorRest[1]:GetInverse() or Matrix())*donorHand:GetInverse()*donor[1]
							local restFrame=changed[ids.Hand]*rest[1]
							local rootDirection=fingerDirection(restFrame:GetForward(),joint-base,digit==0 and 55 or 80)
							joint=base+rootDirection*l1
							local middleDirection=fingerDirection(rootDirection,endPoint-joint,digit==0 and 85 or 110)
							endPoint=joint+middleDirection*l2
							local first=fingerAngle(baseFrame,rootDirection)
							local rootFrame=copyAt(donor[1],base,first,scale)
							local midFrame=rootFrame*rest[2]*(donorRest[2] and donorRest[2]:GetInverse() or Matrix())*donor[1]:GetInverse()*donor[2]
							local second=fingerAngle(midFrame,middleDirection)
							write(root,copyAt(donor[1],base,first,scale))
							write(mid,copyAt(donor[2],joint,second,scale))
							local relative=rest[3]*(donorRest[3] and donorRest[3]:GetInverse() or Matrix())*donor[2]:GetInverse()*donor[3]
							local oldRelative=before[mid]:GetInverse()*before[tip]
							relative:SetAngles(LerpAngle(weight,oldRelative:GetAngles(),relative:GetAngles()))
							write(tip,copyAt(donor[3],endPoint,(changed[mid]*relative):GetAngles(),scale))
						end
					else
						 
						for _,id in ipairs(chain) do
							local parent=p:GetBoneParent(id)
							if before[id] and before[parent] and changed[parent] then write(id,changed[parent]*before[parent]:GetInverse()*before[id]) end
						end
					end
				end
				if nativeHinges and source.IVCartTransform then
					local a=p:LookupBone(prefix.."Finger02");local b=p:LookupBone(prefix.."Finger12")
					local da=source:LookupBone(prefix.."Finger02");local db=source:LookupBone(prefix.."Finger12")
					if changed[a] and changed[b] and da and db then
						local actual=(changed[a]:GetTranslation()+changed[b]:GetTranslation())*.5
						local original=(source:GetBoneMatrix(da):GetTranslation()+source:GetBoneMatrix(db):GetTranslation())*.5+offset
						local attached=math.Clamp((V.SeatSeconds-elapsed)/.3,0,1)
						local cart=source.IVCartTransform
						cart:SetTranslation(cart:GetTranslation()+(actual-original)*(attached*weight))
					end
				end
			end
		end
		if side=="L" and weight==0 and inserting and original.Hand and authored.Hand then
			local cartID=source:LookupBone("IV.Cartridge")
			local cart=cartID and source:GetBoneMatrix(cartID)
			if cart then
				local actual=Matrix(original.Hand);actual:SetScale(Vector(1,1,1))
				source.IVCartTransform=actual*authored.Hand:GetInverse()*cart
			end
		end
	end
	 
	 
	if not w.MRPPaquet and (not mouthAttached or mouthHandsVisible~=false) then clearGrip(p,source,before,changed,write) end
	 
	 
	local visiting={}
	local function follow(id)
		if changed[id] then return changed[id] end
		if visiting[id] or not before[id] then return end
		visiting[id]=true
		local parent=p:GetBoneParent(id)
		local rule=rules[id]
		if rule and (changed[rule.control] or changed[rule.controlParent] or changed[rule.parent]) then
			local m=V.EvaluateCorrective(rule,before,changed)
			if m then write(id,m);return m end
		end
		local moved=parent and parent>=0 and follow(parent)
		if moved and before[parent] then
			 
			 
			 
			local relative=bind and bind[parent] and bind[id] and bind[parent].matrix*bind[id].matrix:GetInverse()
			local m=moved*(relative or before[parent]:GetInverse()*before[id])
			write(id,m)
		end
		return changed[id]
	end
	for id=0,p:GetBoneCount()-1 do follow(id) end
	if not w.MRPPaquet and (not mouthAttached or mouthHandsVisible~=false) then clearGrip(p,source,before,changed,write) end
	p.IVPoseFrame=frameNumber;p.IVPoseCache=changed
end
 








 
 
V.AbordPrise = Vector(3, -1.5, 2.1)
V.AbordAngle = Angle(0, 0, 180)

local function abordLocal()
	local m = Matrix()
	m:Translate(V.AbordPrise)
	m:Rotate(V.AbordAngle)
	return m
end

 
function V.AbordDevice(hand)
	local m = Matrix(hand)
	m:SetScale(Vector(1, 1, 1))
	return m * abordLocal()
end

 
local function fist(digit, segment)
	return -({ 35, 55, 40 })[segment]
end

function V.ApplyAbordPose(p, count)
	if p.IVAbordSampling then return end

	local w = p:GetActiveWeapon()
	if not V.IsWeapon(w) or not p:Alive() or w.IVAbordFrame ~= FrameNumber() or not T.EnMainABord(p, w) then return end

	local hand = p:LookupBone("ValveBiped.Bip01_R_Hand")
	if not hand then return end

	local old = {}
	for i = 0, count - 1 do old[i] = p:GetBoneMatrix(i) end
	if not old[hand] then return end

	local posed = {}
	for i, m in pairs(old) do posed[i] = m end

	 
	local k = math.Clamp((w.IVWorldLift or 0) / V.InhaleContact, 0, 1)
	k = k * k * (3 - 2 * k)

	local rest = T.AMoto(p) and T.ReposMain(p, old)
	local _, attached = V.MouthState(w)

	 
	if k <= 0 and not rest and attached then return end

	if not attached and T.Cig.Curl then T.Cig.Curl(p, old, posed, { 1, 4 }, fist) end

	local base = rest or old[hand]:GetTranslation()
	local target, handAng = base, old[hand]:GetAngles()

	if k > 0 and w.IVAbordMouth then
		local d = Matrix()
		d:SetTranslation(w.IVAbordMouth.pos)
		d:SetAngles(w.IVAbordMouth.ang)

		local wanted = d * abordLocal():GetInverse()
		target = LerpVector(k, base, wanted:GetTranslation())
		handAng = LerpAngle(k, handAng, wanted:GetAngles())
	end

	T.Cig.WriteArm(p, count, old, posed, target, handAng)
end

 
function V.PrepareAbord(p, w)
	local frame = FrameNumber()
	if w.IVAbordFrame == frame then return end

	local blend = math.Clamp(FrameTime() * 20, 0, 1)
	w.IVWorldLift = Lerp(blend, w.IVWorldLift or w:GetMouthLift() or 0, w:GetMouthLift() or 0)
	w.IVAbordFrame = frame

	if not p.IVVapeAbordCallback then
		p.IVVapeAbordCallback = p:AddCallback("BuildBonePositions", function(actor, count) V.ApplyAbordPose(actor, count) end)
	end

	if w.IVWorldLift > 0 then
		p.IVAbordSampling = true
		p:InvalidateBoneCache()
		p:SetupBones()

		local pos, ang = V.MouthDevicePose(p, false)

		p.IVAbordSampling = nil
		w.IVAbordMouth = { pos = pos, ang = ang }
	else
		w.IVAbordMouth = nil
	end

	p:InvalidateBoneCache()
end

hook.Add("PrePlayerDraw","mrp_tabac.VapeBras",function(p)
	local w=p:GetActiveWeapon()
	if not V.MainsPortees(w) then return end

	 
	if T.EnMainABord(p, w) then if V.IsWeapon(w) and T.BrasCalcules(p) then V.PrepareAbord(p, w) end return end
	V.PrepareThirdPerson(p,w)
end)

