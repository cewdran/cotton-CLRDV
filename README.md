# Cotton leafroll dwarf virus (CLRDV) workflows

Sanitized, annotated workflows reconstructed from the CLRDV project notebook.
They cover short-read preprocessing, RNA viral assembly, CLRDV-contig recovery,
reference scaffolding, read-back mapping and within-sample variation,
phylogenetics, Nextstrain preparation, and an exploratory leaf-image
segmentation workflow. No publication association is claimed.

## Main workflow

1. `01_trim_and_assemble.sbatch`
2. `02_identify_clrdv_contigs.sbatch`
3. `03_scaffold_and_filter_assemblies.sbatch`
4. `04_map_reads_and_call_variants.sbatch`
5. `05_align_and_infer_tree.sbatch`
6. `06_prepare_nextstrain_inputs.py`
7. `07_build_nextstrain.sbatch`

The separate `08_segment_leaf_images.py` script preserves the notebook's image
analysis branch and is not required for the sequence workflow.

Copy `config/config.example.env` to `config/config.env`, populate the sample and
metadata templates, and review all resource requests before submitting jobs.
The archived sanitized notes preserve commands that were exploratory, repeated,
or specific to individual samples and therefore were not promoted into the main
workflow.

