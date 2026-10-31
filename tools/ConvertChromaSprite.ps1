param(
    [Parameter(Mandatory = $true)]
    [string]$Source,

    [Parameter(Mandatory = $true)]
    [string]$Destination,

    [ValidateSet("Chroma", "NormalizeAlpha")]
    [string]$Mode = "Chroma"
)

$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing

$sourcePath = (Resolve-Path -LiteralPath $Source).Path
$destinationPath = [System.IO.Path]::GetFullPath($Destination)
$destinationDirectory = [System.IO.Path]::GetDirectoryName($destinationPath)
if (-not [System.IO.Directory]::Exists($destinationDirectory)) {
    [System.IO.Directory]::CreateDirectory($destinationDirectory) | Out-Null
}

$sourceBitmap = [System.Drawing.Bitmap]::FromFile($sourcePath)
$bitmap = New-Object System.Drawing.Bitmap(
    $sourceBitmap.Width,
    $sourceBitmap.Height,
    [System.Drawing.Imaging.PixelFormat]::Format32bppArgb
)
$graphics = [System.Drawing.Graphics]::FromImage($bitmap)
$graphics.CompositingMode = [System.Drawing.Drawing2D.CompositingMode]::SourceCopy
$graphics.DrawImageUnscaled($sourceBitmap, 0, 0)
$graphics.Dispose()
$sourceBitmap.Dispose()

$rectangle = New-Object System.Drawing.Rectangle(0, 0, $bitmap.Width, $bitmap.Height)
$data = $bitmap.LockBits(
    $rectangle,
    [System.Drawing.Imaging.ImageLockMode]::ReadWrite,
    [System.Drawing.Imaging.PixelFormat]::Format32bppArgb
)

try {
    $length = [Math]::Abs($data.Stride) * $bitmap.Height
    $pixels = New-Object byte[] $length
    [Runtime.InteropServices.Marshal]::Copy($data.Scan0, $pixels, 0, $length)

    for ($y = 0; $y -lt $bitmap.Height; $y++) {
        $row = $y * $data.Stride
        for ($x = 0; $x -lt $bitmap.Width; $x++) {
            $index = $row + ($x * 4)
            $blue = [int]$pixels[$index]
            $green = [int]$pixels[$index + 1]
            $red = [int]$pixels[$index + 2]
            $oldAlpha = [int]$pixels[$index + 3]

            if ($Mode -eq "NormalizeAlpha") {
                if ($oldAlpha -le 24) {
                    $alpha = 0
                } elseif ($oldAlpha -ge 220) {
                    $alpha = 255
                } else {
                    $alpha = [int][Math]::Round((($oldAlpha - 24) / 196.0) * 255.0)
                }
            } else {
                # The generated backgrounds vary slightly around magenta.  This
                # score recognizes the magenta axis while protecting reds, blues,
                # whites, dark outlines, and skin tones used by the characters.
                $magentaPurity = [Math]::Min($red, $blue) - $green
                $channelImbalance = [Math]::Abs($red - $blue)
                $keyScore = $magentaPurity - (0.60 * $channelImbalance)

                if ($keyScore -le 5) {
                    $alpha = 255
                } elseif ($keyScore -ge 80) {
                    $alpha = 0
                } else {
                    $alpha = [int][Math]::Round((80.0 - $keyScore) / 75.0 * 255.0)
                }

                if (($alpha -gt 24) -and ($alpha -lt 255)) {
                    # Recover edge color from compositing over the approximate key.
                    $a = $alpha / 255.0
                    $red = [int][Math]::Round(($red - ((1.0 - $a) * 245.0)) / $a)
                    $green = [int][Math]::Round(($green - ((1.0 - $a) * 12.0)) / $a)
                    $blue = [int][Math]::Round(($blue - ((1.0 - $a) * 245.0)) / $a)
                    $red = [Math]::Max(0, [Math]::Min(255, $red))
                    $green = [Math]::Max(0, [Math]::Min(255, $green))
                    $blue = [Math]::Max(0, [Math]::Min(255, $blue))
                }
            }

            if ($alpha -eq 0) {
                $red = 0
                $green = 0
                $blue = 0
            }

            $pixels[$index] = [byte]$blue
            $pixels[$index + 1] = [byte]$green
            $pixels[$index + 2] = [byte]$red
            $pixels[$index + 3] = [byte]$alpha
        }
    }

    [Runtime.InteropServices.Marshal]::Copy($pixels, 0, $data.Scan0, $length)
} finally {
    $bitmap.UnlockBits($data)
}

$bitmap.Save($destinationPath, [System.Drawing.Imaging.ImageFormat]::Png)
$bitmap.Dispose()

Write-Output $destinationPath
