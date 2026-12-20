"""Shared rules must load the same way in Claude Code (paths) and Antigravity (trigger / globs)."""

from pathlib import Path
import json
import shutil
import subprocess

rules = Path(__file__).resolve().parent.parent / 'home/.agents/rules'
yq = shutil.which('yq')
assert yq, 'yq is required; run mise bootstrap first'

assert not [path for path in rules.iterdir() if path.is_dir()], 'Antigravity reads only top-level rules'

for path in sorted(rules.glob('*.md')):
    lines = path.read_text(encoding='utf-8').splitlines()
    assert lines[0] == '---', f'{path.name}: missing frontmatter'
    end = lines.index('---', 1)
    parsed = subprocess.run([yq, '--output-format=json', '.'], input='\n'.join(lines[1:end]),
                            text=True, capture_output=True, check=True)
    fields = json.loads(parsed.stdout)
    paths = fields.get('paths')
    if paths is None:
        assert fields.get('trigger') == 'always_on', f'{path.name}: rules without paths must be always_on'
        assert 'globs' not in fields, f'{path.name}: globs without paths'
    else:
        expected = paths if isinstance(paths, str) else ', '.join(paths)
        assert fields.get('trigger') == 'glob', f'{path.name}: rules with paths must use trigger: glob'
        assert fields.get('globs') == expected, f'{path.name}: globs must match paths'
    assert len(path.read_bytes()) <= 24000, f'{path.name}: Antigravity truncates rules over 24,000 bytes'

print('ok')
