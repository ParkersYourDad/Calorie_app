#!/usr/bin/env python3
"""Configure the Nourish email-auth callback on generated native runners."""

from pathlib import Path
import plistlib
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
SCHEME = "nourish"
HOST = "auth-callback"
ANDROID_NS = "http://schemas.android.com/apk/res/android"
ET.register_namespace("android", ANDROID_NS)


def configure_android() -> None:
    manifest = ROOT / "android/app/src/main/AndroidManifest.xml"
    if not manifest.exists():
        raise SystemExit(f"Android manifest not found: {manifest}")

    tree = ET.parse(manifest)
    root = tree.getroot()
    activity_name = f"{{{ANDROID_NS}}}name"
    activity = next(
        (
            item
            for item in root.findall(".//activity")
            if item.get(activity_name, "").endswith("MainActivity")
        ),
        None,
    )
    if activity is None:
        raise SystemExit("Could not find MainActivity in Android manifest.")

    for intent_filter in activity.findall("intent-filter"):
        data = intent_filter.find("data")
        if data is not None and data.get(f"{{{ANDROID_NS}}}scheme") == SCHEME:
            return

    intent_filter = ET.SubElement(activity, "intent-filter")
    ET.SubElement(
        intent_filter,
        "action",
        {activity_name: "android.intent.action.VIEW"},
    )
    category_name = f"{{{ANDROID_NS}}}name"
    ET.SubElement(
        intent_filter,
        "category",
        {category_name: "android.intent.category.DEFAULT"},
    )
    ET.SubElement(
        intent_filter,
        "category",
        {category_name: "android.intent.category.BROWSABLE"},
    )
    ET.SubElement(
        intent_filter,
        "data",
        {
            f"{{{ANDROID_NS}}}scheme": SCHEME,
            f"{{{ANDROID_NS}}}host": HOST,
        },
    )
    tree.write(manifest, encoding="utf-8", xml_declaration=True)


def configure_ios() -> None:
    info_plist = ROOT / "ios/Runner/Info.plist"
    if not info_plist.exists():
        raise SystemExit(f"iOS Info.plist not found: {info_plist}")

    with info_plist.open("rb") as source:
        values = plistlib.load(source)

    url_types = values.setdefault("CFBundleURLTypes", [])
    for entry in url_types:
        schemes = entry.get("CFBundleURLSchemes", [])
        if SCHEME in schemes:
            return

    url_types.append(
        {
            "CFBundleURLName": "app.nourish.auth",
            "CFBundleURLSchemes": [SCHEME],
        }
    )
    with info_plist.open("wb") as destination:
        plistlib.dump(values, destination, fmt=plistlib.FMT_XML, sort_keys=False)


if __name__ == "__main__":
    configure_android()
    configure_ios()
    print(f"Configured {SCHEME}://{HOST} on Android and iOS.")
