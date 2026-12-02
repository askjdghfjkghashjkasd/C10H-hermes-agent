# rerun-demo.ps1 — 一条命令补齐 C10H 的 demo 证据
# 用法：powershell -ExecutionPolicy Bypass -File demos/rerun-demo.ps1
# 前置：.env 中至少有一个有效模型密钥（hermes doctor 的 API Connectivity 段无 ✗）

$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $PSScriptRoot
$log  = Join-Path $PSScriptRoot 'demo-run.log'
$usage = Join-Path $PSScriptRoot 'usage-02.json'

function Write-Section([string]$title) {
    $line = "`n===== $title  [$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')] ====="
    Write-Host $line -ForegroundColor Cyan
    Add-Content -Path $log -Value $line -Encoding UTF8
}

function Invoke-Hermes([string]$label, [string[]]$args) {
    Write-Section $label
    $out = & hermes @args 2>&1 | Out-String
    Write-Host $out
    Add-Content -Path $log -Value $out -Encoding UTF8
    return $out
}

"" | Set-Content -Path $log -Encoding UTF8
Write-Host "日志：$log"

# 1) 自证与环境
Invoke-Hermes 'hermes --version' @('--version') | Out-Null
Invoke-Hermes 'hermes status'    @('status')    | Out-Null
Invoke-Hermes 'hermes doctor'    @('doctor')    | Out-Null

# 2) 推理 demo（一次最小提问，带 usage 记录）
$prompt = '用三句话解释：AI Agent 的 tool calling 是什么，为什么它比纯文本生成更适合做工程任务。'
$out = Invoke-Hermes 'hermes -z <最小提问>' @('-z', $prompt, '--usage-file', $usage)

# 3) 判定
Write-Section '判定'
if (Test-Path $usage) {
    $u = Get-Content $usage -Raw | ConvertFrom-Json
    $verdict = if ($u.completed -eq $true) { "PASS: 推理链路可用，tokens=$($u.input_tokens)/$($u.output_tokens)" }
               else { "FAIL: 推理仍受阻（failed=$($u.failed), api_calls=$($u.api_calls)）。检查 .env 中密钥有效性。" }
} else {
    $verdict = 'FAIL: 未生成 usage 文件，检查 hermes 是否在 PATH 中。'
}
Write-Host $verdict -ForegroundColor Yellow
Add-Content -Path $log -Value $verdict -Encoding UTF8

if ($verdict -like 'PASS*') {
    Write-Host "`n完成：把 demos/usage-02.json 与 demo-run.log 一并提交，即可作为推理 demo 证据。" -ForegroundColor Green
} else {
    Write-Host "`n下一步：运行 'hermes model' 换 provider/填有效密钥，再执行本脚本。" -ForegroundColor Yellow
}
