#!/usr/bin/env bash
#SBATCH --job-name=clrdv_assembly
#SBATCH --cpus-per-task=16
#SBATCH --mem=120G
#SBATCH --time=3-00:00:00
#SBATCH --output=%x.%j.out

set -euo pipefail
config=${1:-config/config.env}
manifest=${2:-config/samples.tsv}
source "$config"

: "${ADAPTERS_FASTA:?}"
: "${RESULTS_DIR:?}"
threads=${THREADS:-16}
memory=${MEMORY_GB:-120}
trim_dir="$RESULTS_DIR/trimmed"
assembly_dir="$RESULTS_DIR/assemblies"
mkdir -p "$trim_dir" "$assembly_dir" logs

tail -n +2 "$manifest" | while IFS=$'\t' read -r sample read1 read2; do
  [[ -n "$sample" ]] || continue
  out1="$trim_dir/${sample}_R1.fastq.gz"
  out2="$trim_dir/${sample}_R2.fastq.gz"
  bbduk.sh in1="$read1" in2="$read2" out1="$out1" out2="$out2" \
    ref="$ADAPTERS_FASTA" ktrim=r k=23 mink=8 hdist=1 tpe tbo \
    barcodefilter chastityfilter ftm=5

  work_dir="$assembly_dir/${sample}.spades"
  rnaviralspades.py -m "$memory" -t "$threads" \
    -1 "$out1" -2 "$out2" -o "$work_dir"
  cp "$work_dir/contigs.fasta" "$assembly_dir/${sample}.contigs.fasta"
done

