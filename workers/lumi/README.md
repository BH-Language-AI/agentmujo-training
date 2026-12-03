# LUMI worker — AMD MI250X trening (verificirano 2026-11-08)

Pristup: **samo preko internog skočnog čvora** (SSH alias `<JUMP_HOST>`,
korisnik i ključ su lokalni — **nisu u gitu**, `IdentitiesOnly=yes`).
Direktan pristup treba svjež cert (~10h) — skočni čvor ga ima gotovog
(wrapper skripta živi na skočnom čvoru, nije u gitu).

```bash
ssh <JUMP_HOST> "<WRAPPER> 'hostname'"  # login čvor
<WRAPPER> "squeue -u $LUMI_USER"         # queue (LUMI_USER = tvoj LUMI login)
<WRAPPER> "sinfo -p dev-g,small-g,standard-g"
```

Lokalni env (postavi na skočnom čvoru / LUMI, nikad u git):

```bash
export LUMI_USER=<tvoj-LUMI-login>
export LUMI_PROJECT=<tvoj-LUMI-projekt>          # za sbatch --account
export LUMI_SCRATCH=/scratch/$LUMI_PROJECT/agentmujo
```

Pravila: sa laptopa NIKAD direktno na LUMI; fajlovi idu stdin-forwardom
(`ssh <JUMP_HOST> "<WRAPPER> 'cat > $LUMI_SCRATCH/<f>'" < lokalni-fajl`) ili
tar-streamom; ključevi i certovi NIKAD u git.

## Stack (kontejner `lumi-multitorch-latest.sif`, ROCm 7.2)

- torch 2.11+rocm7.2 (cuda True), python 3.12; MI250X GCD 64GB.
- Kontejner ima transformers 5.10.1 / trl 1.16.0 — NE koriste se;
  pinovi se instaliraju `pip install --target=$PYLIBS` (compute čvor
  ima internet: HF 200, PyPI 200) + `PYTHONPATH`. bitsandbytes se
  preskače (bf16 trening, ROCm ga ne podržava).
- HF cache: `$LUMI_SCRATCH/hfcache` (modeli su
  javni — token ne treba).

## Tok posla

1. `amj job create --config workers/lumi/lumi_<x>.yaml --job-id <id>`
   (yaml koristi `${LUMI_SCRATCH}` placeholder — širi ga `job_run.py` iz enva)
2. tar-stream job dir + `workers/lumi/train.sbatch` na scratch.
3. `sbatch --account="$LUMI_PROJECT" train.sbatch <job-dir>` (dev-g test / small-g produkcija).
4. `squeue` + citanje `.out` fajla; artefakti ostaju na scratchu,
   manifesti se vracaju lokalno (`amj artifacts fetch` rucno).

Particije: `dev-g` (test, max 1 job, 3h, 8 idle u novembru),
`small-g`/`standard-g` (produkcija, MI250X čvorovi).
Projekt: `$LUMI_PROJECT`, user `$LUMI_USER`,
storage `/project/...` (trajno) i `/scratch/...` (poslovi).
EFP cert na skočnom čvoru vazi ~10h — planirati poslove unutar prozora.
VAZNO (spool zamka, vidjeno 2x 2026-11-17): Slurm spooluje skriptu u trenutku
submita — `git pull` UNUTAR joba dolazi prekasno. Zato uvijek prvo
`git pull` na scratch repou PA TEK ONDA `sbatch` (inace se vrti stara skripta).
