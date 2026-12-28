#! /bin/bash
#SBATCH --job-name=fitvar-sim
#SBATCH --account=quc16_cr_default
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=2G
#SBATCH --time=04:00:00
#SBATCH --output=output/slurm/sim-%A-%a.out
#SBATCH --error=output/slurm/sim-%A-%a.err
# submit from .sim/ (see README.md)
#   TIMING=1: array 1-14, one condition each, replications 1 and 2, with
#   the Kalman filter checks
#   LIB=<folder>: a library with fitVARMxID, used before .library

set -Eeuo pipefail

cd "${SLURM_SUBMIT_DIR:-${PWD}}"
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1
SIF=${SIF:-${HOME}/work/sif/docs.sif}
BINDS=(-B "${HOME}/work:$(readlink -f "${HOME}/work")" -B /scratch/ibp5092)
R() {
  apptainer exec "${BINDS[@]}" "${SIF}" Rscript "$@"
}
# the commit of the code; set COMMIT for code that is not sent yet
COMMIT=${COMMIT:-$(git -C ../.verify log -1 --format=%h)}

if [ "${TIMING:-0}" = "1" ]; then
  OUT=output/timing
  TASK=${SLURM_ARRAY_TASK_ID}
  FROM=1
  TO=2
else
  OUT=output/layer2
  read -r TASK FROM TO < <(R block.R "${SLURM_ARRAY_TASK_ID}")
fi
mkdir -p "${OUT}" output/tmp
# temporary files on scratch: a node's /tmp folder disappeared in the middle
# of a task in a run of simStateSpace
TMPDIR=$(mktemp -d "${PWD}/output/tmp/XXXXXX")
export TMPDIR
trap 'rm -rf "${TMPDIR}"' EXIT
echo "taskid: ${TASK} repid: ${FROM}-${TO} commit: ${COMMIT}"
R sim.R "${TASK}" "${FROM}" "${TO}" "${OUT}" "${COMMIT}"
if [ "${TIMING:-0}" = "1" ]; then
  mkdir -p output/timing-agreement
  R agree.R "${TASK}" "${FROM}" "${TO}" "${OUT}" output/timing-agreement
fi
echo "done"
