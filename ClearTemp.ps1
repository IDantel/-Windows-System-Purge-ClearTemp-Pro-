# ClearTemp Pro Edition
$ErrorActionPreference = 'SilentlyContinue'
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host " ЗАПУСК ГЛУБОКОЙ ОЧИСТКИ СИСТЕМЫ" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan

$global:TotalDeletedSize = 0
$global:DeletedFiles = 0

function Format-Size($bytes) {
    if ($bytes -ge 1GB) { return "{0:N2} GB" -f ($bytes / 1GB) }
    elseif ($bytes -ge 1MB) { return "{0:N2} MB" -f ($bytes / 1MB) }
    else { return "{0:N0} KB" -f ($bytes / 1KB) }
}

$paths = @(
    "$env:TEMP",
    "C:\Windows\Temp",
    "C:\Windows\Prefetch",
    "C:\Windows\SoftwareDistribution\Download",
    "$env:LOCALAPPDATA\Microsoft\Windows\INetCache"
)

foreach ($p in $paths) {
    if (Test-Path $p) {
        Write-Host " Анализ папки: $p" -ForegroundColor Yellow
        $items = Get-ChildItem -Path $p -Recurse -Force
        $count = 0
        
        foreach ($item in $items) {
            $count++
            Write-Progress -Activity "Очистка $p" -Status "Файл $count" -PercentComplete (($count / $items.Count) * 100)
            
            if (-not $item.PSIsContainer) {
                $size = $item.Length
                Remove-Item -Path $item.FullName -Force -Recurse
                if (-not (Test-Path $item.FullName)) {
                    $global:TotalDeletedSize += $size
                    $global:DeletedFiles++
                }
            }
        }
    }
}

Write-Progress -Activity "Очистка" -Completed
Write-Host ""
Write-Host " ОЧИСТКА ЗАВЕРШЕНА!" -ForegroundColor Green
Write-Host "------------------------------------------"
Write-Host " ИТОГИ:"
Write-Host " Удалено файлов: $global:DeletedFiles" -ForegroundColor White
Write-Host " Освобождено:    $(Format-Size $global:TotalDeletedSize)" -ForegroundColor Cyan
Write-Host "------------------------------------------"
Write-Host "Нажмите Enter, чтобы выйти..."
Read-Host