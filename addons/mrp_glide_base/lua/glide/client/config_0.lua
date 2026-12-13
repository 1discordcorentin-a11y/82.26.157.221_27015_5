-- oink.industries
-- lua source: addons/mrp_glide_base/lua/glide/client/config.lua
local Config = Glide.Config

 
 
 
 
 
function Config:Reset()
    self.version = 3

     
    self.carVolume = 1.0
    self.aircraftVolume = 1.0
    self.explosionVolume = 1.0
    self.hornVolume = 1.0
    self.windVolume = 0.7
    self.warningVolume = 0.8
    self.vcVolume = 0.4
    self.engineStreamBackend = 2

     
    self.lookSensitivity = 1.0
    self.cameraInvertX = false
    self.cameraInvertY = false

    self.cameraDistance = 1.0
    self.cameraHeight = 1.0
    self.cameraFOVInternal = GetConVar( "fov_desired" ):GetFloat()
    self.cameraFOVExternal = GetConVar( "fov_desired" ):GetFloat()

    self.fixedCameraMode = 0
    self.enableAutoCenter = true
    self.autoCenterDelay = 1.5
    self.shakeStrength = 1.0

     
    self.mouseFlyMode = Glide.MOUSE_FLY_MODE.AIM
    self.mouseSensitivityX = 1.0
    self.mouseSensitivityY = 1.0
    self.mouseInvertX = false
    self.mouseInvertY = false

    self.pitchMouseAxis = 2  
    self.yawMouseAxis = 0  
    self.rollMouseAxis = 1  
    self.mouseDeadzone = 0.15
    self.mouseShow = true
    self.mouseFlyDecayRate = 0.0

    self.mouseSteerMode = Glide.MOUSE_STEER_MODE.DISABLED
    self.mouseSteerSensitivity = 0.5
    self.mouseSteerDecayRate = 1.5

     
     
     
     
    self.maxSkidMarkPieces = 250
    self.maxTireRollPieces = 150
    self.skidmarkTimeLimit = 12

    self.headlightShadows = true
    self.reduceTireParticles = false

     
    self.showHUD = true
    self.showPassengerList = true
    self.showCustomHealth = true
    self.showEmptyVehicleHealth = false
    self.showSkyboxOnLand = false
    self.showSkyboxOnAircraft = true
    self.useKMH = false

     
    self.manualGearShifting = false
    self.throttleModifierMode = 0
    self.autoHeadlightOn = true
    self.autoHeadlightOff = true
    self.autoTurnOffLights = true
    self.autoTurnOnEngine = true
    self.enableTips = true
end

 
function Config:ResetBinds()
    local binds = {}

     
    for groupId, actions in pairs( Glide.InputGroups ) do
        binds[groupId] = {}

        for action, button in pairs( actions ) do
            binds[groupId][action] = button
        end
    end

     
    local SetButtonFromBinding = function( bind, groupId, action )
        local keyName = input.LookupBinding( bind )
        if not keyName then return end

        local buttonCode = input.GetKeyCode( keyName )
        if not buttonCode then return end

        binds[groupId][action] = buttonCode
    end

    SetButtonFromBinding( "+forward", "land_controls", "accelerate" )
    SetButtonFromBinding( "+back", "land_controls", "brake" )
    SetButtonFromBinding( "+moveleft", "land_controls", "steer_left" )
    SetButtonFromBinding( "+moveright", "land_controls", "steer_right" )

    self.binds = binds
end

 
function Config:GetInputActionButton( action, groupId )
    local group = self.binds[groupId]
    if group then
        return group[action]
    end
end

 
function Config:Save( immediate )
    timer.Remove( "Glide.SaveConfig" )

    if not immediate then
         
        timer.Create( "Glide.SaveConfig", 1, 1, function()
            self:Save( true )
        end )

        return
    end

    local data = Glide.ToJSON( {
        version = self.version,

         
        carVolume = self.carVolume,
        aircraftVolume = self.aircraftVolume,
        explosionVolume = self.explosionVolume,
        hornVolume = self.hornVolume,
        windVolume = self.windVolume,
        warningVolume = self.warningVolume,
        vcVolume = self.vcVolume,
        engineStreamBackend = self.engineStreamBackend,

         
        lookSensitivity = self.lookSensitivity,
        cameraInvertX = self.cameraInvertX,
        cameraInvertY = self.cameraInvertY,

        cameraDistance = self.cameraDistance,
        cameraHeight = self.cameraHeight,
        cameraFOVInternal = self.cameraFOVInternal,
        cameraFOVExternal = self.cameraFOVExternal,

        fixedCameraMode = self.fixedCameraMode,
        enableAutoCenter = self.enableAutoCenter,
        autoCenterDelay = self.autoCenterDelay,
        shakeStrength = self.shakeStrength,

         
        mouseFlyMode = self.mouseFlyMode,
        mouseSensitivityX = self.mouseSensitivityX,
        mouseSensitivityY = self.mouseSensitivityY,
        mouseInvertX = self.mouseInvertX,
        mouseInvertY = self.mouseInvertY,
        mouseFlyDecayRate = self.mouseFlyDecayRate,

        mouseSteerMode = self.mouseSteerMode,
        mouseSteerSensitivity = self.mouseSteerSensitivity,
        mouseSteerDecayRate = self.mouseSteerDecayRate,

        pitchMouseAxis = self.pitchMouseAxis,
        yawMouseAxis = self.yawMouseAxis,
        rollMouseAxis = self.rollMouseAxis,
        mouseDeadzone = self.mouseDeadzone,
        mouseShow = self.mouseShow,

         
        maxSkidMarkPieces = self.maxSkidMarkPieces,
        maxTireRollPieces = self.maxTireRollPieces,
        skidmarkTimeLimit = self.skidmarkTimeLimit,

        headlightShadows = self.headlightShadows,
        reduceTireParticles = self.reduceTireParticles,

         
        showHUD = self.showHUD,
        showPassengerList = self.showPassengerList,
        showCustomHealth = self.showCustomHealth,
        showEmptyVehicleHealth = self.showEmptyVehicleHealth,
        showSkyboxOnLand = self.showSkyboxOnLand,
        showSkyboxOnAircraft = self.showSkyboxOnAircraft,
        useKMH = self.useKMH,

        manualGearShifting = self.manualGearShifting,
        throttleModifierMode = self.throttleModifierMode,
        autoHeadlightOn = self.autoHeadlightOn,
        autoHeadlightOff = self.autoHeadlightOff,
        autoTurnOffLights = self.autoTurnOffLights,
        autoTurnOnEngine = self.autoTurnOnEngine,
        enableTips = self.enableTips,

         
        binds = self.binds
    }, true )

    Glide.SaveDataFile( "glide.json", data )

    hook.Run( "Glide_OnConfigChange" )
end

 
function Config:CheckVersion( data )
    if type( data.version ) ~= "number" then
        Glide.Print( "glide.json: Pre-release version or no version found." )
        Glide.Print( "glide.json: Resetting all settings to default." )
        return {}
    end

    local upgraded = false

    if data.version == 1 then
         
        if type( data.binds ) == "table" and data.binds.land_controls and data.binds.land_controls.detach_trailer then
            data.binds.land_controls.detach_trailer = nil
        end

        upgraded = true

    elseif data.version == 2 then
         
        data.engineStreamBackend = 2
        upgraded = true
    end

    if upgraded then
        Glide.Print( "glide.json: Upgraded from version %i", data.version )
    else
        Glide.PrintDev( "glide.json: Version %i", data.version )
    end

    return data
end

 
function Config:Load()
    self:Reset()
    self:ResetBinds()

    local data = Glide.FromJSON( Glide.LoadDataFile( "glide.json" ) )
    local SetNumber = Glide.SetNumber

    data = self:CheckVersion( data )

     
     
     

     
    local loadedBinds = type( data.binds ) == "table" and data.binds or {}

    for groupId, actions in pairs( self.binds ) do
        for action, button in pairs( actions ) do
            local loadedGroup = loadedBinds[groupId]

            if type( loadedGroup ) == "table" then
                SetNumber( actions, action, loadedGroup[action], KEY_NONE, BUTTON_CODE_LAST, button )
            end
        end
    end

    hook.Run( "Glide_OnConfigChange" )
end

 
function Config:TransmitInputSettings( immediate )
    timer.Remove( "Glide.TransmitInputSettings" )

    if not immediate then
         
        timer.Create( "Glide.TransmitInputSettings", 1, 1, function()
            self:TransmitInputSettings( true )
        end )

        return
    end

    local data = {
         
        mouseFlyMode = self.mouseFlyMode,
        mouseSteerMode = self.mouseSteerMode,
        replaceYawWithRoll = self.mouseFlyMode == Glide.MOUSE_FLY_MODE.DIRECT and self.yawMouseAxis > 0,

         
        manualGearShifting = self.manualGearShifting,
        throttleModifierMode = self.throttleModifierMode,

         
        autoTurnOffLights = self.autoTurnOffLights,
        autoTurnOnEngine = self.autoTurnOnEngine,

         
        binds = self.binds
    }

    Glide.PrintDev( "Transmitting input data to the server." )

    Glide.StartCommand( Glide.CMD_INPUT_SETTINGS )
    Glide.WriteTable( data )
    net.SendToServer()
end

 
function Config:ApplySkidMarkLimits( immediate )
    timer.Remove( "Glide.ApplySkidMarkLimits" )

    if not immediate then
         
        timer.Create( "Glide.ApplySkidMarkLimits", 1, 1, function()
            self:ApplySkidMarkLimits( true )
        end )

        return
    end

    Glide.SetupSkidMarkMeshes()
end

 
Config:Reset()
Config:ResetBinds()

if game.SinglePlayer() then
     
    hook.Add( "InitPostEntity", "Glide.LoadSettings", function()
        Config:Load()
        Config:TransmitInputSettings()
        Config:ApplySkidMarkLimits()
    end )
else
     
    hook.Add( "SetupMove", "Glide.LoadSettings", function()
        hook.Remove( "SetupMove", "Glide.LoadSettings" )

        Config:Load()
        Config:TransmitInputSettings()
        Config:ApplySkidMarkLimits()
    end )
end

 

 
 
 
 
 
function Config:OpenFrame()
    if Glide.MRP_OpenKeys then Glide.MRP_OpenKeys() end
end

function Config:CloseFrame() end

local volumeMultiplier = 1.0

 
 
 
 
 
local cvVehicules = CreateClientConVar( "mrp_vehicules_volume", "1", true, false,
    "Volume des sons de véhicule (0 à 1)", 0, 1 )
local cvSirenes = CreateClientConVar( "mrp_vehicules_sirenes", "1", true, false,
    "Volume des klaxons et sirènes, en plus du volume des véhicules (0 à 1)", 0, 1 )

local playerVolume, playerHorn = 1, 1

local function readPlayerVolume()
    playerVolume = math.Clamp( cvVehicules:GetFloat(), 0, 1 )
    playerHorn = playerVolume * math.Clamp( cvSirenes:GetFloat(), 0, 1 )
end

readPlayerVolume()
cvars.AddChangeCallback( "mrp_vehicules_volume", readPlayerVolume, "MRP.GlideVolume" )
cvars.AddChangeCallback( "mrp_vehicules_sirenes", readPlayerVolume, "MRP.GlideVolume" )

 
 
function Config.MRP_PlayerVolume( audioType )
    return audioType == "hornVolume" and playerHorn or playerVolume
end

local function addPauseOptions()
    if not ( MRP_Pause and MRP_Pause.AddOption ) then return end

    MRP_Pause.AddOption( {
        id = "vehicules_vol", section = "son", convar = "mrp_vehicules_volume", order = 15,
        kind = "slider", percent = true, min = 0, max = 100,
        label = "Sons des véhicules",
        help = "Moteurs, pneus, vent et hélices, ceux des autres comme le vôtre. Seulement chez vous.",
    } )

    MRP_Pause.AddOption( {
        id = "vehicules_sirenes", section = "son", convar = "mrp_vehicules_sirenes", order = 16,
        kind = "slider", percent = true, min = 0, max = 100,
        label = "Klaxons et sirènes",
        help = "S'ajoute au volume des véhicules, pour baisser les sirènes sans couper les moteurs.",
    } )
end

addPauseOptions()
hook.Add( "InitPostEntity", "MRP.GlideVolumeOptions", addPauseOptions )

 
 
 
 
 
function Config.GetVolume( audioType )
    local mult = audioType == "hornVolume" and playerHorn or playerVolume

    return Config[audioType] * volumeMultiplier * mult
end

 
 
 

local FrameTime = FrameTime
local Approach = math.Approach
local PlayerIterator = player.Iterator

local VoiceVolume = FindMetaTable( "Player" ).VoiceVolume
local IsVoiceAudible = FindMetaTable( "Player" ).IsVoiceAudible
local IsValid = IsValid

local playerIndex = 0
local isAnyoneTalking = false
local shouldReduceVolume = false

hook.Add( "Think", "Glide.DetectVoiceActivity", function()
     
     
    local iterator, allPlayers = PlayerIterator()
    local i, ply = iterator( allPlayers, playerIndex )

    playerIndex = playerIndex + 1

    if i and IsValid( ply ) and IsVoiceAudible( ply ) and VoiceVolume( ply ) > 0.01 then
        isAnyoneTalking = true
        i = nil  
    end

     
    if not i then
        shouldReduceVolume = isAnyoneTalking

         
        playerIndex = 0
        isAnyoneTalking = false
    end

    volumeMultiplier = Approach(
        volumeMultiplier,
        shouldReduceVolume and Config.vcVolume or 1,
        FrameTime() * ( shouldReduceVolume and 4 or 1 )
    )
end )

