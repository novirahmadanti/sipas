param (
    [int]$Port = 3000,
    [string]$RootPath = "$PSScriptRoot\frontend"
)

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$($Port)/")
$listener.Prefixes.Add("http://127.0.0.1:$($Port)/")

try {
    $listener.Start()
    Write-Host "============================================================================"
    Write-Host " SIPAS KOTA BANDAR LAMPUNG - WEB SERVER RUNNING"
    Write-Host " URL: http://localhost:$($Port)/"
    Write-Host " Serving: $RootPath"
    Write-Host "============================================================================"
} catch {
    Write-Error "Failed to start listener on port $($Port): $_"
    exit 1
}

$mimeTypes = @{
    ".html" = "text/html; charset=utf-8"
    ".css"  = "text/css"
    ".js"   = "application/javascript"
    ".json" = "application/json"
    ".png"  = "image/png"
    ".jpg"  = "image/jpeg"
    ".jpeg" = "image/jpeg"
    ".svg"  = "image/svg+xml"
    ".ico"  = "image/x-icon"
}

while ($listener.IsListening) {
    $context = $listener.GetContext()
    $request = $context.Request
    $response = $context.Response

    $urlPath = $request.Url.LocalPath.TrimStart('/')
    if ([string]::IsNullOrEmpty($urlPath) -or $urlPath -eq "/") {
        $urlPath = "index.html"
    }

    $filePath = [System.IO.Path]::Combine($RootPath, $urlPath)

    if ([System.IO.File]::Exists($filePath)) {
        $ext = [System.IO.Path]::GetExtension($filePath).ToLower()
        $contentType = $mimeTypes[$ext]
        if (-not $contentType) { $contentType = "application/octet-stream" }

        $response.ContentType = $contentType
        $bytes = [System.IO.File]::ReadAllBytes($filePath)
        $response.ContentLength64 = $bytes.Length
        $response.OutputStream.Write($bytes, 0, $bytes.Length)
    } else {
        $response.StatusCode = 404
        $notFoundMsg = [System.Text.Encoding]::UTF8.GetBytes("404 Not Found")
        $response.OutputStream.Write($notFoundMsg, 0, $notFoundMsg.Length)
    }

    $response.Close()
}
