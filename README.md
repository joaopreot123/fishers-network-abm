# Network Density and the Tragedy of the Commons

Agent-based simulation of a common-pool fishery, built for **Institutional Economics** at Vrije Universiteit Amsterdam, 2025.

Extends the classic Fishers model with a social network layer to examine how network density (connections per fisher) and population size affect whether a fishing community overshoots the resource, under logistic fish-stock growth with explicit sustainability criteria.

## What's here

- `fishers_network_model.nlogo`: the final model (NetLogo 6.4.0), with a social network layer over the fisher population
- `fishers_base_model.nlogo`: the baseline model without the network layer, for comparison
- `analysis.R`: analysis of the BehaviorSpace experiment results: success rates by network density, binomial confidence intervals, and logistic regressions
- `data/`: BehaviorSpace exports from the network model runs
- `success_rate_by_density.png`: sustainability success rate by connections per fisher

## Running it

Open either `.nlogo` file in [NetLogo](https://ccl.northwestern.edu/netlogo/) (6.4.0 or later). The BehaviorSpace experiment used for the results is saved in the network model.

For the analysis, point `file_path` at the top of `analysis.R` to a BehaviorSpace **table** export (the script expects the table format; `data/` holds the spreadsheet-format exports of the same runs).
