#!/usr/bin/env python3
"""Check conservation of the final arena across shrink, query, allocate and free."""
import os
from pathlib import Path
import subprocess
import sys
import tempfile

root = Path(__file__).resolve().parents[2]
binary = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else root/'kvikdos-soft'
with tempfile.TemporaryDirectory(prefix='kvikdos-arena-') as work:
    program = Path(work)/'BOUNDARY.COM'
    subprocess.run(['nasm', '-f', 'bin', Path(__file__).with_name('boundary.nasm'), '-o', program], check=True)
    for azzy in ('0', '1'):
        result = subprocess.run([binary, program], cwd=work,
            env=dict(os.environ, KVIKDOS_AZZY=azzy), capture_output=True, timeout=10)
        assert result.returncode == 0 and b'ARENA_BOUNDARY_PASS' in result.stdout, result
        print(f'PASS KVIKDOS_AZZY={azzy}')
