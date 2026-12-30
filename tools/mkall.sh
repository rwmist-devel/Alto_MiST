#!/bin/bash
# Writes the projects and the PLLs of the four boards (boards/<board>/)
set -e
cd "$(dirname "$0")/.."
python3 tools/mkboards.py . alto alto_mist_top alto.sdc "16/17|148/85" "16/15|148/75"
# 74.22 and 148.44 MHz for the HDMI of the SiDi128
python3 tools/mkpll.py boards/sidi128/pll_hdmi.v pll_hdmi "Cyclone 10 LP" 20000 95/64 95/32
