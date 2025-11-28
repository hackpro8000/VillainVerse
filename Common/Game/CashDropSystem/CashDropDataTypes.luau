export type CashDrop<Metadata = {}> = {
	CreationDate : number,
	Lifespan : number,
	IsDirty : boolean,
	CashValue : number,
	Location : CFrame,
	InstanceStreamableID : string?, -- just incase.
	Metadata : Metadata,
}

return nil
