import json
import threading
import unittest
from http.server import BaseHTTPRequestHandler, HTTPServer

from scripts_common.web import FetchError, fetch

BODY = b"0123456789"


class _Handler(BaseHTTPRequestHandler):
    """Echoes the request back as JSON on /echo, serves BODY on /body and a 404 elsewhere."""

    def do_GET(self):
        self._respond()

    def do_POST(self):
        self._respond()

    def _respond(self):
        if self.path == "/body":
            self._send(200, BODY)
            return
        if self.path != "/echo":
            self._send(404, b"not here")
            return
        length = int(self.headers.get("Content-Length") or 0)
        echo = {
            "method": self.command,
            "headers": dict(self.headers),
            "body": self.rfile.read(length).decode(),
        }
        self._send(200, json.dumps(echo).encode())

    def _send(self, status, body):
        self.send_response(status)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, *args):
        pass


class FetchTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.server = HTTPServer(("127.0.0.1", 0), _Handler)
        cls.base = f"http://127.0.0.1:{cls.server.server_port}"
        threading.Thread(target=cls.server.serve_forever, daemon=True).start()

    @classmethod
    def tearDownClass(cls):
        cls.server.shutdown()
        cls.server.server_close()

    def test_fetch_json_body_and_token_posts_json_with_bearer_auth(self):
        echo = json.loads(fetch(f"{self.base}/echo", token="secret", json_body={"a": 1}))

        self.assertEqual(echo["method"], "POST")
        self.assertEqual(echo["headers"]["Authorization"], "Bearer secret")
        self.assertEqual(echo["headers"]["Content-Type"], "application/json")
        self.assertEqual(json.loads(echo["body"]), {"a": 1})

    def test_fetch_http_error_raises_fetch_error_with_status(self):
        with self.assertRaisesRegex(FetchError, "HTTP 404 not here"):
            fetch(f"{self.base}/missing")

    def test_fetch_max_bytes_around_body_size(self):
        cases = [("below", len(BODY) - 1, True), ("at", len(BODY), False), ("above", len(BODY) + 1, False)]
        for name, max_bytes, raises in cases:
            with self.subTest(name):
                if raises:
                    with self.assertRaises(FetchError):
                        fetch(f"{self.base}/body", max_bytes=max_bytes)
                else:
                    self.assertEqual(fetch(f"{self.base}/body", max_bytes=max_bytes), BODY)

    def test_fetch_no_connection_raises_fetch_error(self):
        with self.assertRaises(FetchError):
            fetch("http://127.0.0.1:9/", timeout=2)


if __name__ == "__main__":
    unittest.main()
