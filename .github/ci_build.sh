#!/usr/bin/env bash
# One build in the Quartus container of .github/workflows/build.yml: SEED is a line of
# .github/build-seeds, NETOPT_STORE_DIR the folder of tools/netopt's proven steps.
set -e
q=$(find / -xdev -type f -name quartus_map -path '*/quartus/bin/*' 2>/dev/null | head -1)
[ -n "$q" ] || { echo "no quartus_map in the image"; exit 2; }
export PATH="$(dirname "$q"):$PATH" DEBIAN_FRONTEND=noninteractive
(apt-get update -qq && apt-get install -y -qq python3 python3-pil zstd yosys util-linux > /dev/null)   # PIL: package.py encodes the Pocket art; the rest: tools/netopt
head -2 /etc/os-release
python3 --version
quartus_map --version
nproc
# a seed entry may carry one core_top_ds parameter, SEED@NAME=VALUE: that parameter's default for this build
seed=${SEED%%@*}
if [ "$seed" != "$SEED" ]; then
  p=${SEED#*@}; n=${p%%=*}; v=${p#*=}
  grep -q "parameter integer $n = " rtl/pocket/core_top_ds.sv || { echo "no core_top_ds parameter $n"; exit 2; }
  sed -i "s/\\(parameter integer $n = \\)[^,]*,/\\1$v,/" rtl/pocket/core_top_ds.sv
  grep -n "parameter integer $n = " rtl/pocket/core_top_ds.sv | cut -c1-80
fi
rc=0; scripts/build_ds.sh build/ds "$seed" || rc=$?
[ "${DS_PREQUEUE:-0}" = 0 ] || exit $rc      # the netlist job: synthesis and tools/netopt only
# the async SRAM's pin delays on this fit (ds.sdc cuts those paths): what a read leaves the chip
(cd build/ds && quartus_sta -t ../../tools/fit/sram_io_sta.tcl > sram_io.log 2>&1) || true
exit $rc
