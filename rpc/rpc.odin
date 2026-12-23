package rpc

import "core:bufio"
import "core:bytes"
import "core:encoding/json"
import "core:fmt"
import "core:strconv"
import "core:strings"


encode_message :: proc(msg: any, allocator := context.allocator) -> []byte {
	content, err := json.marshal(msg, allocator = context.temp_allocator)
	if err != nil {
		fmt.panicf("marshal failed: %v", err)
	}

	header := fmt.tprintf("Content-Length: %d\r\n\r\n", len(content))
	result := make([]byte, len(header) + len(content), allocator)
	copy(result[:len(header)], header)
	copy(result[len(header):], content)
	return result
}

Message :: struct {
	method: string `json:"method"`,
}


Decode_Error :: union {
	enum {
		Missing_Header,
		Missing_Content_Length,
	},
	json.Unmarshal_Error,
}

decode_message :: proc(msg: []byte) -> (method: string, content: []byte, err: Decode_Error) {
	header, match: []byte
	header, match, content = bytes.partition(msg, {'\r', '\n', '\r', '\n'})
	if (len(match) == 0) {
		return "", nil, .Missing_Header
	}

	content_length, ok := strconv.parse_int(
		strings.trim_space(string(header[len("Content-Length:"):])),
	)
	if !ok {
		return "", nil, .Missing_Content_Length
	}
	content = content[:content_length]

	message: Message
	json.unmarshal(content, &message) or_return

	return message.method, content, nil
}

split :: proc(
	data: []byte,
	_: bool,
) -> (
	advance: int,
	token: []byte,
	err: bufio.Scanner_Error,
	final_token: bool,
) {
	header, match, content := bytes.partition(data, {'\r', '\n', '\r', '\n'})
	if len(match) == 0 {
		return 0, nil, nil, false
	}

	prefix := "Content-Length: "
	if len(header) < len(prefix) {
		return 0, nil, nil, false
	}

	content_length, ok := strconv.parse_int(string(header[len(prefix):]))
	if !ok {
		return 0, nil, nil, false
	}

	if len(content) < content_length {
		return 0, nil, nil, false
	}

	total_length := len(header) + len(match) + content_length
	return total_length, data[:total_length], nil, false
}
