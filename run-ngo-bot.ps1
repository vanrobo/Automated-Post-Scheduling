if (Test-Path "cloudflare.log") { Remove-Item "cloudflare.log" }

Write-Host "Step 1: Launching Cloudflare Tunnel..." -ForegroundColor Cyan
Start-Process cloudflared -ArgumentList "tunnel --url http://127.0.0.1:5678" -RedirectStandardError "cloudflare.log" -NoNewWindow

Write-Host "Waiting for Cloudflare to generate your secure link..." -ForegroundColor Yellow
$tunnelUrl = ""
while (-not $tunnelUrl) {
    Start-Sleep -Seconds 2
    if (Test-Path "cloudflare.log") {
        $content = Get-Content "cloudflare.log"
        $match = $content | Select-String -Pattern "https://[a-z0-9-]+\.trycloudflare\.com"
        if ($match) {
            $tunnelUrl = $match.Matches.Value
        }
    }
}

Write-Host "--------------------------------------------------------" -ForegroundColor Green
Write-Host "SUCCESS! Your temporary NGO link is: $tunnelUrl" -ForegroundColor Green
Write-Host "--------------------------------------------------------" -ForegroundColor Green

$env:NGO_URL = $tunnelUrl + "/"

Write-Host "Step 2: Starting n8n with the new link..." -ForegroundColor Cyan
docker compose up -d --force-recreate

Write-Host "NGO Bot is now ALIVE!" -ForegroundColor Magenta
Write-Host "IMPORTANT: You must still update this URL in your Google/Meta Developer consoles!" -ForegroundColor Red