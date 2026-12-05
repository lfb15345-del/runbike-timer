# 中国本土向けの直接配布APK（10回無料体験＋オフライン解除コード付き）を作る
# 使い方（PowerShell）:
#   powershell -ExecutionPolicy Bypass -File tool\build_china_direct.ps1
#   powershell -ExecutionPolicy Bypass -File tool\build_china_direct.ps1 -FromWorkingTree
#
# 事前準備（初回のみ）:
#   runbike_app\china_direct_secret.env（Git管理外）に以下を記入:
#     UNLOCK_SECRET=あなたの32文字以上の秘密鍵
#     CHECKOUT_URL=https://runbike-china-checkout.あなたのID.workers.dev

param([switch]$FromWorkingTree)

$ErrorActionPreference = 'Stop'
$srcDir     = 'C:\Users\jien0\Documents\ランバイク\runbike_app'
$buildDir   = 'C:\rb_build'
$outDir     = 'C:\Users\jien0\Documents\ランバイク\配布用\中国向け\直接配布'
$keyFile    = 'C:/rb_keystore/runbike_release.jks'
$secretFile = Join-Path $srcDir 'china_direct_secret.env'

if (-not (Test-Path $secretFile)) {
    throw "秘密鍵ファイルが見つかりません: $secretFile`nUNLOCK_SECRET=... と CHECKOUT_URL=... を記入して作成してください。"
}

# 秘密鍵と購入URLを読み込む
$unlockSecret = ''
$checkoutUrl  = ''
foreach ($line in Get-Content $secretFile -Encoding UTF8) {
    $t = $line.Trim()
    if ($t -match '^UNLOCK_SECRET=(.+)$') { $unlockSecret = $Matches[1].Trim() }
    if ($t -match '^CHECKOUT_URL=(.*)$')  { $checkoutUrl  = $Matches[1].Trim() }
}
if ([string]::IsNullOrWhiteSpace($unlockSecret)) {
    throw 'china_direct_secret.env に UNLOCK_SECRET が設定されていません'
}

$env:ANDROID_HOME = 'C:\rb_sdk'
$env:ANDROID_SDK_ROOT = 'C:\rb_sdk'
if (Test-Path 'C:\Program Files\Android\Android Studio\jbr\bin\java.exe') {
    $env:JAVA_HOME = 'C:\Program Files\Android\Android Studio\jbr'
}

# 1. ビルド用フォルダを最新に揃える
Set-Location $buildDir
git fetch -q origin
git reset -q --hard origin/master

if ($FromWorkingTree) {
    Write-Output '手元の変更も入れて中国直接配布APKをビルドします'
    foreach ($sub in @('lib', 'android\app\src\main\res', 'assets')) {
        robocopy "$srcDir\$sub" "$buildDir\$sub" /MIR /NFL /NDL /NJH /NJS /NP | Out-Null
        if ($LASTEXITCODE -ge 8) { throw "コピーに失敗しました: $sub" }
    }
    Copy-Item "$srcDir\pubspec.yaml" "$buildDir\pubspec.yaml" -Force
    Copy-Item "$srcDir\l10n.yaml" "$buildDir\l10n.yaml" -Force
}

$wanted = (Select-String -Path pubspec.yaml -Pattern '^version:\s*([0-9.]+)\+(\d+)').Matches[0]
$versionName = $wanted.Groups[1].Value
$versionCode = $wanted.Groups[2].Value
Write-Output "ビルドするバージョン: $versionName ($versionCode) 中国直接配布版"

# 2. 本番の鍵の設定ファイルを一時的に配置（finallyで必ず削除）
$keyProps = Join-Path $buildDir 'android\key.properties'
(Get-Content "$srcDir\android\key.properties" -Encoding UTF8) |
    ForEach-Object { if ($_ -match '^storeFile=') { "storeFile=$keyFile" } else { $_ } } |
    Set-Content $keyProps -Encoding ASCII

try {
    flutter clean | Out-Null
    flutter build apk --release `
        --dart-define=STORE=china_direct `
        "--dart-define=UNLOCK_SECRET=$unlockSecret" `
        "--dart-define=CHECKOUT_URL=$checkoutUrl"
    if ($LASTEXITCODE -ne 0) { throw 'APKのビルドに失敗しました' }
}
finally {
    Remove-Item $keyProps -Force -ErrorAction SilentlyContinue
}

$apk = Join-Path $buildDir 'build\app\outputs\flutter-apk\app-release.apk'
New-Item -ItemType Directory -Force $outDir | Out-Null
$outApk = Join-Path $outDir "平衡车计时器_v${versionName}_china.apk"
Copy-Item $apk $outApk -Force
Write-Output ("出力完了: {0} ({1:N1} MB)" -f $outApk, ((Get-Item $outApk).Length / 1MB))
