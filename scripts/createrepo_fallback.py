#!/usr/bin/python3
"""Generate DNF/YUM-consumable repository metadata when createrepo_c is unavailable.

This is a constrained fallback for isolated qualification repositories that contain
only forge-ref packages. Production publication must use createrepo_c.
"""

from __future__ import annotations

import argparse
import gzip
import hashlib
import subprocess
import xml.sax.saxutils
from pathlib import Path


def esc(value: str) -> str:
    return xml.sax.saxutils.escape(value, {"'": "&apos;", '"': "&quot;"})


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(65536), b""):
            digest.update(chunk)
    return digest.hexdigest()


def rpm_query(rpm: Path, fmt: str) -> str:
    result = subprocess.run(
        ["rpm", "-qp", "--qf", fmt, str(rpm)],
        check=True,
        capture_output=True,
        text=True,
    )
    return result.stdout


def rpm_files(rpm: Path) -> list[str]:
    result = subprocess.run(
        ["rpm", "-qpl", str(rpm)],
        check=True,
        capture_output=True,
        text=True,
    )
    return [line for line in result.stdout.splitlines() if line]


def write_gz(path: Path, data: bytes) -> tuple[str, int, str, int]:
    compressed = gzip.compress(data, compresslevel=9, mtime=0)
    path.write_bytes(compressed)
    return sha256_file(path), path.stat().st_size, hashlib.sha256(data).hexdigest(), len(data)


def build_metadata(repo_dir: Path) -> None:
    rpms = sorted(p for p in repo_dir.glob("*.rpm") if not p.name.endswith(".src.rpm"))
    if not rpms:
        raise SystemExit(f"no RPM packages found in {repo_dir}")

    primary_pkgs: list[str] = []
    filelist_pkgs: list[str] = []
    other_pkgs: list[str] = []

    for rpm in rpms:
        name = rpm_query(rpm, "%{NAME}")
        version = rpm_query(rpm, "%{VERSION}")
        release = rpm_query(rpm, "%{RELEASE}")
        epoch = rpm_query(rpm, "%{EPOCH}")
        arch = rpm_query(rpm, "%{ARCH}")
        summary = rpm_query(rpm, "%{SUMMARY}")
        description = rpm_query(rpm, "%{DESCRIPTION}")
        license_ = rpm_query(rpm, "%{LICENSE}")
        if epoch in {"", "(none)"}:
            epoch = "0"
        pkgid = sha256_file(rpm)
        size = rpm.stat().st_size
        installed = rpm_query(rpm, "%{SIZE}")
        archive = rpm_query(rpm, "%{ARCHIVESIZE}")
        sourcerpm = rpm_query(rpm, "%{SOURCERPM}")
        mtime = str(int(rpm.stat().st_mtime))

        req_out = subprocess.run(["rpm", "-qpR", str(rpm)], check=True, capture_output=True, text=True)
        requires = []
        for req in req_out.stdout.splitlines():
            req = req.strip()
            if not req or req.startswith("rpmlib(") or req.startswith("config("):
                continue
            requires.append(f'        <rpm:entry name="{esc(req.split()[0])}"/>')

        files_xml = "\n".join(f"    <file>{esc(filename)}</file>" for filename in rpm_files(rpm))
        primary_pkgs.append(
            f"""  <package type="rpm">
    <name>{esc(name)}</name>
    <arch>{esc(arch)}</arch>
    <version epoch="{esc(epoch)}" ver="{esc(version)}" rel="{esc(release)}"/>
    <checksum type="sha256" pkgid="YES">{pkgid}</checksum>
    <summary>{esc(summary)}</summary>
    <description>{esc(description)}</description>
    <packager>Christopher Jones &lt;124682923+l28bit@users.noreply.github.com&gt;</packager>
    <url>https://github.com/l28bit/FORGE</url>
    <time file="{mtime}" build="{mtime}"/>
    <size package="{size}" installed="{esc(installed)}" archive="{esc(archive)}"/>
    <location href="{esc(rpm.name)}"/>
    <format>
      <rpm:license>{esc(license_)}</rpm:license>
      <rpm:sourcerpm>{esc(sourcerpm)}</rpm:sourcerpm>
      <rpm:provides>
        <rpm:entry name="{esc(name)}" flags="EQ" epoch="{esc(epoch)}" ver="{esc(version)}" rel="{esc(release)}"/>
      </rpm:provides>
      <rpm:requires>
{chr(10).join(requires)}
      </rpm:requires>
    </format>
  </package>"""
        )
        filelist_pkgs.append(
            f"""  <package pkgid="{pkgid}" name="{esc(name)}" arch="{esc(arch)}">
    <version epoch="{esc(epoch)}" ver="{esc(version)}" rel="{esc(release)}"/>
{files_xml}
  </package>"""
        )
        other_pkgs.append(
            f"""  <package pkgid="{pkgid}" name="{esc(name)}" arch="{esc(arch)}">
    <version epoch="{esc(epoch)}" ver="{esc(version)}" rel="{esc(release)}"/>
  </package>"""
        )

    primary_xml = (
        '<?xml version="1.0" encoding="UTF-8"?>\n'
        f'<metadata xmlns="http://linux.duke.edu/metadata/common" xmlns:rpm="http://linux.duke.edu/metadata/rpm" packages="{len(rpms)}">\n'
        + "\n".join(primary_pkgs)
        + "\n</metadata>\n"
    ).encode("utf-8")
    filelists_xml = (
        '<?xml version="1.0" encoding="UTF-8"?>\n'
        f'<filelists xmlns="http://linux.duke.edu/metadata/filelists" packages="{len(rpms)}">\n'
        + "\n".join(filelist_pkgs)
        + "\n</filelists>\n"
    ).encode("utf-8")
    other_xml = (
        '<?xml version="1.0" encoding="UTF-8"?>\n'
        f'<otherdata xmlns="http://linux.duke.edu/metadata/other" packages="{len(rpms)}">\n'
        + "\n".join(other_pkgs)
        + "\n</otherdata>\n"
    ).encode("utf-8")

    repodata = repo_dir / "repodata"
    if repodata.exists():
        for child in repodata.iterdir():
            child.unlink()
    else:
        repodata.mkdir(parents=True)

    p_csum, p_size, p_open_csum, p_open_size = write_gz(repodata / "primary.xml.gz", primary_xml)
    f_csum, f_size, f_open_csum, f_open_size = write_gz(repodata / "filelists.xml.gz", filelists_xml)
    o_csum, o_size, o_open_csum, o_open_size = write_gz(repodata / "other.xml.gz", other_xml)

    def data_block(typ: str, href: str, csum: str, size: int, open_csum: str, open_size: int) -> str:
        return f"""  <data type="{typ}">
    <checksum type="sha256">{csum}</checksum>
    <open-checksum type="sha256">{open_csum}</open-checksum>
    <location href="{href}"/>
    <timestamp>1700000000</timestamp>
    <size>{size}</size>
    <open-size>{open_size}</open-size>
  </data>"""

    repomd = (
        '<?xml version="1.0" encoding="UTF-8"?>\n'
        '<repomd xmlns="http://linux.duke.edu/metadata/repo">\n'
        "  <revision>1700000000</revision>\n"
        + data_block("primary", "repodata/primary.xml.gz", p_csum, p_size, p_open_csum, p_open_size)
        + "\n"
        + data_block("filelists", "repodata/filelists.xml.gz", f_csum, f_size, f_open_csum, f_open_size)
        + "\n"
        + data_block("other", "repodata/other.xml.gz", o_csum, o_size, o_open_csum, o_open_size)
        + "\n</repomd>\n"
    )
    (repodata / "repomd.xml").write_text(repomd, encoding="utf-8")


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("repo_dir")
    args = parser.parse_args()
    build_metadata(Path(args.repo_dir).resolve())
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
