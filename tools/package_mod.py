"""Build a reproducible installation archive with the optional Windows launcher."""

from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo
import hashlib
import re

ROOT = Path(__file__).resolve().parents[1]
MOD = ROOT / "ProjectZomboidTrainer"
CLIENT = MOD / "42/media/lua/client"


def client_files():
    modules = {path.relative_to(CLIENT).as_posix()[:-4]: path for path in CLIENT.rglob("*.lua")}
    pending = ["PZTPanel"]
    included = set()
    while pending:
        name = pending.pop()
        if name in included:
            continue
        if name not in modules:
            raise ValueError(f"Missing trainer module: {name}")
        included.add(name)
        source = modules[name].read_text(encoding="utf-8")
        pending.extend(re.findall(r"""(?m)^\s*require\s*\(?\s*["'](PZT/[^"']+)["']""", source))
    unexpected = sorted(set(modules) - included)
    if unexpected:
        raise ValueError(f"Unreferenced client modules: {unexpected}")
    return sorted(modules.values())


def build():
    info = (MOD / "42/mod.info").read_text(encoding="utf-8")
    version = re.search(r"description=Version (\d+\.\d+\.\d+)\.", info)[1]
    panel = (CLIENT / "PZTPanel.lua").read_text(encoding="utf-8")
    if f'"v{version}"' not in panel or f"## {version} " not in (ROOT / "CHANGELOG.md").read_text(encoding="utf-8"):
        raise ValueError("Panel, manifest and changelog versions must agree")
    for filename in ("LICENSE", "NOTICE"):
        if (MOD / filename).read_bytes() != (ROOT / filename).read_bytes():
            raise ValueError(f"{filename} differs from repository copy")
    files = [ROOT / "Start Trainer.cmd", MOD / "42/mod.info", MOD / "LICENSE", MOD / "NOTICE", *client_files()]
    for path in files:
        if any(marker in path.read_bytes() for marker in (b"[PZT-TEST]", b"[PZT-LIVE]", b"[LAN-QA]", b"qa-login.txt")):
            raise ValueError(f"Unexpected test harness in {path}")
    archive = ROOT / "dist" / f"{MOD.name}-{version}.zip"
    archive.parent.mkdir(exist_ok=True)
    # Build 42.23 scans both roots even for mods without custom animations.
    folders = ["common/"] + [
        f"{root}/media/{kind}/" for root in ("common", "42") for kind in ("AnimSets", "actiongroups")
    ]
    with ZipFile(archive, "w") as out:
        for folder in folders:
            out.writestr(ZipInfo(f"{MOD.name}/{folder}"), b"")
        for path in files:
            name = path.relative_to(ROOT).as_posix()
            out.writestr(ZipInfo(name), path.read_bytes().replace(b"\r\n", b"\n"), ZIP_DEFLATED)
    with ZipFile(archive) as check:
        if check.testzip() or len(check.namelist()) != len(files) + len(folders):
            raise ValueError("Archive verification failed")
    digest = hashlib.sha256(archive.read_bytes()).hexdigest()
    archive.with_suffix(".zip.sha256").write_text(f"{digest}  {archive.name}\n", encoding="ascii")
    print(archive, digest)


if __name__ == "__main__":
    build()
