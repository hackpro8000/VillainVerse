local PlayerProfileStruct = require(script.Parent.PlayerProfileStruct)

export type Base = {
    PlayerProfiles : {[string] : PlayerProfile}
}
export type PlayerProfile = typeof(PlayerProfileStruct)

return nil
