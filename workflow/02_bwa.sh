##RUN FIRST AS SEPARATE JOB TO GET CORRECT INDEX FILES##
module load bwa-mem2/2.3
bwa-mem2 index /work/moorelab/bfadool2/cichlid_cg/raw_cichlid_sequence/genome/genome/M_zebra_UMD2.fasta

#!/bin/bash
#SBATCH --time=48:00:00
#SBATCH --job-name=BWA
#SBATCH --error=./logs/%x.%J.err
#SBATCH --output=./logs/%x.%J.out
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=1
#SBATCH --cpus-per-task=4
#SBATCH --mem=50gb
#SBATCH --partition=batch

# Environment Setup
# Software (BWA, samtools, and GNU Parallel)
module load bwa-mem2/2.3
module load samtools/1.6
module load gnu-parallel/20220722


#==================================================================#
# Purpose: Align Paired End Reads with BWA
#==================================================================#

# Path templates for your data, outputs, and accession list (Change to your paths)
WKDIR="/work/moorelab/bfadool2/cichlid_cg/sra_data/cichild_compartive_genomics/trimmed_reads"
FASTQ_DIR="/work/moorelab/bfadool2/cichlid_cg/sra_data/cichild_compartive_genomics/trimmed_reads/PAIRED"
OUTDIR="/work/moorelab/bfadool2/cichlid_cg/sra_data/cichild_compartive_genomics/malinski_aligned"
ACC_FILE="/work/moorelab/bfadool2/cichlid_cg/sra_data/cichild_compartive_genomics/accession_numbers.txt"

# BWA Parameters in String Format
REF="/work/moorelab/bfadool2/cichlid_cg/raw_cichlid_sequence/genome/genome/M_zebra_UMD2.fasta"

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
    bwa-mem2 mem -t $N $REF $FASTQ_DIR/{}/{}_1.paired.fastq.gz $FASTQ_DIR/{}/{}_2.paired.fastq.gz | \
    samtools sort -@ $ST_T -o $OUTDIR/BAM/{}.sorted.bam -
"

echo "Alignment complete."



echo "######################################################################"
echo "=== SLURM Job Efficiency Summary ==="
echo "Check with: seff $SLURM_JOB_ID"
echo "######################################################################"