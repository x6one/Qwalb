#!/usr/bin/env python3
"""Reject an IPA that sideload signers such as gBox/zsign cannot re-sign.

The checker is intentionally strict: a single-architecture FAT Mach-O, a
simulator slice, a leftover code signature, or a framework executable that is
not marked executable all fail the build.
"""

from __future__ import annotations

import plistlib
import struct
import sys
import zipfile

FAT_MAGIC = 0xCAFEBABE
FAT_CIGAM = 0xBEBAFECA
MH_MAGIC_64 = 0xFEEDFACF
CPU_TYPE_ARM64 = 0x0100000C
LC_CODE_SIGNATURE = 0x1D
LC_BUILD_VERSION = 0x32
PLATFORM_IOS = 2
PLATFORM_IOSSIMULATOR = 7


def unix_mode(info: zipfile.ZipInfo) -> int:
    made_by = info.create_system
    mode = (info.external_attr >> 16) & 0xFFFF
    if mode:
        return mode
    extra = info.extra
    offset = 0
    while offset + 4 <= len(extra):
        header_id, size = struct.unpack_from("<HH", extra, offset)
        offset += 4
        payload = extra[offset : offset + size]
        offset += size
        if header_id == 0x7875 and len(payload) >= 4:  # Info-ZIP Unix (new)
            # version, uid size, uid, gid size, gid, then mode if present
            version = payload[0]
            if version == 1 and len(payload) >= 12:
                uid_size = payload[1]
                gid_size = payload[2 + uid_size] if 2 + uid_size < len(payload) else 0
                mode_at = 3 + uid_size + gid_size
                if mode_at + 4 <= len(payload):
                    return struct.unpack_from("<I", payload, mode_at)[0] & 0xFFFF
        if header_id == 0x000D and len(payload) >= 8:  # Info-ZIP Unix (old)
            return struct.unpack_from("<H", payload, 6)[0]
    if made_by == 0 and mode == 0:
        return 0
    return mode


def load_commands(data: bytes, base: int = 0):
    magic = struct.unpack_from("<I", data, base)[0]
    if magic != MH_MAGIC_64:
        raise ValueError(f"expected thin MH_MAGIC_64 at {base}, got {magic:#x}")
    cputype, _cpusub, filetype, ncmds, _sizeof, flags = struct.unpack_from(
        "<IIIIII", data, base + 4
    )
    commands = []
    pos = base + 32
    for _ in range(ncmds):
        cmd, cmdsize = struct.unpack_from("<II", data, pos)
        body = data[pos : pos + cmdsize]
        commands.append((cmd, body))
        pos += cmdsize
    return cputype, filetype, flags, commands


def build_platform(commands) -> int | None:
    for cmd, body in commands:
        if cmd == LC_BUILD_VERSION and len(body) >= 16:
            platform = struct.unpack_from("<I", body, 8)[0]
            return platform
    return None


def has_code_signature(commands) -> bool:
    return any(cmd == LC_CODE_SIGNATURE for cmd, _ in commands)


def describe_macho(data: bytes) -> str:
    if len(data) < 8:
        return "too-small"
    magic = struct.unpack(">I", data[:4])[0]
    if magic in (FAT_MAGIC, FAT_CIGAM):
        count = struct.unpack(">I", data[4:8])[0]
        return f"fat narch={count}"
    try:
        cputype, filetype, _flags, commands = load_commands(data)
    except ValueError as error:
        return str(error)
    platform = build_platform(commands)
    signed = has_code_signature(commands)
    return (
        f"thin cputype={cputype:#x} filetype={filetype} "
        f"platform={platform} signed={signed}"
    )


def check(path: str) -> list[str]:
    errors: list[str] = []
    with zipfile.ZipFile(path) as archive:
        bad = archive.testzip()
        if bad:
            errors.append(f"zip CRC failed at {bad}")
        infos = archive.infolist()
        names = [info.filename for info in infos]
        if any(not name.startswith("Payload/") for name in names):
            errors.append("archive contains entries outside Payload/")
        apps = {
            name.split("/")[1]
            for name in names
            if name.startswith("Payload/") and name.count("/") >= 2
        }
        apps = {app for app in apps if app.endswith(".app")}
        if apps != {"Runner.app"}:
            errors.append(f"expected only Payload/Runner.app, found {sorted(apps)}")

        for info in infos:
            mode = unix_mode(info)
            name = info.filename
            if mode == 0:
                errors.append(f"missing unix mode: {name}")
                continue
            if name.endswith("/"):
                if mode & 0o170000 != 0o040000:
                    errors.append(f"directory bit missing: {name} mode={oct(mode)}")
                if (mode & 0o755) != 0o755:
                    errors.append(f"directory not traversable (need 0755): {name} mode={oct(mode)}")
                continue
            if "_CodeSignature" in name or name.endswith("embedded.mobileprovision"):
                errors.append(f"stale signature material: {name}")
            data_head = archive.read(info)[:8] if info.file_size >= 8 else b""
            magic = struct.unpack(">I", data_head[:4])[0] if len(data_head) >= 4 else 0
            is_macho = magic in (FAT_MAGIC, FAT_CIGAM, 0xFEEDFACE, 0xCEFAEDFE, 0xFEEDFACF, 0xCFFAEDFE)
            if is_macho:
                blob = archive.read(info)
                if magic in (FAT_MAGIC, FAT_CIGAM):
                    errors.append(f"fat Mach-O (signer expects thin arm64): {name} ({describe_macho(blob)})")
                else:
                    try:
                        cputype, _filetype, _flags, commands = load_commands(blob)
                    except ValueError as error:
                        errors.append(f"{name}: {error}")
                        continue
                    if cputype != CPU_TYPE_ARM64:
                        errors.append(f"not arm64: {name} cputype={cputype:#x}")
                    platform = build_platform(commands)
                    if platform == PLATFORM_IOSSIMULATOR:
                        errors.append(f"simulator slice: {name}")
                    elif platform not in (None, PLATFORM_IOS):
                        errors.append(f"unexpected platform {platform}: {name}")
                    if has_code_signature(commands):
                        errors.append(f"embedded code signature remains: {name}")
                if (mode & 0o755) != 0o755:
                    errors.append(f"Mach-O is not executable: {name} mode={oct(mode)}")
            elif (mode & 0o444) != 0o444:
                errors.append(f"file not world-readable: {name} mode={oct(mode)}")

        plist_name = "Payload/Runner.app/Info.plist"
        if plist_name not in names:
            errors.append("missing Payload/Runner.app/Info.plist")
            return errors
        plist = plistlib.loads(archive.read(plist_name))
        executable = plist.get("CFBundleExecutable")
        if executable != "Runner":
            errors.append(f"CFBundleExecutable is {executable!r}, expected Runner")
        exe_path = f"Payload/Runner.app/{executable}"
        if exe_path not in names:
            errors.append(f"CFBundleExecutable file missing: {exe_path}")
        if not plist.get("CFBundleIdentifier"):
            errors.append("CFBundleIdentifier missing")
        if not plist.get("MinimumOSVersion"):
            errors.append("MinimumOSVersion missing")
        if plist.get("CFBundleSupportedPlatforms") != ["iPhoneOS"]:
            errors.append(
                f"CFBundleSupportedPlatforms is {plist.get('CFBundleSupportedPlatforms')!r}"
            )

        frameworks = set()
        prefix = "Payload/Runner.app/Frameworks/"
        for name in names:
            if not name.startswith(prefix):
                continue
            rest = name[len(prefix) :]
            head = rest.split("/", 1)[0]
            if head.endswith(".framework"):
                frameworks.add(head)
        for framework in sorted(frameworks):
            info_path = f"{prefix}{framework}/Info.plist"
            if info_path not in names:
                errors.append(f"framework missing Info.plist: {framework}")
                continue
            info = plistlib.loads(archive.read(info_path))
            binary = info.get("CFBundleExecutable")
            if not binary:
                errors.append(f"framework CFBundleExecutable missing: {framework}")
                continue
            binary_path = f"{prefix}{framework}/{binary}"
            if binary_path not in names:
                errors.append(f"framework executable missing: {binary_path}")
    return errors


def main() -> int:
    if len(sys.argv) != 2:
        print("usage: check_ipa.py <file.ipa>", file=sys.stderr)
        return 2
    errors = check(sys.argv[1])
    if errors:
        print(f"{sys.argv[1]} is not signable ({len(errors)} problems):")
        for error in errors:
            print(f"  - {error}")
        return 1
    print(f"{sys.argv[1]} passed sideload signing checks")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
