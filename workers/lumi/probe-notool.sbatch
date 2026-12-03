#!/bin/bash
#SBATCH --job-name=amj-probe-nt
#SBATCH --account=<LUMI_PROJECT>  # submituj s: sbatch --account="$LUMI_PROJECT"
#SBATCH --partition=small-g
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=7
#SBATCH --gpus-per-task=1
#SBATCH --time=00:30:00
#SBATCH --output=amj-probent-%j.out
set -euo pipefail
: "${LUMI_SCRATCH:?postavi LUMI_SCRATCH=/scratch/<projekt>/agentmujo}"
ADAPTER="${1:?upotreba: sbatch probe-notool.sbatch <adapter-dir> <out.json>}"
OUT="${2:?upotreba: sbatch probe-notool.sbatch <adapter-dir> <out.json>}"
module purge
module load Local-LAIF lumi-aif-singularity-bindings
export SIF=/appl/local/laifs/containers/lumi-multitorch-latest.sif
export PYLIBS=$LUMI_SCRATCH/pylibs
export SINGULARITYENV_HF_HUB_CACHE=$LUMI_SCRATCH/hfcache
export SINGULARITYENV_PYTHONPATH="$PYLIBS:/repo/src"
export SINGULARITYENV_PROBE_THINKING="${PROBE_THINKING:-0}"
srun singularity exec -B $LUMI_SCRATCH/repo:/repo -B /scratch:/scratch "$SIF" python -u /repo/workers/lumi/probe_notool.py "$ADAPTER" "$OUT"
echo PROBE_NT_DONE
