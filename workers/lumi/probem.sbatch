#!/bin/bash
#SBATCH --job-name=amj-probe-m
#SBATCH --account=<LUMI_PROJECT>  # submituj s: sbatch --account="$LUMI_PROJECT"
#SBATCH --partition=small-g
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=7
#SBATCH --gpus-per-task=1
#SBATCH --time=00:30:00
#SBATCH --output=amj-probem-%j.out
set -euo pipefail
: "${LUMI_SCRATCH:?postavi LUMI_SCRATCH=/scratch/<projekt>/agentmujo}"
module purge
module load Local-LAIF lumi-aif-singularity-bindings
export SIF=/appl/local/laifs/containers/lumi-multitorch-latest.sif
export PYLIBS=$LUMI_SCRATCH/pylibs
export SINGULARITYENV_HF_HUB_CACHE=$LUMI_SCRATCH/hfcache
export SINGULARITYENV_PYTHONPATH="$PYLIBS:/repo/src"
srun singularity exec -B $LUMI_SCRATCH/repo:/repo -B /scratch:/scratch "$SIF" python -u /repo/workers/lumi/probe_merged.py $LUMI_SCRATCH/merged-09e $LUMI_SCRATCH/probe-merged-09e.json
