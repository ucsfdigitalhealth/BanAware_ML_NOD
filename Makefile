SHELL := /bin/bash

# Makefile for BanAware ML Pipeline Comparison
#
# Available targets:
#   all                    - Run all experiments (original, undersample, oversample) for all pipelines
#   personal_original      - Run only personalized SSL models with original sampling
#   personal_undersample   - Run only personalized SSL models with undersample balancing  
#   personal_oversample    - Run only personalized SSL models with oversample balancing
#   personal_all           - Run all personalized SSL experiments (all sampling modes)
#   compare_original       - Run all pipelines with original sampling
#   compare_undersample    - Run all pipelines with undersample balancing
#   compare_oversample     - Run all pipelines with oversample balancing
#
# Examples:
#   make personal_original                    # Run only personal SSL with original sampling
#   make personal_all                        # Run personal SSL with all sampling modes
#   make compare_original                     # Run all pipelines with original sampling
#
# To run a single experiment manually:
#   python3 -m src.compare_pipelines --user ID9 --fruit Melon --scenario Crave \
#     --output-dir personal_test --sample-mode original --pipelines personal_ssl

.PHONY: all deps compare_original compare_undersample compare_oversample personal_original personal_undersample personal_oversample personal_all

# list of user:fruit:scenario specs
SCENARIOS := \
	ID5:Melon:Crave \
	ID9:Melon:Crave \
	ID10:Nectarine:Use \
	ID10:Carrot:Use \
	ID10:Carrot:Crave \
	ID10:Nectarine:Crave \
	ID11:Carrot:Use \
	ID11:Nectarine:Use \
	ID11:Almond:Use \
	ID11:Carrot:Crave \
	ID11:Nectarine:Crave \
	ID11:Almond:Crave \
	ID12:Melon:Use \
	ID12:Nectarine:Use \
	ID12:GHB:Use \
	ID12:Melon:Crave \
	ID12:Nectarine:Crave \
	ID13:Nectarine:Use \
	ID13:Carrot:Use \
	ID13:Almond:Use \
	ID14:Carrot:Use \
	ID14:Carrot:Crave \
	ID15:Carrot:Use \
	ID15:Carrot:Crave \
	ID18:Carrot:Use \
	ID18:Carrot:Crave \
	ID19:Melon:Use \
	ID19:Almond:Use \
	ID19:Melon:Crave \
	ID19:Almond:Crave \
	ID20:Melon:Use \
	ID20:Nectarine:Use \
	ID20:Melon:Crave \
	ID20:Nectarine:Crave \
	ID21:Nectarine:Use \
	ID21:Melon:Crave \
	ID21:Nectarine:Crave \
	ID25:Almond:Use \
	ID25:Almond:Crave \
	ID25:Carrot:Crave \
	ID26:Carrot:Use \
	ID27:Melon:Use \
	ID27:Nectarine:Use \
	ID27:Melon:Crave \
	ID27:Nectarine:Crave \
	ID28:Coffee:Use \
	ID28:Almond:Use

all: deps compare_original compare_undersample compare_oversample

# New target: Run only personalized models with original sampling
personal_original:
	@echo "→ Running PERSONAL-SSL only with ORIGINAL sampling…"
	@for spec in $(SCENARIOS); do \
	  IFS=':' read -r user fruit scenario <<< $$spec; \
	  python3 -m src.compare_pipelines \
	    --user $$user \
	    --fruit $$fruit \
	    --scenario $$scenario \
	    --output-dir original \
	    --results-subdir results \
	    --sample-mode original \
	    --pipelines personal_ssl; \
	done
	@echo "→ Aggregating PERSONAL-SSL ORIGINAL results…"
	@python3 -m src.aggregate_comparison --root original --out personal_original.csv

# Run only personalized models with undersample sampling
personal_undersample:
	@echo "→ Running PERSONAL-SSL only with UNDERSAMPLE sampling…"
	@for spec in $(SCENARIOS); do \
	  IFS=':' read -r user fruit scenario <<< $$spec; \
	  python3 -m src.compare_pipelines \
	    --user $$user \
	    --fruit $$fruit \
	    --scenario $$scenario \
	    --output-dir personal_undersample \
	    --results-subdir results \
	    --sample-mode undersample \
	    --pipelines personal_ssl; \
	done
	@echo "→ Aggregating PERSONAL-SSL UNDERSAMPLE results…"
	@python3 -m src.aggregate_comparison --root personal_undersample --out personal_undersample.csv

# Run only personalized models with oversample sampling
personal_oversample:
	@echo "→ Running PERSONAL-SSL only with OVERSAMPLE sampling…"
	@for spec in $(SCENARIOS); do \
	  IFS=':' read -r user fruit scenario <<< $$spec; \
	  python3 -m src.compare_pipelines \
	    --user $$user \
	    --fruit $$fruit \
	    --scenario $$scenario \
	    --output-dir personal_oversample \
	    --results-subdir results \
	    --sample-mode oversample \
	    --pipelines personal_ssl; \
	done
	@echo "→ Aggregating PERSONAL-SSL OVERSAMPLE results…"
	@python3 -m src.aggregate_comparison --root personal_oversample --out personal_oversample.csv

# Run all personalized model experiments
personal_all: personal_original personal_undersample personal_oversample

deps:
	@echo "→ Installing Python dependencies…"
	pip install -r requirements.txt

compare_original:
	@echo "→ Running ORIGINAL sampling…"
	@for spec in $(SCENARIOS); do \
	  IFS=':' read -r user fruit scenario <<< $$spec; \
	  python3 -m src.compare_pipelines \
	    --user $$user \
	    --fruit $$fruit \
	    --scenario $$scenario \
	    --output-dir original \
	    --results-subdir results \
	    --sample-mode original; \
	done
	@echo "→ Aggregating ORIGINAL results…"
	@python3 -m src.aggregate_comparison --root original --out original.csv

compare_undersample:
	@echo "→ Running UNDERSAMPLE sampling…"
	@for spec in $(SCENARIOS); do \
	  IFS=':' read -r user fruit scenario <<< $$spec; \
	  python3 -m src.compare_pipelines \
	    --user $$user \
	    --fruit $$fruit \
	    --scenario $$scenario \
	    --output-dir undersample \
	    --results-subdir results \
	    --sample-mode undersample; \
	done
	@echo "→ Aggregating UNDERSAMPLE results…"
	@python3 -m src.aggregate_comparison --root undersample --out undersample.csv

compare_oversample:
	@echo "→ Running OVERSAMPLE sampling…"
	@for spec in $(SCENARIOS); do \
	  IFS=':' read -r user fruit scenario <<< $$spec; \
	  python3 -m src.compare_pipelines \
	    --user $$user \
	    --fruit $$fruit \
	    --scenario $$scenario \
	    --output-dir oversample \
	    --results-subdir results \
	    --sample-mode oversample; \
	done
	@echo "→ Aggregating OVERSAMPLE results…"
	@python3 -m src.aggregate_comparison --root oversample --out oversample.csv