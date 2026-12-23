package analysis

import "../lsp"
import "base:runtime"
import "core:fmt"
import "core:strings"

State :: struct {
	documents: map[string]string,
}

get_diagnostics_for_file :: proc(
	text: string,
	allocator: runtime.Allocator = context.allocator,
) -> []lsp.Diagnostics {
	text := text

	diagnostics := make([dynamic]lsp.Diagnostics, allocator)
	row := 0
	for line in strings.split_lines_iterator(&text) {
		defer row += 1
		if idx := strings.index(line, "VS Code"); idx != -1 {
			append(
				&diagnostics,
				lsp.Diagnostics {
					range = {
						start = {line = row, character = idx},
						end = {line = row, character = idx + len("VS Code")},
					},
					severity = .Error,
					source = "Common Sense",
					message = "Please make sure we use good editors going forward",
				},
			)
		}
		if idx := strings.index(line, "Neovim"); idx != -1 {
			append(
				&diagnostics,
				lsp.Diagnostics {
					range = {
						start = {line = row, character = idx},
						end = {line = row, character = idx + len("Neovim")},
					},
					severity = .Information,
					source = "Common Sense",
					message = "Greate choice :)",
				},
			)
		}
	}


	return diagnostics[:]
}

open_document :: proc(
	s: ^State,
	document, text: string,
	allocator: runtime.Allocator = context.allocator,
) -> []lsp.Diagnostics {
	s.documents[document] = text
	return get_diagnostics_for_file(text, allocator)
}

update_document :: proc(
	s: ^State,
	document, text: string,
	allocator: runtime.Allocator = context.allocator,
) -> []lsp.Diagnostics {
	s.documents[document] = text
	return get_diagnostics_for_file(text, allocator)
}

hover :: proc(s: ^State, id: int, uri: string, position: lsp.Position) -> lsp.Hover_Response {

	document := s.documents[uri]

	return lsp.Hover_Response {
		rpc = "2.0",
		id = id,
		result = {contents = fmt.aprintf("File: %s, Characters: %d", uri, len(document))},
	}
}

definition :: proc(
	s: ^State,
	id: int,
	uri: string,
	position: lsp.Position,
) -> lsp.Definition_Response {

	document := s.documents[uri]

	return lsp.Definition_Response {
		rpc = "2.0",
		id = id,
		result = {
			uri = uri,
			range = {
				start = {line = position.line - 1, character = 0},
				end = {line = position.line - 1, character = 0},
			},
		},
	}
}

text_document_code_action :: proc(
	s: ^State,
	id: int,
	uri: string,
	allocator: runtime.Allocator = context.allocator,
) -> lsp.Code_Action_Response {
	target :: "VS Code"

	text := s.documents[uri]
	actions := make([dynamic]lsp.Code_Action, allocator)

	row := 0
	for line in strings.split_lines_iterator(&text) {
		defer row += 1

		idx := strings.index(line, target)
		if idx == -1 do continue

		edit_range := lsp.Range {
			start = {line = row, character = idx},
			end = {line = row, character = idx + len(target)},
		}

		replace_edits := make([]lsp.Text_Edit, 1, allocator)
		replace_edits[0] = {
			range    = edit_range,
			new_text = "Neovim",
		}
		replace_change := make(map[string][]lsp.Text_Edit, allocator)
		replace_change[uri] = replace_edits

		append(
			&actions,
			lsp.Code_Action {
				title = "Replace VS C*de with a superior editor",
				edit = {changes = replace_change},
			},
		)

		censor_edits := make([]lsp.Text_Edit, 1, allocator)
		censor_edits[0] = {
			range    = edit_range,
			new_text = "VS C*de",
		}
		censor_change := make(map[string][]lsp.Text_Edit, allocator)
		censor_change[uri] = censor_edits

		append(
			&actions,
			lsp.Code_Action{title = "Censor to VS C*de", edit = {changes = censor_change}},
		)
	}

	return lsp.Code_Action_Response{rpc = "2.0", id = id, result = actions[:]}
}

text_document_completion :: proc(
	s: ^State,
	id: int,
	allocator := context.allocator,
) -> lsp.Completion_Response {
	items := make([]lsp.Completion_Item, 1, allocator)
	items[0] = {
		label         = "Neovim (BTW)",
		detail        = "Very cool editor",
		documentation = "Fun to watch in videos. Don't forget to RTFM",
	}

	return lsp.Completion_Response{rpc = "2.0", id = id, result = items}
}
