#!/bin/bash
#SBATCH --job-name=amj-merge
#SBATCH --account=<LUMI_PROJECT>  # submituj s: sbatch --account="$LUMI_PROJECT"
#SBATCH --partition=small
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=16
#SBATCH --mem=64G
#SBATCH --time=04:00:00
#SBATCH --output=amj-merge-%j.out
# LUMI merge: baza (pinovana revizija, HF cache) + LoRA adapter -> pune tezine.
# Upotreba: sbatch merge.sbatch <adapter-dir> <revision> <out-dir> [baza]
#   baza izostavljena -> Qwen/Qwen3.5-9B (SFT adapteri, ukljucujuci NASTAVKE:
#   continued-LoRA vec sadrzi cijelu lozu (dpo03>joint08>joint09...), merge
#   uvijek na CISTU bazu. Merge nastavka na merged-bazu DUPLO broji staru
#   lozu -> brbljanje/hallucinirani alati (vidjeno joint10/joint11, 2026-11-19).
#   baza zadana (npr. merged-joint07) -> SAMO DPO adapteri trenirani nad
#   merge_and_unload modelom (vidi job_run.py:409); DPO LoRA je svjeza delta.
#   force=1 (5. arg) preskace lineage slug provjeru — samo uz dokaz:
#   DPO delta nad merge_and_unload fuzijom (adapter_config nosi pred-fuzijsko
#   ime baze pa slug ne moze proci; dokazano ista fuzija: cista baza + isti adapter).
set -euo pipefail
: "${LUMI_SCRATCH:?postavi LUMI_SCRATCH=/scratch/<projekt>/agentmujo}"
ADAPTER="${1:?upotreba: sbatch merge.sbatch <adapter-dir> <revision> <out-dir> [baza] [force]}"
REVISION="${2:-}"
OUTDIR="${3:?upotreba: sbatch merge.sbatch <adapter-dir> <revision> <out-dir> [baza] [force]}"
BASE="${4:-Qwen/Qwen3.5-9B}"
FORCE="${5:-}"
module purge
module load Local-LAIF lumi-aif-singularity-bindings
export SIF=/appl/local/laifs/containers/lumi-multitorch-latest.sif
export PYLIBS=$LUMI_SCRATCH/pylibs
export REPO=$LUMI_SCRATCH/repo
export HF_HUB_CACHE=$LUMI_SCRATCH/hfcache
export SINGULARITYENV_HF_HUB_CACHE="$HF_HUB_CACHE"
export SINGULARITYENV_PYTHONPATH="$PYLIBS:/repo/src"
cd "$REPO"
git pull -q 2>/dev/null || echo "WARN: git pull nije uspio"
srun --unbuffered singularity exec -B "$REPO:/repo" -B /scratch:/scratch "$SIF" \
  env PYTHONPATH="$PYLIBS" python -u /repo/quantization/merge_adapter.py \
    --base "$BASE" ${REVISION:+--revision "$REVISION"} \
    --adapter "$ADAPTER" --out "$OUTDIR" ${FORCE:+--force}
echo MERGE_DONE
