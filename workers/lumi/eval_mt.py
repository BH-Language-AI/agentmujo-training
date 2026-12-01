#!/usr/bin/env python3
"""MT eval: prevede eval JSONL (messages[]) bazom+LoRA adapterom -> {src, ref, hyp}.

Upotreba (LUMI): sbatch eval_mt.sbatch <adapter-dir|BASE> <out.jsonl> [max_n]
Ulazni redovi: {"messages": [user, assistant]}; prompt = sve osim zadnje poruke.
"""
from __future__ import annotations

import json
import sys
from pathlib import Path


def load_model(base: str, adapter: str | None):
    import torch
    from transformers import AutoModelForCausalLM, AutoTokenizer
    try:
        model = AutoModelForCausalLM.from_pretrained(
            base, torch_dtype=torch.bfloat16, device_map="auto",
            trust_remote_code=True)
    except (ValueError, OSError):
        from transformers import AutoModelForImageTextToText
        model = AutoModelForImageTextToText.from_pretrained(
            base, torch_dtype=torch.bfloat16, device_map="auto",
            trust_remote_code=True)
    if adapter:
        from peft import PeftModel
        model = PeftModel.from_pretrained(model, adapter)
    model.eval()
    tok = AutoTokenizer.from_pretrained(base, trust_remote_code=True)
    if tok.pad_token is None:
        tok.pad_token = tok.eos_token
    tok.padding_side = "left"
    return model, tok


def main() -> None:
    adapter = sys.argv[1]
    out_path = Path(sys.argv[2])
    max_n = int(sys.argv[3]) if len(sys.argv) > 3 else 10**9
    base = "Qwen/Qwen3.5-9B"
    model, tok = load_model(base, None if adapter == "BASE" else adapter)

    from huggingface_hub import hf_hub_download
    eval_file = hf_hub_download("BH-Language-AI/bs-lang-mt-enbs-v01",
                                "data/eval_opus100test.jsonl", repo_type="dataset")
    rows = [json.loads(l) for l in open(eval_file, encoding="utf-8")][:max_n]
    prompts, srcs, refs = [], [], []
    for r in rows:
        msgs = r["messages"]
        try:
            p = tok.apply_chat_template(
                msgs[:-1], tokenize=False, add_generation_prompt=True,
                enable_thinking=False)
        except Exception:
            p = tok.apply_chat_template(
                msgs[:-1], tokenize=False,
                add_generation_prompt=True) + "<think>\n\n</think>\n\n"
        prompts.append(p)
        refs.append(msgs[-1]["content"])
        srcs.append(msgs[-2]["content"].split("\n", 1)[-1])
    import torch
    hyps: list[str] = []
    B = 16
    for i in range(0, len(prompts), B):
        enc = tok(prompts[i:i + B], return_tensors="pt",
                  padding=True, truncation=True, max_length=512).to(model.device)
        with torch.no_grad():
            out = model.generate(**enc, max_new_tokens=128,
                                 do_sample=False, pad_token_id=tok.eos_token_id)
        for j in range(len(out)):
            gen = out[j][enc["input_ids"].shape[1]:]
            hyps.append(tok.decode(gen, skip_special_tokens=True).strip())
        print(f"eval {min(i + B, len(prompts))}/{len(prompts)}", flush=True)
    with open(out_path, "w", encoding="utf-8") as f:
        for s, r, h in zip(srcs, refs, hyps):
            f.write(json.dumps({"src": s, "ref": r, "hyp": h},
                               ensure_ascii=False) + "\n")
    print(f"DONE {len(hyps)} -> {out_path}")


if __name__ == "__main__":
    main()
