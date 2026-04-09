param(
  [int]$Port = 4173,
  [string]$Root = "dist-relative"
)

$ErrorActionPreference = "Stop"

$baseDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$siteRoot = Join-Path $baseDir $Root

if (-not (Test-Path $siteRoot)) {
  Write-Host "Directory not found: $siteRoot" -ForegroundColor Red
  Write-Host "Run 'npm run build:share' first." -ForegroundColor Yellow
  exit 1
}

$listener = [System.Net.HttpListener]::new()
$prefix = "http://localhost:$Port/"
$listener.Prefixes.Add($prefix)

$mimeTypes = @{
  ".html" = "text/html; charset=utf-8"
  ".js"   = "text/javascript; charset=utf-8"
  ".mjs"  = "text/javascript; charset=utf-8"
  ".css"  = "text/css; charset=utf-8"
  ".json" = "application/json; charset=utf-8"
  ".png"  = "image/png"
  ".jpg"  = "image/jpeg"
  ".jpeg" = "image/jpeg"
  ".svg"  = "image/svg+xml"
  ".ico"  = "image/x-icon"
  ".txt"  = "text/plain; charset=utf-8"
  ".map"  = "application/json; charset=utf-8"
  ".woff" = "font/woff"
  ".woff2" = "font/woff2"
}

function Get-ContentType([string]$path) {
  $ext = [System.IO.Path]::GetExtension($path).ToLowerInvariant()
  if ($mimeTypes.ContainsKey($ext)) {
    return $mimeTypes[$ext]
  }
  return "application/octet-stream"
}

try {
  $listener.Start()
  Write-Host "Serving $siteRoot" -ForegroundColor Green
  Write-Host "Open $prefix" -ForegroundColor Cyan
  Start-Process $prefix | Out-Null

  while ($listener.IsListening) {
    $context = $listener.GetContext()
    $requestPath = [System.Uri]::UnescapeDataString($context.Request.Url.AbsolutePath.TrimStart('/'))

    if ([string]::IsNullOrWhiteSpace($requestPath)) {
      $requestPath = "index.html"
    }

    $localPath = Join-Path $siteRoot $requestPath

    if ((Test-Path $localPath) -and (Get-Item $localPath).PSIsContainer) {
      $localPath = Join-Path $localPath "index.html"
    }

    if (-not (Test-Path $localPath)) {
      $localPath = Join-Path $siteRoot "index.html"
    }

    try {
      $bytes = [System.IO.File]::ReadAllBytes($localPath)
      $context.Response.StatusCode = 200
      $context.Response.ContentType = Get-ContentType $localPath
      $context.Response.ContentLength64 = $bytes.Length
      if ($context.Request.HttpMethod -ne "HEAD") {
        $context.Response.OutputStream.Write($bytes, 0, $bytes.Length)
      }
    }
    catch {
      $message = [System.Text.Encoding]::UTF8.GetBytes("Internal Server Error")
      $context.Response.StatusCode = 500
      $context.Response.ContentType = "text/plain; charset=utf-8"
      $context.Response.ContentLength64 = $message.Length
      if ($context.Request.HttpMethod -ne "HEAD") {
        $context.Response.OutputStream.Write($message, 0, $message.Length)
      }
    }
    finally {
      $context.Response.OutputStream.Close()
    }
  }
}
finally {
  if ($listener.IsListening) {
    $listener.Stop()
  }
  $listener.Close()
}
