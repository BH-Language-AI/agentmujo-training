#!/usr/bin/env python3
"""bs-lang-mt-enbs-v01: en<->bs MT dataset iz OPUS-100 + Tatoeba eval.

Izvor treninga: Helsinki-NLP/opus-100 (bs-en, 1M; mjesovite licence izvornih
OPUS korpusa — vidi dataset card). Eval: OPUS-100 bs-en test split (held-out,
ista distribucija; Tatoeba/Flores nedostupni — gated).

Format (kucni standard): {"messages": [{user},{assistant}]}.
"""
from __future__ import annotations

import json
import random
from pathlib import Path

from datasets import load_dataset

OUT = Path(__file__).resolve().parents[1] / "datasets" / "mt-enbs-v01"
TRAIN_N = "data/train.jsonl"
VAL_N = "data/val.jsonl"
EVAL_N = "data/eval_opus100test.jsonl"

P_BS_EN = "Prevedi sljedeći tekst s bosanskog na engleski:\n{src}"
P_EN_BS = "Prevedi sljedeći tekst s engleskog na bosanski:\n{src}"


def clean(bs: str, en: str) -> bool:
    bs, en = bs.strip(), en.strip()
    if not bs or not en or bs == en:
        return False
    if not (3 <= len(bs) <= 400 and 3 <= len(en) <= 400):
        return False
    r = len(bs) / max(1, len(en))
    return 0.3 <= r <= 3.0


def fmt(bs: str, en: str, rng: random.Random) -> dict:
    if rng.random() < 0.5:
        return {"messages": [
            {"role": "user", "content": P_BS_EN.format(src=bs)},
            {"role": "assistant", "content": en}]}
    return {"messages": [
        {"role": "user", "content": P_EN_BS.format(src=en)},
        {"role": "assistant", "content": bs}]}


def main() -> None:
    rng = random.Random(42)
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / "data").mkdir(parents=True, exist_ok=True)
    print("load opus-100 bs-en ...", flush=True)
    train = load_dataset("Helsinki-NLP/opus-100", "bs-en", split="train")
    val = load_dataset("Helsinki-NLP/opus-100", "bs-en", split="validation")
    seen, kept, dropped = set(), 0, 0
    with open(OUT / TRAIN_N, "w", encoding="utf-8") as f:
        for r in train:
            bs = r["translation"]["bs"].strip()
            en = r["translation"]["en"].strip()
            if not clean(bs, en):
                dropped += 1
                continue
            key = (bs, en)
            if key in seen:
                dropped += 1
                continue
            seen.add(key)
            f.write(json.dumps(fmt(bs, en, rng), ensure_ascii=False) + "\n")
            kept += 1
    print(f"train: kept={kept} dropped={dropped}", flush=True)
    with open(OUT / VAL_N, "w", encoding="utf-8") as f:
        for r in val:
            bs = r["translation"]["bs"].strip()
            en = r["translation"]["en"].strip()
            if clean(bs, en):
                f.write(json.dumps(fmt(bs, en, rng), ensure_ascii=False) + "\n")
    print("opus-100 bs-en test -> eval ...", flush=True)
    n_eval = 0
    test = load_dataset("Helsinki-NLP/opus-100", "bs-en", split="test")
    with open(OUT / EVAL_N, "w", encoding="utf-8") as f:
        for r in test:
            bs = r["translation"]["bs"].strip()
            en = r["translation"]["en"].strip()
            if clean(bs, en):
                f.write(json.dumps(fmt(bs, en, rng), ensure_ascii=False) + "\n")
                n_eval += 1
    print(f"eval: {n_eval}", flush=True)
    print("DONE", OUT)


if __name__ == "__main__":
    main()
