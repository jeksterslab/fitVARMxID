#! /bin/bash
# progress of the run, and the cells to check; run from .sim/
set -euo pipefail

cd "$(dirname "$0")"
mkdir -p output/layer2 output/units
for name in dt ct ct-irregular dt-error ct-error dt-short ct-long \
  dt-error-long dt-ols dt-missing ct-short dt-persistent dt-error-full \
  dt-panel; do
  done_n=$(find output/layer2 -name "${name}-[0-9]*.Rds" 2>/dev/null | wc -l)
  run_n=$(find output/layer2 -name "${name}-[0-9]*.Rds.running" 2>/dev/null | wc -l)
  printf '%-14s done %4d / 500, running or died %d\n' "${name}" "${done_n}" "${run_n}"
done
agree_n=$(find output/agreement -name '*.Rds' 2>/dev/null | wc -l)
echo "Kalman filter checks: ${agree_n} (50 for each condition)"
for name in dt-units dt-error-units ct-units; do
  done_n=$(find output/units -name "${name}-[0-9]*.Rds" 2>/dev/null | wc -l)
  run_n=$(find output/units -name "${name}-[0-9]*.Rds.running" 2>/dev/null | wc -l)
  printf '%-14s done %4d / 200, running or died %d\n' "${name}" "${done_n}" "${run_n}"
done
squeue -u "${USER}" -h -n fitvar-sim,fitvar-agree,fitvar-units -o '%T' | sort | uniq -c || true
grep -h -A1 '^check taskid' output/slurm/sim-*.out output/slurm/agree-*.out output/slurm/units-*.out 2>/dev/null | head -20 || true
