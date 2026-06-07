param(
    [string]$BeforeFile = ".\backup\redis_before.json",
    [string]$AfterFile  = ".\backup\redis_after.json",
    [string]$DiffFile   = ".\backup\redis_diff.txt"
)

[Console]::InputEncoding  = [System.Text.Encoding]::UTF8
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8
chcp 65001 > $null

#$ADD    = [string]([char]0x65B0) + [string]([char]0x589E)
#$DELETE = [string]([char]0x522A) + [string]([char]0x9664)
#$CHANGE = [string]([char]0x8B8A) + [string]([char]0x66F4)
#$SAME   = [string]([char]0x76F8) + [string]([char]0x540C)
$ADD    = "新增"
$DELETE = "刪除"
$CHANGE = "變更"
$SAME   = "相同"

$BeforeFileFullPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($BeforeFile)
$AfterFileFullPath  = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($AfterFile)
$DiffFileFullPath   = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($DiffFile)

$DiffDir = Split-Path $DiffFileFullPath -Parent
if (!(Test-Path $DiffDir)) {
    New-Item -ItemType Directory -Path $DiffDir | Out-Null
}

$before = Get-Content $BeforeFileFullPath -Raw -Encoding UTF8 | ConvertFrom-Json
$after  = Get-Content $AfterFileFullPath  -Raw -Encoding UTF8 | ConvertFrom-Json

$beforeKeys = $before.PSObject.Properties.Name
$afterKeys  = $after.PSObject.Properties.Name
$allKeys = $beforeKeys + $afterKeys | Sort-Object -Unique

$diffResult = @()

foreach ($key in $allKeys) {

    $beforeExists = $beforeKeys -contains $key
    $afterExists  = $afterKeys -contains $key

    if (-not $beforeExists) {
        $diffResult += "[$ADD] $key"
        $diffResult += "Before: <Not Exists>"
        $diffResult += "After : " + ($after.$key | ConvertTo-Json -Depth 20 -Compress)
        $diffResult += ""
        continue
    }

    if (-not $afterExists) {
        $diffResult += "[$DELETE] $key"
        $diffResult += "Before: " + ($before.$key | ConvertTo-Json -Depth 20 -Compress)
        $diffResult += "After : <Not Exists>"
        $diffResult += ""
        continue
    }

    $beforeValue = $before.$key | ConvertTo-Json -Depth 20 -Compress
    $afterValue  = $after.$key  | ConvertTo-Json -Depth 20 -Compress

    if ($beforeValue -ne $afterValue) {
        $diffResult += "[$CHANGE] $key"
        $diffResult += "Before: $beforeValue"
        $diffResult += "After : $afterValue"
        $diffResult += ""
    }
}

if ($diffResult.Count -eq 0) {
    $diffResult += $SAME
}

$text = $diffResult -join "`r`n"

$utf8Bom = New-Object System.Text.UTF8Encoding($true)

[System.IO.File]::WriteAllText(
    $DiffFileFullPath,
    $text,
    $utf8Bom
)

Write-Host ("diff saved to " + $DiffFileFullPath)