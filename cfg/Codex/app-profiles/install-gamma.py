#!/usr/bin/env python3
"""Build an independently named ChatGPT copy for the existing work profile."""
import argparse
import pathlib
import plistlib
import shutil
import subprocess
import tempfile
import time

source = pathlib.Path('/Applications/ChatGPT.app')
assets = pathlib.Path(__file__).resolve().parent
destination = pathlib.Path.home() / 'Applications/ChatGPT GAMMA.app'
profile = pathlib.Path.home() / 'Library/Application Support/ChatGPT Profiles/Work'
identifier = 'local.sherwin.chatgpt-gamma'
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('--allow-library-validation-exception', action='store_true',
                    help='Allow this locally signed copy to load OpenAI-signed frameworks.')
args = parser.parse_args()
if not args.allow_library_validation_exception:
    raise SystemExit('A local signature cannot satisfy the original library Team ID check. '
                     'Review and explicitly accept --allow-library-validation-exception before installing.')


def run(*args, **kwargs):
    return subprocess.run([str(a) for a in args], check=True, **kwargs)


if destination.exists():
    info = plistlib.loads((destination / 'Contents/Info.plist').read_bytes())
    if info.get('CFBundleIdentifier') != identifier:
        raise SystemExit(f'Refusing to replace an unrelated app: {destination}')
    processes = subprocess.check_output(['ps', '-axo', 'command='], text=True)
    if any(line.startswith(str(destination / 'Contents/MacOS/')) for line in processes.splitlines()):
        raise SystemExit('Quit ChatGPT GAMMA before refreshing its app copy.')

destination.parent.mkdir(parents=True, exist_ok=True)
with tempfile.TemporaryDirectory(prefix='.gamma-build-', dir=destination.parent) as temp:
    app = pathlib.Path(temp) / destination.name
    # APFS copy-on-write avoids duplicating unchanged app resources on disk.
    run('/bin/cp', '-cR', source, app)
    contents = app / 'Contents'
    info_path = contents / 'Info.plist'
    info = plistlib.loads(info_path.read_bytes())
    info.update({
        'CFBundleName': 'ChatGPT GAMMA',
        'CFBundleDisplayName': 'ChatGPT GAMMA',
        'CFBundleIdentifier': identifier,
        'CFBundleExecutable': 'launch-gamma',
        'CFBundleIconFile': 'Gamma.icns',
        'SUEnableAutomaticChecks': False,
        'SUAutomaticallyUpdate': False,
        'LSEnvironment': {
            **info.get('LSEnvironment', {}),
            'CODEX_HOME': str(profile / 'codex'),
            'CODEX_ELECTRON_USER_DATA_PATH': str(profile / 'app'),
            'CODEX_SPARKLE_ENABLED': 'false',
        },
    })
    # Use the custom ICNS rather than the original asset-catalog icon.
    info.pop('CFBundleIconName', None)
    info.pop('CFBundleAlternateNames', None)
    # Keep ordinary web/document/default-app associations with the vendor app.
    info.pop('CFBundleURLTypes', None)
    info.pop('CFBundleDocumentTypes', None)
    info_path.write_bytes(plistlib.dumps(info))
    shutil.copyfile(assets / 'gamma-icon.icns', contents / 'Resources/Gamma.icns')
    for strings in (contents / 'Resources').glob('*.lproj/InfoPlist.strings'):
        data = plistlib.loads(subprocess.check_output(['plutil', '-convert', 'xml1', '-o', '-', str(strings)]))
        for key in ('CFBundleName', 'CFBundleDisplayName'):
            if key in data:
                data[key] = 'ChatGPT GAMMA'
        strings.write_bytes(plistlib.dumps(data))

    raw = subprocess.check_output(['codesign', '-d', '--entitlements', ':-', str(source)], stderr=subprocess.DEVNULL)
    entitlements = plistlib.loads(raw)
    # A local build cannot claim OpenAI's team, Keychain groups, push service,
    # or provisioned app groups. Keep the original non-team runtime capabilities.
    for key in list(entitlements):
        if key.startswith('com.apple.developer.') or key in {
            'com.apple.application-identifier', 'com.apple.security.application-groups',
            'keychain-access-groups',
        }:
            del entitlements[key]
    # Explicitly opted-in, scoped to this local copy. Hardened runtime stays on.
    entitlements['com.apple.security.cs.disable-library-validation'] = True
    entitlements_path = pathlib.Path(temp) / 'entitlements.plist'
    entitlements_path.write_bytes(plistlib.dumps(entitlements))
    run('xcrun', 'clang', '-Wall', '-Wextra', '-Werror', '-Os',
        assets / 'gamma-launcher.c', '-o', contents / 'MacOS/launch-gamma')
    # Sign the actual Electron executable with its runtime capabilities, then
    # sign the small outer launcher with the ordinary hardened runtime.
    run('codesign', '--force', '--sign', '-', '--options', 'runtime',
        '--entitlements', entitlements_path, contents / 'MacOS/ChatGPT')
    run('codesign', '--force', '--sign', '-', '--options', 'runtime', app)
    run('codesign', '--verify', '--deep', '--strict', app)

    if destination.exists():
        backup = profile / 'app-backups' / f'ChatGPT GAMMA-{time.time_ns()}.app.backup'
        backup.parent.mkdir(parents=True, exist_ok=True)
        destination.rename(backup)
        print(f'Previous copy retained at {backup}')
    app.rename(destination)
    run('/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister',
        '-f', destination)
print(f'Installed {destination}')
print('The personal app and existing work profile data were not changed.')
