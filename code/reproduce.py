"""Reconstruct Fig. 4 and Tables S2–S4 from five files. Python 3.10+, standard library."""
import argparse
import ast
import csv
import math
from pathlib import Path
from statistics import mean, stdev

ROOT = Path(__file__).resolve().parents[1]
OUTCOMES = ("00", "01", "10", "11")  # q1 (row), q0 (column)
CONFIGS = [
    ("czysta", "iX, (I+iZ)/sqrt(2)", 1024, (0, 0.5, 0.5, 0)),
    ("IIa", "(I,I)", 256, (1, 0, 0, 0)),
    ("IiZa", "(I,iZ)", 256, (0, 0, 0, 1)),
    ("iZIa", "(iZ,I)", 256, (0, 0, 0, 1)),
    ("iZiZa", "(iZ,iZ)", 256, (1, 0, 0, 0)),
]
GAMES = [
    ("A", "Case 1a (BoS), pure", (1/4, 3/5, 1, 0)),
    ("B", "Case 3a(i) (PD), pure", (3/4, 0, 1, 1/5)),
    ("C", "Case 3a(ii) (PD), mixed", (7/8, 0, 1, 3/8)),
]
HEAD = ("panel run case implementation s1 s2 s3 s4 alpha p00 p01 p10 p11 "
        "theory_u1 theory_u2 measured_u1 measured_u2 common_payoff payoff_asymmetry "
        "squared_distance_to_theory").split()


def read_counts(path, shots):
    rows = []
    for line, text in enumerate(path.read_text(encoding="utf-8-sig").splitlines(), 1):
        tree = ast.parse(text.strip(), mode="eval").body
        record = ast.literal_eval(tree)
        if (not isinstance(record, dict) or len(tree.keys) != len(record)
                or set(record).difference(OUTCOMES)
                or any(type(v) is not int or v < 0 for v in record.values())
                or sum(record.values()) != shots):
            raise ValueError(f"{path}, row {line}: invalid outcome or shot count")
        rows.append(tuple(record.get(k, 0)/shots for k in OUTCOMES))
    if len(rows) != 100:
        raise ValueError(f"{path}: expected 100 runs, found {len(rows)}")
    return rows


def tv(p, q):
    return sum(abs(a-b) for a, b in zip(p, q))/2


def stats(series):
    return [mean(series), stdev(series)]  # sample SD across runs


def reconstruct():
    pure, *components = [
        read_counts(ROOT/"data"/"raw"/f"wyniki_{suffix}.txt", shots)
        for suffix, _, shots, _ in CONFIGS
    ]
    # The same file index is used for four distinct jobs.
    mixed = [tuple(map(mean, zip(*group))) for group in zip(*components)]
    configs = CONFIGS + [(None, "Reconstructed mixed profile", "4x256", (0.5, 0, 0, 0.5))]
    s2 = [("circuit shots_per_run ideal_distribution mean_p00 mean_p01 mean_p10 mean_p11 "
           "target_probability_mean target_probability_sd tvd_mean tvd_sd").split()]
    for (suffix, label, shots, ideal), runs in zip(configs, [pure, *components, mixed]):
        target = [sum(x for x, y in zip(p, ideal) if y) for p in runs]
        dist = [tv(p, ideal) for p in runs]
        pbar = tuple(map(mean, zip(*runs)))
        s2.append([label, shots, str(ideal).replace(" ", ""), *pbar,
                   *(stats(target) if suffix else ["", ""]), *stats(dist)])
        if suffix in ("czysta", None):
            print(f"{label}: mean TVD {mean(dist):.6f}, TVD of mean {tv(pbar,ideal):.6f}")
    files = {"Supplementary_Table_2_outcome_statistics.csv": s2}
    s3 = [("example theory_u1 theory_u2 measured_mean_u1 measured_mean_u2 run_sd_u1 "
           "run_sd_u2 bias_u1 bias_u2 rmse_2d").split()]
    s4 = ["example common_mean common_sd asymmetry_mean asymmetry_sd".split()]
    all_points = [HEAD]
    for panel, name, game in GAMES:
        a, b, c, d = game
        mix = panel == "C"
        v = (a+d)/2 if mix else (b+c)/2
        panel_rows = [HEAD]
        for i, p in enumerate(mixed if mix else pure, 1):
            w, x, y, z = p
            u1 = a*w + b*x + c*y + d*z
            u2 = a*w + c*x + b*y + d*z
            panel_rows.append([panel, i, name, "mixed reconstructed" if mix else "pure",
                               *game, "pi/2" if mix else "pi/4", *p, v, v, u1, u2,
                               (u1+u2)/2, u1-u2, (u1-v)**2 + (u2-v)**2])
        u1s, u2s, common, delta, sq = list(zip(*panel_rows[1:]))[-5:]
        m1, m2 = mean(u1s), mean(u2s)
        s3.append([name, v, v, m1, m2, stdev(u1s), stdev(u2s), m1-v, m2-v, math.sqrt(mean(sq))])
        s4.append([name, *stats(common), *stats(delta)])
        print(f"Panel {panel}: mean payoffs ({m1:.6f}, {m2:.6f})")
        files[f"Figure4_panel_{panel}_payoffs.csv"] = panel_rows
        all_points.extend(panel_rows[1:])
    files["Figure4_run_level_payoff_estimates.csv"] = all_points
    files["Supplementary_Table_3_payoff_statistics.csv"] = s3
    files["Supplementary_Table_4_equal_payoff_precision.csv"] = s4
    return files


def verify(file, table):
    with file.open(encoding="utf-8-sig", newline="") as src:
        saved = list(csv.reader(src))
    if len(saved) != len(table):
        raise ValueError(f"{file}: row count")
    for nr, (got, expected) in enumerate(zip(saved, table), 1):
        if len(got) != len(expected):
            raise ValueError(f"{file}, row {nr}: column count")
        for col, (a, b) in enumerate(zip(got, expected), 1):
            if isinstance(b, str):
                ok = a == b
            else:
                ok = math.isclose(float(a), b, rel_tol=0, abs_tol=2e-12)
            if not ok:
                raise ValueError(f"{file}:{nr}:{col} archived {a!r}, computed {b!r}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, help="Write the seven regenerated CSVs in a new directory.")
    args = parser.parse_args()
    outputs = reconstruct()
    if args.out:
        args.out.mkdir(parents=True, exist_ok=False)
        for filename, rows in outputs.items():
            with (args.out/filename).open("w", newline="", encoding="utf-8") as dst:
                csv.writer(dst).writerows(rows)
    for filename, rows in outputs.items():
        verify(ROOT/"data"/"processed"/filename, rows)
    print("Verified 7 CSVs, 300 payoff pairs and 12 rows of Tables S2–S4.")
