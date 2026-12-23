# Stochastic End-to-End Latency Modeling of the IoT-Edge-Cloud Continuum

This code implements the analytical end-to-end latency models for the IoT-edge-cloud continuum presented in:

> K. Aghababaiyan, J. Gozalvez, and B. Coll-Perales, "Stochastic End-to-End Latency Modeling of the IoT-Edge-Cloud Continuum: Impact of Jitter and Traffic Variability on Deterministic Service Provisioning," submitted to *IEEE Transactions on Network Science and Engineering (TNSE)*. *(Note: Links to the published version and DOI will be added here once accepted).*

**In order to comply with our sponsor guidelines, we would appreciate it if any publication using this code references the above-mentioned paper.**

## Abstract
6G will integrate communication and computing capabilities in an IoT-edge–cloud continuum, enabling distributed workload execution. Supporting time-sensitive services requires controlling both communication and computing latencies against arrival-time jitter and traffic variability, which perturb data generation, transmission, and processing and propagate latency uncertainty. This paper studies the impact of stochastic temporal variability on end-to-end deterministic service provisioning across the continuum. To this end, we present and openly release a novel queueing-based latency model that jointly captures communication and computing latencies and characterizes the complete latency distribution, including tail latency. Our analysis shows that services with stringent deadlines and larger computing demands are highly sensitive to temporal variability, favoring local execution, whereas those with relaxed deadlines remain resilient locally or at the edge despite higher average and tail latencies. Edge offloading benefits from good cellular connectivity and growing local workloads, whereas cloud execution is more sensitive to traffic variability due to additional communication latency. Under the evaluated regimes, bursty traffic variability degrades performance more than jitter due to burst accumulation and communication latency. These findings highlight that effective offloading must jointly consider service requirements and temporal variability to guarantee deterministic service levels.

## Simulation Framework
This simulation framework models the end-to-end latency of computing tasks across three deployment architectures—**Cloud**, **Edge**, and **Local**—each representing a different computing tier and its associated communication and processing delays.

### Architectures
* **Cloud Architecture:** Models a complete end-to-end path that includes:
  1. Radio Access Network (RAN)
  2. Transport Network (TN)
  3. Core Network (CN)
  4. Internet
  5. A high-capacity cloud computing server cluster
* **Edge Architecture:** Models task execution through:
  1. Radio Access Network (RAN)
  2. An edge computing server
* **Local Architecture:** Represents on-device execution using the local compute unit, where different background occupancy ratios are considered to capture varying processing workloads.

### Main Scripts
All system and network parameters are explicitly configured within the main script of each architectural model:
* `cloud_main.m`
* `edge_main.m`
* `local_main.m`

### Parameters
These parameters include:
1. Number of parallel processing units / cores (`sys.num_cores`)
2. Effective processing capacity per unit in GHz, i.e., GCycles/s (`sys.core_cpu_GHz`, representing per-core clock speed at the edge or effective aggregated multi-core/accelerated server capacity in local and cloud tiers)
3. Background computing utilization ratio (`sys.busy_Ratio`)
4. Task computing demand in million CPU cycles (`sys.param_mcycles`)
5. Task input data size in bits (`sys.param_Size`)
6. Wireless channel bandwidth (`phy.BW`)
7. Average signal-to-noise ratio (`phy.Gbar_dB`)
8. Transport and core network link capacities (`net.c_TN_bps` and `net.c_CN_bps`)
9. Physical link distances (`net.d_TN` and `net.d_CN`)
10. Signal propagation speed (`net.v_prop`)

## Evaluation
Furthermore, the framework evaluates system performance under a range of operational scenarios. For representative baseline and stress-test configurations, the Probability Density Function (PDF) and Cumulative Distribution Function (CDF) of the end-to-end latency have been pre-computed and stored. These saved latency distributions enable direct comparison of key statistical metrics, including the mean, 90th percentile, and 99th percentile latencies, across the three execution architectures.

## Contact
Feel free to contact the corresponding author Dr. Keyvan Aghababaiyan (kaghababaiyan@umh.es) if you have any questions regarding the evolution or implementation of these models.

## License
This code is licensed under the Apache License, Version 2.0.
