import copy
import importlib.util
import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

spec = importlib.util.spec_from_file_location('shape', Path(__file__).resolve().parents[1] / 'local/share/omarchy-shape/control.py')
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)

class ShapeTests(unittest.TestCase):
    def state(self, **kw):
        return dict(m.clean(kw), baseline=dict(windows=14, group=10))
    def test_square_and_original(self):
        self.assertEqual(m.radii(self.state(amount=0)), (0, 0))
        self.assertEqual(m.radii(self.state(original=True, amount=0)), (14, 10))
    def test_window_override_does_not_change_other_categories(self):
        s = self.state(amount=0, overrides={'windows': 50})
        self.assertEqual(m.radii(s), (14, 10))
        self.assertEqual(s['amount'], 0)
    def test_bad_values_rejected(self):
        for v in [float('nan'), float('inf'), -1, 101, True, '14', None]:
            with self.subTest(v=v), self.assertRaises(ValueError):
                m.clean({'amount': v})
        for v in [{'overrides': {'unknown': 1}}, {'version': 2}, {'original': 'false'}]:
            with self.assertRaises(ValueError):
                m.clean(v)
    def test_preview_never_persists(self):
        with patch.object(m, 'run', return_value='ok') as run, patch.object(m, 'atomic') as atomic:
            m.preview(self.state(amount=0))
            atomic.assert_not_called()
            self.assertEqual(run.call_args.args[0][:2], ['hyprctl', 'eval'])
    def test_failed_apply_restores_both_files(self):
        with tempfile.TemporaryDirectory() as d:
            lua = Path(d)/'shape.lua'; settings = Path(d)/'shape.json'
            lua.write_text('before lua'); settings.write_text('before state')
            with patch.object(Path, 'home', return_value=Path(d)), patch.object(m, 'LUA', lua), patch.object(m, 'SETTINGS', settings), patch.object(m, 'run', side_effect=['ok', 'config error', 'ok']):
                with self.assertRaises(RuntimeError):
                    m.apply(self.state(amount=0))
            self.assertEqual(lua.read_text(), 'before lua')
            self.assertEqual(settings.read_text(), 'before state')
    def test_success_verifies_runtime_and_persists(self):
        with tempfile.TemporaryDirectory() as d:
            lua = Path(d)/'shape.lua'; settings = Path(d)/'shape.json'
            with patch.object(Path, 'home', return_value=Path(d)), patch.object(m, 'LUA', lua), patch.object(m, 'SETTINGS', settings), patch.object(m, 'run', side_effect=['ok', '', '{"int": 0}']):
                m.apply(self.state(amount=0))
            self.assertEqual(json.loads(settings.read_text())['amount'], 0)
    def test_preset_roundtrip(self):
        for _, _, amount in m.BUILTINS:
            s = self.state(amount=amount)
            self.assertEqual(m.clean(json.loads(m.encode(s))), m.clean(s))

if __name__ == '__main__':
    unittest.main()
