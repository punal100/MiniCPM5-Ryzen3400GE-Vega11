# MiniCPM5-15B-A2.5B on AMD Ryzen 5 PRO 3400GE + Radeon Vega 11 (Setup 1/3: CPU + iGPU)

[![Hugging Face Hub (Apache-2.0)](https://img.shields.io/badge/Hugging%20Face-MiniCPM5--Looped--15B--A2.5B%20(Apache--2.0)-FFD21E?logo=huggingface&logoColor=000)](https://huggingface.co/punalmanalan/MiniCPM5-Looped-15B-A2.5B)
[![Main Core Repo](https://img.shields.io/badge/Main%20Core%20Repo-MiniCPM5--Looped--512K-1D4ED8?logo=github)](https://github.com/punal100/MiniCPM5-Looped-512K)
[![License](https://img.shields.io/badge/License-Apache%202.0-green.svg)](LICENSE)

Portable Windows x64 (`Vulkan 1.4` + `AVX2/FMA/F16C`) deployment and verified benchmarks for running **OpenBMB `MiniCPM5-15B-A2.5B`** (15B total / 2.5B active Mixture-of-Experts) as a **34-effective-layer Looped Transformer** on a 35W **AMD Ryzen 5 PRO 3400GE** (`4C/8T`, `16 GB` DDR4-2133, `8.7 GiB` Vulkan shared GPU heap) and integrated **Radeon Vega 11** graphics—using our reversible `5.46 MiB` Looped `v1.1` adapter and `16 MiB` FP16 shared-expert overlay without modifying base `.gguf` weights.

- **Setup 1 — CPU + Integrated GPU (this repo):** [punal100/MiniCPM5-Ryzen3400GE-Vega11](https://github.com/punal100/MiniCPM5-Ryzen3400GE-Vega11)
- **Setup 2 — CPU + Dedicated 2 GB GPU (Quadro P600 CUDA):** [punal100/MiniCPM5-QuadroP600-2GB](https://github.com/punal100/MiniCPM5-QuadroP600-2GB)
- **Setup 3 — CPU + Integrated GPU + Dedicated GPU (3-Way Hybrid):** [punal100/MiniCPM5-Ryzen3400GE-Vega11-QuadroP600](https://github.com/punal100/MiniCPM5-Ryzen3400GE-Vega11-QuadroP600)
- **Engine Patches, Full Zero-Overlap Benchmarks & Training Code:** [punal100/MiniCPM5-Looped-512K](https://github.com/punal100/MiniCPM5-Looped-512K)
- **Pre-trained Looped Adapters & Overlays (~24 MB total):** [punalmanalan/MiniCPM5-Looped-15B-A2.5B](https://huggingface.co/punalmanalan/MiniCPM5-Looped-15B-A2.5B) *(100% Apache-2.0)*

---

## 1. Verified Windows x64 Vulkan Benchmarks (35W AMD Ryzen 5 PRO 3400GE + Vega 11)

All evaluations use deterministic greedy decoding (`temperature=0.0`, `700`-token thinking cap unless noted) with zero AMD-specific retraining.

| Configuration & Placement | Benchmark Suite | Score | Breakdown | Mean Prefill | Mean Decode | Repetition Loops |
| :--- | :--- | :---: | :--- | :---: | :---: | :---: |
| **4-Bit (`Q4_K_M`, L0–22 Vega 11) + Looped `v1.1` (`5.46 MiB`) — Recommended** | **42-Task Local Suite** | **`40/42` (95.2%)** | **`12/12` Math** · `8/10` Code · **`12/12` Abstention · `8/8` Anti-Rep** | `19.8 tok/s` | **`9.63 tok/s`** | **`0.0%`** |
| **4-Bit (`Q4_K_M`, L0–22 Vega 11) + Looped `v1.1` (`5.46 MiB`) — Recommended** | **100 Unseen Code & Math** | **`69/100` (69.0%)** | `41/56` Coding · `16/22` Math · `9/16` Abstain · `3/6` QA (`0` timeouts) | — | — | — |
| **4-Bit (`Q4_K_M`, L0–22 Vega 11) + Looped `v1.1` (`5.46 MiB`) — Recommended** | **32-Task Honesty / Budget Scaling** | `21/32` · **`32/32` (100%)** | `0%` false refusals (`4` loops vs. Stock `9` loops) · **`32/32 (0 loops)`** `256→4K` | — | — | **`0.0%`** (`256→4K`) |
| **4-Bit (`Q4_K_M`, L0–22 Vega 11) + Looped RL-Only** | **42-Task Local Suite** | **`42/42` (100.0%)** | **`12/12` Math · `10/10` Code · `12/12` Abstention · `8/8` Anti-Rep** | `19.9 tok/s` | **`9.64 tok/s`** | **`0.0%`** |
| **4-Bit (`Q4_K_M`, L0–22 Vega 11) + Looped RL-Only** | **48 & 100 Unseen / Honesty** | **`38/48` (79.2%)** · **`74/100`** · **`23/32`** | **`24/28` (`85.7%`)** coding (`48`) · **`71–74/100`** (`0` timeouts) · **`23/32`** (`0%` false refusals) | — | — | Low |
| *Stock 4-Bit (`Q4_K_M`, 28L non-looped ablation on same AMD PC)* | *48 Unseen Code & Math* | *`33/48` (68.8%)* | *Direct ablation: **`-6.2` to `-10.4 pp`** behind Looped 34L adapters* | — | — | **`43.8%` (`21/48`)** |
| **3-Bit (`Q3_gud`, 100% GPU-resident on Vega 11)** | **42-Task / 48 & 100 Unseen** | **`39/42`** · `33/48` · `63/100` | Matches exact `39/42` 3-bit score on Jetson & Mac M1 (`0` timeouts) | — | **`10.63 tok/s`** | **`0.0%`** |
| **2-Bit (`IQ2_M`, 100% GPU-resident on Vega 11)** | **42-Task / 48 & 100 Unseen** | `34/42` · `33/48` · `61/100` | `12/12` Abstention (`0` timeouts) | **`24.3 tok/s`** | **`10.48 tok/s`** | **`0.0%`** |
| **Pure CPU Fallback (`AVX2`, 8 threads, no GPU)** | **16-Task Hard Subset** | **`14/16` (87.5%)** | `3/4` Math · `3/4` Code · `4/4` Abstention · `4/4` Anti-Rep | `15.6 tok/s` | `7.76 tok/s` | **`0.0%`** |
| *Split-Loop Offload (Do NOT use)* | *16-Task Hard Subset* | *`5–6/16` (Degraded)* | *Splitting looped layers 12–17 across CPU & GPU breaks reasoning* | *`18.1 tok/s`* | *`6.7–7.4 tok/s`* | *`44–50%`* |

---

## 2. Model Landscape & Precision Comparison

On a 35W APU with `16 GB` DDR4 (`8.7 GiB` Vulkan heap), original BF16 (`28.0 GiB`) and 2× larger models (`Qwen4-35B-A3B`, `Gemma 4 26B / 31B`, `Qwen3.5/3.6/3.8-27B`) exceed memory limits, while stock 4-bit `MiniCPM5-15B` hits **`43.8%` repetition loops** on unseen coding & math tasks—which our `5.46 MiB` Looped `v1.1` adapter resolves cleanly.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/model_landscape_comparison_dark.png">
    <source media="(prefers-color-scheme: light)" srcset="assets/model_landscape_comparison_light.png">
    <img src="assets/model_landscape_comparison_light.png" alt="Model Landscape: Base Capability Density and Weight Footprint" width="100%">
  </picture>
</p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/blind_vault_rc1_4k_fleet_dark.png">
    <source media="(prefers-color-scheme: light)" srcset="assets/blind_vault_rc1_4k_fleet_light.png">
    <img src="assets/blind_vault_rc1_4k_fleet_light.png" alt="Extended 4K Reasoning Scaling and Cross-Silicon Portability" width="100%">
  </picture>
</p>

| Model / Precision Tier | Params (Total / Active) | Weight Size *(4-Bit)* | Fits `16 GB` Vega 11 APU? | Verified Standing |
| :--- | :---: | :---: | :---: | :--- |
| **Ours: `MiniCPM5-15B` 4-Bit Looped `v1.1`** | **`15B` / `2.5B`** MoE | **`8.58 GiB`** | **Yes** (`9.63 tok/s`, L0–22 GPU) | Sweeps stock 4-bit **`11–0–1`** on 12 zero-overlap benchmarks (`2.90×` Olympiads, `-29 pp` SimpleQA hallucinations); wins `4/7` at `4K` cap; eliminates stock `43.8%` AMD loop rate. |
| `MiniCPM5-15B` Original BF16 / 8-Bit (`Q8_0`) | `15B` / `2.5B` MoE | `28.0 GiB` / `14.9 GiB` | No (BF16) / CPU-bound (`Q8_0`) | Official BF16 unconstrained: `97.3%` AIME '25, `95.8%` AIME '26, `82.1%` LCB v6, `64.4` 36-bench avg. |
| `Qwen3.5-9B` / `Gemma 4 12B` *(similar size)* | `9B–12B` Dense | `18–24 GiB` (`5.5–7.5 GiB`) | Yes (`4-bit`, slower dense decode) | Official BF16 36-bench avg: `53.7` (`Qwen3.5-9B`), `51.9` (`Gemma 4 12B`). |
| `Gemma 4 26B-A4B` / `Qwen3.5–3.6 35B-A3B` | `26B–35B` / `3–3.8B` MoE | `48–70 GiB` (`15–20 GiB`) | Exceeds `16 GB` RAM + OS | Official BF16 36-bench avg: `55.1` (`Gemma 4 26B`), `58.7–59.9` (`Qwen3.5/3.6 35B`). |
| `Qwen4-35B-A3B` *(Dec 2026)* | `35B` / `3B` MoE *(+20B n-gram)* | `105.8 GiB` *(split `16–20 GiB`)* | No (`24–32+ GB` RAM) | Official BF16: `86.9` GPQA, `61.8` DeepSWE v1.1, `51.7` NL2Repo. |
| `Qwen3.5/3.6/3.8-27B` / `Gemma 4 31B` / `Gemma 3 27B` | `27B–31B` Dense | `54–58 GiB` (`16–18 GiB`) | No (`24+ GB` RAM) | Official BF16: `63.0–63.2` avg (`Qwen3.5/3.6-27B`); `89.2` GPQA & `90.3` LCB v6 (`Qwen3.8-27B`); `89.2` AIME '26 (`Gemma 4 31B`). |

*See the [main core repository](https://github.com/punal100/MiniCPM5-Looped-512K) for complete 12-benchmark zero-overlap tables (`700`-token & `4K` budgets) and official model-card citations.*

---

## 3. Key Architectural Insight: Keep Looped Layers 12–17 on One Backend

1. **Never Split the Looped Core (Layers 12–17) Across CPU and GPU:** Offloading MoE experts to CPU while leaving dense attention and looped adapters on GPU splits layers 12–17 across two backends, collapsing accuracy (`5–6/16`, `44–50%` loops).
2. **Keep Layers 0–22 Together on Vega 11's Unified Vulkan Heap:** Offloading only the tail 5 MoE layers (`blk.23..27`) to CPU keeps **100% of layers 0–22—including the entire looped core (layers 12–17)—on the integrated GPU**, hitting **`42/42 (100%, 0% loops)`** at `9.64 tok/s` on a 35W desktop APU.
3. **100% GPU-Resident 3-Bit (`Q3_gud`) Matches Jetson & Mac M1 Exactly:** At `6.35 GiB`, 3-bit fits completely inside Vega 11's `8.7 GiB` Vulkan heap with zero CPU tail offload (`39/42` at `10.63 tok/s`).

## Quick Launch (Portable Windows x64 — Zero System Installs)
See [`launch_vega11_looped.ps1`](./launch_vega11_looped.ps1) (pass `-PureCpu` for pure AVX2 CPU mode).

---

## Licenses & Attribution

- **Repository, Commercial-Safe Adapters (minicpm5_loop_a2_c1_s0240.loopbin, spsa_v1.loopbin), & FP16 Overlay (ovl_set1_shexp20_27_bf16.f16ovl):** [Apache License 2.0](LICENSE) — available on the main hardware-agnostic hub [**punalmanalan/MiniCPM5-Looped-15B-A2.5B**](https://huggingface.co/punalmanalan/MiniCPM5-Looped-15B-A2.5B) and core repo [**punal100/MiniCPM5-Looped-512K**](https://github.com/punal100/MiniCPM5-Looped-512K).
- **Base Model:** [OpenBMB MiniCPM5-15B-A2.5B](https://huggingface.co/openbmb/MiniCPM5-15B-A2.5B) (Apache-2.0).
- **Legacy Stage 3 Research Preview (1.1, CC-BY-NC-4.0 — Non-Commercial Research Only):** Benchmarks citing 1.1 (minicpm5_loop_rc1_opsd_r16_s400.loopbin), jetson_stageb_v1, or 
lvr_v1 refer to non-commercial research-only checkpoints archived at [punalmanalan/MiniCPM5-15B-A2.5B-Jetson-Looped-Adapters](https://huggingface.co/punalmanalan/MiniCPM5-15B-A2.5B-Jetson-Looped-Adapters). For commercial deployments, use the 100% Apache-2.0 Stage 4 stack from [punalmanalan/MiniCPM5-Looped-15B-A2.5B](https://huggingface.co/punalmanalan/MiniCPM5-Looped-15B-A2.5B).
