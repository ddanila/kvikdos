#!/usr/bin/env python3
"""The NLS identity map must survive BIOS-data-area cursor writes."""
from pathlib import Path
import subprocess
import sys
import tempfile

binary=Path(sys.argv[1]).resolve() if len(sys.argv)>1 else Path(__file__).resolve().parents[2]/'kvikdos-soft'
with tempfile.TemporaryDirectory(prefix='kvikdos-nls-') as directory:
    program=Path(directory)/'CHECK.COM'
    subprocess.run(['nasm','-f','bin',Path(__file__).with_name('check.nasm'),'-o',program],check=True)
    for args in ([],['--azzy']):
        result=subprocess.run([binary,*args,program],cwd=directory,capture_output=True,timeout=10)
        assert result.returncode==0 and b'NLS_COLLATION_PASS' in result.stdout,result
        print('PASS: NLS table independent of BIOS data',args)
