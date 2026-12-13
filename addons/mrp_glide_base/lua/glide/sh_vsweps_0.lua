-- oink.industries
-- lua source: addons/mrp_glide_base/lua/glide/sh_vsweps.lua





if SERVER then
     
     
    Glide.IncludeDir( "glide/vsweps/", false, true )
end

Glide.WeaponRegistry = Glide.WeaponRegistry or {}

function Glide.CreateVehicleWeapon( className, data )
    local class = Glide.WeaponRegistry[className]
    assert( class, "Tried to create invalid weapon class: " .. className )

    return setmetatable( data or {}, { __index = class } )
end

local function ValidateTableKey( tbl, key, expectedType )
    local value = tbl[key]

    if value == nil then
        return
    end

    local actualType = type( value )

    assert( actualType == expectedType, "Invalid type for property '" .. key ..
        "' (expected a " .. expectedType .. ", but got a " .. actualType .. ")" )
end

local function RunWeaponScript( path, className )
    local func = CompileFile( path )
    if not func then
        Glide.Print( "Failed to load vehicle weapon script '%s'!", className )
        return
    end
    func()

     
    VSWEP.ClassName = className

     
    if CLIENT then
        ValidateTableKey( VSWEP, "Name", "string" )
        ValidateTableKey( VSWEP, "Icon", "string" )
    end

     
    if SERVER then
        ValidateTableKey( VSWEP, "FireDelay", "number" )
        ValidateTableKey( VSWEP, "ReloadDelay", "number" )
        ValidateTableKey( VSWEP, "EnableLockOn", "boolean" )
        ValidateTableKey( VSWEP, "LockOnTimeMultiplier", "number" )

        ValidateTableKey( VSWEP, "Spread", "number" )
        ValidateTableKey( VSWEP, "Damage", "number" )
        ValidateTableKey( VSWEP, "TracerScale", "number" )

        ValidateTableKey( VSWEP, "MaxAmmo", "number" )
        ValidateTableKey( VSWEP, "AmmoType", "string" )
        ValidateTableKey( VSWEP, "AmmoTypeShareCapacity", "boolean" )
        ValidateTableKey( VSWEP, "ProjectileOffsets", "table" )
        ValidateTableKey( VSWEP, "SingleShotSound", "string" )
    end
end

local function RefreshInheritance( className )
     
    if className == "base" then return end

     
    local class = Glide.WeaponRegistry[className]
    local baseClassName = class.Base

    if type( baseClassName ) ~= "string" then
        ErrorNoHalt( className .. ": Invalid base class type! (string expected, got " .. type( baseClassName ) .. ")\n" )
        return
    end

     
    local baseClass = Glide.WeaponRegistry[baseClassName]

    if baseClass == nil then
        ErrorNoHalt( className .. ": Invalid base class: " .. baseClassName .. "\n" )
        return
    end

     
    class.BaseClass = baseClass

     
    setmetatable( class, { __index = baseClass } )
end

function Glide.ReloadWeaponScript( className )
    local path = "glide/vsweps/" .. className .. ".lua"

    if not file.Exists( path, "LUA" ) then
        Glide.Print( "Vehicle weapon script '%s' does not exist!", className )
        return
    end

    Glide.PrintDev( "Reloading vehicle weapon script '%s'", className )

    local registry = Glide.WeaponRegistry

     
    if registry[className] then
         
        VSWEP = registry[className]
    else
         
        VSWEP = {}
    end

     
    local success = ProtectedCall( RunWeaponScript, path, className )
    if success then
        registry[className] = VSWEP
    else
        Glide.Print( "Failed to load vehicle weapon script '%s'!", className )
    end

    VSWEP = nil
end

 
function Glide.InitializeVSWEPS()
     
    local files = file.Find( "glide/vsweps/*.lua", "LUA" )

    for _, fileName in ipairs( files ) do
        Glide.ReloadWeaponScript( string.StripExtension( fileName ) )
    end

     
     
     
    for className, _ in pairs( Glide.WeaponRegistry ) do
        RefreshInheritance( className )
    end
end





if CLIENT then
    return
end

local function CmdReloadWeaponScript( ply, _, args )
    if not ply:IsSuperAdmin() then
        Glide.Print( "You must be a super admin to run this." )
        return
    end

    local classToReload = args[1]

    if type( classToReload ) ~= "string" then
        Glide.Print( "Please give one of the weapon script class names:" )

        for class, _ in pairs( Glide.WeaponRegistry ) do
            Glide.Print( class )
        end

        return
    end

    Glide.ReloadWeaponScript( classToReload )
    RefreshInheritance( classToReload )

    Glide.StartCommand( Glide.CMD_RELOAD_VSWEP, false )
    net.WriteString( classToReload )
    net.Broadcast()
end

local function AutoCompleteCmdReloadWeaponScript( cmd, _, args )
    if #args > 1 then return end

    local partialClass = args[1] and string.Trim( args[1] ) or nil

    if partialClass and partialClass:len() == 0 then
        partialClass = nil
    end

    local files = file.Find( "glide/vsweps/*.lua", "LUA" )
    local filtered = {}

    for _, fileName in ipairs( files ) do
        if not partialClass or string.StartsWith( fileName, partialClass ) then
            filtered[#filtered + 1] = cmd .. " " .. string.StripExtension( fileName )
        end
    end

    return filtered
end

concommand.Add( "glide_reload_weapon_script", CmdReloadWeaponScript, AutoCompleteCmdReloadWeaponScript,
    "Given a Glide weapon script class, this command will reload the code from disk on both the server and client." )

