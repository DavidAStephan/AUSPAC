#!/usr/bin/env python3
"""check_data_dictionary.py -- CHECK DICT (row DB7.5, register §1.-769): data/DATA_DICTIONARY.md regenerates byte-identically from the
consolidated-data manifest, the consolidated files' date ranges and the dd model's readers (data/make_data_dictionary.py --check). Wrapper;
writes nothing."""
import os, subprocess, sys
here = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(os.path.dirname(here))
r = subprocess.run([sys.executable, os.path.join(root, 'data', 'make_data_dictionary.py'), '--check'], capture_output=True, text=True)
out = (r.stdout or r.stderr).strip().splitlines(); print(out[-1] if out else 'CHECK DICT: FAIL -- no output'); sys.exit(r.returncode)
