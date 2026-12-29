#!/usr/bin/env python3
"""Serve the MovieClipLoader fixture with headers preceding the delayed body."""

from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from time import sleep
from urllib.parse import parse_qs, urlsplit


FIXTURE = Path(__file__).parent / "127.0.0.1" / "child.swf"
PARENT = Path(__file__).parent / "test.swf"


class Handler(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"

    def do_GET(self):
        request = urlsplit(self.path)
        if request.path == "/health":
            self.send_response(204)
            self.send_header("Content-Length", "0")
            self.end_headers()
            return

        if request.path == "/test.swf":
            try:
                body = PARENT.read_bytes()
            except OSError as error:
                self.send_error(500, str(error))
                return
            self.send_response(200)
            self.send_header("Content-Type", "application/x-shockwave-flash")
            self.send_header("Content-Length", str(len(body)))
            self.send_header("Connection", "close")
            self.end_headers()
            self.wfile.write(body)
            return

        if request.path == "/crossdomain.xml":
            policy = (
                b'<?xml version="1.0"?>'
                b'<cross-domain-policy><allow-access-from domain="*" /></cross-domain-policy>'
            )
            self.send_response(200)
            self.send_header("Content-Type", "text/x-cross-domain-policy")
            self.send_header("Content-Length", str(len(policy)))
            self.end_headers()
            self.wfile.write(policy)
            return

        if request.path != "/child.swf":
            self.send_error(404)
            return

        try:
            body = FIXTURE.read_bytes()
            delay_ms = int(parse_qs(request.query).get("debug-body-delay-ms", ["0"])[0])
        except (OSError, ValueError) as error:
            self.send_error(500, str(error))
            return

        self.send_response(200)
        self.send_header("Content-Type", "application/x-shockwave-flash")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Connection", "close")
        self.end_headers()
        self.wfile.flush()

        # Deliver the headers first so onLoadStart runs before any SWF bytes arrive.
        sleep(max(0, min(delay_ms, 5000)) / 1000)
        try:
            self.wfile.write(body)
            self.wfile.flush()
        except BrokenPipeError:
            pass

    def log_message(self, format_string, *args):
        print(format_string % args, flush=True)


if __name__ == "__main__":
    server = ThreadingHTTPServer(("127.0.0.1", 8765), Handler)
    server.serve_forever()
