#!/usr/bin/env python3
"""Install the checked-in WAY/NORTH icon resources after Flutter scaffolding.

Flutter platform folders are generated in CI, so source icon resources live in
platform_icons/ and are copied into the freshly generated native projects.
This script intentionally uses only the Python standard library.
"""
from __future__ import annotations

import argparse
import json
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def require(path: Path, description: str) -> None:
    if not path.exists():
        raise FileNotFoundError(f"Missing {description}: {path.relative_to(ROOT)}")


def copy_tree_contents(source: Path, destination: Path) -> None:
    require(source, "platform icon source directory")
    destination.mkdir(parents=True, exist_ok=True)
    for item in source.iterdir():
        target = destination / item.name
        if item.is_dir():
            shutil.copytree(item, target, dirs_exist_ok=True)
        else:
            shutil.copy2(item, target)


def apply_android() -> None:
    source = ROOT / "platform_icons/android/res"
    destination = ROOT / "android/app/src/main/res"
    require(ROOT / "android/app/src/main/AndroidManifest.xml", "generated Android manifest")
    copy_tree_contents(source, destination)
    manifest = (ROOT / "android/app/src/main/AndroidManifest.xml").read_text(encoding="utf-8")
    if '@mipmap/ic_launcher' not in manifest:
        raise RuntimeError("Generated Android manifest does not reference @mipmap/ic_launcher")
    print("Applied Android launcher and adaptive icon resources.")


def apply_ios() -> None:
    source = ROOT / "platform_icons/ios/AppIcon.appiconset"
    destination = ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset"
    require(ROOT / "ios/Runner/Info.plist", "generated iOS Info.plist")
    require(source / "Contents.json", "iOS AppIcon asset catalog manifest")
    destination.parent.mkdir(parents=True, exist_ok=True)
    if destination.exists():
        shutil.rmtree(destination)
    shutil.copytree(source, destination)
    project = ROOT / "ios/Runner.xcodeproj/project.pbxproj"
    require(project, "generated iOS Xcode project")

    project_settings = project.read_text(encoding="utf-8")
    if "ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon;" not in project_settings:
        raise RuntimeError(
            "Generated iOS Xcode project does not configure "
            "ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon"
        )

    print("Applied and verified iOS AppIcon asset catalog.")


def apply_windows() -> None:
    source = ROOT / "platform_icons/windows/app_icon.ico"
    destination = ROOT / "windows/runner/resources/app_icon.ico"
    require(source, "Windows ICO source")
    require(ROOT / "windows/runner/Runner.rc", "generated Windows runner resource script")
    destination.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(source, destination)
    resource_script = (ROOT / "windows/runner/Runner.rc").read_text(encoding="utf-8")
    if "app_icon.ico" not in resource_script:
        raise RuntimeError("Windows Runner.rc does not reference resources/app_icon.ico")
    print("Applied Windows executable icon.")


def verify_web() -> None:
    required = [
        ROOT / "web/favicon.ico",
        ROOT / "web/favicon.png",
        ROOT / "web/manifest.json",
        ROOT / "web/icons/Icon-192.png",
        ROOT / "web/icons/Icon-512.png",
        ROOT / "web/icons/Icon-maskable-192.png",
        ROOT / "web/icons/Icon-maskable-512.png",
    ]
    for path in required:
        require(path, "web icon resource")
    manifest = json.loads((ROOT / "web/manifest.json").read_text(encoding="utf-8"))
    if not any(icon.get("purpose") == "maskable" for icon in manifest.get("icons", [])):
        raise RuntimeError("Web manifest is missing a maskable PWA icon")
    print("Verified website favicon and PWA icon resources.")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--platform", choices=("all", "android", "ios", "windows", "web"), required=True)
    args = parser.parse_args()
    actions = {
        "android": apply_android,
        "ios": apply_ios,
        "windows": apply_windows,
        "web": verify_web,
    }
    try:
        if args.platform == "all":
            for name in ("android", "ios", "windows", "web"):
                actions[name]()
        else:
            actions[args.platform]()
    except (FileNotFoundError, RuntimeError, json.JSONDecodeError) as error:
        print(f"Platform icon integration failed: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
