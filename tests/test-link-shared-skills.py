from pathlib import Path
import os
import runpy
import shutil
import tempfile

repo = Path(__file__).resolve().parent.parent
link = runpy.run_path(str(repo / 'bootstrap/link-shared-skills.py'))['link']


def skill(source, name):
    (source / name).mkdir(parents=True)
    (source / name / 'SKILL.md').write_text(f'---\nname: {name}\ndescription: {name}\n---\n')


with tempfile.TemporaryDirectory() as temporary:
    root = Path(temporary)
    source = root / 'agents/skills'
    target = root / 'claude/skills'
    skill(source, 'first')
    skill(source, 'second')
    (source / 'no-manifest').mkdir()
    (source / '.hidden').mkdir()

    assert link(source, target) == 2
    assert os.readlink(target / 'first') == str(source / 'first')
    assert not (target / 'no-manifest').exists()
    assert not (target / '.hidden').exists()

    skill(source, 'relative')
    (target / 'relative').symlink_to(Path('../../agents/skills/relative'), target_is_directory=True)
    assert link(source, target) == 3
    assert os.readlink(target / 'relative') == '../../agents/skills/relative'

    local = target / 'local-only'
    local.mkdir()
    assert link(source, target) == 3
    assert local.is_dir()

    shutil.rmtree(source / 'second')
    link(source, target)
    assert not (target / 'second').is_symlink()

    skill(source, 'collision')
    (target / 'collision').mkdir()
    try:
        link(source, target)
    except ValueError:
        pass
    else:
        raise AssertionError('Replaced an existing local skill')
    assert (target / 'collision').is_dir() and not (target / 'collision').is_symlink()
    assert os.readlink(target / 'first') == str(source / 'first')

print('ok')
