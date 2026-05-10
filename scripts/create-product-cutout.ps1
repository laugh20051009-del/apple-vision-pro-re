Add-Type -AssemblyName System.Drawing

$source = Join-Path (Get-Location) "re.png"
$assetDir = Join-Path (Get-Location) "assets"
$target = Join-Path $assetDir "re-cutout.png"

if (-not (Test-Path $assetDir)) {
  New-Item -ItemType Directory -Path $assetDir | Out-Null
}

$code = @"
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Imaging;

public static class ProductCutout {
  static bool IsBackground(Color c) {
    int max = Math.Max(c.R, Math.Max(c.G, c.B));
    int min = Math.Min(c.R, Math.Min(c.G, c.B));
    return c.R > 226 && c.G > 226 && c.B > 226 && (max - min) < 26;
  }

  public static void Create(string input, string output) {
    using (Bitmap src = new Bitmap(input))
    using (Bitmap dst = new Bitmap(src.Width, src.Height, PixelFormat.Format32bppArgb)) {
      int w = src.Width;
      int h = src.Height;
      bool[,] bg = new bool[w, h];
      Queue<Point> q = new Queue<Point>();

      Action<int,int> enqueue = (x, y) => {
        if (x < 0 || y < 0 || x >= w || y >= h || bg[x, y]) return;
        if (!IsBackground(src.GetPixel(x, y))) return;
        bg[x, y] = true;
        q.Enqueue(new Point(x, y));
      };

      for (int x = 0; x < w; x++) {
        enqueue(x, 0);
        enqueue(x, h - 1);
      }
      for (int y = 0; y < h; y++) {
        enqueue(0, y);
        enqueue(w - 1, y);
      }

      int[] dx = { 1, -1, 0, 0 };
      int[] dy = { 0, 0, 1, -1 };
      while (q.Count > 0) {
        Point p = q.Dequeue();
        for (int i = 0; i < 4; i++) enqueue(p.X + dx[i], p.Y + dy[i]);
      }

      for (int y = 0; y < h; y++) {
        for (int x = 0; x < w; x++) {
          Color c = src.GetPixel(x, y);
          if (bg[x, y]) {
            dst.SetPixel(x, y, Color.FromArgb(0, c.R, c.G, c.B));
            continue;
          }

          int near = 0;
          for (int oy = -2; oy <= 2; oy++) {
            for (int ox = -2; ox <= 2; ox++) {
              int nx = x + ox;
              int ny = y + oy;
              if (nx >= 0 && ny >= 0 && nx < w && ny < h && bg[nx, ny]) near++;
            }
          }
          int alpha = near > 0 ? Math.Max(180, 255 - near * 7) : 255;
          dst.SetPixel(x, y, Color.FromArgb(alpha, c.R, c.G, c.B));
        }
      }

      dst.Save(output, ImageFormat.Png);
    }
  }
}
"@

Add-Type -TypeDefinition $code -ReferencedAssemblies System.Drawing
[ProductCutout]::Create($source, $target)
Write-Output $target
