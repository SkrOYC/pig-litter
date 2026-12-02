package piglitter

type ChildID string

type State string

const (
	Active      State = "active"
	Paused      State = "paused"
	Finished    State = "finished"
	Interrupted State = "interrupted"
	Stopped     State = "stopped"
)
