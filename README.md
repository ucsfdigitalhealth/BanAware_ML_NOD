# BanAware ML Pipeline

A machine learning pipeline for analyzing behavioral patterns using heart rate and step data across multiple users and scenarios. The pipeline compares three different approaches: Global-Supervised, Personal-SSL, and Global-SSL with optional class balancing techniques.

## 📋 Project Overview

This project implements three ML pipelines to predict behavioral events:

- **Global-Supervised**: Shared CNN trained on all users' data
- **Personal-SSL**: User-specific self-supervised learning with encoders  
- **Global-SSL**: Global SSL encoders with user-specific classifiers

Each pipeline supports three sampling modes for class balancing:
- `original`: No sampling (default)
- `undersample`: Remove excess negative samples
- `oversample`: Add synthetic positive samples with noise

---

## 🚀 Quick Start

### Prerequisites

- Python 3.8+
- Git
- Required Python packages (see `requirements.txt`)

### Installation

1. **Clone the repository:**
   ```bash
   git clone <repository-url>
   cd BanAware_ML
   ```

2. **Install dependencies:**
   ```bash
   pip install -r requirements.txt
   ```
   
   Or use the Makefile:
   ```bash
   make deps
   ```

### Data Setup

Ensure your data is organized in the following structure:
```
BanAware_ML/
├── ID5/
│   ├── 5.csv              # Signal data
│   ├── ID5_Crave.csv      # Crave events
│   ├── ID5_Use.csv        # Use events
│   └── ID5_None.csv       # None events
├── ID9/
├── ID10/
└── ...
```

---

## 🏃 Running the Pipeline

### Option 1: Run Everything (Recommended)

Run all experiments across all sampling modes:

```bash
make all
```

This will:
1. Install dependencies
2. Run experiments with original sampling  
3. Run experiments with undersampling
4. Run experiments with oversampling
5. Aggregate results for each mode
6. Combine split details from all modes

### Option 2: Run Individual Sampling Modes

**Original sampling (no balancing):**
```bash
make compare_original
```

**Undersampling:**
```bash
make compare_undersample  
```

**Oversampling:**
```bash
make compare_oversample
```

### Option 3: Run Single Experiment

For a specific user, fruit, and scenario:

```bash
python3 -m src.compare_pipelines \
  --user ID10 \
  --fruit Carrot \
  --scenario Use \
  --sample-mode original \
  --output-dir check_results
```

**Parameters:**
- `--user`: User ID (e.g., ID10, ID11, etc.)
- `--fruit`: Fruit type (e.g., Carrot, Melon, Nectarine, Almond, etc.)
- `--scenario`: Event type (Use, Crave, None)
- `--sample-mode`: Sampling strategy (original, undersample, oversample)
- `--output-dir`: Output directory (default: check_results)

---

## 🔧 Folder Structure

```
P-ML_BanAware_Study/
├── results_from_train_threshold/         # Results with threshold tuned on train set
│   ├── original.csv                      # Original sampling
│   ├── undersample.csv                   # With undersampling
│   └── oversample.csv                    # With oversampling
├── results_from_val_threshold/           # Results with threshold tuned on validation set
│   ├── original.csv
│   ├── undersample.csv
│   └── oversample.csv
├── src/
│   ├── compare_pipelines.py              # Main script to run and evaluate pipelines
│   ├── classifier_utils.py               # Signal loading, data processing, etc.
│   ├── signal_utils.py                   # Windowing, SimCLR encoder creation
│   ├── chart_utils.py                    # Plotting and bootstrap-based evaluation
└── README.md
```

---

## 🚀 How to Run the Code

### 1. **Install Dependencies**
Make sure Python 3.8+ is installed, then install required packages:

```bash
pip install -r requirements.txt
```

If no `requirements.txt` is present yet, install the essentials manually:
```bash
pip install numpy pandas matplotlib scikit-learn tensorflow
```

---

### 2. **Prepare Your Dataset**

Organize your biosignal and label data under a structure similar to:
```
data/
└── USER_ID/
    ├── heart_rate.csv
    ├── steps.csv
    ├── craving_labels.csv
    ├── use_labels.csv
```

Then, set the `BASE_DATA_DIR` constant inside `classifier_utils.py` to your data directory path.

---

### 3. **Run a Pipeline**

To run all three pipelines (Global Supervised, Global SSL, Personal SSL) for a specific user and scenario:

```bash
python src/compare_pipelines.py \
  --user <USER_ID> \
  --fruit <SUBSTANCE> \
  --scenario <TASK_TYPE> \
  --sample-mode <original|undersample|oversample> \
  --output-dir results_from_val_threshold \
  --results-subdir results
```

- `--fruit`: Substance code (e.g., `Melon` for Methamphetamine, `Carrot` for Cannabis, etc.)
- `--scenario`: Task type (`use` or `craving`)
- `--sample-mode`: Balancing strategy used in training.
- `--output-dir`: Root directory for storing all result artifacts.
- `--results-subdir`: Subdirectory inside each pipeline's folder for CSVs and plots.

---

## 🧠 Pipelines Compared

| Pipeline        | Description |
|----------------|-------------|
| `global_supervised` | CNN-LSTM trained on all users with shared features; threshold from train set. |
| `global_ssl`        | Shared SimCLR encoders, classifier trained on global features. |
| `personal_ssl`      | Personalized SimCLR encoder and classifier for each user. |

Each pipeline computes the best threshold from either the training or validation set and evaluates on the test set.

---

## 📊 Output Files

Inside each run, you’ll find:

- `bootstrap_metrics.csv` – Performance metrics (Accuracy, Sensitivity, Specificity).
- `selected_threshold.txt` – Optimal decision threshold found.
- `split_details.txt` – Info on sampling strategy, window counts per user, and data splits.
- Visual plots for performance analysis and SimCLR loss curves.

---

## ✅ Result Summaries

Final performance for each run is aggregated into:
```
results/<user>/<substance>_<scenario>/comparison_summary.csv
```

This file compares the pipelines by threshold-based metrics and AUC.

---

## ✨ Contributions

New collaborators should:
1. Understand the sampling modes (`original`, `undersample`, `oversample`) used in training.
2. Begin experimenting with `compare_pipelines.py` using existing data.
3. Optionally contribute new classifier architectures or fusion strategies.
