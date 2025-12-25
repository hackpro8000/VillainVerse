local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer

local GlideState = require(ReplicatedStorage.Common.Game.GlideSystem.GlideState)
local ViewportWindow = require(ReplicatedStorage.CommonUtils.ViewportWindow)
local LobbyNetworker = require(script.Parent.LobbyNetworker)

local function onLobbyAdded(lobbyInstance)
	local portals = lobbyInstance:WaitForChild("Portals")
	local portal1 = portals:WaitForChild("Portal1")
	local portal2 = portals:WaitForChild("Portal2")
	
	local viewportWindow = ViewportWindow.fromPart(portal1, Enum.NormalId.Back)
	
	workspace:WaitForChild("CityScene").Parent = viewportWindow:GetViewportFrame()
	workspace.CurrentCamera:GetPropertyChangedSignal("CFrame"):Connect(function()
		local camera = workspace.CurrentCamera
		local cameraCFrame = camera.CFrame

		local surfaceACF, surfaceASize = viewportWindow:GetSurfaceCFrameSize()
		local surfaceBCF, surfaceBSize = portal2.CFrame, surfaceASize

		local rotatedSurfaceBCF = surfaceBCF * CFrame.fromEulerAnglesYXZ(0, math.pi, 0)
		local rotatedSurfaceACF = surfaceACF * CFrame.fromEulerAnglesYXZ(0, math.pi, 0)

		local renderACF = rotatedSurfaceBCF * surfaceACF:ToObjectSpace(cameraCFrame)
		local renderBCF = rotatedSurfaceACF * surfaceBCF:ToObjectSpace(cameraCFrame)
		
		viewportWindow:RenderManual(renderACF, rotatedSurfaceBCF, surfaceASize)
	end)
	
	portal1.Touched:Connect(function(touchedPart : BasePart)
		if LocalPlayer.Character and touchedPart:IsDescendantOf(LocalPlayer.Character) then
			local characterCF = LocalPlayer.Character:GetPivot()
			local relative = portal1.CFrame:ToObjectSpace(characterCF)
			local newCharacterCF = relative * portal2.CFrame
			
			LocalPlayer.Character:PivotTo(newCharacterCF)
			GlideState.startGlide()
			LobbyNetworker.exitLobby()
		end
	end)
end

for _, lobbyInstance in CollectionService:GetTagged("Lobby") do
	onLobbyAdded(lobbyInstance)
end
CollectionService:GetInstanceAddedSignal("Lobby"):Connect(onLobbyAdded)

return nil
