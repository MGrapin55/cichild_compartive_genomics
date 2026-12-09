#!/bin/bash
#SBATCH --time=168:00:00          
#SBATCH --job-name=BWA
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
# Software (Trimmomatic, Fastqc, MultiQC, and GNU Parallel)
module load bwa-mem/
module load samtools
module load gnu-parallel/20220722


#==================================================================#
# Purpose: Align Paired End Reads with BWA
#==================================================================#

# Path templates for your data, outputs, and accession list (Change to your paths)
WKDIR="./trimmomatic_output/"
FASTQ_DIR=
OUTDIR="$HOME/results/malinski_aligned"
ACC_FILE="./fastq_output/accessions.txt"

# BWA Parameters in String Format
REF=

# Threads per parallel job (8 cores per job) 
N=4     # 4 threads for BWA 
ST_T=4  # $ threads for samtools

# Number of Jobs to run in Parallel (4 jobs * 8 threads = 32 cores matching --cpus-per-task=32)
J=4
# Set to 1 if you want just single job. For each J memory overhead increases by ~size of reference genome because it loads a copy into memory. 
# So 4 x 1gb genome = ~4gb memory + some extra.

#############################################################
##                 DIRECTORY SETUP                         ##
#############################################################
mkdir -p "$OUTDIR" "$OUTDIR/BAM"

#############################################################
##                        Commands                         ##
#############################################################
# Read the text file into the ACCESSIONS array variable properly
mapfile -t ACCESSIONS < "$ACC_FILE"

printf "%s\n" "${ACCESSIONS[@]}"
# Run GNU Parallel using {} as the placeholder for each accession
printf "%s\n" "${ACCESSIONS[@]}" | parallel -j "$J" "
    echo 'Processing accession: {}'
    bwa mem -t '$N' '$REF' '$FASTQ_DIR/{}/{}_1.fastq.gz' '$FASTQ_DIR/{}/{}_2.fastq.gz' | \
    samtools sort -@ '$ST_T' -o '$OUTDIR/BAM/{}.sorted.bam' -
"

echo "Alignment complete."



echo "######################################################################"
echo "=== SLURM Job Efficiency Summary ==="
echo "Check with: seff $SLURM_JOB_ID"
echo "######################################################################"
