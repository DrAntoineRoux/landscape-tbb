# LANDSCAPE: transbronchial biopsy cluster tool

Online tool that assigns a lung allograft transbronchial biopsy to one of six histological clusters from seven lesions, and shows the hazard ratios for graft loss and death attached to each cluster.

Tool: https://drantoineroux.github.io/landscape-tbb/

Archive (all versions): [doi:10.5281/zenodo.25215700](https://doi.org/10.5281/zenodo.25215700)

## Reference
LANDSCAPE study, manuscript under review. The link to the published article will be added here.

## Method
- Derivation cohort: 4,820 transbronchial biopsies, Hôpital Foch.
- Clusters: hierarchical clustering on principal components of seven binary lesions.
- A lesion combination observed in the cohort gets the cluster of those biopsies (each observed combination maps to one cluster only). A combination never observed gets the cluster with the nearest centre in the multiple-correspondence space, and is flagged in the tool.
- Hazard ratios: time-dependent Cox models, cluster 1 as reference.

## Warning
The histological clusters presented here were derived from a single-center cohort and have not yet been externally validated. Cluster assignment and associated prognostic estimates are not currently generalizable beyond this cohort. Results are provided for informational and educational purposes only, and should not be used to guide clinical decisions at other institutions.

## Files
- `index.html`: the tool, a single self-contained page.
- `shiny/`: equivalent R Shiny app (`app.R`, `cluster_lookup.csv`, `cluster_profiles.csv`).
