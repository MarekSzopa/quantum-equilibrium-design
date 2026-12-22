# Quantum extensions for equilibrium design in symmetric two-player games

**Code and data for the revised manuscript, v1.1.0**

Marek Szopa, Remigiusz Smoliński, Piotr Frąckiewicz and Katarzyna Rycerz

## Reproduce the reported measurements

Extract the entire archive and run the following command from its root with Python 3.10 or later. This step uses only the standard library and requires no network connection, IBM account or quantum hardware.

```sh
python3 code/reproduce.py
```

The script reads the five count files, computes all 300 payoff pairs and the 12 rows of Supplementary Tables S2–S4, and checks all seven CSVs in `data/processed/`. It requires exact labels and uses an absolute numerical tolerance of 2 × 10⁻¹². To save a fresh set of seven CSVs, use `python3 code/reproduce.py --out regenerated` with a new directory name.

| Figure 4 | Game parameters (s₁, s₂, s₃, s₄) | α | Ideal common payoff | Mean measured pair |
|---|---|---|---:|---|
| a | (1/4, 3/5, 1, 0) | π/4 | 0.8 | (0.7894, 0.7887) |
| b | (3/4, 0, 1, 1/5) | π/4 | 0.5 | (0.5005, 0.4987) |
| c | (7/8, 0, 1, 3/8) | π/2 | 0.625 | (0.6237, 0.6268) |

### Measurement files and conventions

Each row of a file in `data/raw/` gives counts for one run. Each configuration used one job with 100 runs. Missing outcome keys represent zero counts. The circuit operations are listed in qubit order (q₀, q₁). The Qiskit bit strings use (q₁, q₀), with the row player first. The probability columns follow 00, 01, 10, 11.

| File | Operation on q₀ | Operation on q₁ | Shots per run | Panel |
|---|---|---|---:|---|
| `wyniki_czysta.txt` | iX | (I + iZ)/√2 | 1024 | a and b |
| `wyniki_IIa.txt` | I | I | 256 | c |
| `wyniki_IiZa.txt` | I | iZ | 256 | c |
| `wyniki_iZIa.txt` | iZ | I | 256 | c |
| `wyniki_iZiZa.txt` | iZ | iZ | 256 | c |

Panels a and b apply different payoff matrices to the same 100 runs. For panel c, average the four distributions at each file index with weights 1/4. Each reconstructed point uses 1024 shots. File order does not imply simultaneous execution. The five files contain 204,800 shots overall.

For a distribution p, the row payoff is p₀₀s₁ + p₀₁s₂ + p₁₀s₃ + p₁₁s₄. Interchange s₂ and s₃ for the column payoff. The average payoff is (u₁ + u₂)/2 and the asymmetry is u₁ − u₂. All standard deviations use the sample denominator 99. The summaries are descriptive because independence within each job could not be established.

### Source data

- `Figure4_run_level_payoff_estimates.csv` combines all points in panel and run order. Three panel CSVs give the same data separately.
- `Supplementary_Table_2_outcome_statistics.csv` reports mean probabilities and run-level statistics. TVD is half the sum of absolute differences from the ideal distribution. The mean of the run-level distances generally differs from the distance of the mean distribution. The target probability for the reconstructed profile is left blank as in Table S2.
- `Supplementary_Table_3_payoff_statistics.csv` gives payoff means, standard deviations, biases and the root mean squared Euclidean distance to the theoretical pair.
- `Supplementary_Table_4_equal_payoff_precision.csv` gives means and sample standard deviations for the average payoff and asymmetry.
- [Excel source data](source_data/Source_Data_Fig4_and_Supplementary_Tables_2-4.xlsx) contains a static copy of the counts, probabilities, reconstructed distributions, payoff estimates and summaries. The Python script recomputes these results from the text files.

## Generate the figures

Open each notebook in a fresh Mathematica 14.2 kernel and evaluate the notebook. Preserve the directory structure. Figure 1 clears the Global context. Figures 2 and 4 load `PayoffFigures.wl` from the notebook directory.

| Notebook in `code/` | Output |
|---|---|
| `Figure1_parameter_regions.nb` | Figure 1 with the revised boundary K in Case 2a |
| `Figure2&3_payoff_regions.nb` | All six panels of Figure 2 and the three panels of Figure 3 |
| `Figure4_hardware_results.nb` | Three sets of 100 payoff pairs, panel means and Figure 4 with ×5, ×5 and ×9 insets |

The parameters in the notebooks and the Wolfram package determine Figures 1–3. The Figure 2 code projects the vertices of the correlated-equilibrium polytope to payoff space. The appendix preserves the original single-panel example with s₁ = 5/6 as an inactive cell. The active Figure 2b uses s₁ = 7/10. The optional original package `QEGS.wl` remains available for the example. Figures 2 and 4 reconstruct the manuscript panels programmatically. Label positions and margins can differ from the typeset figures.

With Mathematica and its front end available, the following command generates four PNG files and the 300 ordered payoff pairs in a new `rendered/` directory.

```sh
wolframscript -file code/render_figures.wls
```

## Inspect or simulate the quantum circuits

Use a separate Python environment. From the repository root, run

```sh
python3 -m pip install -r code/IBMQ/requirements.txt
python3 -m jupyter lab code/IBMQ/Figure4_circuits.ipynb
```

Run all cells in **Figure4_circuits.ipynb** for an offline check of the five ideal distributions, bit order and shot budgets. The local samples do not enter the reported results. Only an explicit call to `new_hardware_job(name, backend_name)` submits a new job. It requires a configured IBM Quantum account, an available backend and the additional dependencies in `code/IBMQ/requirements-hardware.txt`. A new hardware run may incur charges. Save any new counts outside the archive.

### Historical examples

The nine `example*.ipynb` notebooks in `code/IBMQ/` document earlier work. Some cells run on IBM devices or write files. Inspect them before executing any cells. The saved output in `example_czysta.ipynb` matches the pure-strategy counts. The four saved mixed-component outputs use 1024 shots per run. **Figure 4c and Tables S2–S4 use the four 256-shot files listed above.** The original calls use the library defaults. The backend used to draw an illustrative transpilation does not establish which device executed a historical job. The archive contains no verified job identifiers or calibration snapshots.

The [EWL source snapshot](https://github.com/kzajac/ewl/tree/2ac4f88671ce9375d8a3edd7cd8c2cf69b19e795/src/ewl) in `code/src/ewl/` supports the original relative imports when the working directory is `code/IBMQ/`. This snapshot documents the implementation available for review. The exact commit used on each execution date is unknown. The reported software versions were Qiskit SDK 2.3.0 and Qiskit IBM Runtime 0.45.0.

## Changes since v1.0.0

This release updates Case 2a, restores executable figure sources, adds offline analysis and circuit checks, and aligns Table S4 with the revised descriptive analysis. The five raw files are unchanged. The account setup cell in the auxiliary `example.ipynb` has been removed from the executable code.

## Citation and licences

Please cite the archived version you use. Author and version metadata are in [CITATION.cff](CITATION.cff). The [Zenodo record for all versions](https://doi.org/10.5281/zenodo.21643161) links to the available releases.

Code is distributed under the [MIT licence](LICENSE). The bundled EWL source retains its [original MIT licence](code/src/LICENSE). The measurement and processed data in `data/` and `source_data/` are distributed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Credit the four authors listed above and indicate any changes.
