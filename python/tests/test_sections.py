import tempfile
import unittest
from pathlib import Path

from scripts_common.sections import replace_between, update_between

START = "<!-- list:start -->"
END = "<!-- list:end -->"


class ReplaceBetweenTest(unittest.TestCase):
    def test_replace_between_markers_present_replaces_only_the_section(self):
        content = f"intro\n{START}\nold\n{END}\noutro\n"

        result = replace_between(content, START, END, "new")

        self.assertEqual(result, f"intro\n{START}\n\nnew\n\n{END}\noutro\n")

    def test_replace_between_custom_padding_uses_it(self):
        result = replace_between(f"{START}{END}", START, END, "x", padding="\n")

        self.assertEqual(result, f"{START}\nx\n{END}")

    def test_replace_between_markers_missing_raises_value_error(self):
        with self.assertRaises(ValueError):
            replace_between("no markers here", START, END, "new")

    def test_replace_between_body_with_backslashes_keeps_them_literally(self):
        result = replace_between(f"{START}{END}", START, END, r"C:\new\1")

        self.assertIn(r"C:\new\1", result)


class UpdateBetweenTest(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.TemporaryDirectory()
        self.path = Path(self.dir.name) / "page.md"

    def tearDown(self):
        self.dir.cleanup()

    def test_update_between_new_body_writes_and_returns_true(self):
        self.path.write_text(f"{START}\n{END}\n")

        changed = update_between(self.path, START, END, "item")

        self.assertTrue(changed)
        self.assertEqual(self.path.read_text(), f"{START}\n\nitem\n\n{END}\n")

    def test_update_between_same_body_returns_false(self):
        self.path.write_text(f"{START}\n\nitem\n\n{END}\n")

        changed = update_between(self.path, START, END, "item")

        self.assertFalse(changed)


if __name__ == "__main__":
    unittest.main()
