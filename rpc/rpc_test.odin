package rpc

import "core:testing"


@(test)
test_encode :: proc(t: ^testing.T) {
	EncodingExample :: struct {
		testing: bool,
	}

	testing.expect_value(
		t,
		"Content-Length: 16\r\n\r\n{\"testing\":true}",
		string(encode_message(EncodingExample{testing = true})),
	)
}

@(test)
test_decode :: proc(t: ^testing.T) {
	incoming_message := transmute([]byte)string("Content-Length: 15\r\n\r\n{\"Method\":\"hi\"}")
	method, content, err := decode_message(incoming_message)
	testing.expect_value(t, err, nil)
	testing.expect_value(t, len(content), 15)
	testing.expect_value(t, method, "hi")

}
