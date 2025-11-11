package definitions

type AcidSync interface {
	CreateProject(Project) Project
	DeleteProject(DeleteProject) Void
	ListProjects(ListProjectsRequest) ListProjectsResponse
	GetProject(GetProject) Project
	GetProjectByName(GetProjectByName) Project

	CreateSequence(CreateSequenceRequest) ChangeResult
	CreateSequences(CreateSequencesRequest) ChangeResult
	GetSequence(GetSequenceRequest) Sequence
	ListSequences(ListSequencesRequest) SequenceDb
	DeleteSequence(DeleteSequenceRequest) ChangeResult
}

type Void struct{}

type GetSequenceRequest struct {
	ID string `json:"id"`
}

type Sequence struct {
	ID          string `json:"id"`
	CreatorID   string `json:"creatorID"`
	Type        int    `json:"type"`
	Data        string `json:"data"`
	Timestamp   string `json:"timestamp"` // ISO 8601 format
	Description string `json:"description,omitempty"`
}

type GetProject struct {
	ID string `json:"id"`
}

type GetProjectByName struct {
	Name string `json:"name"`
}

type ListProjectsRequest struct {
	CreatedByUserID string `json:"createdByUserID"`
	VisibleToUserID string `json:"visibleToUserID"`
}

type ListProjectsResponse struct {
	Projects []*Project `json:"projects"`
}

type Collaborator struct {
	ID       string `json:"id"`
	Username string `json:"username"`
}

type Project struct {
	ID          string   `json:"id"`
	Name        string   `json:"name"`
	CreatorID   string   `json:"creatorID"`
	Created     int64    `json:"created"`
	GroupID     string   `json:"groupID"`
	Description string   `json:"description,omitempty"`
	Tags        []string `json:"tags,omitempty"`
}

type DeleteProject struct {
	ID   string `json:"id"`
	Name string `json:"name"`
}

type CreateSequenceRequest struct {
	Sequence    Sequence `json:"sequence"`
	SubmitterID string   `json:"submitterID"`
}

type CreateSequencesRequest struct {
	Sequences   []*Sequence `json:"sequences"`
	DeleteIDs   []string    `json:"deleteIDs,omitempty"` // IDs of sequences to delete
	SubmitterID string      `json:"submitterID"`
}

type DeleteSequenceRequest struct {
	IDs []string `json:"ids"`
}

type ListSequencesRequest struct {
	Filter string `json:"filter,omitempty"` // e.g., "projectID/" to list all sequences in a project
}

type SequenceDb struct {
	Sequences []*Sequence   `json:"sequences,omitempty"`
	Children  []*SequenceDb `json:"children,omitempty"` // for nested sequences
}

type ChangeResult struct {
	ChangeIDs []string `json:"changeIDs"`
}
