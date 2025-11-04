#!/usr/bin/env python3
"""
analyze_missing_ids.py
=====================

Analyze participants where models failed to be created:
- Data volume (number of samples)
- Duration (time span of data)
- Class imbalance (positive vs negative examples)
- Signal availability (HR and step data completeness)
"""

import os
from pathlib import Path
import pandas as pd
import numpy as np

# Import project helpers
from src.classifier_utils import (
    BASE_DATA_DIR, 
    load_signal_data, 
    load_label_data
)

def analyze_participant(pid):
    """Analyze data characteristics for a single participant."""
    print(f"\n{'='*50}")
    print(f"Analyzing Participant {pid}")
    print(f"{'='*50}")
    
    try:
        # PASS THE PARTICIPANT DIRECTORY (not the CSV file)
        base_dir = Path(BASE_DATA_DIR) / f"ID{pid}"
        print(str(base_dir))  # debug output

        # loader helpers in classifier_utils expect the participant directory
        hr_df, st_df = load_signal_data(str(base_dir))
        
        # duration in days (keep as before)
        duration_days = 0
        if not hr_df.empty:
            duration_days = (hr_df.index.max() - hr_df.index.min()).days
        
        # Label scenarios (use project naming)
        scenarios = {
            'apple': ('Melon', 'Crave'),    # adjust if your project uses other mapping
            'banana': ('Nectarine', 'Use'),
            'orange': ('Carrot', 'Use')
        }
        # Note: above mapping is placeholder; if your project uses different fruit/scenario names,
        # keep the scenarios dict consistent with your dataset.

        label_stats = {}
        total_labels = 0
        for key, (fruit_name, scenario) in scenarios.items():
            try:
                pos_df = load_label_data(str(base_dir), fruit_name, scenario)
                neg_df = load_label_data(str(base_dir), fruit_name, 'None')
                pos = len(pos_df) if pos_df is not None else 0
                neg = len(neg_df) if neg_df is not None else 0
                total = pos + neg
                total_labels += total
                label_stats[key] = {
                    'positive_samples': pos,
                    'negative_samples': neg,
                    'pos_neg_ratio': (pos / neg) if neg > 0 else (np.nan if pos == 0 else np.inf),
                    'total_labels': total
                }
            except Exception as e:
                label_stats[key] = {'error': str(e)}

        # Print summary
        print(f"Duration (days): {duration_days}")
        print(f"Total labels (all scenarios): {total_labels}")
        for k, v in label_stats.items():
            print(f"  {k}: {v}")

        return {
            'pid': pid,
            'duration_days': duration_days,
            'label_stats': label_stats,
            'total_labels': total_labels
        }
    except Exception as e:
        print(f"Error analyzing participant {pid}: {e}")
        return None

def main():
    # List of IDs to analyze
    problem_ids = [30, 23, 34, 29, 32]
    
    results = []
    for pid in problem_ids:
        r = analyze_participant(pid)
        if r:
            results.append(r)

    # Build summary DataFrame
    summary_rows = []
    for r in results:
        row = {
            'PID': r['pid'],
            'Data Duration (days)': r['duration_days'],
            'Total Labels': r['total_labels']
        }
        for fruit, stats in r['label_stats'].items():
            if isinstance(stats, dict):
                row[f'{fruit}_pos'] = stats.get('positive_samples', 0)
                row[f'{fruit}_neg'] = stats.get('negative_samples', 0)
                row[f'{fruit}_total'] = stats.get('total_labels', 0)
                row[f'{fruit}_ratio'] = stats.get('pos_neg_ratio', np.nan)
            else:
                row[f'{fruit}_error'] = stats
        summary_rows.append(row)

    df_summary = pd.DataFrame(summary_rows)
    output_dir = Path('results/missing_ids_analysis')
    output_dir.mkdir(parents=True, exist_ok=True)
    df_summary.to_csv(output_dir / 'summary_stats.csv', index=False)
    print(f"\nSummary saved to {output_dir / 'summary_stats.csv'}")
    print(df_summary.to_markdown(index=False))

if __name__ == "__main__":
    main()