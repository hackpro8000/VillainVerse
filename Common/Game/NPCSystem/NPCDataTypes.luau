local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BezierPath = require(ReplicatedStorage.CommonUtils.BezierPath)

export type EmotionalState = "Normal" | "Scared"

export type Traits = {
	WalkSpeed : number,
	RunSpeed : number,
	ReactionTime : number,
	OffsetFromPath : CFrame?
}

export type PathData = {
	CurveConnectionID : string?,
	CurveConnectionCFrame : CFrame?,
	CurveConnectionTime : number?,
	Path : BezierPath.Path,
	Direction : number,
}

export type NPC = {
	DestructibleID : string,
	InstanceStreamableID : string,
	EmotionalState : EmotionalState,
	ScaredUntil : number?,
	IsBorrowed : boolean,
	Traits : Traits,
	PathData : PathData?,
}

return nil
