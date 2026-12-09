#!/bin/bash
#SBATCH --time=168:00:00          
#SBATCH --job-name=Variants
#SBATCH --error=./logs/%x.%J.err
#SBATCH --output=./logs/%x.%J.out
#SBATCH --mail-user=your_email@university.edu
#SBATCH --mail-type=END,FAIL
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=1
#SBATCH --cpus-per-task=4 
#SBATCH --mem=50gb
#SBATCH --partition=batch

# Environment Setup
# https://github.com/brwnj/freebayes-nf/tree/master
module load apptainer


#==================================================================#
# Purpose: Call Sequence Variants with Free Bayes and the filter variants
#==================================================================#

# Path templates for your data, outputs, and accession list (Change to your paths)
WKDIR="./bamMarked_output/"
OUTDIR="$HOME/results/malinski_VCF"


# Create output directories
mkdir -p "${OUTDIR}"

# Run the next flow pipeline
nextflow run brwnj/freebayes-nf -latest -resume -profile docker \
    --alignments '*.bam' \
    --fasta $REF \
    --outdir $OUTDIR

# Additional parameters, or getting the nextflow engine up and running. 
# Can always just use regular freebayes or parallel wrapper script if this is to hard. 