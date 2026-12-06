param(
    [string]$Workspace = "C:\llm_workspace",
    [string]$VulkanDevice = "Vulkan1",
    [int]$Threads = 8,
    [int]$ThinkBudget = 0,
    [int]$Port = 8080,
    [switch]$PureCpu
)

$env:LLAMA_MINICPM5_LOOP_ADAPTER = Join-Path $Workspace "checkpoints\minicpm5_loop_12_18_t2_best.loopbin"
$env:LLAMA_WSP_F16_OVERLAY = Join-Path $Workspace "overlays\ovl_set1_shexp20_27_bf16.f16ovl"
$env:LLAMA_MINICPM5_LOOP_HARD_EE_COS = "0.0"
$env:LLAMA_MINICPM5_LOOP_HARD_EE_THINK_ONLY = "1"
if ($ThinkBudget -gt 0) {
    $env:LLAMA_MINICPM5_THINK_BUDGET = "$ThinkBudget"
} else {
    Remove-Item Env:LLAMA_MINICPM5_THINK_BUDGET -ErrorAction SilentlyContinue
}

# CRITICAL UNIFIED-LOOP RULE:
# Never split blk.12..17 (the Looped layers) across GPU and CPU!
# Default Vega 11 VK24 mode keeps 24/28 MoE layers (including ALL of blk.12..17) GPU-resident on Vega 11 UMA
# and offloads only the final 4 tail layers blk.24..27 MoE experts to CPU (~9.2-10.0 tok/s).
# Pass -PureCpu for 100% CPU AVX2 execution (7.76 tok/s, 14/16 verified, 0% cycles).
if ($PureCpu) {
    & (Join-Path $Workspace "bin-vulkan\llama-server.exe") `
        -m (Join-Path $Workspace "models\MiniCPM5-15B-A2.5B-Q4_K_M.gguf") `
        -a MiniCPM5-15B-A2.5B --host 127.0.0.1 --port $Port `
        -dev none -ngl 0 -t $Threads `
        -b 256 -ub 128 -c 4096 -ctk q8_0 -ctv q8_0 -fa on -fit off -np 1 `
        --cache-ram 0 --ctx-checkpoints 0 --min-p 0 --jinja
} else {
    & (Join-Path $Workspace "bin-vulkan\llama-server.exe") `
        -m (Join-Path $Workspace "models\MiniCPM5-15B-A2.5B-Q4_K_M.gguf") `
        -a MiniCPM5-15B-A2.5B --host 127.0.0.1 --port $Port `
        -dev $VulkanDevice -ngl 99 -t $Threads `
        -b 256 -ub 128 -c 4096 -ctk q8_0 -ctv q8_0 -fa on -fit off -np 1 `
        -ot "blk\.(2[4-7])\.ffn_.*_exps\.weight=CPU" `
        --cache-ram 0 --ctx-checkpoints 0 --min-p 0 --jinja
}
