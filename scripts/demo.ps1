<#
.SYNOPSIS
    Runs the demo sequence from docs/DEMO.md step by step, for the camera.

.DESCRIPTION
    One command starts the whole on-chain demo. Each step prints the exact
    gnokey invocation it is about to run, executes it (with the DNS retry the
    onyx-1 RPC needs), shows the result, then waits for you to press Enter so
    you can narrate and refresh the browser between transactions.

    Nothing is typed on camera; nothing runs unless you ask for it.

.EXAMPLE
    # Print every step, change nothing (rehearsal / verify the script):
    powershell -NoProfile -ExecutionPolicy Bypass -File scripts\demo.ps1

.EXAMPLE
    # Actually run it while recording:
    powershell -NoProfile -ExecutionPolicy Bypass -File scripts\demo.ps1 -Execute
#>
param(
    [switch]$Execute,   # send the transactions (default: print only, spend nothing)
    [switch]$SkipTests  # skip the local `gno test` scene
)

$ErrorActionPreference = "Continue"
$env:Path = "C:\Program Files\Go\bin;$env:USERPROFILE\go\bin;$env:Path"

$PKG     = "gno.land/r/nym-deadswitch001/vault"
$CHAINID = "onyx-1"
$RPC     = "https://rpc.latest.testnets.gno.land"

$OWNER_KEY   = "dmsdeploy"   # created vault #1; also creates the on-camera vault
$NONOWNER    = "dmsdemo"     # funded, owns nothing at vault #1 -> the rejection shot
$OWNER_ADDR  = "g1ku5vp2fayf2mdz509decnlq09fsphnwl4ka7xa"
$HEIR1       = "g1d8u8jz9dd8m3c30kk5twydp4xrj8exvx646xnh"
$HEIR2       = "g16pyx2037f9hdu644wcqxd0zua83rcmfl26vxww"
$V1          = 1            # the showcase vault (Scene 2, 4, 5)
$V2          = 2            # the vault created on camera (Scene 3)

# Proven on onyx-1: gas is simulated before broadcast, so -gas-wanted must
# exceed the node's simulation or the tx fails with "out of gas ... simulation".
$GAS = @("-gas-wanted", "100000000", "-gas-fee", "5000000ugnot")

$script:step = 0

function Show-Step {
    param([string]$Title, [string]$Line)
    $script:step++
    Write-Host ""
    Write-Host ("=== STEP {0} — {1}" -f $script:step, $Title) -ForegroundColor Cyan
    Write-Host ("    > " + $Line) -ForegroundColor DarkGray
    if (-not $Execute) {
        Write-Host "    (dry run — nothing sent; add -Execute to run)" -ForegroundColor DarkYellow
    }
}

function Wait-Beat {
    # Pause between steps so the recording has a natural cut point.
    if ($Execute) { Read-Host "    [Enter] next step (Ctrl+C to stop)" | Out-Null }
}

function Invoke-Gnokey {
    param([string[]]$Argv)
    $out = ""
    for ($i = 1; $i -le 6; $i++) {
        $out = @("pass", "pass") | gnokey @Argv 2>&1 | Out-String
        if ($out -notmatch "no such host|invalid status code") { break }
        Write-Host "    (transient DNS, retry $i/6...)" -ForegroundColor DarkYellow
        Start-Sleep -Seconds 5
    }
    # Keep only the lines a viewer cares about.
    $keep = $out -split "`n" | Where-Object {
        $_ -match "OK!|HEIGHT|GAS USED|Data:|PKGPATH|panic|require at|\(\d+ int"
    } | Select-Object -First 8
    ($keep -join "`n").Trim()
}

function Send-Call {
    param([string]$Title, [string]$Func, [string[]]$FuncArgs, [string]$Signer, [string]$Send = "")
    $display = "gnokey maketx call -pkgpath $PKG -func $Func"
    foreach ($a in $FuncArgs) { $display += " -args $a" }
    if ($Send) { $display += " -send $Send" }
    $display += " ... $Signer"
    Show-Step $Title $display
    if ($Execute) {
        $argv = @("maketx", "call", "-pkgpath", $PKG, "-func", $Func)
        foreach ($a in $FuncArgs) { $argv += @("-args", $a) }
        if ($Send) { $argv += @("-send", $Send) }
        $argv += $GAS
        $argv += @("-chainid", $CHAINID, "-remote", $RPC, "-insecure-password-stdin", $Signer)
        Invoke-Gnokey $argv
    }
    Wait-Beat
}

function Invoke-Query {
    param([string]$Title, [string]$Expr)
    Show-Step $Title ("gnokey query vm/qeval -data '" + $Expr.Replace('"', '\"') + "'")
    if ($Execute) {
        # Inner quotes must be backslash-escaped: PowerShell strips bare ones
        # from native arguments before gnokey ever sees them.
        $data = $Expr.Replace('"', '\"')
        $out = ""
        for ($i = 1; $i -le 6; $i++) {
            $out = gnokey query vm/qeval -data $data -remote $RPC 2>&1 | Out-String
            if ($out -notmatch "no such host|invalid status code") { break }
            Start-Sleep -Seconds 4
        }
        ($out -split "`n" | Where-Object { $_ -match "^\s*(data|height|Data|Log):" } |
            Select-Object -First 3) -join "`n"
    }
    Wait-Beat
}

Write-Host "Dead Man's Switch — demo driver" -ForegroundColor Green
Write-Host ("Mode: " + $(if ($Execute) { "EXECUTE (transactions will be sent)" } else { "dry run" }))

# ---------------------------------------------------------------- Scene 3
Send-Call "create the vault (its id comes back in the output)" "CreateDefaultVault" `
    @("Ship it. All of it. To all of them.") $OWNER_KEY
if ($Execute) { Write-Host "    ^ note the '(N int)' above — that is the new vault id, and it should appear on the dashboard after a refresh" -ForegroundColor DarkGray }

Send-Call "name heir one (60%)" "AddHeir" @("$V2", $HEIR1, "6000") $OWNER_KEY
Send-Call "name heir two (40%)" "AddHeir" @("$V2", $HEIR2, "4000") $OWNER_KEY
Send-Call "fund the vault (5 GNOT on the GNOT rail)" "Deposit" @("$V2") $OWNER_KEY -Send "5000000ugnot"
Send-Call "the heartbeat" "Ping" @("$V2") $OWNER_KEY

# ---------------------------------------------------------------- Scene 4
Send-Call "a non-owner tries to ping vault $V1 — must be rejected" "Ping" @("$V1") $NONOWNER

# ---------------------------------------------------------------- Scene 5
Invoke-Query "is the owner alive? (the liveness primitive)" `
    "gno.land/r/nym-deadswitch001/vault.CheckLiveness(`"$OWNER_ADDR`")"
Invoke-Query "vault $V1 state (0 = ping)" `
    "gno.land/r/nym-deadswitch001/vault.VaultStatus($V1)"
Invoke-Query "vault $V1 balance" `
    "gno.land/r/nym-deadswitch001/vault.GnotBalance($V1)"

# ---------------------------------------------------------------- Scene 6
if (-not $SkipTests) {
    Show-Step "the whole lifecycle, 43 tests with an injected clock" "gno test -v ."
    if ($Execute) {
        Push-Location (Join-Path $PSScriptRoot "..")
        $out = gno test -v . 2>&1 | Out-String
        $passed = ($out -split "`n" | Where-Object { $_ -match "--- PASS" }).Count
        Pop-Location
        Write-Host ("    passed: " + $passed) -ForegroundColor Green
    }
    Wait-Beat
}

Write-Host ""
Write-Host "Done." -ForegroundColor Green
Write-Host "Between steps: Alt-Tab to the browser and refresh, so the dashboard catches up on camera."
