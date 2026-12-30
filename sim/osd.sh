#!/bin/sh
# Test of the video timing and the OSD, in the VGA and the HDMI: ./osd.sh <build folder>
set -e
cd "$(dirname "$0")/.."
M=mist-modules
S=$M/scandoubler
mkdir -p "$1"
# Verilator would repeat this initial value in every clock
sed "s/reg \[15:0\] cnt = 0;/reg [15:0] cnt;/" $M/osd.v > "$1/osd.v"
verilator --cc --exe --build -j 8 -O3 -Wno-fatal -Wno-lint -Wno-MULTIDRIVEN --top-module osd_tb \
    -Mdir "$1/osd" -o "$1/osd_tb" sim/osd_tb.sv sim/scaledepth_stub.v rtl/alto_video.sv rtl/alto_osd.sv $M/mist_video.v \
    $(ls $S/*.v | grep -v scaledepth) \
    $(for m in RGBtoYPbPr cofi video_cleaner; do grep -lE "module +$m\b" $M/*.v $M/*.sv; done | sort -u | grep -v mist_video.v) "$1/osd.v" \
    "$PWD/sim/osd_tb.cpp"
verilator --cc --exe --build -j 8 -O3 -Wno-fatal -Wno-lint -Wno-MULTIDRIVEN --top-module hdmi_tb \
    -Mdir "$1/hdmi" -o "$1/hdmi_tb" sim/hdmi_tb.sv sim/scaledepth_stub.v rtl/alto_video.sv rtl/alto_osd.sv rtl/alto_hdmi.sv $M/mist_video.v \
    $(ls $S/*.v | grep -v scaledepth) \
    $(for m in RGBtoYPbPr cofi video_cleaner; do grep -lE "module +$m\b" $M/*.v $M/*.sv; done | sort -u | grep -v mist_video.v) "$1/osd.v" \
    "$PWD/sim/hdmi_tb.cpp"
for b in 0 1 2; do "$1/hdmi_tb" "$1/hdmi$b.ppm" $b; done
for m in 0 1 2 3; do for b in 0 1 2; do "$1/osd_tb" "$1/osd$m$b.ppm" $m $b & done; done
wait
