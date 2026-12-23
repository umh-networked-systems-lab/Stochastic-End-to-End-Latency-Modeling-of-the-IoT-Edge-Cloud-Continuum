# Stochastic End-to-End Latency Modeling of the IoT-Edge-Cloud Continuum

This repository provides the open-source MATLAB implementation of the analytical end-to-end latency models for the IoT–edge–cloud continuum presented in:

> K. Aghababaiyan, J. Gozalvez, and B. Coll-Perales, "Stochastic End-to-End Latency Modeling of the IoT-Edge-Cloud Continuum: Impact of Jitter and Traffic Variability on Deterministic Service Provisioning," submitted to *IEEE Transactions on Network Science and Engineering (TNSE)*. *(Links to the published version and DOI will be added upon acceptance.)*

**In order to comply with our sponsor guidelines, please cite the above-mentioned paper in any publication that uses this code.**

## Abstract
6G will integrate communication and computing capabilities in an IoT-edge–cloud continuum, enabling distributed workload execution. Supporting time-sensitive services requires controlling both communication and computing latencies against arrival-time jitter and traffic variability, which perturb data generation, transmission, and processing and propagate latency uncertainty. This paper studies the impact of stochastic temporal variability on end-to-end deterministic service provisioning across the continuum. To this end, we present and openly release a novel queueing-based latency model that jointly captures communication and computing latencies and characterizes the complete latency distribution, including tail latency. Our analysis shows that services with stringent deadlines and larger computing demands are highly sensitive to temporal variability, favoring local execution, whereas those with relaxed deadlines remain resilient locally or at the edge despite higher average and tail latencies. Edge offloading benefits from good cellular connectivity and growing local workloads, whereas cloud execution is more sensitive to traffic variability due to additional communication latency. Under the evaluated regimes, bursty traffic variability degrades performance more than jitter due to burst accumulation and communication latency. These findings highlight that effective offloading must jointly consider service requirements and temporal variability to guarantee deterministic service levels.

## Framework Overview
The framework analytically computes the complete end-to-end latency Probability Density Function (PDF), Cumulative Distribution Function (CDF), tail percentiles (90th and 99th), mean latency, and deadline satisfaction probability across three execution architectures under two sources of stochastic temporal variability: **arrival-time jitter** ($C_J = \sigma_J / T$) and **bursty traffic rate variability** ($C_V = \sigma_V / \lambda_V$).

### Architectures
* **Cloud Architecture:** Models the complete uplink–compute–downlink end-to-end path:
  1. Radio Access Network (RAN: GI/G/1 uplink, M/G/1 downlink with Rayleigh fading)
  2. Hierarchical Transport Network (TN: multi-hop M/M/1 uplink, GI/M/1 + M/M/1 downlink)
  3. Core Network (CN: M/D/1 uplink, G/D/1 downlink)
  4. Wide-Area Internet (empirical Weibull uplink and downlink transit legs)
  5. Multi-unit Cloud Computing cluster (GI/M/m queue)
* **Edge Architecture:** Models uplink RAN transmission, multi-core Edge Computing (GI/M/m queue), and downlink RAN return transmission.
* **Local Architecture:** Models on-device execution as a GI/M/1 queue with configurable background processor occupancy ratios.

## Repository Structure

```text
.
├── J/                                            # Arrival-Time Jitter (C_J) models
│   ├── main_cloud_jitter.m                       # Entry point: Cloud E2E latency under jitter
│   ├── main_edge_jitter.m                        # Entry point: Edge E2E latency under jitter
│   ├── main_local_jitter.m                       # Entry point: Local latency under jitter
│   ├── cloud_simulate_model_jitter.m             # Analytical Cloud E2E solver
│   ├── build_phy_pdf_cloud_jitter.m              # RAN fading transmission-time PDF (Cloud)
│   ├── build_systemA_case_PHY_cloud_jitter.m     # RAN uplink/downlink queueing model (Cloud)
│   ├── build_core_transport_exact_cloud_jitter.m # TN and CN latency distributions
│   ├── build_internet_return_path_cloud_jitter.m # Empirical Weibull Internet & return path
│   ├── conv_full_cloud_jitter.m                  # Numerical PDF convolution across hops
│   ├── shift_pdf_cloud_jitter.m                  # Deterministic propagation/processing shift
│   ├── cloud_plot_cdf_jitter.m                   # Cloud E2E latency CDF plotting
│   ├── edge_simulate_model_jitter.m              # Analytical Edge E2E solver
│   ├── edge_build_phy_jitter.m                   # RAN fading & queueing model (Edge)
│   ├── edge_get_metrics_jitter.m                 # Mean, p90, p99, and deadline metrics (Edge)
│   ├── edge_plot_cdf_jitter.m                    # Edge E2E latency CDF plotting
│   ├── local_simulate_model_jitter.m             # Analytical Local GI/M/1 solver
│   ├── build_G_M_1_System_local_jitter.m         # GI/M/1 root and latency PDF builder
│   └── local_plot_cdf_jitter.m                   # Local latency CDF plotting
└── V/                                            # Traffic Variability (C_V) models
    ├── main_cloud_variability.m                  # Entry point: Cloud E2E latency under traffic variability
    ├── main_edge_variability.m                   # Entry point: Edge E2E latency under traffic variability
    ├── main_local_variability.m                  # Entry point: Local latency under traffic variability
    ├── cloud_simulate_model_variability.m        # Analytical Cloud solver (bursty Cox/MMPP arrivals)
    ├── edge_simulate_model_variability.m         # Analytical Edge solver (bursty Cox/MMPP arrivals)
    └── local_simulate_model_variability.m        # Analytical Local solver (bursty Cox/MMPP arrivals)
```

## Quick Start (MATLAB)
1. Clone or download this repository and open MATLAB.
2. To evaluate **arrival-time jitter** ($C_J$), navigate to `J/` and run any main script:
   ```matlab
   cd J
   main_local_jitter    % Local execution
   main_edge_jitter     % Edge offloading
   main_cloud_jitter    % Cloud offloading
   ```
3. To evaluate **traffic variability** ($C_V$), navigate to `V/` and run any main script (each script automatically adds `../J` to the MATLAB path to reuse shared network and plotting modules):
   ```matlab
   cd V
   main_local_variability
   main_edge_variability
   main_cloud_variability
   ```

Each main script prints the analytical **mean latency**, **90th percentile (`p90`)**, **99th percentile (`p99`)**, and **deadline satisfaction probability (`P(<= deadline)`)** to the MATLAB console and plots the complete end-to-end latency CDF.

## Key Configurable Parameters
All computing, network, and temporal variability parameters are configured at the top of each `main_*.m` script:

* **Computing & Workload (`sys`):**
  * `sys.total_cpu_GHz` (Local): Effective aggregated onboard computing capacity in GHz (default: `12` GHz)
  * `sys.num_cores` (Edge / Cloud): Number of parallel processing units/cores ($m_e = 5$, $m_c = 25$)
  * `sys.core_cpu_GHz` (Edge / Cloud): Per-core clock speed at the edge (`4.3` GHz) or effective aggregated capacity per cloud server unit (`30.0` GHz, i.e., 30 GCycles/s)
  * `sys.busy_Ratio`: Background computing utilization ratio in `[0, 1]`
  * `sys.n_ue_share`: Number of concurrent UEs sharing the edge or cloud pool
  * `sys.mcycles` / `sys.param_mcycles`: Task computing demand per packet in MCycles
  * `sys.param_Size`, `sys.dl_size_ratio`: Uplink packet size $L$ (bits) and downlink-to-uplink packet size ratio
  * `sys.lambda`, `sys.deadline_ms`: Mean packet arrival rate (packets/s) and service latency deadline (ms)
* **5G RAN, Transport, Core & Internet (`phy` in Edge scripts / `net` in Cloud scripts):**
  * `BW`, `alpha_RAN`, `Gbar_dB`, `Gmin_dB`, `rmax_bpsHz`: 5G NR channel bandwidth, per-UE RB share, mean and minimum SNR (dB), and 3GPP 64-QAM spectral efficiency cap
  * `t_proc_ul`, `t_proc_dl`: 5G NR uplink and downlink baseband/scheduling/slot-alignment latency (s)
  * `d_TN`, `c_TN_bps`, `alpha_TN`, `d_CN`, `n_CN`, `c_CN_bps`, `v_prop`, `lambda_net_base`, `coreTrans_mult`: Transport and core network distances, link capacities, allocation fractions, hop count, and fiber propagation speed
  * `k_w`, `lambda_w`: Empirical Weibull shape and scale parameters for Internet transit latency
* **Temporal Variability (`sys`):**
  * `sys.single_jitter_val` (`J/`): Normalized arrival-time jitter $C_J = \sigma_J / T \in [0, 2]$
  * `sys.cv_val`, `sys.burst_duration_ms` (`V/`): Normalized traffic rate variability $C_V = \sigma_V / \lambda_V \in [0, 2]$ and mean burst correlation time $\tau_c$ (ms)

## Contact
Feel free to contact the corresponding author, Dr. Keyvan Aghababaiyan (kaghababaiyan@umh.es), if you have any questions regarding the models or implementation.

## License
This code is licensed under the Apache License, Version 2.0.
