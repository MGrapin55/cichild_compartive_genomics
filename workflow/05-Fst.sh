#!/bin/bash
#SBATCH --time=168:00:00          
#SBATCH --job-name=Fst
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
module load VCFtools

#==================================================================#
# Purpose: Run Fst comparisons with VCFtools 
#==================================================================#

# Path templates for your data, outputs, and accession list (Change to your paths)
WKDIR="./VCF_output/"
OUTDIR="$HOME/results/malinski_FST"
VCF="input.vcf.gz"

# Parmameters
WINDOW_SIZE=50000
WINDOW_STEP=10000

N=4  # Number of simultaneous VCFtools jobs

# Will need to make pops *.txt files for comparisons
# i.g. SpeciesA vs SpeciesB or SpeciesA + SpeciesB  = Rock vs SpeciesC + SpeciesD = Sand


#############################################################
##                 DIRECTORY SETUP                         ##
#############################################################
mkdir -p "$OUTDIR"


#############################################################
##                        Commands                         ##
#############################################################
parallel -j "$N" --bar --joblog ${OUTDIR}/run.log \
    'if [[ "{1}" < "{2}" ]]; then
        vcftools --gzvcf "'"$VCF"'" \
            --weir-fst-pop {1} \
            --weir-fst-pop {2} \
            --fst-window-size "'"$WINDOW_SIZE"'" \
            --fst-window-step "'"$WINDOW_STEP"'" \
            --out "'"$OUTDIR"'/{1/.}_vs_{2/.}" > /dev/null 2>&1
    fi' \
    ::: pops/*.txt ::: pops/*.txt
