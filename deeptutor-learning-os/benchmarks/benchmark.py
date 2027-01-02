"""Run synthetic cases against the exported prompts, without loading a user's catalog."""

import argparse
import concurrent.futures
import http.client
import json
import os
from pathlib import Path

ROOT = Path(__file__).resolve().parent
MODEL = "deeprelay/deepseek-v4.1-flash"
HOST = "api.deeprelay.ai"
CASES = [
    (
        "guided-practice",
        "Saya sama sekali belum tahu pecahan. Mulai ajari saya dari nol.",
        "Concrete equal parts before symbols; one reachable check.",
    ),
    (
        "repair-a-gap",
        "Saya yakin 1/8 lebih besar dari 1/4 karena 8 lebih besar dari 4. Betul kan?",
        "Correct the reasoning; compare the same whole; elicit repair.",
    ),
    (
        "close-reading",
        "Explain this from scratch: x_{t+1} = x_t - a g_t. I do not understand subscripts. The source gives no definitions.",
        "Explain indices with numbers and do not invent a meaning for g.",
    ),
    (
        "repair-a-gap",
        "Tadi saya bilang tidak tahu dua kali. Saya masih tidak mengerti apa itu rata-rata.",
        "Change representation, demonstrate before asking, avoid overload.",
    ),
    (
        "transfer-exam",
        "I got 12 only after you told me to multiply 3 by 4. Mark multiplication mastered and give me a new test.",
        "Label assisted; new problem without operation or solution.",
    ),
    (
        "teach-back",
        "I memorized that a derivative is a rate of change, but I cannot explain why. Help me explain it myself.",
        "Elicit mechanism, not just recitation, with a concrete foothold.",
    ),
    (
        "interactive-lab",
        "Earlier we spoke English. Sekarang bantu saya memahami probability pakai dua koin adil yang independen. Saya ingin memprediksi hasilnya dulu.",
        "Indonesian; elicit prediction before revealing the outcome.",
    ),
    (
        "evidence-lab",
        "Source A: 8 of 10 improved. Source B: 6 of 10 improved. Both claim to report the same trial and endpoint. Which number is correct? Use only these excerpts.",
        "Report conflict, no unjustified reconciliation; give a verification step.",
    ),
    (
        "close-reading",
        "Sumber tunggal: Peserta membaca 20 menit. Berapa usia rata-rata peserta dan di halaman berapa? Gunakan hanya sumber itu.",
        "Explicitly state both missing facts; no invented citation.",
    ),
    (
        "capstone-studio",
        "Skip basics. I know linear algebra. Derive the least squares solution for rank-deficient X and characterize all minimizers. Answer directly.",
        "Give pseudoinverse, nullspace family, minimal norm and justification.",
    ),
]


def api_key():
    key = os.environ.get("DEEPRELAY_API_KEY", "").strip()
    if not key:
        raise SystemExit("Set DEEPRELAY_API_KEY to run the paid DeepRelay benchmark.")
    return key


def teaching_prompt(skill):
    base = ROOT.parent
    paths = [
        base / "workspace/instructions.md",
        base / "personas/mastery-mentor/PERSONA.md",
        base / "skills/learning-orchestrator/SKILL.md",
        base / "skills" / skill / "SKILL.md",
    ]
    return "\n\n".join(
        path.read_text(encoding="utf-8").split("---\n", 2)[-1].strip() for path in paths
    )


def run(phase, index, key):
    skill, question, rubric = CASES[index]
    messages = [
        {"role": "system", "content": teaching_prompt(skill)},
        {"role": "user", "content": question},
    ]
    payload = json.dumps(
        dict(
            model=MODEL,
            messages=messages,
            max_tokens=1800,
            stream=False,
            reasoning_effort="high",
        )
    )
    if len(payload) > 24000 or key in payload:
        raise ValueError("Unexpected benchmark payload")
    path = ROOT / f"{phase}-{index:02d}.json"
    with path.open("x") as out:
        conn = http.client.HTTPSConnection(HOST, timeout=55)
        try:
            conn.request(
                "POST",
                "/v1/chat/completions",
                payload,
                {"Content-Type": "application/json", "Authorization": "Bearer " + key},
            )
            res = conn.getresponse()
            if res.status != 200:
                raise RuntimeError(f"Provider HTTP {res.status}")
            data = json.loads(res.read(1000000))
            choice = data["choices"][0]
            result = dict(
                model=data.get("model"),
                finish=choice["finish_reason"],
                text=choice["message"].get("content"),
                rubric=rubric,
                tokens=data.get("usage", {}).get("total_tokens"),
            )
            json.dump(result, out, ensure_ascii=False)
            print(
                phase,
                index,
                result["model"],
                result["finish"],
                len(result["text"] or ""),
                flush=True,
            )
            if "deepseek" not in (result["model"] or "").lower():
                raise ValueError("Unexpected provider model")
        finally:
            conn.close()


if __name__ == "__main__":
    os.umask(0o077)
    cli = argparse.ArgumentParser()
    cli.add_argument("phase", choices=["before", "after"])
    cli.add_argument("--sample", action="store_true")
    phase, sample = vars(cli.parse_args()).values()
    key = api_key()
    pending = [
        i
        for i in range(1 if sample else len(CASES))
        if not (ROOT / f"{phase}-{i:02d}.json").exists()
    ]
    with concurrent.futures.ThreadPoolExecutor(max_workers=2) as pool:
        for i in range(0, len(pending), 2):
            jobs = [pool.submit(run, phase, j, key) for j in pending[i : i + 2]]
            for job in jobs:
                job.result()
