#! /bin/bash
#SBATCH --job-name=fitvar-sum
#SBATCH --account=quc16_cr_default
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=8G
#SBATCH --time=01:00:00
#SBATCH --output=output/slurm/sum-%j.out
#SBATCH --error=output/slurm/sum-%j.err
# submit from .sim/ after the array

set -Eeuo pipefail

cd "${SLURM_SUBMIT_DIR:-${PWD}}"
SIF=${SIF:-${HOME}/work/sif/docs.sif}
BINDS=(-B "${HOME}/work:$(readlink -f "${HOME}/work")" -B /scratch/ibp5092)
apptainer exec "${BINDS[@]}" "${SIF}" \
  Rscript sum-layer2.R "$(git -C ../.verify log -1 --format=%h)"
