# BCI Motor Imagery Analysis

This repository contains the MATLAB scripts and analysis for a Brain-Computer Interface (BCI) experiment on classifying left vs. right hand motor imagery using EEG data. This project utilizes EEGLAB for preprocessing and BCILAB for classification.

## Dataset

The dataset used in this experiment is from subject `S011`, who performed left versus right hand motor imagery. The raw data (EEG in EEGLAB format: `.set` and `.fdt` files) is not included in this repository due to its size.

You can download the original dataset from [nemar.org](https://nemar.org/dataexplorer/detail?dataset_id=ds004362). Please place the `S011_L_vs_R_hand.set` and `S011_L_vs_R_hand.fdt` files (or similarly named files for subject S011) into a directory named `DataSet/` in the project root.

## Repository Structure

- `DataSet/`: *(Requires manual download of dataset files)*
- `experiment/`: Contains the MATLAB scripts for the analysis.
  - `EeglabPreprocessS011.m`: Script for preprocessing the data using EEGLAB.
  - `BCIlabPreprocessS011.m`: Script for training and evaluating the BCI model using BCILAB.
- `.gitignore`: Specifies files and directories to be ignored by Git.
- `README.md`: This file.

## Installation

1.  **MATLAB:** This project requires MATLAB (tested with version R2019a).
2.  **EEGLAB:** Download and install the [EEGLAB toolbox](https://sccn.ucsd.edu/eeglab/download.php).
3.  **BCILAB:** Download and install the [BCILAB toolbox](https://sccn.ucsd.edu/wiki/BCILAB).

Make sure to add both EEGLAB and BCILAB to your MATLAB path before running the scripts.

## Usage

To run the experiment, follow these steps:

1.  **Preprocessing:** Open `experiment/EeglabPreprocessS011.m` in MATLAB. This script will load the raw data, apply filters, and epoch the data. Run the script to generate the preprocessed dataset.
2.  **Classification:** Open `experiment/BCIlabPreprocessS011.m`. This script will load the preprocessed data, define a BCI paradigm using CSP and LDA, train the model, and evaluate its performance using cross-validation. Run the script to see the classification accuracy.

## Results

The classification results, including accuracy and confusion matrices, will be displayed in the MATLAB command window upon running the `BCIlabPreprocessS011.m` script. The trained model, including CSP spatial patterns, can be visualized using BCILAB's visualization tools.
