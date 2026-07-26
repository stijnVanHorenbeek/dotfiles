import subprocess
import unittest
from pathlib import Path


REPO_ROOT = Path(__file__).resolve().parents[1]
ZSHRC = REPO_ROOT / ".zshrc"
INSTALLER = REPO_ROOT / "bin" / "dotfiles"


class NodeRuntimeTest(unittest.TestCase):
    def test_zsh_loads_nvm_default_before_running_node_command(self):
        if not Path("/opt/homebrew/opt/nvm/nvm.sh").is_file():
            self.skipTest("Homebrew nvm is not installed")

        result = subprocess.run(
            [
                "zsh",
                "-dfc",
                f'source "{ZSHRC}"; print -r -- "$commands[node]"',
            ],
            check=True,
            capture_output=True,
            text=True,
        )

        self.assertTrue(
            result.stdout.strip().startswith(str(Path.home() / ".nvm/versions/node/")),
            result.stdout,
        )

    def test_node_upgrade_migrates_from_exact_current_version(self):
        installer = INSTALLER.read_text()
        function = installer.split("ensure_node_lts() {", 1)[1].split("\n}\n", 1)[0]

        current_version = 'current_version=$(node --version)'
        latest_version = 'latest_lts=$(nvm version-remote --lts 2>/dev/null || true)'
        migration = 'nvm install --reinstall-packages-from="$current_version" "$latest_lts"'

        self.assertIn(current_version, function)
        self.assertIn(migration, function)
        self.assertLess(function.index(current_version), function.index(latest_version))
        self.assertNotIn("--reinstall-packages-from=default", function)


if __name__ == "__main__":
    unittest.main()
