#! /bin/bash
#SBATCH --job-name=fitvar-units
#SBATCH --account=quc16_cr_default
#SBATCH --partition=standard
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=3G
#SBATCH --time=08:00:00
#SBATCH --output=output/slurm/units-%A-%a.out
#SBATCH --error=output/slurm/units-%A-%a.err
# submit from .sim/ (see README.md)
#   TIMING=1: array 1-3, one model each, replications 1 and 2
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
  OUT=output/units-timing
  TASK=${SLURM_ARRAY_TASK_ID}
  FROM=1
  TO=2
else
  OUT=output/units
  read -r TASK FROM TO < <(R block.R "${SLURM_ARRAY_TASK_ID}" units)
fi
mkdir -p "${OUT}" output/tmp
# temporary files on scratch: a node's /tmp folder disappeared in the middle
# of a task in a run of simStateSpace
TMPDIR=$(mktemp -d "${PWD}/output/tmp/XXXXXX")
export TMPDIR
trap 'rm -rf "${TMPDIR}"' EXIT
echo "taskid: ${TASK} repid: ${FROM}-${TO} commit: ${COMMIT}"
R sim-units.R "${TASK}" "${FROM}" "${TO}" "${OUT}" "${COMMIT}"
echo "done"
