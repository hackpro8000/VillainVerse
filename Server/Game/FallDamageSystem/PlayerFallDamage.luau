local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")

local NetLibServer = require(ReplicatedStorage.TLib.NetLib.NetLibServer)
local FallDamageConfig = require(ReplicatedStorage.Common.Configuration.FallDamageConfiguration.FallDamageConfig)
local DestructibleHelper = require(ReplicatedStorage.Common.Game.DestructionSystem.DestructibleHelper)
local DestructibleManager = require(ServerScriptService.Server.Game.DestructionSystem.DestructibleManager)
local FallDamageState = require(ReplicatedStorage.Common.Game.FallDamageSystem.FallDamageState)
local GlideState = require(ReplicatedStorage.Common.Game.GlideSystem.GlideState)
local TimeLib = require(ReplicatedStorage.TLib.TimeLib)

local RE_FallStarted = NetLibServer.RemoteEvent("FallDamageSystem/FallStarted")
local RE_FallEnded = NetLibServer.RemoteEvent("FallDamageSystem/FallEnded")

-- Check if player was gliding during the fall
local function wasGlidingDuringFall(player: Player): boolean
    local glider = GlideState.Data.Gliders[`{player.UserId}`]
    
    return glider and glider.isGliding
end

-- Calculate fall damage based on height
local function calculateFallDamage(fallHeight: number): number
    if fallHeight <= FallDamageConfig.MinimumFallHeight then
        return 0
    end
    
    local effectiveHeight = math.min(fallHeight, FallDamageConfig.MaximumFallHeight)
    local damageHeight = effectiveHeight - FallDamageConfig.MinimumFallHeight
    
    local damage = damageHeight * FallDamageConfig.DamagePerStud
    
    return math.floor(damage)
end

-- Apply fall damage to player
local function applyFallDamage(player: Player, destructibleID: string, fallHeight: number)
    -- Check if player was gliding
    if FallDamageConfig.GlidingPreventsDamage and wasGlidingDuringFall(player) then
        if FallDamageConfig.Debug.EnableDebugPrints then
            print(`Fall damage prevented for {player.Name} - was gliding`)
        end
        return
    end
    
    -- Calculate damage
    local damage = calculateFallDamage(fallHeight)
    
    if damage <= 0 then
        if FallDamageConfig.Debug.EnableDebugPrints then
            print(`No fall damage for {player.Name} - height {fallHeight} below threshold`)
        end
        return
    end
    
    -- Apply damage to player's destructible
    DestructibleManager.dealDamageTo(destructibleID, damage, {
        source = "FallDamage",
        fallHeight = fallHeight,
        damageType = "Fall"
    })
    
    if FallDamageConfig.Debug.EnableDebugPrints then
        print(`Applied {damage} fall damage to {player.Name} from height {fallHeight}`)
    end
end

-- Handle fall start
RE_FallStarted.OnServerEvent:Connect(function(player: Player, destructibleID: string, fallLocation: CFrame)
    if FallDamageConfig.Debug.EnableDebugPrints then
        print(`Fall started for {player.Name} (destructible: {destructibleID}) at {fallLocation.Position}`)
    end

    -- Store fall start data in state
    FallDamageState:GetServer().startFall.withMiddleware(function(player1 : Player)  
        return player1 ~= player
    end).proceed(destructibleID, fallLocation, TimeLib.getTime())
end)

-- Handle fall end
RE_FallEnded.OnServerEvent:Connect(function(player: Player, destructibleID: string, landingLocation: CFrame)
    -- Get fall data from state
    local fallData = FallDamageState.Data.Falls[destructibleID]
    
    if not fallData then
        if FallDamageConfig.Debug.EnableDebugPrints then
            print(`No fall data found for destructible {destructibleID}`)
        end
        return
    end
    
    -- Calculate fall height
    local fallHeight = math.max(0, fallData.StartingLocation.Position.Y - landingLocation.Position.Y)
    
    if FallDamageConfig.Debug.EnableDebugPrints then
        print(`Fall ended for {player.Name} (destructible: {destructibleID}) at {landingLocation.Position}, height: {fallHeight}`)
    end
    
    -- Apply fall damage
    applyFallDamage(player, destructibleID, fallHeight)
    
    -- Clean up fall data from state
    local middleware = function(player1 : Player) return player1 ~= player end
    FallDamageState:GetServer().startFall.withMiddleware(middleware).proceed(destructibleID, landingLocation, TimeLib.getTime())
end)

return nil
