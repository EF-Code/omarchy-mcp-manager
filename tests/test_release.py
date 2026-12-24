"""Regression checks for the Qt 6.12 compatibility release."""

import json
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class ReleaseTests(unittest.TestCase):
    def test_plugin_identity_matches_widget_panel_and_install_instructions(self):
        manifest = json.loads((ROOT / "manifest.json").read_text(encoding="utf-8"))
        plugin_id = "io.github.ef-code.omarchy-mcp-manager"
        self.assertEqual(manifest["id"], plugin_id)
        for name in ("BarWidget.qml", "Panel.qml"):
            content = (ROOT / name).read_text(encoding="utf-8")
            self.assertIn(f'moduleName: "{plugin_id}"', content)
            self.assertNotIn('"io.github.ef-code.mcp-manager"', content)
        readme = (ROOT / "README.md").read_text(encoding="utf-8")
        self.assertIn(f"omarchy plugin enable {plugin_id} right", readme)

    def test_qml_uses_qualified_commons_and_literal_text(self):
        for path in sorted([*ROOT.glob("*.qml"), *(ROOT / "components").glob("*.qml")]):
            with self.subTest(path=path.name):
                content = path.read_text(encoding="utf-8")
                self.assertNotRegex(content, r"(?m)^import qs\.Commons\s*$")
                self.assertNotRegex(content, r"(?<![.\w])(?:Color|Style|Border)\.")
                for match in re.finditer(r"\bText\s*\{", content):
                    self.assertRegex(content[match.end():], r"^\s*textFormat:\s*Text\.PlainText\b")
