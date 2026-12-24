import json
import os
import stat
import tempfile
import unittest
from pathlib import Path
from unittest import mock

from scripts_common.gh import gh, gh_api
from scripts_common.proc import RunError

# Stands in for the GitHub CLI: saves its arguments and stdin as JSON, then prints GH_STDOUT and exits with
# GH_STATUS.
FAKE_GH = """#!/usr/bin/env python3
import json, os, sys
with open(os.environ["GH_CALL_FILE"], "w") as call_file:
    json.dump({"args": sys.argv[1:], "stdin": sys.stdin.read()}, call_file)
print(os.environ.get("GH_STDOUT", ""))
print(os.environ.get("GH_STDERR", ""), file=sys.stderr)
sys.exit(int(os.environ.get("GH_STATUS", "0")))
"""


class GhTest(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        fake = Path(folder.name) / "gh"
        fake.write_text(FAKE_GH)
        fake.chmod(fake.stat().st_mode | stat.S_IXUSR)
        self.call_file = Path(folder.name) / "call.json"
        environment = {
            "PATH": f"{folder.name}{os.pathsep}{os.environ['PATH']}",
            "GH_CALL_FILE": str(self.call_file),
        }
        patcher = mock.patch.dict(os.environ, environment)
        patcher.start()
        self.addCleanup(patcher.stop)

    def respond(self, stdout: str = "", status: int = 0, stderr: str = ""):
        os.environ.update(GH_STDOUT=stdout, GH_STATUS=str(status), GH_STDERR=stderr)

    def call(self) -> dict:
        return json.loads(self.call_file.read_text())

    def test_gh_any_arguments_returns_stripped_stdout(self):
        self.respond("owner/repo")

        output = gh("repo", "view", "--json", "nameWithOwner")

        self.assertEqual(output, "owner/repo")
        self.assertEqual(self.call()["args"], ["repo", "view", "--json", "nameWithOwner"])

    def test_gh_command_fails_raises_with_ghs_message(self):
        self.respond(status=1, stderr="HTTP 404: Not Found")

        with self.assertRaises(RunError) as raised:
            gh("api", "repos/owner/missing")

        self.assertIn("HTTP 404: Not Found", str(raised.exception))

    def test_gh_api_endpoint_only_returns_parsed_json(self):
        self.respond('{"default_branch": "main"}')

        response = gh_api("repos/owner/repo")

        self.assertEqual(response, {"default_branch": "main"})
        self.assertEqual(self.call()["args"], ["api", "repos/owner/repo"])

    def test_gh_api_body_given_sends_it_as_json_on_stdin(self):
        self.respond("{}")
        new_settings = {"delete_branch_on_merge": True}

        gh_api("repos/owner/repo", "--method", "PATCH", body=new_settings)

        expected_args = ["api", "--method", "PATCH", "--input", "-", "repos/owner/repo"]
        self.assertEqual(self.call()["args"], expected_args)
        self.assertEqual(json.loads(self.call()["stdin"]), new_settings)

    def test_gh_api_paginate_asks_for_every_page_as_one_list(self):
        self.respond("[[1, 2], [3]]")

        pages = gh_api("repos/owner/repo/tags", paginate=True)

        self.assertEqual(pages, [[1, 2], [3]])
        self.assertEqual(self.call()["args"], ["api", "--paginate", "--slurp", "repos/owner/repo/tags"])

    def test_gh_api_response_not_json_raises_decode_error(self):
        self.respond("")

        with self.assertRaises(json.JSONDecodeError):
            gh_api("repos/owner/repo/dispatches")


if __name__ == "__main__":
    unittest.main()
