# Local dev only. Credentials are read into this process and inherited by Maven, never saved.
param([switch]$CreateDemoAccounts)
$ErrorActionPreference = 'Stop'
Set-Location (Split-Path -Parent $PSScriptRoot)
if (-not (Test-Path '.\mvnw.cmd')) { throw 'Khong tim thay Maven Wrapper.' }
if ($env:JAVA_HOME) { $javac = Join-Path $env:JAVA_HOME 'bin\javac.exe' }
else { $javac = (Get-Command javac.exe -ErrorAction Stop).Source }
if ((& $javac -version | Out-String) -notmatch 'javac 21(\.|\s)') {
    throw 'Can JDK 21. Kiem tra JAVA_HOME va PATH truoc khi chay.'
}
function Read-Secret([string]$Message) {
    $secret = Read-Host $Message -AsSecureString
    try { return [System.Net.NetworkCredential]::new('', $secret).Password }
    finally { $secret.Dispose() }
}
$previous = @{}
foreach ($key in 'TIVAREK_DB_PASSWORD','TIVAREK_DEMO_ENABLED','TIVAREK_DEMO_PASSWORD') {
    $previous[$key] = [Environment]::GetEnvironmentVariable($key, 'Process')
}
try {
    if ($env:TIVAREK_DB_URL -and $env:TIVAREK_DB_URL -notmatch '^jdbc:(mysql|mariadb)://(localhost|127\.0\.0\.1)(:\d+)?/tivarek_dev(\?.*)?$') {
        throw 'Launcher chi dung MySQL/MariaDB noi bo voi database tivarek_dev. Kiem tra TIVAREK_DB_URL.'
    }
    if ([string]::IsNullOrWhiteSpace($env:TIVAREK_DB_PASSWORD)) {
        $env:TIVAREK_DB_PASSWORD = Read-Secret 'Mat khau database cua ung dung (mac dinh: tivarek_app)'
    }
    if ([string]::IsNullOrWhiteSpace($env:TIVAREK_DB_PASSWORD)) {
        throw 'Hay tao user database co mat khau rieng theo MYSQL_XAMPP.md.'
    }
    $env:TIVAREK_DEMO_ENABLED = 'false'
    if ($CreateDemoAccounts) {
        $env:TIVAREK_DEMO_PASSWORD = Read-Secret 'Mat khau website cho 6 tai khoan mau (12 ky tu tro len, toi da 72 byte UTF-8)'
        if ($env:TIVAREK_DEMO_PASSWORD.Length -lt 12 -or [Text.Encoding]::UTF8.GetByteCount($env:TIVAREK_DEMO_PASSWORD) -gt 72 -or
            $env:TIVAREK_DEMO_PASSWORD -ceq $env:TIVAREK_DB_PASSWORD) {
            throw 'Dung mat khau website dung do dai va khac mat khau database.'
        }
        $env:TIVAREK_DEMO_ENABLED = 'true'
    }
    Write-Host 'TIVAREK MySQL / XAMPP - mac dinh http://127.0.0.1:8080/login'
    Write-Host 'Sau khi thay Started TivarekApplication, mo trinh duyet. Ctrl+C de dung.'
    & '.\mvnw.cmd' spring-boot:run '-Dspring-boot.run.profiles=mysql'
    if ($LASTEXITCODE -ne 0) { throw 'Khoi dong loi. Xem MYSQL_XAMPP.md va log phia tren.' }
} finally {
    foreach ($key in $previous.Keys) {
        [Environment]::SetEnvironmentVariable($key, $previous[$key], 'Process')
    }
}
