#!/bin/bash
#SBATCH --job-name=amj-evalmt
#SBATCH --account=project_465003647
#SBATCH --partition=dev-g
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=7
#SBATCH --gpus-per-task=1
#SBATCH --time=02:00:00
#SBATCH --output=amj-evalmt-%j.out
# MT eval adaptera: prevede eval_opus100test (1966) -> {src, ref, hyp} JSONL.
# Upotreba: sbatch eval_mt.sbatch <adapter-dir|BASE> <out.jsonl> [max_n]
set -euo pipefail
ADAPTER="${1:?upotreba: sbatch eval_mt.sbatch <adapter|BASE> <out> [max_n]}"
OUT="${2:?upotreba: sbatch eval_mt.sbatch <adapter|BASE> <out> [max_n]}"
MAXN="${3:-1000000000}"
module purge
module load Local-LAIF lumi-aif-singularity-bindings
export SIF=/appl/local/laifs/containers/lumi-multitorch-latest.sif
export PYLIBS=/scratch/project_465003647/agentmujo/pylibs
export SINGULARITYENV_HF_HUB_CACHE=/scratch/project_465003647/agentmujo/hfcache
export SINGULARITYENV_PYTHONPATH="$PYLIBS:/repo/src"
REPO=/scratch/project_465003647/agentmujo/repo
mkdir -p "$(dirname "$OUT")"
cd "$REPO" && git pull -q 2>/dev/null || true
srun --unbuffered singularity exec -B "$REPO:/repo" -B /scratch:/scratch "$SIF" \
  python -u /repo/workers/lumi/eval_mt.py "$ADAPTER" "$OUT" "$MAXN"
echo EVALMT_DONE
