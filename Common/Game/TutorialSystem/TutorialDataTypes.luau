export type TutorialState = 
	"DestroyingObjects" | 
	"GoingToLobby" | 
	"SellingEarnings" | 
	"Upgrading" | 
	"Complete"

export type TutorialSession = {
	UserID : string,
	State : TutorialState,
}

return nil
