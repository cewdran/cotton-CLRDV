#!/usr/bin/env bash
#SBATCH --job-name=clrdv_scaffold
#SBATCH --cpus-per-task=16
#SBATCH --mem=64G
#SBATCH --time=2-00:00:00
#SBATCH --output=%x.%j.out

set -euo pipefail
config=${1:-config/config.env}
source "$config"

: "${REFERENCE_FASTA:?}"
: "${REFERENCE_LENGTH:?}"
: "${RESULTS_DIR:?}"
threads=${THREADS:-16}
hit_dir="$RESULTS_DIR/clrdv_contigs"
out_dir="$RESULTS_DIR/scaffolded"
script_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
mkdir -p "$out_dir" logs

for sample_dir in "$hit_dir"/*/; do
  sample=$(basename "$sample_dir")
  compgen -G "$sample_dir/*.fasta" > /dev/null || continue
  combined="$out_dir/${sample}.query.fasta"
  cat "$sample_dir"/*.fasta > "$combined"
  ragtag.py scaffold -t "$threads" -o "$out_dir/${sample}.ragtag" \
    "$REFERENCE_FASTA" "$combined"
  python3 "$script_dir/filter_fasta_by_length.py" \
    "$out_dir/${sample}.ragtag/ragtag.scaffold.fasta" \
    "$out_dir/${sample}.retained.fasta" \
    --reference-length "$REFERENCE_LENGTH" \
    --minimum-percent "${MIN_LENGTH_PERCENT:-90}" \
    --summary "$out_dir/${sample}.length_summary.tsv"
done

