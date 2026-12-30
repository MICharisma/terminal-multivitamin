"""Serve the current lesson’s copied files on an OS-assigned loopback port."""
from functools import partial
from http.server import HTTPServer, SimpleHTTPRequestHandler


if __name__ == "__main__":
    handler = partial(SimpleHTTPRequestHandler, directory="www")
    with HTTPServer(("127.0.0.1", 0), handler) as server:
        print(server.server_port, flush=True)
        server.serve_forever()
