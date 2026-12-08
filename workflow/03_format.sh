#!/bin/bash
#SBATCH --time=168:00:00          
#SBATCH --job-name=QC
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
module load picard
module load qualimap/2.3
module load gnu-parallel/20220722


#==================================================================#
# Purpose: Mark PCR duplicates in bam files and preform QC
#==================================================================#

# Path templates for your data, outputs, and accession list (Change to your paths)
WKDIR="./aligned_output/"
OUTDIR="$HOME/results/malinski_aligned_QC"
ACC_FILE="./fastq_output/accessions.txt"

# Number of Jobs to run in Parallel (4 jobs * 1 threads = 4 cores matching --cpus-per-task=4)
J=4

#############################################################
##                 DIRECTORY SETUP                         ##
#############################################################
# Create output directories
mkdir -p "${OUTDIR}/DUP/marked" "${OUTDIR}/DUP/metric" "${OUTDIR}/DUP/multiqc" "${OUTDIR}/BamQC" "${OUTDIR}/BamQC/multiqc"

#############################################################
##                        Commands                         ##
#############################################################

# Run MarkDuplicates in Parallel
find "$WKDIR" -name "*.bam" | parallel -j "$J" "
  picard MarkDuplicates \
    I={} \
    O=\"${OUTDIR}/DUP/metric/{/.}.marked.bam\" \
    M=\"${OUTDIR}/DUP/metric/{/.}.metrics\" \
    CREATE_INDEX=true \
    VALIDATION_STRINGENCY=LENIENT
"
# Generate Multiqc Report for Picard 
multiqc "${OUTDIR}/DUP/metric" --outdir "${OUTDIR}/DUP/multiqc" --filename "MarkDup.html"


# Parallel Run of Qualimap Bam files 
find "${OUTDIR}/DUP/marked" -name "*.bam" | parallel -j "$J" "
    qualimap bamqc -bam {} -outdir \"$OUTDIR/BamQC/{/.}\" -sd -sdmode 0 --java-mem-size=4G
"

# Generate MultiQC Report for Qualimap 
multiqc "$OUTDIR/BamQC" --outdir "$OUTDIR/BamQC/multiqc" --filename "BAM_REPORT.html" 

# print statements to file files
echo "Marked BAMs in: ${OUTDIR}/DUP/marked"
echo "Examine results in: ${OUTDIR}/DUP/metric/multiqc"
echo "Examine BAM QC results in: ${OUTDIR}/BamQC/multiqc"

echo "######################################################################"
echo "=== SLURM Job Efficiency Summary ==="
echo "Check with: seff $SLURM_JOB_ID"
echo "######################################################################"
