"""Write the metadata Apple requires for vendored framework slices."""

from pathlib import Path


def write_framework_plist(framework: Path, identifier: str) -> None:
    """Add the bundle metadata missing from some upstream/CMake frameworks."""
    name = framework.stem
    plist = framework / 'Info.plist'
    plist.write_text(
        '''<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleDevelopmentRegion</key>
  <string>en</string>
  <key>CFBundleExecutable</key>
  <string>''' + name + '''</string>
  <key>CFBundleIdentifier</key>
  <string>''' + identifier + '''</string>
  <key>CFBundleInfoDictionaryVersion</key>
  <string>6.0</string>
  <key>CFBundleName</key>
  <string>''' + name + '''</string>
  <key>CFBundlePackageType</key>
  <string>FMWK</string>
  <key>CFBundleShortVersionString</key>
  <string>1.0.0</string>
  <key>CFBundleVersion</key>
  <string>1</string>
  <key>MinimumOSVersion</key>
  <string>15.5</string>
</dict>
</plist>
''',
        encoding='utf-8',
    )
