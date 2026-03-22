from __future__ import annotations

import csv
import re
import statistics
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
LOG_DIR = ROOT / "logs"
RESULTS_DIR = ROOT / "results"

LOCAL_RE = re.compile(r"local_smoke_5070(?:_[a-z0-9]+)*\.txt$")
PHASE_RE = re.compile(r"phase_a_5070_([a-z0-9]+)_r(\d+)\.txt$")
STEP_VAL_RE = re.compile(r"step:(\d+)/(\d+) val_loss:([0-9.]+) val_bpb:([0-9.]+) train_time:([0-9]+)ms step_avg:([0-9.]+)ms")
SIZE_RE = re.compile(r"Total submission size int8\+zlib: ([0-9]+) bytes")
PEAK_RE = re.compile(r"peak memory allocated: ([0-9]+) MiB reserved: ([0-9]+) MiB")
PARAM_RE = re.compile(r"model_params:([0-9]+)")
UNIQUE_RE = re.compile(r"unique_layers:([0-9/]+)")
SPECTRAL_RE = re.compile(r"spectral_mixer:(\w+)(?: impl:([a-z0-9_]+))? modes:([0-9]+) groups:([0-9]+) softshrink:([0-9.]+)")
ROUNDTRIP_RE = re.compile(r"final_int8_zlib_roundtrip_exact val_loss:([0-9.]+) val_bpb:([0-9.]+)")
FINAL_EVAL_MODE_RE = re.compile(r"final_eval_mode:([a-z_]+)(?: stride:([0-9]+) batch_seqs:([0-9]+))?")


def parse_common(path: Path) -> dict[str, str]:
    text = path.read_text(encoding="utf-8", errors="replace").splitlines()
    row: dict[str, str] = {
        "run_id": path.stem,
        "status": "incomplete",
        "model_params": "",
        "unique_layers": "",
        "spectral_mixer": "",
        "spectral_impl": "",
        "spectral_modes": "",
        "spectral_groups": "",
        "spectral_softshrink": "",
        "final_val_loss": "",
        "final_val_bpb": "",
        "roundtrip_val_loss": "",
        "roundtrip_val_bpb": "",
        "final_eval_mode": "",
        "eval_stride": "",
        "eval_batch_seqs": "",
        "train_time_ms": "",
        "step_avg_ms": "",
        "peak_mem_mib": "",
        "reserved_mem_mib": "",
        "submission_int8_zlib_bytes": "",
        "log_path": str(path),
    }
    for line in text:
        if m := PARAM_RE.search(line):
            row["model_params"] = m.group(1)
        if m := UNIQUE_RE.search(line):
            row["unique_layers"] = m.group(1)
        if m := SPECTRAL_RE.search(line):
            row["spectral_mixer"] = m.group(1)
            row["spectral_impl"] = m.group(2) or ("complex" if row["spectral_mixer"] == "True" else "")
            row["spectral_modes"] = m.group(3)
            row["spectral_groups"] = m.group(4)
            row["spectral_softshrink"] = m.group(5)
        if m := STEP_VAL_RE.search(line):
            row["final_val_loss"] = m.group(3)
            row["final_val_bpb"] = m.group(4)
            row["train_time_ms"] = m.group(5)
            row["step_avg_ms"] = m.group(6)
        if m := ROUNDTRIP_RE.search(line):
            row["roundtrip_val_loss"] = m.group(1)
            row["roundtrip_val_bpb"] = m.group(2)
        if m := PEAK_RE.search(line):
            row["peak_mem_mib"] = m.group(1)
            row["reserved_mem_mib"] = m.group(2)
        if m := SIZE_RE.search(line):
            row["submission_int8_zlib_bytes"] = m.group(1)
        if m := FINAL_EVAL_MODE_RE.search(line):
            row["final_eval_mode"] = m.group(1)
            row["eval_stride"] = m.group(2) or ""
            row["eval_batch_seqs"] = m.group(3) or ""
    if row["roundtrip_val_bpb"] and row["submission_int8_zlib_bytes"]:
        row["status"] = "complete"
    return row


def write_csv(path: Path, rows: list[dict[str, str]], fieldnames: list[str]) -> None:
    with path.open("w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=fieldnames)
        writer.writeheader()
        writer.writerows(rows)


def write_md(path: Path, title: str, rows: list[dict[str, str]], headers: list[str], preface: str = "") -> None:
    lines = [f"# {title}", ""]
    if preface:
        lines.extend([preface, ""])
    lines.append("| " + " | ".join(headers) + " |")
    lines.append("| " + " | ".join(["---"] * len(headers)) + " |")
    for row in rows:
        lines.append("| " + " | ".join(row.get(h, "") for h in headers) + " |")
    lines.append("")
    path.write_text("\n".join(lines), encoding="utf-8")


def collect_local_smokes() -> None:
    rows = [parse_common(path) for path in sorted(LOG_DIR.glob("local_smoke_5070*.txt")) if LOCAL_RE.match(path.name)]
    if not rows:
        return
    baseline = next((row for row in rows if row["run_id"] == "local_smoke_5070"), None)
    baseline_bpb = float(baseline["roundtrip_val_bpb"]) if baseline and baseline["roundtrip_val_bpb"] else None
    baseline_bytes = float(baseline["submission_int8_zlib_bytes"]) if baseline and baseline["submission_int8_zlib_bytes"] else None
    for row in rows:
        row["delta_roundtrip_bpb_vs_baseline"] = ""
        row["submission_bytes_ratio_vs_baseline"] = ""
        if baseline_bpb is not None and row["roundtrip_val_bpb"]:
            row["delta_roundtrip_bpb_vs_baseline"] = f"{float(row['roundtrip_val_bpb']) - baseline_bpb:+.4f}"
        if baseline_bytes is not None and row["submission_int8_zlib_bytes"]:
            row["submission_bytes_ratio_vs_baseline"] = f"{100.0 * float(row['submission_int8_zlib_bytes']) / baseline_bytes:.1f}%"
    fieldnames = [
        "run_id", "log_path", "status", "model_params", "unique_layers", "spectral_mixer",
        "spectral_impl", "spectral_modes", "spectral_groups", "spectral_softshrink",
        "final_val_loss", "final_val_bpb", "roundtrip_val_loss", "roundtrip_val_bpb",
        "delta_roundtrip_bpb_vs_baseline", "final_eval_mode", "eval_stride", "eval_batch_seqs",
        "train_time_ms", "step_avg_ms", "peak_mem_mib", "reserved_mem_mib",
        "submission_int8_zlib_bytes", "submission_bytes_ratio_vs_baseline",
    ]
    write_csv(RESULTS_DIR / "official_local_smoke_matrix.csv", rows, fieldnames)
    write_md(
        RESULTS_DIR / "official_local_smoke_matrix.md",
        "Official Local Smoke Matrix",
        rows,
        [
            "run_id", "model_params", "status", "unique_layers", "spectral_mixer",
            "spectral_impl", "spectral_modes", "roundtrip_val_bpb",
            "delta_roundtrip_bpb_vs_baseline", "final_val_bpb",
            "submission_int8_zlib_bytes", "step_avg_ms",
        ],
    )


def collect_phase_a() -> None:
    rows: list[dict[str, str]] = []
    for path in sorted(LOG_DIR.glob("phase_a_5070_*.txt")):
        m = PHASE_RE.match(path.name)
        if not m:
            continue
        row = parse_common(path)
        row["variant"] = m.group(1)
        row["repetition"] = m.group(2)
        rows.append(row)
    if not rows:
        return
    grouped: dict[str, list[dict[str, str]]] = {}
    for row in rows:
        grouped.setdefault(row["variant"], []).append(row)
    summary_rows: list[dict[str, str]] = []
    for variant, group in sorted(grouped.items()):
        complete = [row for row in group if row["status"] == "complete"]
        summary = {
            "variant": variant,
            "runs_total": str(len(group)),
            "runs_complete": str(len(complete)),
            "model_params": complete[0]["model_params"] if complete else group[0]["model_params"],
            "unique_layers": complete[0]["unique_layers"] if complete else group[0]["unique_layers"],
            "spectral_mixer": complete[0]["spectral_mixer"] if complete else group[0]["spectral_mixer"],
            "spectral_impl": complete[0]["spectral_impl"] if complete else group[0]["spectral_impl"],
            "mean_roundtrip_val_bpb": "",
            "min_roundtrip_val_bpb": "",
            "max_roundtrip_val_bpb": "",
            "mean_step_val_bpb": "",
            "mean_step_avg_ms": "",
            "mean_submission_bytes": "",
        }
        if complete:
            roundtrip_bpbs = [float(row["roundtrip_val_bpb"]) for row in complete if row["roundtrip_val_bpb"]]
            step_bpbs = [float(row["final_val_bpb"]) for row in complete if row["final_val_bpb"]]
            steps = [float(row["step_avg_ms"]) for row in complete if row["step_avg_ms"]]
            bytes_ = [float(row["submission_int8_zlib_bytes"]) for row in complete if row["submission_int8_zlib_bytes"]]
            if roundtrip_bpbs:
                summary["mean_roundtrip_val_bpb"] = f"{statistics.mean(roundtrip_bpbs):.4f}"
                summary["min_roundtrip_val_bpb"] = f"{min(roundtrip_bpbs):.4f}"
                summary["max_roundtrip_val_bpb"] = f"{max(roundtrip_bpbs):.4f}"
            if step_bpbs:
                summary["mean_step_val_bpb"] = f"{statistics.mean(step_bpbs):.4f}"
            if steps:
                summary["mean_step_avg_ms"] = f"{statistics.mean(steps):.2f}"
            if bytes_:
                summary["mean_submission_bytes"] = f"{statistics.mean(bytes_):.0f}"
        summary_rows.append(summary)
    fieldnames = [
        "variant", "runs_total", "runs_complete", "model_params", "unique_layers",
        "spectral_mixer", "spectral_impl", "mean_roundtrip_val_bpb",
        "min_roundtrip_val_bpb", "max_roundtrip_val_bpb", "mean_step_val_bpb",
        "mean_step_avg_ms", "mean_submission_bytes",
    ]
    write_csv(RESULTS_DIR / "phase_a_official_summary.csv", summary_rows, fieldnames)
    write_md(
        RESULTS_DIR / "phase_a_official_summary.md",
        "Phase A Official Summary",
        summary_rows,
        fieldnames,
        "Only `complete` runs are included in the averages.",
    )


def main() -> None:
    RESULTS_DIR.mkdir(parents=True, exist_ok=True)
    LOG_DIR.mkdir(parents=True, exist_ok=True)
    collect_local_smokes()
    collect_phase_a()
    print(RESULTS_DIR)


if __name__ == "__main__":
    main()
