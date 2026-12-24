"""隔离 HOME 和 PATH，不调用开发机上的任何客户端。"""
import json
from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]


class SetupTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.home = Path(tmp.name)
        self.env = dict(HOME=str(self.home), PATH=f'{self.home}:/usr/bin:/bin')
        self.pointer = self.home / '.codex/AGENTS.md'

    def cli(self, name, action='exit 1'):
        f = self.home / name
        f.write_text('#!/bin/sh\n' + action + '\n')
        f.chmod(0o755)

    def invoke(self, name, *args):
        return subprocess.run(['bash', str(ROOT / 'scripts' / name), *args],
                              env=self.env, text=True, capture_output=True)

    def doctor(self):
        result = self.invoke('doctor.sh', '--json')
        data = json.loads(result.stdout)
        self.assertEqual(result.returncode, data['exit_code'])
        return data

    def test_empty(self):
        self.assertEqual(self.invoke('apply.sh').returncode, 2)

    def test_experimental(self):
        self.cli('gemini', 'if [ "$2" = list ]; then echo empty; else touch "$HOME/wrote"; fi')
        self.invoke('apply.sh')
        self.assertFalse((self.home / 'wrote').exists())
        self.assertFalse((self.home / '.gemini').exists())
        self.assertFalse(self.doctor()['clients'][0]['supported'])

    def test_pointer(self):
        self.cli('codex')
        self.pointer.parent.mkdir()
        self.pointer.write_text('personal')
        self.invoke('apply.sh', '--dry-run')
        self.assertEqual(self.pointer.read_text(), 'personal')
        self.invoke('apply.sh', '--no-install')
        original = self.pointer.read_text()
        self.assertTrue(original.startswith('personal\n'))
        self.assertEqual(self.doctor()['clients'][0]['pointer']['status'], 'present')
        before = self.pointer.stat().st_mtime_ns
        self.invoke('apply.sh', '--no-install')
        self.assertEqual(before, self.pointer.stat().st_mtime_ns)
        for invalid in (original + original, original.replace('README.md', 'old.md')):
            self.pointer.write_text(invalid)
            self.assertEqual(self.doctor()['clients'][0]['pointer']['status'], 'invalid')
            self.invoke('apply.sh', '--no-install')
            self.assertEqual(invalid, self.pointer.read_text())

    def test_disabled(self):
        self.cli('codex', 'touch "$HOME/wrote"')
        self.pointer.parent.mkdir()
        (self.pointer.parent / 'config.toml').write_text(
            '[plugins."superpowers@superpowers-dev"]\n# enabled = true\nenabled = false\n')
        self.assertEqual(self.doctor()['clients'][0]['superpowers']['status'], 'disabled')
        self.invoke('apply.sh', '--no-pointer')
        self.assertFalse(self.pointer.exists())
        self.assertFalse((self.home / 'wrote').exists())

    def test_override(self):
        self.cli('codex')
        self.invoke('apply.sh', '--no-install')
        self.pointer.with_name('AGENTS.override.md').write_text('personal')
        self.assertNotEqual(self.doctor()['clients'][0]['pointer']['status'], 'present')

    def test_install_once(self):
        self.cli('claude', """if [ "$2" = install ]; then
  echo installed >> "$HOME/actions"
elif [ -f "$HOME/actions" ]; then
  echo '[{"id":"superpowers@test","enabled":true}]'
else
  echo '[]'
fi""")
        for _ in range(2):
            self.assertEqual(self.invoke('apply.sh').returncode, 0)
        self.assertEqual((self.home / 'actions').read_text(), 'installed\n')

    def test_version(self):
        self.cli('claude', """echo '[{"id":"superpowers@test","enabled":true,"version":"7.1.0"}]'""")
        self.assertEqual(self.doctor()['clients'][0]['superpowers']['version'], '7.1.0')


    def test_bootstrap(self):
        def git(*args):
            return subprocess.check_output(['git', *args], env=self.env, cwd=self.home, text=True).strip()

        git('init', '-q', '-b', 'main')
        def commit():
            git('-c', 'user.name=test', '-c', 'user.email=test@example.invalid',
                'commit', '-q', '--allow-empty', '-m', 'fixture')
            return git('rev-parse', 'HEAD')

        first, second = commit(), commit()
        checkout = self.home / '.team/baseline'
        snippet = (ROOT / 'BOOTSTRAP.md').read_text().split('```bash')[1].split('```')[0]

        def update(rev):
            script = snippet.replace('<完整提交SHA>', rev).replace(
                'https://github.com/mainpro/nesp-agent-rules.git', str(self.home))
            return subprocess.run(['bash', '-c', script], env=self.env, capture_output=True).returncode

        self.assertEqual(update(first), 0)
        self.assertEqual(git('-C', str(checkout), 'rev-parse', 'HEAD'), first)
        self.assertEqual(update(second), 0)
        self.assertEqual(update(second), 0)
        self.assertNotEqual(update(first), 0)
        (checkout / 'personal').touch()
        self.assertNotEqual(update(second), 0)
        self.assertEqual(git('-C', str(checkout), 'rev-parse', 'HEAD'), second)

    def test_ready(self):
        self.cli('codex', 'exit 1')
        self.pointer.parent.mkdir()
        (self.pointer.parent / 'config.toml').write_text(
            '[plugins."superpowers@superpowers-dev"]\nenabled = true\n')
        self.assertEqual(self.invoke('apply.sh').returncode, 0)
        self.assertEqual(self.doctor()['exit_code'], 0)


if __name__ == '__main__':
    unittest.main()
