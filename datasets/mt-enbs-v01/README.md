---
language:
- bs
- en
license: other
task_categories:
- translation
---

# bs-lang-mt-enbs-v01

Bosanski↔engleski mašinski prijevod — SFT format (`messages[]`, kućni standard).
Za treniranje BH-Translate 9B modela (`Qwen/Qwen3.5-9B`, Apache-2.0).

| split | redova | izvor |
|---|---|---|
| train | 894.976 | OPUS-100 `bs-en` train, očišćeno (dedupe, 3–400 znaka, omjer 0.3–3.0) |
| val | 1.960 | OPUS-100 `bs-en` validation, isti format (overfitting kontrola) |
| eval_opus100test | 1.966 | OPUS-100 `bs-en` test, held-out (finalni eval) |

Smjerovi 50/50: `Prevedi ... s bosanskog na engleski` / `... s engleskog na bosanski`.

## Licence — pročitati

- **OPUS-100** (Helsinki-NLP): agregat izvornih OPUS korpusa (OpenSubtitles,
  Tatoeba, GNOME/KDE, itd.) — **mješovite licence** po korpusu, uglavnom
  slobodne za istraživanje (Tatoeba CC-BY; podnaslovi i lokalizacije uz
  navođenje izvora). Nije za komercijalno prepakivanje bez provjere.
- Trenirani **model** se objavljuje pod Apache-2.0 (baza Qwen3.5-9B je Apache-2.0).

## Ograničenja

- Dominiraju kratki titlovski segmenti (OpenSubtitles stil) — dugi i stručni
  tekstovi su podzastupljeni (faza 2: HPLT/terminologija).
- Eval je in-distribucijski; vanjski eval (Tatoeba/Flores) blokiran — oba
  gated na Hubu, OPUS direktni downloadi ugašeni (Next.js migracija, 12/2026).
