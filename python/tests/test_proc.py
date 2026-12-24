import sys
import tempfile
import unittest
from pathlib import Path

from scripts_common.proc import RunError, run

PYTHON = sys.executable


class RunTest(unittest.TestCase):
    def test_run_command_succeeds_returns_stripped_stdout(self):
        output = run([PYTHON, "-c", "print('  hello  ')"])

        self.assertEqual(output, "hello")

    def test_run_input_given_writes_it_to_stdin(self):
        output = run([PYTHON, "-c", "import sys; print(sys.stdin.read())"], input="piped")

        self.assertEqual(output, "piped")

    def test_run_no_input_gives_the_command_an_empty_stdin(self):
        output = run([PYTHON, "-c", "import sys; print(repr(sys.stdin.read()))"])

        self.assertEqual(output, "''")

    def test_run_cwd_given_runs_in_that_folder(self):
        with tempfile.TemporaryDirectory() as folder:
            output = run([PYTHON, "-c", "import os; print(os.getcwd())"], cwd=folder)

            self.assertEqual(Path(output).resolve(), Path(folder).resolve())

    def test_run_env_given_replaces_the_environment(self):
        output = run([PYTHON, "-c", "import os; print(os.environ['GREETING'])"], env={"GREETING": "hi"})

        self.assertEqual(output, "hi")

    def test_run_command_fails_raises_with_status_and_stderr(self):
        failing = [PYTHON, "-c", "import sys; print('bad thing', file=sys.stderr); sys.exit(2)"]

        with self.assertRaises(RunError) as raised:
            run(failing)

        self.assertRegex(str(raised.exception), r"failed: bad thing$")
        self.assertEqual(raised.exception.returncode, 2)

    def test_run_command_fails_silently_raises_naming_the_status(self):
        with self.assertRaises(RunError) as raised:
            run([PYTHON, "-c", "import sys; sys.exit(3)"])

        self.assertRegex(str(raised.exception), r"failed: exit status 3$")

    def test_run_command_not_installed_raises_without_a_status(self):
        with self.assertRaises(RunError) as raised:
            run(["no-such-command-xyz"])

        self.assertIsNone(raised.exception.returncode)


if __name__ == "__main__":
    unittest.main()
