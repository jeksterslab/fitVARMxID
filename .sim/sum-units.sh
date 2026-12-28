#! /bin/bash
#SBATCH --job-name=fitvar-sum-units
#SBATCH --account=quc16_cr_default
#SBATCH --partition=standard
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=8G
#SBATCH --time=01:00:00
#SBATCH --output=output/slurm/sum-units-%j.out
#SBATCH --error=output/slurm/sum-units-%j.err
# submit from .sim/ after the array; arguments: [cells] [summary file]

set -Eeuo pipefail

cd "${SLURM_SUBMIT_DIR:-${PWD}}"
SIF=${SIF:-${HOME}/work/sif/docs.sif}
BINDS=(-B "${HOME}/work:$(readlink -f "${HOME}/work")" -B /scratch/ibp5092)
# the commit of the code; set COMMIT for code that is not sent yet
COMMIT=${COMMIT:-$(git -C ../.verify log -1 --format=%h)}
apptainer exec "${BINDS[@]}" "${SIF}" \
  Rscript sum-units.R "${COMMIT}" "$@"
