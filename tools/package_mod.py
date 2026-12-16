"""Build a reproducible installation archive with the optional Windows launcher."""

from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo
import hashlib
import re

ROOT = Path(__file__).resolve().parents[1]
MOD = ROOT / "ProjectZomboidTrainer"
CLIENT = MOD / "42/media/lua/client"


def build():
    info = (MOD / "42/mod.info").read_text(encoding="utf-8")
    version = re.search(r"description=Version (\d+\.\d+\.\d+)\.", info)[1]
    panel = (CLIENT / "PZTPanel.lua").read_text(encoding="utf-8")
    if f'"v{version}"' not in panel or f"## {version} " not in (ROOT / "CHANGELOG.md").read_text(encoding="utf-8"):
        raise ValueError("Panel, manifest and changelog versions must agree")
    for filename in ("LICENSE", "NOTICE"):
        if (MOD / filename).read_bytes() != (ROOT / filename).read_bytes():
            raise ValueError(f"{filename} differs from repository copy")
    files = [ROOT / "Start Trainer.cmd", MOD / "42/mod.info", MOD / "LICENSE", MOD / "NOTICE", *sorted(CLIENT.rglob("*.lua"))]
    for path in files:
        if any(marker in path.read_bytes() for marker in (b"[PZT-TEST]", b"[PZT-LIVE]", b"[LAN-QA]", b"qa-login.txt")):
            raise ValueError(f"Unexpected test harness in {path}")
    archive = ROOT / "dist" / f"{MOD.name}-{version}.zip"
    archive.parent.mkdir(exist_ok=True)
    with ZipFile(archive, "w") as out:
        out.writestr(ZipInfo(f"{MOD.name}/common/"), b"")
        for path in files:
            name = path.relative_to(ROOT).as_posix()
            out.writestr(ZipInfo(name), path.read_bytes().replace(b"\r\n", b"\n"), ZIP_DEFLATED)
    with ZipFile(archive) as check:
        if check.testzip() or len(check.namelist()) != len(files) + 1:
            raise ValueError("Archive verification failed")
    digest = hashlib.sha256(archive.read_bytes()).hexdigest()
    archive.with_suffix(".zip.sha256").write_text(f"{digest}  {archive.name}\n", encoding="ascii")
    print(archive, digest)


if __name__ == "__main__":
    build()
