# Source-to-cleaned map

| Source notebook content | Cleaned location |
| --- | --- |
| Adapter trimming and RNAviralSPAdes | `scripts/01_trim_and_assemble.sbatch` |
| Taxon-limited BLAST and contig extraction | `scripts/02_identify_clrdv_contigs.sbatch` |
| RagTag and length-bin summaries | `scripts/03_scaffold_and_filter_assemblies.sbatch`, `filter_fasta_by_length.py` |
| Read-back mapping and quasispecies variants | `scripts/04_map_reads_and_call_variants.sbatch` |
| Global alignment and phylogeny | `scripts/05_align_and_infer_tree.sbatch` |
| Nextstrain metadata and Augur commands | `scripts/06_prepare_nextstrain_inputs.py`, `scripts/07_build_nextstrain.sbatch` |
| Exploratory SLIC image segmentation | `scripts/08_segment_leaf_images.py` |

