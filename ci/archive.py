"""Archive Dalje with a matching installed App Store profile and signing identity."""
import datetime
import hashlib
import plistlib
import re
import subprocess
from pathlib import Path
import sys

BUNDLE = "app.dalje.counters.a71f39"


def select(profiles, identities):
    candidates = []
    for profile in profiles:
        ent = profile["Entitlements"]
        if ent.get("application-identifier", "").partition(".")[2] != BUNDLE:
            continue
        if ent.get("get-task-allow") or profile.get("ProvisionsAllDevices") or "ProvisionedDevices" in profile:
            continue
        if profile["ExpirationDate"] <= datetime.datetime.now(datetime.timezone.utc).replace(tzinfo=None):
            continue
        candidates.append(profile)
    if not candidates:
        sys.exit("No valid App Store profile installed for " + BUNDLE + ". Check Codemagic iOS provisioning profiles.")
    for profile in sorted(candidates, key=lambda p: p["ExpirationDate"], reverse=True):
        for cert in profile["DeveloperCertificates"]:
            fingerprint = hashlib.sha1(cert).hexdigest().upper()
            if fingerprint in identities:
                return profile, fingerprint
    sys.exit("Profile found but no matching signing identity. Check the profile uses the same Apple Distribution certificate as Codemagic, including its private key.")


def installed_profiles():
    for folder in ["Developer/Xcode/UserData", "MobileDevice"]:
        directory = Path.home() / "Library" / folder / "Provisioning Profiles"
        for path in directory.glob("*.mobileprovision"):
            data = subprocess.run(["security", "cms", "-D", "-i", str(path)], capture_output=True)
            if data.returncode == 0:
                yield plistlib.loads(data.stdout)


def main(number):
    if not number.isdecimal():
        sys.exit("Expected a numeric Codemagic project build number")
    output = subprocess.check_output(["security", "find-identity", "-v", "-p", "codesigning"], text=True)
    identities = set(re.findall(r"\b[A-F0-9]{40}\b", output.upper()))
    if not identities:
        sys.exit("No usable signing identity. Check Apple Distribution certificate and private key in Codemagic.")
    profile, fingerprint = select(installed_profiles(), identities)
    team = profile["TeamIdentifier"][0]
    uuid = profile["UUID"]
    print("Matched signing identity to profile", profile["Name"], flush=True)
    build = Path("build/ios")
    build.mkdir(parents=True, exist_ok=True)
    archive = str(build / "Dalje.xcarchive")
    options = build / "ExportOptions.plist"
    options.write_bytes(plistlib.dumps(dict(
        method="app-store-connect", signingStyle="manual", teamID=team,
        signingCertificate=fingerprint, provisioningProfiles={BUNDLE: uuid},
        manageAppVersionAndBuildNumber=False,
    )))
    subprocess.run([
        "xcodebuild", "-project", "Dalje.xcodeproj", "-scheme", "Dalje",
        "-configuration", "Release", "-destination", "generic/platform=iOS",
        "-archivePath", archive, "CODE_SIGN_STYLE=Manual", "DEVELOPMENT_TEAM=" + team,
        "CODE_SIGN_IDENTITY=" + fingerprint, "PROVISIONING_PROFILE_SPECIFIER=" + uuid,
        "CURRENT_PROJECT_VERSION=" + number, "archive",
    ], check=True)
    subprocess.run([
        "xcodebuild", "-exportArchive", "-archivePath", archive,
        "-exportOptionsPlist", str(options), "-exportPath", str(build / "ipa"),
    ], check=True)


if __name__ == "__main__":
    main(sys.argv[1])
