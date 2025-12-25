-- CharacterTypes.luau - Type definitions for character changes
-- Inspired by CineLib's approach

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataLib = require(ReplicatedStorage.TLib.DataLib)

export type HumanoidProperties = {
    WalkSpeed: number?,
    JumpHeight: number?,
    AutoRotate: boolean?,
    PlatformStand: boolean?,
    [string]: any?,  -- Additional humanoid properties
}

export type CharacterChanges = {
    CFrame: CFrame?,
    HumanoidProperties: HumanoidProperties?,
}

export type CharacterModifier = (characterChanges: CharacterChanges, character: Model, dt: number) -> ()

export type CharacterModifierInfo = {
    ID: string,
    Priority: number,
    Modifier: CharacterModifier,
    Cleanup: any?,  -- For resource cleanup
}

return nil