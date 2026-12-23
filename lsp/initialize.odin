package lsp

Initialize_Request :: Request(Initialize_Request_Params)

Initialize_Request_Params :: struct {
	client_info: Client_Info `json:"clientInfo"`,
}

Client_Info :: struct {
	name:    string `json:"name"`,
	version: string `json:"version"`,
}

Initialize_Response :: Response(Initialize_Result)

Initialize_Result :: struct {
	capabilities: Server_Capabilities `json:"capabilities"`,
	server_info:  Server_Info `json:"serverInfo"`,
}

Server_Info :: struct {
	name:    string `json:"name"`,
	version: string `json"version"`,
}

Server_Capabilities :: struct {
	text_document_sync:   int `json:"textDocumentSync"`,
	hover_provider:       bool `json:"hoverProvider"`,
	definition_provider:  bool `json:"definitionProvider"`,
	code_action_provider: bool `json:"codeActionProvider"`,
	completion_provider:  map[string]any `json:"completionProvider"`,
}

new_initialize_response :: proc(id: int) -> Initialize_Response {
	return Initialize_Response {
		rpc = "2.0",
		id = id,
		result = {
			capabilities = {
				text_document_sync = 1,
				hover_provider = true,
				definition_provider = true,
				code_action_provider = true,
				completion_provider = {},
			},
			server_info = {name = "educationalsp", version = "0.0.0.0.0-beta1.final"},
		},
	}

}
