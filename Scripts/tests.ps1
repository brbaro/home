#!/usr/bin/env pwsh

function Format-ActualValue {
  param(
    [Parameter(Mandatory)]
    $Value
  )

  return ([string]$Value).Trim()
}

function Test-ResultMatch {
  param(
    [Parameter(Mandatory)]
    [string]$Actual,
    [Parameter(Mandatory)]
    [string]$Expected
  )

  return ($Actual -eq $Expected)
}

function Write-MatchStatus {
  param(
    [Parameter(Mandatory)]
    [string]$Actual,
    [Parameter(Mandatory)]
    [string]$Expected
  )

  Write-Host "PASS: got '$Actual' (expected '$Expected')" -ForegroundColor Cyan
}

function Write-MismatchStatus {
  param(
    [Parameter(Mandatory)]
    [string]$Actual,
    [Parameter(Mandatory)]
    [string]$Expected
  )

  Write-Host "FAIL: got '$Actual' (expected '$Expected')" -ForegroundColor Magenta
}

function Expect-Result {
  [CmdletBinding()]
  param(
    [Parameter(Mandatory, Position = 0)]
    [string]$Expected,
    [Parameter(ValueFromPipeline)]
    $InputObject
  )

  process {
    $actualValue = Format-ActualValue -Value $InputObject
    $isMatch = Test-ResultMatch -Actual $actualValue -Expected $Expected

    if ($isMatch) {
      Write-MatchStatus -Actual $actualValue -Expected $Expected
    } else {
      Write-MismatchStatus -Actual $actualValue -Expected $Expected
    }
  }
}

clac 1+1+pi | Expect-Result 5.14
fibonacci 10 | Expect-Result 55
intreverse 123456789 | Expect-Result 987654321
proportion 1920 1080 16 | Expect-Result 9
