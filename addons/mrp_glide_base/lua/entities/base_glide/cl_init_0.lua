-- oink.industries
-- lua source: addons/mrp_glide_base/lua/entities/base_glide/cl_init.lua
include( "shared.lua" )
include( "cl_lights.lua" )
include( "cl_hud.lua" )
include( "cl_water.lua" )
include( "sh_vehicle_compat.lua" )

ENT.AutomaticFrameAdvance = true

function ENT:OnReloaded()
     
    self.headlightState = 0

     
    self:OnEntityReload()
end

function ENT:Initialize()
    self.shouldThinkNow = false
    self.lazyThinkCD = 0

    self.sounds = {}
    self.isSoundActive = false
    self.isLocalPlayerInFirstPerson = false
    self.isLocalPlayerInVehicle = false
    self.waterSideSlide = 0

    self.weapons = {}
    self.weaponSlotIndex = 0

     
     
    self.rfMisc = Glide.CreateRangedFeature( self, self.MaxFeaturesDistance )
    self.rfMisc:SetActivateCallback( "InternalActivateFeatures" )
    self.rfMisc:SetDeactivateCallback( "InternalDeactivateFeatures" )
    self.rfMisc:SetUpdateCallback( "InternalUpdateFeatures" )

    self:OnPostInitialize()
end

function ENT:OnRemove( fullUpdate )
    if self.lockOnSound then
        self.lockOnSound:Stop()
        self.lockOnSound = nil
    end

    if fullUpdate then return end

    if self.rfMisc then
        self.rfMisc:Destroy()
        self.rfMisc = nil
    end
end

function ENT:OnEngineStateChange( _, lastState, state )
    if state == 1 then
         
        if self.rfMisc and self.rfMisc.isActive and self.StartSound and self.StartSound ~= "" then
            local snd = self:CreateLoopingSound( "start", Glide.GetRandomSound( self.StartSound ), 70, self )
            snd:PlayEx( 1, 100 )
        end

    elseif lastState ~= 3 and state == 2 then
        self:OnTurnOn()

    elseif state == 0 then
        self:OnTurnOff()
    end
end

local IsValid = IsValid

function ENT:GetWheelSpin( index )
    local wheels = self.wheels

    if wheels then
        local wheel = wheels[index]

        if IsValid( wheel ) then
            local GetLastSpin = wheel.GetLastSpin

            if GetLastSpin then
                return GetLastSpin( wheel )
            end
        end
    end

    return 0
end

function ENT:GetWheelOffset( index )
    local wheels = self.wheels

    if wheels then
        local wheel = wheels[index]

        if IsValid( wheel ) then
            local GetBaseZPos = wheel.GetBaseZPos

            if GetBaseZPos then
                return wheel:GetLocalPos()[3] - GetBaseZPos( wheel )
            end
        end
    end

    return 0
end

local EntityPairs = Glide.EntityPairs












local SUSPENSION = {
	suspLF = "suspension_lf", suspRF = "suspension_rf",
	suspLR = "suspension_lr", suspRR = "suspension_rr",
}

local animReported = {}

local function FindMissingBones( self, selfTbl )
	for field, bone in pairs( SUSPENSION ) do
		if selfTbl[field] == nil then
			selfTbl[field] = self:LookupBone( bone )
		end
	end
end









local QUIET_AFTER = 2
local QUIET_RATE = 0.2

local function IsQuiet( self, selfTbl )
	if selfTbl.isLocalPlayerInVehicle then return false end
	if selfTbl.GetEngineState and selfTbl.GetEngineState( self ) ~= 0 then return false end
	if selfTbl.GetDriver and IsValid( selfTbl.GetDriver( self ) ) then return false end

	local steer = selfTbl.GetSteering and selfTbl.GetSteering( self ) or 0
	if steer > 0.001 or steer < -0.001 then return false end

	return self:GetVelocity():LengthSqr() < 4
end

local function UpdateAnimationsGuarded( self, selfTbl )
	local now = RealTime()

	if IsQuiet( self, selfTbl ) then
		local since = selfTbl.mrpQuietSince

		if not since then
			selfTbl.mrpQuietSince = now
		elseif now - since > QUIET_AFTER then
			if now < ( selfTbl.mrpAnimNext or 0 ) then return end
			selfTbl.mrpAnimNext = now + QUIET_RATE
		end
	else
		selfTbl.mrpQuietSince = nil
	end

	if selfTbl.mrpAnimWaitUntil then
		if now < selfTbl.mrpAnimWaitUntil then return end
		selfTbl.mrpAnimWaitUntil = nil
		FindMissingBones( self, selfTbl )
	end

	local ok, err = pcall( selfTbl.OnUpdateAnimations, self )
	if ok then return end

	 
	selfTbl.mrpAnimWaitUntil = now + 1

	local class = self:GetClass()

	if not animReported[class] then
		animReported[class] = true
		ErrorNoHalt( ( "[mrp_glide_base] animation de %s en echec (une fois par session) : %s\n" ):format( class, tostring( err ) ) )
	end
end

function ENT:InternalActivateFeatures()
     
    local wheels = {}
    local seats = {}

    for _, ent in ipairs( self:GetChildren() ) do
        if ent:GetClass() == "glide_wheel" then
            wheels[#wheels + 1] = ent

        elseif ent:IsVehicle() then
            seats[#seats + 1] = ent
        end
    end

    self.wheels = table.Reverse( wheels )
    self.seats = table.Reverse( seats )

     
    self.lastNick = {}

     
    self.particleCD = 0
    self.headlightState = nil
    self.activeHeadlights = {}

     
    self:OnActivateMisc()

     
    for i, w in EntityPairs( self.wheels ) do
        self:OnActivateWheel( w, i )
    end
end

function ENT:InternalDeactivateFeatures()
    if self.wheels then
        for _, w in EntityPairs( self.wheels ) do
            w:CleanupSounds()
        end
    end

     
     
    if self.engineFireSound then
        self.engineFireSound:Stop()
        self.engineFireSound = nil
    end

    self.wheels = nil
    self.seats = nil
    self.lastNick = nil
    self:RemoveHeadlights()
    self:InternalDeactivateSounds()

     
    self:OnDeactivateMisc()
end

 
 
 
 
function ENT:CreateLoopingSound( id, path, level, parent )
    local snd = self.sounds[id]

    if not snd then
        snd = CreateSound( parent or self, path )
        snd:SetSoundLevel( level )
        self.sounds[id] = snd
    end

    return snd
end

function ENT:InternalDeactivateSounds()
    self.isSoundActive = false

     
    local sounds = self.sounds

    for k, snd in pairs( sounds ) do
        snd:Stop()
        sounds[k] = nil
    end

     
    self:OnDeactivateSounds()
end

local RealTime = RealTime
local Effect = util.Effect
local GetTable = FindMetaTable( "Entity" ).GetTable

local DEFAULT_FLAME_ANGLE = Angle()










local function RescanWheels( self, selfTbl, t )
    if t < ( selfTbl.mrpWheelScan or 0 ) then return end
    selfTbl.mrpWheelScan = t + 1

    local found = {}

    for _, ent in ipairs( self:GetChildren() ) do
        if ent:GetClass() == "glide_wheel" then
            found[#found + 1] = ent
        end
    end

    local known = selfTbl.wheels or {}
    if #found == #known then return end

    local before = {}
    for _, w in ipairs( known ) do before[w] = true end

    selfTbl.wheels = table.Reverse( found )

    for i, w in EntityPairs( selfTbl.wheels ) do
        if not before[w] then selfTbl.OnActivateWheel( self, w, i ) end
    end
end

function ENT:InternalUpdateFeatures()
    local t = RealTime()
    local selfTbl = GetTable( self )

    RescanWheels( self, selfTbl, t )

     
    if t > selfTbl.particleCD and self:WaterLevel() < 3 then
        selfTbl.particleCD = t + 0.03
        selfTbl.OnUpdateParticles( self )

         
         
        if selfTbl.GetIsEngineOnFire( self ) and t >= ( selfTbl.mrpFireNext or 0 ) then
            selfTbl.mrpFireNext = t + 0.06

            local velocity = self:GetVelocity()
            local eff = EffectData()

            for _, v in ipairs( selfTbl.EngineFireOffsets ) do
                eff:SetStart( velocity )
                eff:SetOrigin( self:LocalToWorld( v.offset ) )
                eff:SetAngles( self:LocalToWorldAngles( v.angle or DEFAULT_FLAME_ANGLE ) )
                eff:SetScale( v.scale or 1 )
                Effect( "glide_fire", eff, true, true )
            end
        end
    end

     
    if selfTbl.GetIsEngineOnFire( self ) then
        if not selfTbl.engineFireSound then
            selfTbl.engineFireSound = CreateSound( self, "glide/fire/fire_loop_1.wav" )
            selfTbl.engineFireSound:SetSoundLevel( 80 )
            selfTbl.engineFireSound:PlayEx( 0.9, 100 )
        end
    elseif selfTbl.engineFireSound then
        selfTbl.engineFireSound:Stop()
        selfTbl.engineFireSound = nil
    end

    if selfTbl.shouldThinkNow then
        local isSoundActive = selfTbl.ShouldActivateSounds( self )

        if isSoundActive then
            if not selfTbl.isSoundActive then
                selfTbl.isSoundActive = true
                selfTbl.OnActivateSounds( self )
            end

             
            selfTbl.OnUpdateSounds( self )
        elseif selfTbl.isSoundActive then
            selfTbl.InternalDeactivateSounds( self )
        end

        local signal = selfTbl.GetTurnSignalState( self )

        if signal > 0 and selfTbl.TurnSignalVolume > 0 then
            local signalBlink = ( CurTime() % selfTbl.TurnSignalCycle ) > selfTbl.TurnSignalCycle * 0.5

            if selfTbl.lastSignalBlink ~= signalBlink then
                selfTbl.lastSignalBlink = signalBlink

                 
                local signalVolume = selfTbl.TurnSignalVolume * Glide.Config.GetVolume( "carVolume" )

                if signalBlink and selfTbl.TurnSignalTickOnSound ~= "" then
                    self:EmitSound( selfTbl.TurnSignalTickOnSound, 65, selfTbl.TurnSignalPitch, signalVolume )

                elseif not signalBlink and selfTbl.TurnSignalTickOffSound ~= "" then
                    self:EmitSound( selfTbl.TurnSignalTickOffSound, 65, selfTbl.TurnSignalPitch, signalVolume )
                end
            end
        end

        local sounds = selfTbl.sounds

        if sounds.start and selfTbl.GetEngineState( self ) ~= 1 then
            sounds.start:Stop()
            sounds.start = nil

            if selfTbl.StartTailSound and selfTbl.StartTailSound ~= "" then
                Glide.PlaySoundSet( selfTbl.StartTailSound, self )
            end
        end
    end

     
    selfTbl.UpdateLights( self, selfTbl )

     
    selfTbl.OnUpdateMisc( self )
    UpdateAnimationsGuarded( self, selfTbl )
end

function ENT:Think()
    self:SetNextClientThink( CurTime() )

     
     
    local t = RealTime()
    local selfTbl = GetTable( self )
    local shouldThinkNow = true

    if not selfTbl.isLocalPlayerInVehicle then
        shouldThinkNow = t > selfTbl.lazyThinkCD

        if shouldThinkNow then
            selfTbl.lazyThinkCD = t + 0.05
        end
    end

    selfTbl.shouldThinkNow = shouldThinkNow

    if selfTbl.rfMisc then
        selfTbl.rfMisc:Think()
    end

    return true
end

