# pfWithinHostModel

Code for a longitudinal within-host model of *Plasmodium falciparum* infection, and analyses that use the model to improve infection inference from malaria genomic data.

The model simulates individual people over several years of mosquito exposure: infectious bites introduce parasite strains with multi-locus genotypes, each strain grows or declines depending on the host's allele-specific immunity, immunity is boosted by exposure and wanes over time, and symptomatic malaria triggers treatment when parasite density exceeds an age-dependent fever threshold. Simulations are run across a large parameter space and compared against observed patterns from the PRISM cohort in Uganda.

## PRISM data

The PRISM visit and entomological data used to compare the model against real cohort data are not stored in this repository. They have been previously published on ClinEpiDB:

- **PRISM Cohort:** visit and entomological data are available at ClinEpiDB: https://clinepidb.org/ce/app/workspace/analyses/DS_0ad509829e/new/details

## Repository structure

```
pfWithinHostModel/
├── code/        Model, simulation pipeline scripts, analysis notebooks and R plotting scripts
├── config/      Parameter ranges and the conda environment used by the Snakemake pipeline
├── data/        Fever-threshold inputs used by the model. 
├── figs/        Main-text and supplemental figures
├── Snakefile    Snakemake pipeline for generating parameter sets and running simulations
├── LICENSE
└── README.md
```

### `code/`

**Model and simulation pipeline (Python)**

| File | Description |
|---|---|
| `pfMech.py` | The within-host model. Simulates bites as a Poisson process set by the EIR, draws strain genotypes (with skewed allele frequencies), starting merozoite counts and intrinsic growth rates, and tracks parasite density per strain and per locus-allele each day. Allele-specific immunity is boosted by exposure (after a 14-day lag) and decays with a set half-life, and it slows strain growth. Malaria is treated when total density exceeds an age- and EIR-dependent fever threshold, followed by a period of post-treatment protection. |
| `generateParams.py` | Draws parameter sets by Latin hypercube sampling between the lower and upper bounds given in `config/params.yaml`|
| `simulateParamsMech.py` | Runs `pfMech.simulate_cohort` for each parameter set in an input file (100 people for 8 years by default), samples visits every 30 days plus all malaria episodes, and computes per-person summary outcomes. |
| `concatSims.py` | Combines the numbered parameter and outcome files from the pipeline into one parameter file (`.npy`) and one compressed outcome file (`.npz`). |
| `plotting.py` | Helper plots for checking simulations.|

**Immune effect structures** (the `immunity` option in `simulate_cohort` and `simulateParamsMech.py`):

| Option | How the immune effect varies |
|---|---|
| `same` | One fixed value for all people, loci and alleles |
| `person` | Varies between people, same across loci and alleles |
| `locus` | Varies between loci, shared by all people |
| `personLocus` | Per-locus effects scaled by a per-person effect |

**Analysis notebooks**

| Notebook | Description |
|---|---|
| `ImmunityGrowthRate.ipynb` | Illustrates how parasite growth rate declines as immunity increases, for a range of starting growth rates.  |
| `ModelFit.ipynb` | Loads the combined simulation outputs for each immune effect structure and keeps parameter sets that reproduce key cohort patterns. |
| `identifyInfections.ipynb` | Tests how well the number of infections a person experiences can be recovered from sequencing data. |

**R scripts**

| File | Description |
|---|---|
| `plot_prism.R` | Compares simulated cohorts with the PRISM cohort (children up to 8 years, visits through November 2014): malaria cases per year, parasite density, percent symptomatic and percent parasite-positive by age, for each immune effect structure.|
| `ageCensor.R` | Plots parasite density against the estimated number of prior infections in simulated data |
| `correlation.R` | Fits regression models of how accurately infections are recovered (`rall`) as a function of sampling and sequencing settings. |

### `config/`

| File | Description |
|---|---|
| `params.yaml` | Lower and upper bounds for each model parameter, for each immune effect structure (`same_lower`, `same_upper`, `locus_lower`, and so on), and the indices of integer-valued parameters (`ints_mech`). Used by `generateParams.py` through the Snakefile. |
| `antigens.yaml` | Conda environment for the pipeline (Python, NumPy, SciPy, Matplotlib, Snakemake). |

### `data/`

| File | Description |
|---|---|
| `fever.npy` | Parasite density thresholds for fever by age, at a range of transmission intensities. Used by `pfMech.py` to decide when an infection becomes symptomatic and is treated. |
| `breaks.npy` | EIR breakpoints matching the columns of `fever.npy`. |

## Running the simulation pipeline

The parameter sweep is run with [Snakemake](https://snakemake.readthedocs.io/). From the top of the repository:

```bash
conda env create -f config/antigens.yaml
conda activate antigens
snakemake --cores <N> --use-conda
```

For each immune effect structure, the pipeline:

1. generates 5,000 files of 100 parameter sets each (`generateParams.py`)
2. simulates a cohort for every parameter set (`simulateParamsMech.py`)
3. combines the results into `output/paramsMech_<type>.npy` and `output/simsMech_<type>.npz` (`concatSims.py`)

This is a large number of simulations and is intended to be run on a computing cluster. The combined outputs are then analyzed in `ModelFit.ipynb`, and the R scripts and `identifyInfections.ipynb` are used for the comparisons with PRISM and the infection-inference analyses.

## Requirements

**Python:** `numpy`, `scipy`, `matplotlib`, `pandas`, `snakemake`, `jupyter`

**R:** `tidyverse`, `lubridate`, `mgcv`, `ggpubr`, `htmlTable`

Some notebooks and R scripts set the working directory to a local project path. Update this to the location of your clone before running.

## License

This project is licensed under the MIT License. See [LICENSE](LICENSE).
