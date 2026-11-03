#!/usr/bin/env python3
"""Install a Finder/Spotlight launcher without modifying the signed ChatGPT app."""
import pathlib
import plistlib
import shutil

source = pathlib.Path(__file__).resolve().parent
bundle = pathlib.Path.home() / "Applications/ChatGPT GAMMA.app"
contents = bundle / "Contents"
identifier = "local.sherwin.chatgpt-gamma-launcher"
if bundle.exists():
    info = contents / "Info.plist"
    if not info.exists() or plistlib.loads(info.read_bytes()).get("CFBundleIdentifier") != identifier:
        raise SystemExit(f"Refusing to replace an unrelated app: {bundle}")

(contents / "MacOS").mkdir(parents=True, exist_ok=True)
(contents / "Resources").mkdir(exist_ok=True)
launcher = contents / "MacOS/launch-work"
if launcher.is_symlink():
    launcher.unlink()
elif launcher.exists():
    raise SystemExit(f"Refusing to replace an unexpected launcher: {launcher}")
launcher.symlink_to(source / "launch-work.sh")

metadata = {
    "CFBundleIdentifier": identifier,
    "CFBundleName": "ChatGPT GAMMA",
    "CFBundleDisplayName": "ChatGPT GAMMA",
    "CFBundleExecutable": "launch-work",
    "CFBundlePackageType": "APPL",
    "CFBundleVersion": "1",
    "CFBundleShortVersionString": "1.0",
    "LSUIElement": True,
}
icon = source / "gamma-icon.icns"
if icon.exists():
    shutil.copyfile(icon, contents / "Resources/ChatGPT.icns")
    metadata["CFBundleIconFile"] = "ChatGPT.icns"
(contents / "Info.plist").write_bytes(plistlib.dumps(metadata))
print(f"Installed {bundle}")
