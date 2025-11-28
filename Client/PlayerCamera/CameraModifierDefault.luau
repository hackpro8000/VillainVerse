local CameraManager = require("./CameraManager")

local modifier = CameraManager.addModifier {
	id = "CameraModiferDefault",
	priority = 1
}

function modifier:OnUpdate()
	self:PushChanges {
		CameraType = Enum.CameraType.Custom
	}
end

return modifier