# MiniCPM5-Ryzen3400GE-Vega11 — Setup 1/3 (CPU + Integrated GPU): Looped 15B MiniCPM5 on a 35W AMD Ryzen 5 PRO 3400GE

Portable Windows x64 (`Vulkan 1.4` + `AVX2/FMA/F16C`) deployment and verified benchmarks for **OpenBMB `MiniCPM5-15B-A2.5B`** (34-effective-layer Looped Transformer + 16 MB lossless 16-bit shared-expert overlay + 700-token reasoning budget + anti-empty-answer guard) on a budget 35W **AMD Ryzen 5 PRO 3400GE** (`4C/8T`) with **16 GB DDR4-2133** (`8.7 GiB` Vulkan shared GPU memory) and integrated **AMD Radeon Vega 11** graphics.

> **AMD Ryzen 5 PRO 3400GE Multi-Setup Series:**
> - **Setup 1 — CPU + Integrated GPU (this repo):** [punal100/MiniCPM5-Ryzen3400GE-Vega11](https://github.com/punal100/MiniCPM5-Ryzen3400GE-Vega11) (**`41/42 = 97.6%`**, **`37/48 = 77.1%` unseen**, `9.6–10.6 tok/s`)
> - **Setup 2 — CPU + Dedicated 2 GB GPU (Quadro P600):** [punal100/MiniCPM5-QuadroP600-2GB](https://github.com/punal100/MiniCPM5-QuadroP600-2GB)
> - **Setup 3 — CPU + Integrated GPU + Dedicated GPU (3-Way Hybrid):** [punal100/MiniCPM5-Ryzen3400GE-Vega11-QuadroP600](https://github.com/punal100/MiniCPM5-Ryzen3400GE-Vega11-QuadroP600)
> - **Engine Patches & Jetson Reference Stack:** [punal100/MiniCPM5-Jetson-Orin-Looped-512K](https://github.com/punal100/MiniCPM5-Jetson-Orin-Looped-512K)
> - **Pre-trained Looped Adapters & Overlays:** [punalmanalan/MiniCPM5-15B-A2.5B-Jetson-Looped-Adapters](https://huggingface.co/punalmanalan/MiniCPM5-15B-A2.5B-Jetson-Looped-Adapters)

---

## Verified Windows x64 Vulkan Benchmarks (35W AMD Ryzen 5 PRO 3400GE + Vega 11)

All accuracy runs use deterministic decoding (`temperature=0.0`, `max_tokens=1024`) with a 700-token reasoning budget.

| Quantization & Placement | Benchmark Suite | Score | Breakdown | Mean Prefill | Mean Decode | Repetition Cycles |
|---|---|---:|---|---:|---:|:---:|
| **4-bit (`Q4_K_M`, Layers 0–22 on Vega 11, tail 23–27 MoE on CPU, RLVR v2 Adapter — Recommended)** | **42-Task Suite** | **`41/42` (97.6%)** | **`12/12` Math** · `9/10` Code · **`12/12` No-Hallucination** · **`8/8` Anti-Repetition** | `19.9 tok/s` | **`9.62 tok/s`** | **`0.0%`** |
| **4-bit (`Q4_K_M`, Layers 0–22 on Vega 11, RLVR v2 Adapter)** | **48 Unseen Tasks** | **`37/48` (77.1%)** | **`21/24` Python Assert** · **`3/4` Stdio (`85.7%` coding)** · `6/10` Math · `7/10` Grounded QA/Abstain (`0` timeouts) | — | — | — |
| **4-bit (`Q4_K_M`, Layers 0–22 on Vega 11, RLVR v2 Adapter)** | **100 Unseen Tasks** | `69/100` (69.0%) | `40/52` Python Assert · **`3/4` Stdio** · `15/22` Math · `11/22` Grounded QA/Abstain (`0` timeouts) | — | — | — |
| **4-bit (`Q4_K_M`, Layers 0–22 on Vega 11, initial v2 Adapter)** | **42-Task Suite** | `40/42` (95.2%) | `11/12` Math · **`10/10` Code** · **`12/12` No-Hallucination** · `7/8` Anti-Repetition | `20.0 tok/s` | `9.77 tok/s` | **`0.0%`** |
| **4-bit (`Q4_K_M`, Layers 0–22 on Vega 11, initial v2 Adapter)** | **48 Unseen Tasks** | `35/48` (72.9%) | `20/24` Python Assert · `3/4` Stdio · `6/10` Math · `6/10` Grounded QA/Abstain (`0` timeouts) | — | — | — |
| **4-bit (`Q4_K_M`, Layers 0–22 on Vega 11, initial v2 Adapter)** | **100 Unseen Tasks** | **`74/100` (74.0%)** | `41/52` Python Assert · `3/4` Stdio · `17/22` Math · `13/22` Grounded QA/Abstain (`0` timeouts) | — | — | — |
| **3-bit (`Q3_gud`, 100% GPU-resident on Vega 11)** | **42-Task Suite** | **`39/42` (92.9%)** | `10/12` Math · `9/10` Code · **`12/12` No-Hallucination** · **`8/8` Anti-Repetition** | — | **`10.63 tok/s`** | **`0.0%`** |
| **3-bit (`Q3_gud`, 100% GPU-resident on Vega 11)** | **48 Unseen Tasks** | **`33/48` (68.8%)** | `20/24` Python Assert · `2/4` Stdio · `5/10` Math · `6/10` Grounded QA/Abstain (`0` timeouts) | — | — | — |
| **3-bit (`Q3_gud`, 100% GPU-resident on Vega 11)** | **100 Unseen Tasks** | **`63/100` (63.0%)** | `37/52` Python Assert · `2/4` Stdio · `14/22` Math · `10/22` Grounded QA/Abstain (`0` timeouts) | — | — | — |
| **2-bit (`IQ2_M`, 100% GPU-resident on Vega 11)** | **42-Task Suite** | **`34/42` (81.0%)** | `8/12` Math · `7/10` Code · **`12/12` No-Hallucination** · `7/8` Anti-Repetition | **`24.3 tok/s`** | **`10.48 tok/s`** | **`0.0%`** |
| **2-bit (`IQ2_M`, 100% GPU-resident on Vega 11)** | **48 Unseen Tasks** | **`33/48` (68.8%)** | `20/24` Python Assert · `2/4` Stdio · `6/10` Math · `5/10` Grounded QA/Abstain (`0` timeouts) | — | — | — |
| **2-bit (`IQ2_M`, 100% GPU-resident on Vega 11)** | **100 Unseen Tasks** | **`61/100` (61.0%)** | `35/52` Python Assert · `1/4` Stdio · `16/22` Math · `9/22` QA/Abstain (`0` timeouts) | — | — | — |
| **Pure CPU Fallback (`AVX2`, 8 threads, no GPU)** | **16-Task Hard Subset** | **`14/16` (87.5%)** | `3/4` Math · `3/4` Code · `4/4` No-Hallucination · `4/4` Anti-Repetition | `15.6 tok/s` | `7.76 tok/s` | **`0.0%`** |
| *Split-Loop Offload (Do NOT use)* | *16-Task Hard Subset* | *`5–6/16` (Degraded)* | *Splitting looped layers 12–17 across CPU & GPU breaks multi-step reasoning* | *`18.1 tok/s`* | *`6.7–7.4 tok/s`* | *`44–50%`* |

---

## Key Architectural Insight: Keep Looped Layers 12–17 on One Backend

1. **Never Split the Looped Core (Layers 12–17) Across CPU and GPU:** Offloading all Mixture-of-Experts layers to CPU while leaving dense attention and looped adapters on the GPU splits layers 12–17 across two backends, collapsing accuracy (`5–6/16`, `44–50%` repetition cycles).
2. **Keep Layers 0–22 Together on Vega 11's Unified Vulkan Heap:** Because the 16 GB Ryzen 3400GE exposes an `8,920 MiB` Vulkan unified memory heap with FP16 support, offloading only the final 5 tail MoE layers (`blk.23..27`) to CPU keeps **100% of layers 0–22—including the entire looped core (layers 12–17)—on the integrated GPU**. With our updated RLVR looped adapter, that lifted accuracy to **`41/42 (97.6%)`** (**`12/12` Math, `9/10` Code, `12/12` No-Hallucination, `8/8` Anti-Repetition, `0.0%` cycles**) and **`37/48 (77.1%, 85.7% unseen Python coding)`** at **`9.62 tok/s`** decode on a 35W desktop APU!
3. **100% GPU-Resident 3-Bit (`Q3_gud`) Matches Jetson & Mac M1 Exactly:** At `6.35 GiB`, the 3-bit model fits completely inside Vega 11's shared heap with zero CPU tail offload, achieving **`39/42 (92.9%)` at `10.63 tok/s`**—matching our exact `39/42` 3-bit score on Jetson CUDA and MacBook Air M1 Metal!

## Quick Launch (Portable Windows x64 — Zero System Installs)
See [`launch_vega11_looped.ps1`](./launch_vega11_looped.ps1) (pass `-PureCpu` for pure AVX2 CPU mode).
