package lsp

Request :: struct($T: typeid) {
	rpc:    string `json:"jsonrpc"`,
	id:     int `json:"id"`,
	method: string `json:"method"`,
	params: T `json:"params"`,
}

Response :: struct($T: typeid) {
	rpc:    string `json:"jsonrpc"`,
	id:     int `json:"id,omitempty"`,
	result: T `json:"result"`,
}

Notification :: struct($T: typeid) {
	rpc:    string `json:jsonrpc`,
	method: string `json:method`,
	params: T `json:"params"`,
}
