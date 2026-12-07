# Run the rv32ui regression in Vivado's simulator on Windows (no Linux needed).
# Open "Vivado <version> Tcl Shell" or any PowerShell where xvlog/xelab/xsim
# are on PATH (run Vivado's settings64.bat first), then from the repo root:
#   powershell -ExecutionPolicy Bypass -File scripts\xsim_regress.ps1
#   powershell -ExecutionPolicy Bypass -File scripts\xsim_regress.ps1 -Test addi
param([string]$Test = "")

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$work = Join-Path $root "build\xsim"
New-Item -ItemType Directory -Force -Path $work | Out-Null
Push-Location $work
try {
  $rtl = "riscv_pkg","alu","imm_gen","reg_file","branch_unit","control_unit","lsu","rv32i_core","memory","soc_top" |
         ForEach-Object { Join-Path $root "rtl\$_.sv" }
  & xvlog -sv @rtl (Join-Path $root "tb\tb_soc.sv") | Out-Null
  if ($LASTEXITCODE -ne 0) { throw "xvlog failed (see build\xsim\xvlog.log)" }
  & xelab tb_soc -s tb_soc_sim -timescale 1ns/1ps | Out-Null
  if ($LASTEXITCODE -ne 0) { throw "xelab failed (see build\xsim\elaborate.log)" }

  $hexDir = Join-Path $root "tests\hex"
  if ($Test) { $tests = @("rv32ui-$Test") }
  else       { $tests = Get-ChildItem "$hexDir\*.hex" | ForEach-Object { $_.BaseName } }

  $pass = 0; $fail = @()
  foreach ($t in $tests) {
    $hex    = (Join-Path $hexDir "$t.hex") -replace '\\','/'
    $tohost = (Get-Content (Join-Path $hexDir "$t.tohost")).Trim()
    $out = & xsim tb_soc_sim -R -testplusarg "hex=$hex" -testplusarg "tohost=$tohost" 2>&1 | Out-String
    $line = ($out -split "`n" | Where-Object { $_ -match '\[TB\] (PASS|FAIL)' } | Select-Object -Last 1)
    if ($line -match 'PASS') { $pass++; Write-Host "  PASS  $t" }
    else { $fail += $t; Write-Host "  FAIL  $t  $line" }
  }
  Write-Host "----------------------------------------"
  Write-Host "  $pass passed, $($fail.Count) failed"
  if ($fail.Count) { exit 1 }
} finally { Pop-Location }
