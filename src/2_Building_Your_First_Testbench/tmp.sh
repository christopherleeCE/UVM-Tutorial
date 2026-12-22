#!/usr/bin/env bash
set -euo pipefail
cd 2_Building_Your_First_Testbench

for name in transaction driver monitor coverage sequencer sequence agent scoreboard env test; do
    mv -n "reg_$name.sv" "reg_$name.svh"
done
