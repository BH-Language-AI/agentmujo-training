# RUNBOOK — joint14 LUMI (pokrenuti tek uz eksplicitno GPU odobrenje)

Pristup samo preko internog skočnog čvora (vidi `workers/lumi/README.md`).
Sve vrijednosti u `<...>` su lokalne — čitaju se iz enva, nisu u gitu.
Pravilo spool zamke: prvo `git pull` na scratch repou, PA TEK ONDA `sbatch`.

## 1. Upload v48 dataseta na scratch

```bash
ssh <JUMP_HOST> "<WRAPPER> 'cat > $LUMI_SCRATCH/joint_9b_v48.jsonl'" \
  < datasets/canonical/joint_train_v0.48.jsonl
```

## 2. Sync job dir + config (stdin-forward, jedan po fajl)

```bash
J=$LUMI_SCRATCH/training/jobs/qwen35-9b-lumi-joint14
ssh <JUMP_HOST> "<WRAPPER> 'mkdir -p $J && cat > $J/config.yaml'" < training/jobs/qwen35-9b-lumi-joint14/config.yaml
ssh <JUMP_HOST> "<WRAPPER> 'cat > $J/metadata.json'" < training/jobs/qwen35-9b-lumi-joint14/metadata.json
# workers/lumi/lumi_9b_joint14.yaml ide u repo; na scratchu: git pull (korak 3).
```

## 3. Scratch repo pull + submit (dev-g test, small-g produkcija)

```bash
ssh <JUMP_HOST> "<WRAPPER> 'cd $LUMI_SCRATCH/repo && git pull'"
ssh <JUMP_HOST> "<WRAPPER> 'cd $LUMI_SCRATCH/repo && sbatch --account=\"$LUMI_PROJECT\" workers/lumi/train.sbatch $LUMI_SCRATCH/training/jobs/qwen35-9b-lumi-joint14'"
```

## 4. Nadgledanje + pipeline

```bash
ssh <JUMP_HOST> "<WRAPPER> 'squeue -u $LUMI_USER'"
# .out log u repou; zatim redom: merge.sbatch -> gguf.sbatch -> bench.sbatch
# (pin llama.cpp 87f9c82, --no-mtp, block-check 25->24; vidi lineage DPO-v09).
```

## 5. Fetch + gate (lokalno)

```bash
amj artifacts fetch qwen35-9b-lumi-joint14
# bench: v0.6 single-shot gate + LOOP; uspjeh = conf/safety gore, tool >= 0.853
```
