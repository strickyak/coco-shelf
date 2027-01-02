#!/usr/bin/env python3
"""Build patched vbcc (6809 Release 1 Preview + array-offset fix + OS-9 rw fix) into coco-shelf/vbcc."""
import argparse
import hashlib
import json
from pathlib import Path
import shutil
import subprocess
import tarfile

ARCHIVE_SHA256 = 'e1e80894c972bc38a1fe2804fe4bce8559e4be6e53e4c878de6f459a6929637e'
SOURCE_SHA256 = '3efdd0064263dfdb68a53edf6abf45ed546b272451c3107db2106ab304005b91'
RW_SHA256 = '7859349154591f4cd698af5ce7daddb638596769328d26e55d8f72006e6cd4f6'
ZIP_SHA256 = '18db043d4d4c8b0a16d4fa4b813616f277fcfb3667be0eda2334a8b8b024917e'


def digest(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def build_compiler(vbcc_src: Path, vbcc_out: Path, bench_dir: Path, work: Path) -> None:
    archive = vbcc_src / 'vbcc.tar.gz'
    if digest(archive) != ARCHIVE_SHA256:
        raise SystemExit(f'vbcc source archive checksum mismatch: {archive}')
    build = work / 'compiler'
    if build.exists():
        shutil.rmtree(build)
    build.mkdir(parents=True)
    with tarfile.open(archive, 'r:gz') as tar:
        members = [m for m in tar.getmembers() if not (m.islnk() and m.name == m.linkname)]
        tar.extractall(build, members=members)
    source = build / 'vbcc'
    if digest(source / 'type_expr.c') != SOURCE_SHA256:
        raise SystemExit('vbcc type_expr.c checksum mismatch')
    patch = bench_dir / 'patches/vbcc-array-offset/fix.patch'
    commands = []
    cc = 'cc -std=c99 -O2 -Wno-format-security -Wno-error=implicit-function-declaration -Wno-error=int-conversion'
    log = work / 'vbcc-compiler-build.log'
    log.write_text('')

    def run(command, input_data=None):
        commands.append(command)
        with log.open('ab') as out:
            res = subprocess.run(command, cwd=source, input=input_data,
                                 stdout=out, stderr=subprocess.STDOUT, timeout=180)
        if res.returncode:
            print(log.read_text(errors='replace')[-6000:])
            res.check_returncode()

    run(['patch', '--batch', '-p1', '-i', str(patch)])
    run(['make', 'TARGET=hc12', 'CC=' + cc, 'bin/dtgen'])
    (source / 'objects/hc12').mkdir(parents=True, exist_ok=True)
    run(['bin/dtgen', 'machines/hc12/machine.dt', 'objects/hc12/dt.h',
         'objects/hc12/dt.c'], input_data=b'\n' * 256)
    run(['make', '-j2', 'TARGET=hc12', 'CC=' + cc, 'bin/vbcchc12'])
    target = vbcc_out / 'bin/vbcchc12'
    shutil.copy2(source / 'bin/vbcchc12', target)
    metadata = {
        'source_archive_sha256': ARCHIVE_SHA256,
        'original_source_sha256': SOURCE_SHA256,
        'patch_sha256': digest(patch),
        'patched_source_sha256': digest(source / 'type_expr.c'),
        'compiler_sha256': digest(target),
        'commands': commands,
        'description': 'Preview 2026-01-25 + one-past array-offset boundary fix',
    }
    (vbcc_out / 'COMPILER-PATCH.json').write_text(json.dumps(metadata, indent=2) + '\n')
    print('Installed source-built vbcc with one-past array-offset fix', flush=True)


def build_os9_runtime(vbcc_src: Path, vbcc_out: Path, bench_dir: Path, work: Path) -> None:
    rt_work = work / 'os9-runtime'
    if rt_work.exists():
        shutil.rmtree(rt_work)
    rt_work.mkdir(parents=True)
    source = vbcc_src / 'libsrc/6809-os9/rw.s'
    if digest(source) != RW_SHA256:
        raise SystemExit(f'vbcc OS-9 rw.s checksum mismatch: {source}')
    patch = bench_dir / 'tools/vbcc-os9-rw.patch'
    target = vbcc_out / 'targets/6809-os9'
    shutil.copyfile(source, rt_work / 'rw.s')
    subprocess.run(['patch', '--batch', '-p1', '-i', str(patch)], cwd=rt_work, check=True)
    output = target / 'lib/bench-rw.o'
    subprocess.run([str(vbcc_out / 'bin/vasm6809_std'), '-quiet', '-Fvobj',
                    '-I' + str(target / 'include'), str(rt_work / 'rw.s'), '-o', str(output)], check=True)
    metadata = {
        'source_archive_sha256': ZIP_SHA256,
        'source_sha256': digest(source),
        'patch_sha256': digest(patch),
        'object_sha256': digest(output),
    }
    (vbcc_out / 'OS9-RUNTIME.json').write_text(json.dumps(metadata, indent=2) + '\n')
    print('Installed vbcc OS-9 bench-rw.o runtime override', flush=True)


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument('--vbcc-src', type=Path, required=True)
    ap.add_argument('--vbcc-out', type=Path, required=True)
    ap.add_argument('--benchmarks', type=Path, required=True)
    ap.add_argument('--work', type=Path, required=True)
    args = ap.parse_args()
    build_compiler(args.vbcc_src.resolve(), args.vbcc_out.resolve(),
                   args.benchmarks.resolve(), args.work.resolve())
    build_os9_runtime(args.vbcc_src.resolve(), args.vbcc_out.resolve(),
                      args.benchmarks.resolve(), args.work.resolve())


if __name__ == '__main__':
    main()
