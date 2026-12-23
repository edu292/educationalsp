package main

import "analysis"
import "core:bufio"
import "core:encoding/json"
import "core:io"
import "core:log"
import "core:os"
import "lsp"
import "rpc"


main :: proc() {
	log_file :=
		os.open("/tmp/educationalsp.log", os.O_CREATE | os.O_WRONLY | os.O_APPEND) or_else panic(
			"failed to open log file",
		)
	defer os.close(log_file)

	context.logger = log.create_file_logger(log_file)
	defer log.destroy_file_logger(context.logger)

	scanner: bufio.Scanner
	bufio.scanner_init(&scanner, os.to_reader(os.stdin))
	defer bufio.scanner_destroy(&scanner)

	scanner.split = rpc.split

	state: analysis.State
	defer delete(state.documents)

	writer := os.to_writer(os.stdout)

	for bufio.scan(&scanner) {
		msg := bufio.scanner_bytes(&scanner)
		method, contents, err := rpc.decode_message(msg)
		if err != nil {
			log.errorf("got an error: %v", err)
		}
		handle_message(writer, &state, method, contents)
	}

	if err := bufio.scanner_error(&scanner); err != nil {
		log.errorf("SCANNER ERROR: %v", err)
	}
}

handle_message :: proc(
	writer: io.Writer,
	state: ^analysis.State,
	method: string,
	contents: []byte,
) {
	log.debugf("Received msg with method: %s", method)
	switch method {
	case "initialize":
		request: lsp.Initialize_Request
		if err := json.unmarshal(contents, &request); err != nil {
			log.errorf("Hey, we couldn't parse this: %v", err)
			return
		}

		log.debugf(
			"Connected to: %s %s",
			request.params.client_info.name,
			request.params.client_info.version,
		)

		write_response(writer, lsp.new_initialize_response(request.id))
	case "textDocument/didOpen":
		request: lsp.Did_Open_Text_Document_Notification
		if err := json.unmarshal(contents, &request); err != nil {
			log.errorf("Hey, we couldn't parse this: %v", err)
			return
		}

		diagnostics := analysis.open_document(
			state,
			request.params.text_document.uri,
			request.params.text_document.text,
			context.temp_allocator,
		)

		write_response(
			writer,
			lsp.Publish_Diagnostics_Notification {
				rpc = "2.0",
				method = "textDocument/publishDiagnostics",
				params = {uri = request.params.text_document.uri, diagnostics = diagnostics},
			},
		)
		free_all(context.temp_allocator)
	case "textDocument/didChange":
		request: lsp.Did_Change_Text_Document_Notification
		if err := json.unmarshal(contents, &request); err != nil {
			log.errorf("Hey, we couldn't parse this: %v", err)
			return
		}

		for change in request.params.content_changes {
			diagnostics := analysis.update_document(
				state,
				request.params.text_document.uri,
				change.text,
				context.temp_allocator,
			)
			write_response(
				writer,
				lsp.Publish_Diagnostics_Notification {
					rpc = "2.0",
					method = "textDocument/publishDiagnostics",
					params = {uri = request.params.text_document.uri, diagnostics = diagnostics},
				},
			)
			free_all(context.temp_allocator)
		}

	case "textDocument/hover":
		request: lsp.Hover_Request
		if err := json.unmarshal(contents, &request); err != nil {
			log.errorf("Hey, we couldn't parse this: %v", err)
			return
		}

		response := analysis.hover(
			state,
			request.id,
			request.params.text_document.uri,
			request.params.position,
		)

		write_response(writer, response)
	case "textDocument/definition":
		request: lsp.Definition_Request
		if err := json.unmarshal(contents, &request); err != nil {
			log.errorf("Hey, we couldn't parse this: %v", err)
			return
		}

		response := analysis.definition(
			state,
			request.id,
			request.params.text_document.uri,
			request.params.position,
		)

		write_response(writer, response)
	case "textDocument/codeAction":
		request: lsp.Code_Action_Request
		if err := json.unmarshal(contents, &request); err != nil {
			log.errorf("Hey, we couldn't parse this: %v", err)
			return
		}

		response := analysis.text_document_code_action(
			state,
			request.id,
			request.params.text_document.uri,
			context.temp_allocator,
		)

		write_response(writer, response)
		free_all(context.temp_allocator)
	case "textDocument/completion":
		request: lsp.Completion_Request
		if err := json.unmarshal(contents, &request); err != nil {
			log.errorf("Hey, we couldn't parse this: %v", err)
			return
		}

		response := analysis.text_document_completion(state, request.id, context.temp_allocator)

		write_response(writer, response)
		free_all(context.temp_allocator)

	}
}

write_response :: proc(writer: io.Writer, msg: any) {
	log.debug("sent the response")
	response := rpc.encode_message(msg)
	log.debug(string(response))
	io.write(writer, response)
}
