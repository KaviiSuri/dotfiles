#!/usr/bin/env python3
"""Exercise the adoption wrapper without touching desktop services or HOME."""

import json
from pathlib import Path
import subprocess
import sys
import tempfile
import tomllib
import unittest

ROOT = Path(__file__).resolve().parents[1]
DEFAULT_COMPONENTS = [
    "aerospace", "workspaces", "dwindle", "themes", "borders", "ffm", "overview", "gesture"
]


class OmacosyAdoptTest(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix="omacosy-adopt-test-")
        self.addCleanup(self.temp.cleanup)
        self.home = Path(self.temp.name)
        self.bin = self.home / "bin"
        self.bin.mkdir()
        self.repo = self.home / "repo"
        (self.repo / "bin").mkdir(parents=True)
        self.log = self.home / "calls.jsonl"
        mise = self.bin / "mise"
        mise.write_text(
            '#!/bin/bash\n'
            '[[ "$*" == "where python@3.14.0" ]] || exit 2\n'
            'printf "%s\\n" "$FIXTURE_PYTHON_ROOT"\n'
        )
        mise.chmod(0o755)
        dispatcher = self.repo / "bin/omacosy"
        dispatcher.write_text(
            "#!/usr/bin/env python3\n"
            "import json, os, sys, tomllib\n"
            "with open(os.environ['FIXTURE_LOG'], 'a') as log:\n"
            "    log.write(json.dumps({'args': sys.argv[1:], 'adhoc': {\n"
            "        name: os.environ.get('OMACOSY_' + name + '_ADHOC_BOOTSTRAP')\n"
            "        for name in ['BAR', 'FFM', 'OVERVIEW', 'GESTURE']\n"
            "    }}) + '\\n')\n"
        )
        dispatcher.chmod(0o755)
        self.env = {
            "HOME": str(self.home),
            "PATH": f"{self.bin}:/usr/bin:/bin",
            "OMACOSY_REPO": str(self.repo),
            "FIXTURE_LOG": str(self.log),
            "FIXTURE_PYTHON_ROOT": str(Path(sys.executable).resolve().parent.parent),
        }

    def invoke(self, *args):
        subprocess.run(
            ["/bin/bash", str(ROOT / "dot_local/bin/executable_omacosy-adopt"), *args],
            env=self.env, check=True, capture_output=True, text=True,
        )
        return [json.loads(line) for line in self.log.read_text().splitlines()]

    def test_default_plan_excludes_top_bar(self):
        self.assertEqual(self.invoke()[0]["args"], ["plan", *DEFAULT_COMPONENTS])

    def test_default_apply_enables_only_default_components_in_order(self):
        calls = self.invoke("apply")
        expected = []
        for component in DEFAULT_COMPONENTS:
            expected.extend([["apply", component], ["enable", component]])
        expected.append(["status", *DEFAULT_COMPONENTS])
        self.assertEqual([call["args"] for call in calls], expected)

    def test_adhoc_includes_gesture_signing(self):
        calls = self.invoke("apply", "--adhoc", "overview", "gesture")
        self.assertEqual(calls[0]["adhoc"], {
            "BAR": "1", "FFM": "1", "OVERVIEW": "1", "GESTURE": "1"
        })
        self.assertEqual(calls[-1]["args"], ["status", "overview", "gesture"])

    def test_explicit_components_and_passthrough_are_preserved(self):
        self.assertEqual(self.invoke("disable", "bar")[0]["args"], ["disable", "bar"])

    def test_default_status_excludes_top_bar(self):
        self.assertEqual(self.invoke("status")[0]["args"], ["status", *DEFAULT_COMPONENTS])

    def test_pinned_mise_tools_match_provisioning_script(self):
        config = tomllib.loads((ROOT / "dot_config/mise/config.toml").read_text())
        script = (ROOT / "run_onchange_after_40-mise-tools.sh.tmpl").read_text()
        for tool in [
            "npm:bb-app",
            "npm:@anthropic-ai/claude-code",
            "npm:@earendil-works/pi-coding-agent",
        ]:
            with self.subTest(tool=tool):
                version = config["tools"][tool]["version"]
                self.assertIn(
                    f"mise-get '{tool}[npm_args=--ignore-scripts=false]@{version}'",
                    script,
                )

    def test_pi_npm_uses_supported_node_runtime(self):
        settings = json.loads((ROOT / "dot_pi/agent/settings.json").read_text())
        self.assertEqual(settings["npmCommand"], ["mise", "exec", "node@24", "--", "npm"])


if __name__ == "__main__":
    unittest.main()
