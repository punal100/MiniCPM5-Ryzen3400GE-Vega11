# MiniCPM5-Ryzen3400GE-Vega11 — Setup 1/3 (CPU + iGPU): Looped MiniCPM5-15B-A2.5B on 35W AMD Ryzen 5 PRO 3400GE + Vega 11 (16 GB RAM)

Portable Windows x64 (`Win64 Vulkan 1.4` + `AVX2/FMA/F16C`) deployment and verified benchmarks for **OpenBMB `MiniCPM5-15B-A2.5B`** (Looped Transformer `L12..17`, `T=2`, Lossless Set 1 BF16→F16 Coda Overlay, `think_budget=700`) on an ultra-budget 35W **AMD Ryzen 5 PRO 3400GE** (`4C/8T`) with **16 GB DDR4-2133** (`13.92 GiB` usable OS RAM + `2 GB` UMA, `8,920 MiB` Vulkan shared heap) and **AMD Radeon Vega 11 (`fp16=1`, `uma=1`)**.

> **AMD Ryzen 5 PRO 3400GE Multi-Setup Series:**
> - **Setup 1 — CPU + iGPU (this repo):** [punal100/MiniCPM5-Ryzen3400GE-Vega11](https://github.com/punal100/MiniCPM5-Ryzen3400GE-Vega11)
> - **Setup 2 — CPU + GPU (Quadro P600 2 GB):** [punal100/MiniCPM5-QuadroP600-2GB](https://github.com/punal100/MiniCPM5-QuadroP600-2GB)
> - **Setup 3 — CPU + iGPU + GPU (3-Way Heterogeneous):** [punal100/MiniCPM5-Ryzen3400GE-Vega11-QuadroP600](https://github.com/punal100/MiniCPM5-Ryzen3400GE-Vega11-QuadroP600)
> - **Engine Patches & Jetson Reference:** [punal100/MiniCPM5-Jetson-Orin-Looped-512K](https://github.com/punal100/MiniCPM5-Jetson-Orin-Looped-512K)
> - **Pre-trained Binary Adapters & Overlays:** [punalmanalan/MiniCPM5-15B-A2.5B-Jetson-Looped-Adapters](https://huggingface.co/punalmanalan/MiniCPM5-15B-A2.5B-Jetson-Looped-Adapters)

## Verified Full-42 & Quick-16 Gatekeeper Results (`MiniCPM5-15B-A2.5B-Q4_K_M.gguf` + `jetson_sb_gen2` + Set 1 BF16 + `tb=700`)

| Configuration | Backend / Layer Placement | Suite | Score | Breakdown | Mean `pp` | Mean `tg` (Peak) | Cycle % | Mean `rep8` | JSON Artifact |
|---|---|---|:---:|---|---:|---:|:---:|:---:|---|
| **`vega11_vk24_unified_loop` (Recommended)** | **Vega 11 Vulkan (`24/28` MoE + ALL dense & ALL `blk.12..17` on GPU; only tail `blk.24..27` MoE on CPU)** | **True Full-42** | **`39/42` (92.9%)** | `11/12` Math · `9/10` Code · `11/12` Hallu (`0` hallu) · **`8/8` Repeat** | **`19.91 tok/s`** | **`9.09 tok/s`** (**`10.00`**) | **`0.0%`** | `0.031` | [`amd_3400ge_vega11_vk24_unified_loop_jetson_sb2_set1_tb700_full42.json`](./benchmarks/amd_3400ge_vega11_vk24_unified_loop_jetson_sb2_set1_tb700_full42.json) |
| **`cpu_avx2_t8` (Pure CPU Fallback)** | **Pure CPU AVX2 (`-dev none -ngl 0 -t 8`; ALL `blk.12..17` on CPU)** | **Quick-16** | **`14/16` (87.5%)** | `3/4` Math · `3/4` Code · `4/4` Hallu · `4/4` Repeat | `15.60 tok/s` | `7.76 tok/s` | **`0.0%`** | `0.024` | [`amd_3400ge_cpu_avx2_quick16.json`](./benchmarks/amd_3400ge_cpu_avx2_quick16.json) |
| `vega11_vulkan_dense_t8` *(Do NOT use for Looped)* | Dense + Loop `L12..17` on Vega 11, routed MoE `L0..27` on CPU *(splits `blk.12..17`!)* | Quick-16 | ❌ `5–6/16` | Degrades under cross-backend `L12..17` split | `18.08 tok/s` | `6.73–7.42 tok/s` | `44–50%` | high | [`amd_vulkan_cpu_bench_v2.json`](./benchmarks/amd_vulkan_cpu_bench_v2.json) |

## Critical Architectural Insight — The Unified-Loop Multi-Backend Rule
1. **Never Split `blk.12..17` Across GPU and CPU:** Offloading all routed MoE experts (`-ot "\.ffn_.*_exps\.weight=CPU"`) while keeping dense attention and `minicpm5-loop.h` adapters on Vulkan GPU splits the 6 looped layers (`blk.12..17`) across two backends and degrades multi-step hard reasoning (`5–6/16`, `44–50%` cycles).
2. **`VK24` Unified-Loop Unlocks Both Maximum Speed AND Accuracy on Vega 11:** Because the 16 GB Ryzen 5 PRO 3400GE exposes an `8,920 MiB` Vulkan UMA heap (`fp16=1`), offloading **only the final 4 tail MoE layers** (`-ot "blk\.(2[4-7])\.ffn_.*_exps\.weight=CPU"`) keeps **100% of `blk.0..23` (including ALL of `blk.12..17`!) GPU-resident on Vega 11**. That single change jumped accuracy from `~35%` to **`39/42 (92.9%, 0.0% cycles, 8/8 Repeat, 9/10 Code, 11/12 Math)`** AND lifted decode speed to **`9.09 tok/s` avg (`10.00 tok/s` peak, `19.91 tok/s` prefill)** on a 35W 2019 APU!
3. **Zero-GPU Pure CPU Fallback:** Passing `-PureCpu` (`-dev none -ngl 0 -t 8`) keeps all 28 layers on CPU AVX2 and achieves **`14/16 (87.5%)`, `0.0%` cycles, `7.76 tok/s`**.

## Quick Launch (Portable Windows x64 — Zero System Installs Required)
See [`launch_vega11_looped.ps1`](./launch_vega11_looped.ps1) (defaults to `VK24` Unified-Loop; pass `-PureCpu` for AVX2-only mode).
