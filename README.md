# Stochastic End-to-End Latency Modeling of the IoT-Edge-Cloud Continuum

This code implements the analytical end-to-end latency models for the IoT-edge-cloud continuum presented in: 

> K. Aghababaiyan, J. Gozalvez, and B. Coll-Perales, "Stochastic End-to-End Latency Modeling of the IoT-Edge-Cloud Continuum: Impact of Jitter and Traffic Variability on Deterministic Service Provisioning," submitted to IEEE Transactions on Mobile Computing (TMC). *(Note: Links to the published version and DOI will be added here once accepted).*

**In order to comply with our sponsor guidelines, we would appreciate it if any publication using this code references the above-mentioned paper.**

## Abstract
6G will integrate communication and computing capabilities in a IoT-edge–cloud continuum, enabling nodes to distribute workloads across the continuum. To support time-sensitive services, both communications and computing latencies must be controlled. Two key sources of temporal variability are arrival-time jitter and traffic variability. They can both impact the timing at which data is generated, transmitted and processed, and the resulting fluctuations can propagate throughout the continuum, increasing latency uncertainty. This paper studies the impact of stochastic temporal variability on the ability to support end-to-end deterministic service levels across the continuum. To this end, we present a novel queueing-based end-to-end latency model for the continuum, which we openly release. The model jointly captures computing and communication latency, and characterizes the complete end-to-end latency distribution, including tail latency. Our analysis shows that services with stringent latency deadlines and larger computing demands are more sensitive to temporal variabilities, making local execution the preferred option. In contrast, services with more relaxed deadlines are more resilient to temporal variabilities when executed locally or at the edge despite higher average and tail latencies. Edge offloading is beneficial under good cellular connectivity and increasing local processing workloads, whereas cloud execution is more sensitive to traffic variabilities because of the additional communication latency. Our analysis also shows that services offloaded are more sensitive to traffic variability than jitter due to higher communication latencies. These findings highlight that effective service offloading must jointly consider service requirements and sources of temporal variability to guarantee deterministic service levels.

## Simulation Framework
This simulation framework models the end-to-end latency of computing tasks across three deployment architectures: **Cloud**, **Edge**, and **Local**, each representing a different computing paradigm and its associated communication and processing delays.

### Architectures
*   **Cloud Architecture:** Models a complete end-to-end path that includes:
    1. Radio Access Network (RAN)
    2. Transport Network (TN)
    3. Core Network (CN)
    4. Internet
    5. A high-capacity cloud computing server cluster
*   **Edge Architecture:** Models task execution through:
    1. Radio Access Network (RAN)
    2. An edge computing server
*   **Local Architecture:** Represents on-device execution using the local CPU, where different background CPU occupancy ratios are considered to capture varying processing conditions.

### Main Scripts
All system and network parameters are explicitly configured within the main script of each architectural model:
*   `cloud_main.m`
*   `edge_main.m`
*   `local_main.m`

### Parameters
These parameters include:
1.  The number of CPU cores (`sys.num_cores`)
2.  CPU clock frequency in GHz (`sys.core_cpu_GHz`)
3.  Background CPU utilization ratio (`sys.busy_Ratio`)
4.  Task computing demand in million CPU cycles (`sys.param_mcycles`)
5.  Task input data size in bits (`sys.param_Size`)
6.  Network-related parameters define the wireless channel bandwidth (`phy.BW`)
7.  Average signal-to-noise ratio (`phy.Gbar_dB`)
8.  Transport and core network link capacities (`net.c_TN_bps` and `net.c_CN_bps`)
9.  Physical link distances (`net.d_TN` and `net.d_CN`)
10. Signal propagation speed (`net.v_prop`)

## Evaluation
Furthermore, the framework evaluates system performance under a range of operational scenarios. For representative baseline and stress-test configurations, the Probability Density Function (PDF) and Cumulative Distribution Function (CDF) of the end-to-end latency have been pre-computed and stored. These saved latency distributions enable direct comparison of key statistical metrics, including the mean, 90th percentile, and 99th percentile latencies, across the three execution architectures.

## Contact
Feel free to contact the corresponding author Dr. Keyvan Aghababaiyan (kaghababaiyan@umh.es) if you have any questions regarding the evolution or implementation of these models.

## License
This code is licensed under the Apache License, Version 2.0.
