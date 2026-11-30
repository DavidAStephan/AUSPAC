#!/usr/bin/env python3
"""Batch MD candidate for Tier D: F11 (pe_ibhat driver) + F15 (pe_l_hat driver). Usage: python3 MD_combo.py <joint .mod>"""
import sys, subprocess, os
d = os.path.dirname(os.path.abspath(__file__))
for s in ('F11.py', 'F15_pe_l_hat_driver.py'): subprocess.run([sys.executable, os.path.join(d, s), sys.argv[1]], check=True)
