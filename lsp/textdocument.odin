package lsp

Text_Document_Identifier :: struct {
	uri: string `json:"uri"`,
}

Versioned_Text_Document_Identifier :: struct {
	uri:     string `json:"uri"`,
	version: int `json:"version"`,
}

Text_Document_Item :: struct {
	uri:         string `json:"uri"`,
	language_id: string `json:"languageId"`,
	version:     int `json:"version"`,
	text:        string `json:"text"`,
}

Text_Document_Position_Params :: struct {
	text_document: Text_Document_Identifier `json:"textDocument"`,
	position:      Position `json:"position"`,
}

Position :: struct {
	line:      int `json:"line"`,
	character: int `json:"character"`,
}

Location :: struct {
	uri:   string `json:"uri"`,
	range: Range `json:"range"`,
}

Range :: struct {
	start: Position `json:"start"`,
	end:   Position `json:"end"`,
}

Text_Edit :: struct {
	range:    Range `json:"range"`,
	new_text: string `json:"newText"`,
}

Workspace_Edit :: struct {
	changes: map[string][]Text_Edit `json:"changes"`,
}

Text_Document_Content_Change_Event :: struct {
	text: string `json:"text"`,
}

Did_Open_Text_Document_Notification :: Notification(Did_Open_Text_Document_Params)

Did_Open_Text_Document_Params :: struct {
	text_document: Text_Document_Item `json:"textDocument"`,
}

Did_Change_Text_Document_Notification :: Notification(Did_Change_Text_Document_Params)

Did_Change_Text_Document_Params :: struct {
	text_document:   Versioned_Text_Document_Identifier `json:"textDocument"`,
	content_changes: []Text_Document_Content_Change_Event `json:"contentChanges"`,
}

Hover_Request :: Request(Hover_Params)

Hover_Params :: Text_Document_Position_Params

Hover_Response :: Response(Hover_Result)

Hover_Result :: struct {
	contents: string `json:"contents"`,
}

Definition_Request :: Request(Text_Document_Position_Params)

Definition_Response :: Response(Location)

Code_Action_Request :: Request(Code_Action_Params)

Code_Action_Params :: struct {
	text_document:  Text_Document_Identifier `json:"textDocument"`,
	range:          Range `json:"range"`,
	action_context: Code_Action_Context `json:"context"`,
}

Code_Action_Context :: struct {}

Code_Action_Response :: Response([]Code_Action)

Code_Action :: struct {
	title: string `json:"title"`,
	edit:  Workspace_Edit `json:"edit"`,
}

Completion_Request :: Request(Text_Document_Position_Params)

Completion_Response :: Response([]Completion_Item)

Completion_Item :: struct {
	label:         string `json:"label"`,
	detail:        string `json:"detail"`,
	documentation: string `json:"documentation"`,
}

Publish_Diagnostics_Notification :: Notification(Publish_Diagnostics_Notification_Params)

Publish_Diagnostics_Notification_Params :: struct {
	uri:         string `json:"uri"`,
	diagnostics: []Diagnostics `json:"diagnostics"`,
}

Diagnostics :: struct {
	range:    Range `json:"range"`,
	severity: Diagnostics_Severity `json:"severity"`,
	source:   string `json:"source"`,
	message:  string `json:"message"`,
}

Diagnostics_Severity :: enum {
	Error = 1,
	Warning,
	Information,
	Hint,
}
