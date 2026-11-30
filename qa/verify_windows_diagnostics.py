#!/usr/bin/env python3
"""Validate that external playtester packaging preserves privacy + log access.

Run on Genesis after building the Windows playtest package.
This only checks packaging and a locally usable log flag, not a Windows launch.
"""
from pathlib import Path
from zipfile import ZipFile
import re
import sys

folder = Path(sys.argv[1]).expanduser() if len(sys.argv) > 1 else Path.home() / 'FLESHSHIFT-windows-playtest'
archive = folder / 'FLESHSHIFT-Windows-x64-playtest.zip'
assert archive.is_file(), archive
with ZipFile(archive) as bundle:
    assert bundle.testzip() is None, 'corrupt Windows archive'
    names = set(bundle.namelist())
    expected = {'FLESHSHIFT.exe','FLESHSHIFT.pck','Play-FLESHSHIFT.bat',
        'FLESHSHIFT-Feedback-Form.html','BUILD-INFO.txt','README-WINDOWS.txt',
        'TROUBLESHOOTING-WINDOWS.txt','GODOT-LICENSE.txt','SHA256SUMS.txt'}
    assert names == expected, (names - expected, expected - names)
    launcher = bundle.read('Play-FLESHSHIFT.bat').decode()
    guide = bundle.read('TROUBLESHOOTING-WINDOWS.txt').decode()
    readme = bundle.read('README-WINDOWS.txt').decode()
    form = bundle.read('FLESHSHIFT-Feedback-Form.html').decode()
    metadata = bundle.read('BUILD-INFO.txt').decode()
    assert '--main-pack "%~dp0FLESHSHIFT.pck"' in launcher
    assert '--log-file "%~dp0FLESHSHIFT-Last-Run.log"' in launcher
    assert 'FLESHSHIFT-Last-Run.log' in guide and 'FLESHSHIFT-Last-Run.log' in readme
    assert 'Reviewed diagnostic log excerpt' in form
    assert '__FLESHSHIFT_BUILD_ID__' not in form
    build = re.search(r'^Build ID: ([\w-]+)$', metadata, re.M)
    assert build is not None and build.group(1) in form
    assert 'cary.ortiz@proton.me' in form and 'cary.ortiz@proton.me' in guide
    assert not any('Last-Run.log' in name or 'userdata' in name.lower() or 'progress.cfg' in name.lower() for name in names)
print('WINDOWS DIAGNOSTICS ARCHIVE: exact file set, offline feedback, local logging, no saves/logs: PASS')
