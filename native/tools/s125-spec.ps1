# s125: spectral cosim — native WAV (223721Hz stereo S16, 3732 samples/frame)
# vs web raw spans (44100Hz stereo S16). Native mono is linear-resampled to
# 44.1kHz; both sides mono-mixed (L+R)/2. Comparison = 1/3-octave band-energy
# vectors (dB, per-side normalized) + spectral centroid + top peaks, computed
# in headless Chrome (no Node/Python on this machine). Different FM/PSG cores
# => compare timbre STRUCTURE, not absolute gain or bits.
param(
    [string]$Wav = 'S:\home\dev\boogerman-pc\native\captures-us\s125a\audio.wav',
    [string]$WebDir = 'S:\home\dev\boogerman-pc\native\captures-us\s125w',
    [string]$Windows = '1500-1530,1940-1990,2090-2150',
    [int]$NPerFrame = 3732,
    [string]$Tag = 's125spec',
    [string]$NativeLog = 'S:\home\dev\boogerman-pc\native\captures-us\s125a\err.log',
    [int]$RampLo = 1943,
    [int]$RampHi = 1962
)
$ErrorActionPreference = 'Stop'
$bytes = [IO.File]::ReadAllBytes($Wav)
$ch = [BitConverter]::ToUInt16($bytes, 22)
$rate = [BitConverter]::ToUInt32($bytes, 24)
$bits = [BitConverter]::ToUInt16($bytes, 34)
"wav ch=$ch rate=$rate bits=$bits bytes=$($bytes.Count)"
if ($ch -ne 2 -or $bits -ne 16) { 'UNEXPECTED WAV FORMAT'; exit 1 }

function NativeMono($lo, $hi) {
    $start = $lo * $NPerFrame
    $count = ($hi - $lo) * $NPerFrame
    $m = New-Object double[] $count
    for ($i = 0; $i -lt $count; $i++) {
        $o = 44 + ($start + $i) * 4
        $m[$i] = ([BitConverter]::ToInt16($bytes, $o) + [BitConverter]::ToInt16($bytes, $o + 2)) / 2
    }
    $outLen = [int][Math]::Floor($count * 44100 / $rate)
    $out = New-Object int[] $outLen
    for ($j = 0; $j -lt $outLen; $j++) {
        $pos = $j * $rate / 44100
        $i0 = [int][Math]::Floor($pos)
        $frac = $pos - $i0
        $out[$j] = [int][Math]::Round($m[$i0] + ($m[$i0 + 1] - $m[$i0]) * $frac)
    }
    return $out
}
function WebMono($lo, $hi) {
    $b = [IO.File]::ReadAllBytes("$WebDir\raw-web-$lo-$hi.bin")
    $n = [int]($b.Count / 4)
    $out = New-Object int[] $n
    for ($i = 0; $i -lt $n; $i++) {
        $out[$i] = ([BitConverter]::ToInt16($b, $i * 4) + [BitConverter]::ToInt16($b, $i * 4 + 2)) / 2
    }
    return $out
}

$wins = @()
foreach ($w in $Windows.split(',')) {
    $p = $w.split('-'); $lo = [int]$p[0]; $hi = [int]$p[1]
    $n = NativeMono $lo $hi
    $v = WebMono $lo $hi
    $len = [Math]::Min($n.Count, $v.Count)
    "win=$lo-$hi nativeLen=$($n.Count) webLen=$($v.Count) common=$len"
    $wins += ,@($lo, $hi, $n, $v, $len)
}

$sb = New-Object Text.StringBuilder
[void]$sb.Append('<div id="out">computing</div><script>const DATA=[')
foreach ($w in $wins) {
    [void]$sb.Append('{lo:' + $w[0] + ',hi:' + $w[1] + ',len:' + $w[4] + ',n:[')
    [void]$sb.Append(($w[2][0..($w[4] - 1)] -join ','))
    [void]$sb.Append('],w:[')
    [void]$sb.Append(($w[3][0..($w[4] - 1)] -join ','))
    [void]$sb.Append(']},')
}
[void]$sb.Append(@'
];
const N = 32768, FS = 44100;
function fft(re, im) {
  for (let i = 1, j = 0; i < N; i++) {
    let bit = N >> 1;
    for (; j & bit; bit >>= 1) j ^= bit;
    j ^= bit;
    if (i < j) {
      let t = re[i]; re[i] = re[j]; re[j] = t;
      t = im[i]; im[i] = im[j]; im[j] = t;
    }
  }
  for (let len = 2; len <= N; len <<= 1) {
    const ang = -2 * Math.PI / len, wr = Math.cos(ang), wi = Math.sin(ang);
    for (let i = 0; i < N; i += len) {
      let cr = 1, ci = 0;
      for (let k = 0; k < len / 2; k++) {
        const a = i + k, b = a + len / 2;
        const vr = re[b] * cr - im[b] * ci, vi = re[b] * ci + im[b] * cr;
        re[b] = re[a] - vr; im[b] = im[a] - vi;
        re[a] += vr; im[a] += vi;
        const nr = cr * wr - ci * wi; ci = cr * wi + ci * wr; cr = nr;
      }
    }
  }
}
function spectrum(x, len) {
  const re = new Float64Array(N), im = new Float64Array(N);
  for (let i = 0; i < len; i++) {
    const w = 0.5 - 0.5 * Math.cos(2 * Math.PI * i / (len - 1));
    re[i] = x[i] * w;
  }
  fft(re, im);
  const mag = new Float64Array(N / 2);
  for (let k = 0; k < N / 2; k++) mag[k] = Math.hypot(re[k], im[k]) / len;
  return mag;
}
const CENTERS = [100,125,160,200,250,315,400,500,630,800,1000,1250,1600,2000,2500,3150,4000,5000,6300,8000,10000,12500,16000];
function bands(mag) {
  const e = CENTERS.map(c => {
    const lo = c / Math.pow(2, 1/6), hi = c * Math.pow(2, 1/6);
    let s = 0;
    for (let k = Math.max(1, Math.ceil(lo * N / FS)); k <= Math.min(N/2 - 1, Math.floor(hi * N / FS)); k++) s += mag[k] * mag[k];
    return s;
  });
  const tot = e.reduce((a, b) => a + b, 0);
  return { db: e.map(v => 10 * Math.log10(v / (tot || 1) + 1e-12)), tot };
}
function centroid(mag) {
  let sf = 0, s = 0;
  for (let k = Math.ceil(20 * N / FS); k <= Math.floor(20000 * N / FS); k++) {
    const e = mag[k] * mag[k]; sf += e * k * FS / N; s += e;
  }
  return s ? sf / s : 0;
}
function peaks(mag) {
  const cand = [];
  for (let k = Math.ceil(30 * N / FS); k < Math.floor(16000 * N / FS); k++) {
    if (mag[k] > mag[k-1] && mag[k] >= mag[k+1] && mag[k] > 0) cand.push([k * FS / N, mag[k]]);
  }
  cand.sort((a, b) => b[1] - a[1]);
  const top = cand.slice(0, 6);
  const mx = top.length ? top[0][1] : 1;
  return top.map(p => Math.round(p[0]) + ':' + (20 * Math.log10(p[1] / mx)).toFixed(1)).join(',');
}
function corr(a, b) {
  const n = a.length;
  let sa = 0, sb = 0;
  for (let i = 0; i < n; i++) { sa += a[i]; sb += b[i]; }
  const ma = sa / n, mb = sb / n;
  let cov = 0, va = 0, vb = 0;
  for (let i = 0; i < n; i++) { cov += (a[i]-ma)*(b[i]-mb); va += (a[i]-ma)**2; vb += (b[i]-mb)**2; }
  return (va > 0 && vb > 0) ? cov / Math.sqrt(va * vb) : NaN;
}
const lines = [];
for (const d of DATA) {
  const mn = spectrum(d.n, d.len), mw = spectrum(d.w, d.len);
  const bn = bands(mn), bw = bands(mw);
  const tag = 'win=' + d.lo + '-' + d.hi;
  if (bn.tot < 1e-4 && bw.tot < 1e-4) { lines.push('SPEC ' + tag + ' SILENT both (totN=' + bn.tot.toExponential(2) + ' totW=' + bw.tot.toExponential(2) + ')'); continue; }
  lines.push('SPEC ' + tag + ' len=' + d.len + ' bandCorr=' + corr(bn.db, bw.db).toFixed(3) +
    ' centN=' + Math.round(centroid(mn)) + ' centW=' + Math.round(centroid(mw)) +
    ' totN=' + bn.tot.toExponential(2) + ' totW=' + bw.tot.toExponential(2));
  lines.push('BANDS ' + tag + ' N=' + bn.db.map(v => v.toFixed(1)).join(',') + ' W=' + bw.db.map(v => v.toFixed(1)).join(','));
  lines.push('PEAKS ' + tag + ' N=' + peaks(mn) + ' W=' + peaks(mw));
}
document.getElementById('out').textContent = lines.join('\n');
</script>
'@)
$dir = "S:\home\dev\boogerman-pc\native\captures-us\$Tag"
New-Item -ItemType Directory -Force -Path $dir | Out-Null
$html = "$dir\analysis.html"
[IO.File]::WriteAllText($html, $sb.ToString())
$chrome = 'C:\Program Files\Google\Chrome\Application\chrome.exe'
$tmp = "$env:TEMP\chrome-s125spec-$Tag"
$dom = "$dir-dom.html"
$argline = "--headless=new --disable-gpu --no-first-run --user-data-dir=`"$tmp`" --virtual-time-budget=30000 --timeout=120000 --dump-dom `"$html`""
$p = Start-Process -FilePath $chrome -ArgumentList $argline -Wait -PassThru -NoNewWindow -RedirectStandardOutput $dom -RedirectStandardError "$env:TEMP\s125spec-$Tag-err.txt"
$t = [IO.File]::ReadAllText($dom)
$m = [regex]::Match($t, '<div id="out">([\s\S]*?)</div>')
if (-not $m.Success) { 'NO ANALYSIS OUTPUT'; exit 1 }
$m.Groups[1].Value
# attack ramp: per-frame rms both sides around the s124 web-only onset @1949
$nat = @{}
Select-String -Path $NativeLog -Pattern '\[AUD-TL\] f=(\d+) n=(\d+) rms=(\d+) peak=(\d+)' | ForEach-Object {
    $g = $_.Matches[0].Groups; $nat[[int]$g[1].Value] = [int]$g[3].Value
}
$web = @{}
Get-Content "$WebDir\trace-web-audio.txt" | ForEach-Object {
    if ($_ -match '^(\d+) (\d+) (\d+) (\d+) ') { $web[[int]$Matches[1]] = [int]$Matches[3] }
}
'RAMP (raw rms per frame):'
for ($f = $RampLo; $f -lt $RampHi; $f++) {
    'f=' + $f + ' n=' + $nat[$f] + ' w=' + $web[$f]
}