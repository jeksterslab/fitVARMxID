#! /bin/bash
#SBATCH --job-name=fitvar-check-se
#SBATCH --account=quc16_cr_default
#SBATCH --partition=standard
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=16
#SBATCH --mem=16G
#SBATCH --time=04:00:00
#SBATCH --output=output/slurm/check-se-%j.out
#SBATCH --error=output/slurm/check-se-%j.err
# submit from .sim/; arguments: [new cells] [old cells] [result]

set -Eeuo pipefail

cd "${SLURM_SUBMIT_DIR:-${PWD}}"
SIF=${SIF:-${HOME}/work/sif/docs.sif}
BINDS=(-B "${HOME}/work:$(readlink -f "${HOME}/work")" -B /scratch/ibp5092)
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 MKL_NUM_THREADS=1
STATUS=${HOME}/work/tmp/fitvarmxid-check-se.status
echo "running ${SLURM_JOB_ID:-local} $(date +%FT%T)" > "${STATUS}"
if apptainer exec "${BINDS[@]}" "${SIF}" Rscript check-se.R "$@"; then
  echo "done ${SLURM_JOB_ID:-local} $(date +%FT%T)" > "${STATUS}"
else
  echo "failed ${SLURM_JOB_ID:-local} $(date +%FT%T)" > "${STATUS}"
  exit 1
fi
