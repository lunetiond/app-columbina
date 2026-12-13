#Requires -Version 5.1
<#
.SYNOPSIS
  Membangun App Columbina (Windows release) lalu mengompilasi setup Inno Setup.
  Jalankan dari mana pun; skrip selalu bekerja relatif terhadap root project
  (folder induk dari tools/installer) dan tidak memakai jalur mutlak mesin
  pengguna akhir mana pun.
.EXAMPLE
  powershell -ExecutionPolicy Bypass -File tools\installer\build-installer.ps1
#>
$ErrorActionPreference = 'Stop'

$InstallerDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ProjectRoot = (Resolve-Path (Join-Path $InstallerDir '..\..')).Path
$IssPath = Join-Path $InstallerDir 'app-columbina.iss'

function Invoke-Step {
  param([string]$Name, [scriptblock]$Action)
  Write-Host "==> $Name" -ForegroundColor Cyan
  try {
    & $Action
    if ($LASTEXITCODE -ne 0) { throw "kode keluar $LASTEXITCODE" }
  } catch {
    Write-Error "Langkah '$Name' gagal. $($_.Exception.Message)"
    exit 1
  }
}

Push-Location $ProjectRoot
try {
  Invoke-Step 'Periksa Flutter SDK' {
    if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
      throw 'flutter tidak ditemukan di PATH. Pasang Flutter SDK lalu coba lagi.'
    }
    flutter --version
  }

  Invoke-Step 'Ambil dependensi Flutter (flutter pub get)' {
    flutter pub get
  }

  # Pada build bersih, rule cmake_install Flutter mengharapkan folder
  # build/native_assets/windows sudah ada; siapkan lebih dahulu agar
  # build rilis tidak gagal pada langkah INSTALL.vcxproj.
  Invoke-Step 'Siapkan folder native_assets untuk CMake' {
    New-Item -ItemType Directory -Force -Path (Join-Path $ProjectRoot 'build\native_assets\windows') | Out-Null
  }

  Invoke-Step 'Bangun aplikasi Windows mode rilis (flutter build windows --release)' {
    flutter build windows --release
  }

  $AppVersion = $null
  Invoke-Step 'Baca versi dari pubspec.yaml' {
    $line = Select-String -Path (Join-Path $ProjectRoot 'pubspec.yaml') -Pattern '^version:\s*(.+)$' | Select-Object -First 1
    if (-not $line) { throw 'baris version tidak ditemukan pada pubspec.yaml' }
    $script:AppVersion = ($line.Matches[0].Groups[1].Value.Trim() -split '\+')[0]
    Write-Host "Versi aplikasi: $script:AppVersion"
  }

  $ReleaseDir = Join-Path $ProjectRoot 'build\windows\x64\runner\Release'
  Invoke-Step 'Inventarisasi berkas rilis yang dibundel' {
    $exe = Join-Path $ReleaseDir 'app_columbina.exe'
    if (-not (Test-Path $exe)) { throw "berkas rilis tidak ditemukan: $exe" }
    $files = Get-ChildItem -Recurse -File $ReleaseDir
    Write-Host ("Jumlah berkas rilis: {0}" -f $files.Count)
    $files | ForEach-Object { Write-Host ("  {0}" -f $_.FullName.Substring($ReleaseDir.Length + 1)) }
  }

  $Iscc = $null
  Invoke-Step 'Temukan kompilator Inno Setup (ISCC.exe)' {
    $candidates = @()
    if ($env:INNO_SETUP_COMPILER) { $candidates += $env:INNO_SETUP_COMPILER }
    $candidates += @(
      (Join-Path $env:ProgramFiles 'Inno Setup 6\ISCC.exe'),
      (Join-Path ${env:ProgramFiles(x86)} 'Inno Setup 6\ISCC.exe'),
      (Join-Path $env:LOCALAPPDATA 'Programs\Inno Setup 6\ISCC.exe')
    )
    foreach ($candidate in $candidates) {
      if ($candidate -and (Test-Path $candidate)) { $script:Iscc = $candidate; break }
    }
    if (-not $script:Iscc) {
      throw 'ISCC.exe tidak ditemukan. Pasang Inno Setup 6 dahulu, misalnya: winget install JRSoftware.InnoSetup'
    }
    Write-Host "Kompilator: $script:Iscc"
  }

  Invoke-Step "Kompilasi setup AppColumbina-Setup-$AppVersion.exe" {
    & $script:Iscc "/DAppVersion=$script:AppVersion" $IssPath
  }

  Invoke-Step 'Selesai' {
    $setup = Join-Path $ProjectRoot "build\installer\AppColumbina-Setup-$script:AppVersion.exe"
    if (-not (Test-Path $setup)) { throw "berkas setup tidak terbentuk: $setup" }
    $sizeMb = [Math]::Round((Get-Item $setup).Length / 1MB, 2)
    Write-Host ''
    Write-Host 'Setup berhasil dibuat:' -ForegroundColor Green
    Write-Host $setup
    Write-Host ("Ukuran: {0} MB  |  Versi: {1}" -f $sizeMb, $script:AppVersion)
  }
} finally {
  Pop-Location
}
