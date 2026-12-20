#! /bin/bash
#SBATCH --job-name=fitvar-agree
#SBATCH --account=quc16_cr_default
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=2G
#SBATCH --time=04:00:00
#SBATCH --output=output/slurm/agree-%A-%a.out
#SBATCH --error=output/slurm/agree-%A-%a.err
# the Kalman filter checks; submit from .sim/ after the array of sim.sh
#   CONDITION=13: array 1-50, every replication of that condition

set -Eeuo pipefail

cd "${SLURM_SUBMIT_DIR:-${PWD}}"
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1
SIF=${SIF:-${HOME}/work/sif/docs.sif}
BINDS=(-B "${HOME}/work:$(readlink -f "${HOME}/work")" -B /scratch/ibp5092)
R() {
  apptainer exec "${BINDS[@]}" "${SIF}" Rscript "$@"
}
if [ -n "${CONDITION:-}" ]; then
  TASK=${CONDITION}
  TO=$((SLURM_ARRAY_TASK_ID * 10))
  FROM=$((TO - 9))
else
  read -r TASK FROM TO < <(R block.R "${SLURM_ARRAY_TASK_ID}" agreement)
fi
mkdir -p output/agreement
echo "taskid: ${TASK} repid: ${FROM}-${TO}"
R agree.R "${TASK}" "${FROM}" "${TO}" output/layer2 output/agreement
echo "done"
