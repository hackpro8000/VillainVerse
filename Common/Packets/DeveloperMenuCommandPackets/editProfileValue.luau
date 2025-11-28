local ByteNetMax = require(game.ReplicatedStorage.CommonUtils.ByteNetMax)

return ByteNetMax.definePacket{
	value = ByteNetMax.struct{
		path = ByteNetMax.string;
		newValue = ByteNetMax.unknown;
		target = ByteNetMax.optional(ByteNetMax.inst)
	}
}