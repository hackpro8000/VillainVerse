function FitCameraToSubject(camera : Camera, subject : Model)
	local fov = camera.FieldOfView
	
	local size = subject:GetExtentsSize()
	local diagonal = math.sqrt(size.X^2 + size.Y^2 + size.Z^2)
	local maxExtent = math.max(size.X, size.Y, size.Z)
	local tan = math.tan(math.rad(fov/2))
	local distance = math.sqrt(maxExtent^2 + (size.Z/2)^2) / (2 * tan) + diagonal
	camera.CFrame = CFrame.new(subject:GetPivot().Position + Vector3.new(0,0,distance), subject:GetPivot().Position)
	
	return camera
end

function QuickViewport(sourceSubject, overrideCFrame)
	local subject = Instance.new("Model")
	sourceSubject:Clone().Parent = subject
	subject.Name = "Subject"
	subject:PivotTo(overrideCFrame or CFrame.identity)
	
	local subjectBoundCFrame, subjectBoundSize = subject:GetBoundingBox()
	
	local viewportFrame = Instance.new("ViewportFrame")
	viewportFrame.BackgroundTransparency = 1
	viewportFrame.Size = UDim2.fromScale(1,1)
	
	local camera = Instance.new("Camera")
	camera.FieldOfView = 10
	FitCameraToSubject(camera, subject)
	
	subject.Parent = viewportFrame
	viewportFrame.CurrentCamera = camera
	
	return viewportFrame
end

return QuickViewport
