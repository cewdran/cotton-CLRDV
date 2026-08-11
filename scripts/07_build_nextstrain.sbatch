#!/usr/bin/env bash
#SBATCH --job-name=clrdv_nextstrain
#SBATCH --cpus-per-task=8
#SBATCH --mem=32G
#SBATCH --time=1-00:00:00
#SBATCH --output=%x.%j.out

set -euo pipefail
config=${1:-config/config.env}
source "$config"

build_dir=${NEXTSTRAIN_BUILD_DIR:?}
data_dir="$build_dir/data"
results_dir="$build_dir/results"
mkdir -p "$results_dir" logs

augur index --sequences "$data_dir/sequences.fasta" --output "$results_dir/sequence_index.tsv"
augur align --sequences "$data_dir/sequences.fasta" \
  --output "$results_dir/aligned.fasta" --fill-gaps
augur tree --alignment "$results_dir/aligned.fasta" \
  --output "$results_dir/tree_raw.nwk"
augur refine --tree "$results_dir/tree_raw.nwk" \
  --alignment "$results_dir/aligned.fasta" \
  --metadata "$data_dir/metadata.tsv" \
  --timetree --coalescent opt --date-inference marginal \
  --output-tree "$results_dir/tree.nwk" \
  --output-node-data "$results_dir/branch_lengths.json"
augur traits --tree "$results_dir/tree.nwk" \
  --metadata "$data_dir/metadata.tsv" --columns country region \
  --output-node-data "$results_dir/traits.json"
augur export v2 --tree "$results_dir/tree.nwk" \
  --metadata "$data_dir/metadata.tsv" \
  --node-data "$results_dir/branch_lengths.json" "$results_dir/traits.json" \
  --auspice-config config/auspice_config.json \
  --output "$results_dir/clrdv.json"

