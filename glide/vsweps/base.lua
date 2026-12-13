-- oink.industries
-- lua source: glide/vsweps/base.lua
VSWEP.Name = "#glide.weapons.mgs"
VSWEP.Icon = "glide/icons/bullets.png"

if SERVER then
     
    VSWEP.FireDelay = 0.5

     
    VSWEP.ReloadDelay = 1

     
    VSWEP.EnableLockOn = false

     
    VSWEP.LockOnTimeMultiplier = 1.0

     
    VSWEP.Spread = nil

     
    VSWEP.Damage = nil

     
    VSWEP.TracerScale = nil

     
    VSWEP.MaxAmmo = 0

     
     
     
    VSWEP.AmmoType = ""

     
     
    VSWEP.AmmoTypeShareCapacity = false

     
    VSWEP.ProjectileOffsets = {
        Vector( 0, 0, 0 )
    }

     
    VSWEP.SingleShotSound = ""

     
    VSWEP.SingleReloadSound = ""
end

if CLIENT then
    VSWEP.LocalCrosshairOrigin = Vector()
    VSWEP.LocalCrosshairAngle = Angle()

     
    VSWEP.CrosshairSize = 0.05

     
    VSWEP.CrosshairImage = "glide/aim_dot.png"
end

if SERVER then
    local CurTime = CurTime

    function VSWEP:Initialize()
        self.ammo = self.MaxAmmo
        self.nextFire = 0
        self.nextReload = 0
        self.isFiring = false
        self.isReloading = false
        self.projectileOffsetIndex = 0

         
         
        self.ammoType = self.AmmoType
        self.maxAmmo = self.MaxAmmo

         
         
        self.lockOn = self.EnableLockOn
    end

     
    function VSWEP:Think() end
    function VSWEP:OnRemove() end
    function VSWEP:OnDeploy() end
    function VSWEP:OnHolster() end

     
    function VSWEP:PrimaryAttack()
        self:TakePrimaryAmmo( 1 )
        self:SetNextPrimaryFire( CurTime() + self.FireDelay )
        self:IncrementProjectileIndex()
        self:ShootEffects()

        local vehicle = self.Vehicle

        vehicle:FireBullet( {
            pos = vehicle:LocalToWorld( self.ProjectileOffsets[self.projectileOffsetIndex] ),
            ang = vehicle:GetAngles(),
            attacker = vehicle:GetSeatDriver( 1 ),
            spread = self.Spread,
            damage = self.Damage,
            scale = self.TracerScale
        } )
    end

     
    function VSWEP:Reload()
        self.ammo = self.MaxAmmo

        if self.SingleReloadSound ~= "" then
            self.Vehicle:EmitSound( self.SingleReloadSound )
        end
    end

     
    function VSWEP:ShootEffects()
        if self.SingleShotSound ~= "" then
            self.Vehicle:EmitSound( self.SingleShotSound )
        end
    end

    function VSWEP:SetNextPrimaryFire( time )
        self.nextFire = time
    end

    function VSWEP:TakePrimaryAmmo( amount )
        self.ammo = math.max( 0, self.ammo - amount )
        self.Vehicle:MarkWeaponDataAsDirty()
    end

    function VSWEP:IncrementProjectileIndex()
        self.projectileOffsetIndex = self.projectileOffsetIndex + 1

        if self.projectileOffsetIndex > #self.ProjectileOffsets then
            self.projectileOffsetIndex = 1
        end
    end

    function VSWEP:PrimaryAttackInternal()
         
        local allowDefaultBehaviour = self.Vehicle:OnWeaponFire( self, self.SlotIndex )

         
         
        if allowDefaultBehaviour then
            self:PrimaryAttack()
        else
             
             
            self:TakePrimaryAmmo( 1 )
            self:SetNextPrimaryFire( CurTime() + self.FireDelay )
            self:IncrementProjectileIndex()
        end

         
        if self.ammo < 1 and self.MaxAmmo > 0 then
            self.nextReload = CurTime() + self.ReloadDelay
        end
    end

    local CanUseWeaponry = Glide.CanUseWeaponry

    function VSWEP:InternalThink()
        local time = CurTime()
        local vehicle = self.Vehicle

         
        self.isReloading = self.ammo < 1 and self.MaxAmmo > 0

        if self.isReloading then
            if time > self.nextReload then
                self:Reload()
            end

            vehicle:MarkWeaponDataAsDirty()
        end

        local driver = vehicle:GetDriver()
        local shouldFire = vehicle:GetInputBool( 1, "attack" )

        shouldFire = shouldFire and ( self.MaxAmmo == 0 or self.ammo > 0 )

        if shouldFire and IsValid( driver ) then
            shouldFire = shouldFire and CanUseWeaponry( driver )
        end

        if shouldFire and time > self.nextFire then
            self:PrimaryAttackInternal()
        end

        if self.isFiring ~= shouldFire then
            self.isFiring = shouldFire

            if shouldFire then
                vehicle:OnWeaponStart( self, self.SlotIndex )
            else
                vehicle:OnWeaponStop( self, self.SlotIndex )
            end
        end

        self:Think()
    end

     
     
     
     
     
     
    function VSWEP:OnWriteData()
        net.WriteUInt( self.MaxAmmo, 16 )
        net.WriteUInt( self.ammo, 16 )
        net.WriteFloat( self.isReloading and 1 - ( self.nextReload - CurTime() ) / self.ReloadDelay or 0 )
    end
end

if CLIENT then
    












     
     
    function VSWEP:Initialize()
        self.maxAmmo = 0
        self.ammo = 0
        self.progressBar = 0
        self.reloadProgress = 0
    end

     
     
     
     
     
     
     
     
    function VSWEP:OnReadData()
        self.maxAmmo = net.ReadUInt( 16 )
        self.ammo = net.ReadUInt( 16 )
        self.reloadProgress = net.ReadFloat()
    end

    local Floor = math.floor
    local Clamp = math.Clamp
    local ExpDecay = Glide.ExpDecay

    local SetColor = surface.SetDrawColor
    local DrawRect = surface.DrawRect
    local DrawSimpleText = draw.SimpleText
    local DrawIcon = Glide.DrawIcon

    local colors = {
        accent = Glide.THEME_COLOR,
        text = Color( 255, 255, 255 ),
        lowAmmo = Color( 255, 115, 0 ),
        noAmmo = Color( 255, 50, 50 )
    }

    local ammoText = "%d / %d"

     
    function VSWEP:DrawHUD( screenW, screenH )
        self:DrawCrosshair()

        local ammo = self.ammo or 0
        local maxAmmo = self.maxAmmo or 0
        local text = maxAmmo > 0 and ammoText:format( ammo, maxAmmo ) or "ꝏ"

        surface.SetFont( "GlideHUD" )
        local textW = surface.GetTextSize( text )

        local h = Floor( screenH * 0.04 )
        local margin = Floor( screenH * 0.005 )
        local iconSize = h * 0.8
        local w = textW + iconSize + margin * 3

        local x = Floor( ( screenW * 0.5 ) - ( w * 0.5 ) )
        local y = screenH - Floor( screenH * 0.02 ) - h

        SetColor( 30, 30, 30, 230 )
        DrawRect( x, y, w, h )

         
        local progressBar = self.reloadProgress > 0 and self.reloadProgress or ( maxAmmo > 0 and ammo / maxAmmo or 0 )

        self.progressBar = ExpDecay( self.progressBar, Clamp( progressBar, 0, 1 ), 6, FrameTime() )

        if self.progressBar > 0 then
            SetColor( colors.accent )
            DrawRect( x + 1, y + 1, ( w - 2 ) * self.progressBar, h - 2 )
        end

        local ammoColor = colors.text

        if maxAmmo > 0 then
            ammoColor = ammo > 0 and ( ammo > maxAmmo * 0.3 and colors.text or colors.lowAmmo ) or colors.noAmmo
        end

        DrawSimpleText( text, "GlideHUD", x + iconSize + margin, y + h * 0.5, ammoColor, 0, 1 )
        DrawIcon( x + margin + iconSize * 0.5, y + h * 0.5, self.Icon, iconSize, colors.text, 0 )
    end

    local LOCKON_STATE_COLORS = {
        [0] = Color( 255, 255, 255 ),
        [1] = Color( 100, 255, 100 ),
        [2] = Color( 255, 0, 0 ),
    }

    local DrawWeaponCrosshair = Glide.DrawWeaponCrosshair
    local TraceLine = util.TraceLine
    local IsValid = IsValid

    local traceData = {
        filter = { NULL, "glide_missile", "glide_projectile" }
    }

    function VSWEP:DrawCrosshair()
        if self.CrosshairImage == "" then return end

        local vehicle = self.Vehicle
        local lockOnTarget = vehicle:GetLockOnTarget()
        local origin, color

        if IsValid( lockOnTarget ) then
            origin = lockOnTarget:GetPos()
            color = LOCKON_STATE_COLORS[vehicle:GetLockOnState()]
        else
            origin = vehicle:LocalToWorld( self.LocalCrosshairOrigin )
            color = LOCKON_STATE_COLORS[0]

            local ang = vehicle:LocalToWorldAngles( self.LocalCrosshairAngle )

            traceData.start = origin
            traceData.endpos = origin + ang:Forward() * 10000
            traceData.filter[1] = vehicle

            origin = TraceLine( traceData ).HitPos
        end

        local pos = origin:ToScreen()

        if pos.visible then
            DrawWeaponCrosshair( pos.x, pos.y, self.CrosshairImage, self.CrosshairSize, color )
        end
    end
end

