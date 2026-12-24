import tempfile
import unittest

from scripts_common.git import git
from scripts_common.proc import RunError


class GitTest(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.repo = folder.name
        git("init", "-q", "-b", "main", cwd=self.repo)

    def test_git_cwd_given_runs_in_that_repository(self):
        branch = git("branch", "--show-current", cwd=self.repo)

        self.assertEqual(branch, "main")

    def test_git_command_fails_raises_with_gits_message(self):
        with self.assertRaises(RunError) as raised:
            git("rev-parse", "no-such-ref", cwd=self.repo)

        self.assertIn("no-such-ref", str(raised.exception))


if __name__ == "__main__":
    unittest.main()
