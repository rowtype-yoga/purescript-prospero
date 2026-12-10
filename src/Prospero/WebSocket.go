package ffi

// WebSocket is a connection as graphql-ws sees it: a way to send a text message and to close.
type WebSocket struct {
	send  func(string)
	close func()
}

func FromCallbacks(send func(string), close func()) WebSocket {
	return WebSocket{send: send, close: close}
}

func SendImpl(socket WebSocket, message string) { socket.send(message) }

func CloseImpl(socket WebSocket) { socket.close() }
