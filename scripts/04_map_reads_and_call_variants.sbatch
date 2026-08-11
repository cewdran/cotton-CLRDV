#!/usr/bin/env bash
#SBATCH --job-name=clrdv_variants
#SBATCH --cpus-per-task=16
#SBATCH --mem=64G
#SBATCH --time=2-00:00:00
#SBATCH --output=%x.%j.out

set -euo pipefail
config=${1:-config/config.env}
manifest=${2:-config/samples.tsv}
source "$config"

: "${REFERENCE_FASTA:?}"
: "${RESULTS_DIR:?}"
threads=${THREADS:-16}
out_dir="$RESULTS_DIR/read_back_mapping"
mkdir -p "$out_dir" logs
bwa index "$REFERENCE_FASTA"
samtools faidx "$REFERENCE_FASTA"

tail -n +2 "$manifest" | while IFS=$'\t' read -r sample read1 read2; do
  [[ -n "$sample" ]] || continue
  prefix="$out_dir/$sample"
  bwa mem -t "$threads" "$REFERENCE_FASTA" "$read1" "$read2" \
  | samtools view -@ "$threads" -h -b \
  | samtools sort -@ "$threads" -o "$prefix.sorted.bam"
  samtools index "$prefix.sorted.bam"
  samtools depth -aa "$prefix.sorted.bam" > "$prefix.depth.tsv"
  bcftools mpileup -Ou -f "$REFERENCE_FASTA" "$prefix.sorted.bam" \
  | bcftools call -mv -Oz -o "$prefix.variants.vcf.gz"
  bcftools index "$prefix.variants.vcf.gz"
done

