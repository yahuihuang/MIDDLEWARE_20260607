param(
    [string]$OutputFile = ".\backup\redis_backup.json",
    [string]$ContainerName = "redis",
    [string]$RedisPassword = ""
)

[Console]::InputEncoding  = [System.Text.Encoding]::UTF8
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8
chcp 65001 > $null

$Result = @{}

$OutputFileFullPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputFile)

$OutputDir = Split-Path $OutputFileFullPath -Parent
if (!(Test-Path $OutputDir)) {
    New-Item -ItemType Directory -Path $OutputDir | Out-Null
}

function Invoke-RedisCli {
    param(
        [Parameter(Mandatory = $true)]
        [string[]]$Args
    )

    if ([string]::IsNullOrWhiteSpace($RedisPassword)) {
        docker exec $ContainerName redis-cli --raw @Args
    }
    else {
        docker exec $ContainerName redis-cli -a $RedisPassword --raw @Args
    }
}

# 測試連線
$ping = Invoke-RedisCli -Args @("PING")

if ($ping -ne "PONG") {
    Write-Host "Redis connection failed. Response: $ping"
    exit 1
}

$keys = Invoke-RedisCli -Args @("--scan")

foreach ($key in $keys) {

    if ([string]::IsNullOrWhiteSpace($key)) {
        continue
    }

    $type = Invoke-RedisCli -Args @("TYPE", $key)
    $type = $type.Trim()

    switch ($type) {

        "string" {
            $value = Invoke-RedisCli -Args @("GET", $key)

            $Result[$key] = @{
                type  = "string"
                value = $value
            }
        }

        "hash" {
            $value = Invoke-RedisCli -Args @("HGETALL", $key)

            $Result[$key] = @{
                type  = "hash"
                value = $value
            }
        }

        "list" {
            $value = Invoke-RedisCli -Args @("LRANGE", $key, "0", "-1")

            $Result[$key] = @{
                type  = "list"
                value = $value
            }
        }

        "set" {
            $value = Invoke-RedisCli -Args @("SMEMBERS", $key)

            $Result[$key] = @{
                type  = "set"
                value = $value
            }
        }

        "zset" {
            $value = Invoke-RedisCli -Args @("ZRANGE", $key, "0", "-1", "WITHSCORES")

            $Result[$key] = @{
                type  = "zset"
                value = $value
            }
        }

        default {
            $Result[$key] = @{
                type  = $type
                value = "<unsupported type>"
            }
        }
    }
}

$json = $Result | ConvertTo-Json -Depth 20

$utf8Bom = New-Object System.Text.UTF8Encoding($true)

[System.IO.File]::WriteAllText(
    $OutputFileFullPath,
    $json,
    $utf8Bom
)

Write-Host ("Redis backup saved to " + $OutputFileFullPath)
Write-Host ("Total keys: " + $Result.Count)