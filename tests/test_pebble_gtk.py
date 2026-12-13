"""Run python3 -B tests/test_pebble_gtk.py. No changes to the running theme."""
import importlib.util
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

SCRIPT = Path(__file__).resolve().parents[1] / 'local/share/omarchy-shape/pebble_gtk.py'


def load(home):
    with patch.dict(os.environ, HOME=str(home)):
        spec = importlib.util.spec_from_file_location('pebble', SCRIPT)
        app = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(app)
        return app


class GTKTests(unittest.TestCase):
    def setUp(self):
        home = tempfile.TemporaryDirectory()
        self.addCleanup(home.cleanup)
        self.app = load(home.name)
        self.app.THEME.parent.mkdir(parents=True)
        self.app.THEME.write_text('background="#101622"\naccent="#f3da82"\n')
        self.entry = self.app.CONFIG / "gtk-4.0/gtk.css"
        self.entry.parent.mkdir(parents=True)
        self.sheet = self.entry.with_name(self.app.NAME)

    def test_enable_repeat_edit_and_disable(self):
        before = b'.original { padding: 1px; }\r\n'
        after = b'.extra { padding: 2px; }'
        self.entry.write_bytes(before)
        self.app.apply()
        self.assertFalse(self.sheet.exists())
        self.app.apply('enable')
        self.app.apply('enable')
        self.assertEqual(self.entry.read_bytes(), self.app.PREFIX + before)
        self.entry.write_bytes(self.entry.read_bytes() + after)
        shape = self.app.CONFIG / 'omarchy/shape.json'
        shape.write_text('{"original":false,"amount":50,"overrides":{"controls":70}}')
        self.app.apply()
        self.assertIn('border-radius: 14px', self.sheet.read_text())
        self.app.apply('disable')
        self.assertEqual(self.entry.read_bytes(), before + after)
        self.assertFalse(self.sheet.exists())
        self.assertFalse(self.app.HOOK.exists())
        self.assertFalse((self.app.CONFIG / "gtk-3.0/gtk.css").exists())

    def test_unmanaged_sheet_and_symlink_abort_before_any_writes(self):
        self.sheet.write_text('/* mine */')
        with self.assertRaises(ValueError):
            self.app.apply('enable')
        self.assertFalse((self.app.CONFIG / "gtk-3.0/gtk.css").exists())
        self.assertFalse(self.entry.exists())
        self.sheet.unlink()
        self.entry.symlink_to(self.app.THEME)
        with self.assertRaises(ValueError):
            self.app.apply('enable')
        self.assertTrue(self.entry.is_symlink())
        self.assertFalse(self.app.HOOK.exists())

    @unittest.skipUnless(importlib.util.find_spec("gi"), "PyGObject unavailable")
    def test_installed_themes(self):
        # GTK 3 and 4 must be imported by separate processes.
        for version in (3, 4):
            subprocess.run([sys.executable, '-B', __file__, str(version)], check=True)


def check_themes(version):
    import tomllib
    import gi
    gi.require_version('Gtk', f'{version}.0')
    from gi.repository import Gtk
    with tempfile.TemporaryDirectory() as home:
        app = load(home)
        provider = Gtk.CssProvider()
        errors = []
        provider.connect('parsing-error', lambda p, s, e: errors.append(str(e)))
        themes = list(Path('/usr/share/omarchy/themes').glob('*/colors.toml'))
        assert themes, "No stock Omarchy themes found"
        for path in themes:
            theme = tomllib.loads(path.read_text())
            colors = app.palette(theme)
            for key in ('fg', 'link'):
                for layer in ('window', 'view', 'card', 'pop', 'header', 'side', 'hover', 'selected'):
                    assert app.contrast(app.rgb(colors[key], None), app.rgb(colors[layer], None)) >= 4.5
            for amount in (0, 15, 50, 100):
                css = app.css(theme, dict(original=False, amount=amount), version)
                if version == 4:
                    provider.load_from_string(css)
                else:
                    provider.load_from_data(css.encode())
                assert not errors, errors
        print(f'GTK {version} checked {len(themes)} themes at four radii')


if __name__ == '__main__':
    if len(sys.argv) == 2 and sys.argv[1] in ('3', '4'):
        os.environ.update(GDK_BACKEND='wayland', WAYLAND_DISPLAY='fixture-unavailable', DISPLAY='')
        check_themes(int(sys.argv[1]))
    else:
        unittest.main()
