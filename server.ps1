$port = 8081
$path = $pwd.Path

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$port/")
$listener.Start()

Write-Host "Listening on http://localhost:$port/"
Write-Host "Press Ctrl+C to stop"

try {
  while ($listener.IsListening) {
    $context = $listener.GetContext()
    $request = $context.Request
    $response = $context.Response
    
    $localPath = $request.Url.LocalPath
    if ($localPath -eq "/") {
      $localPath = "/index.html"
    }
    
    $filePath = Join-Path $path $localPath.Replace('/', '\')
    $filePath = [System.IO.Path]::GetFullPath($filePath)
    
    if (Test-Path $filePath -PathType Leaf) {
      $ext = [System.IO.Path]::GetExtension($filePath).ToLower()
      $contentType = "text/plain"
      switch ($ext) {
        ".html" { $contentType = "text/html" }
        ".css" { $contentType = "text/css" }
        ".js" { $contentType = "application/javascript" }
        ".png" { $contentType = "image/png" }
        ".jpg" { $contentType = "image/jpeg" }
        ".jpeg" { $contentType = "image/jpeg" }
      }
      $response.ContentType = $contentType
      
      $content = [System.IO.File]::ReadAllBytes($filePath)
      $response.ContentLength64 = $content.Length
      $response.OutputStream.Write($content, 0, $content.Length)
    } else {
      $response.StatusCode = 404
      $msg = [System.Text.Encoding]::UTF8.GetBytes("404 Not Found")
      $response.ContentLength64 = $msg.Length
      $response.OutputStream.Write($msg, 0, $msg.Length)
    }
    $response.Close()
  }
} finally {
  $listener.Stop()
}
