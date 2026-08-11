#!/usr/bin/env bash
#SBATCH --job-name=clrdv_blast
#SBATCH --cpus-per-task=16
#SBATCH --mem=48G
#SBATCH --time=1-00:00:00
#SBATCH --output=%x.%j.out

set -euo pipefail
config=${1:-config/config.env}
source "$config"

: "${BLAST_DATABASE:?}"
: "${CLRDV_TAXID_LIST:?}"
: "${RESULTS_DIR:?}"
threads=${THREADS:-16}
assembly_dir="$RESULTS_DIR/assemblies"
out_dir="$RESULTS_DIR/clrdv_contigs"
mkdir -p "$out_dir" logs
: > "$out_dir/blast_summary.tsv"
printf 'sample_id\tqseqid\tsseqid\tstitle\tqlen\tslen\talign_length\tmismatch\tpident\n' \
  >> "$out_dir/blast_summary.tsv"

for contigs in "$assembly_dir"/*.contigs.fasta; do
  sample=$(basename "$contigs" .contigs.fasta)
  sample_dir="$out_dir/$sample"
  mkdir -p "$sample_dir"
  blastn -db "$BLAST_DATABASE" -query "$contigs" \
    -taxidlist "$CLRDV_TAXID_LIST" -num_threads "$threads" \
    -max_target_seqs 1 -max_hsps 1 \
    -outfmt '6 qseqid sseqid stitle qlen slen length mismatch pident' \
    -out "$sample_dir/hits.tsv"

  samtools faidx "$contigs"
  while IFS=$'\t' read -r qseqid sseqid stitle qlen slen align_length mismatch pident; do
    [[ -n "$qseqid" ]] || continue
    samtools faidx "$contigs" "$qseqid" > "$sample_dir/${qseqid}.fasta"
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' \
      "$sample" "$qseqid" "$sseqid" "$stitle" "$qlen" "$slen" \
      "$align_length" "$mismatch" "$pident" \
      >> "$out_dir/blast_summary.tsv"
  done < "$sample_dir/hits.tsv"
done
