#!/usr/bin/env bash
#SBATCH --job-name=clrdv_tree
#SBATCH --cpus-per-task=16
#SBATCH --mem=48G
#SBATCH --time=2-00:00:00
#SBATCH --output=%x.%j.out

set -euo pipefail
config=${1:-config/config.env}
input_fasta=${2:?Usage: $0 config/config.env combined_clrdv_genomes.fasta}
source "$config"

threads=${THREADS:-16}
out_dir="$RESULTS_DIR/phylogeny"
mkdir -p "$out_dir" logs
mafft --thread "$threads" --auto "$input_fasta" > "$out_dir/aligned.fasta"
trimal -in "$out_dir/aligned.fasta" -out "$out_dir/aligned.trimmed.fasta" -gt 0.6
raxml-ng --all --msa "$out_dir/aligned.trimmed.fasta" \
  --model "${RAXML_MODEL:-GTR+G}" --bs-trees 1000 \
  --seed "${RANDOM_SEED:-763006}" --threads "$threads" \
  --prefix "$out_dir/clrdv"

