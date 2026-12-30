# Google Play 向けの提出用ファイル（AAB）をビルドして「配布用」フォルダに出力する
# 使い方（PowerShell）:
#   powershell -ExecutionPolicy Bypass -File tool\build_google_play.ps1 -IapFreemium
#   powershell -ExecutionPolicy Bypass -File tool\build_google_play.ps1 -IapFreemium -FromWorkingTree
#
# ・日本語を含むパスでは Android ビルドが失敗するため、英語パスの C:\rb_build で作る
# ・本番の署名鍵（C:/rb_keystore/runbike_release.jks）で署名し、終了時に一時ファイルを必ず消す

param(
    [switch]$IapFreemium,
    [switch]$FromWorkingTree
)

$ErrorActionPreference = 'Stop'
$srcDir   = 'C:\Users\jien0\Documents\ランバイク\runbike_app'
$buildDir = 'C:\rb_build'
$outDir   = 'C:\Users\jien0\Documents\ランバイク\配布用'
$keyFile  = 'C:/rb_keystore/runbike_release.jks'

if (-not (Test-Path "$srcDir\android\key.properties")) {
    throw "署名設定ファイルが見つかりません: $srcDir\android\key.properties"
}
if (-not (Test-Path $keyFile)) {
    throw "リリース署名鍵が見つかりません: $keyFile"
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
    Write-Output '手元の変更を反映して Google Play 用 AAB をビルドします'
    foreach ($sub in @('lib', 'android\app\src\main', 'assets')) {
        robocopy "$srcDir\$sub" "$buildDir\$sub" /MIR /NFL /NDL /NJH /NJS /NP | Out-Null
        if ($LASTEXITCODE -ge 8) { throw "コピーに失敗しました: $sub" }
    }
    Copy-Item "$srcDir\pubspec.yaml" "$buildDir\pubspec.yaml" -Force
    Copy-Item "$srcDir\pubspec.lock" "$buildDir\pubspec.lock" -Force
    Copy-Item "$srcDir\l10n.yaml" "$buildDir\l10n.yaml" -Force
    Copy-Item "$srcDir\android\app\build.gradle.kts" "$buildDir\android\app\build.gradle.kts" -Force
}

$wanted = (Select-String -Path pubspec.yaml -Pattern '^version:\s*([0-9.]+)\+(\d+)').Matches[0]
$versionName = $wanted.Groups[1].Value
$versionCode = $wanted.Groups[2].Value
$modeLabel = if ($IapFreemium) { 'アプリ内課金(無料10回＋買い切り)有効' } else { '通常版' }
Write-Output "ビルドするバージョン: v$versionName+$versionCode （$modeLabel）"

# 2. 本番の鍵の設定ファイルを一時的に配置（finally で必ず削除）
$keyProps = Join-Path $buildDir 'android\key.properties'
(Get-Content "$srcDir\android\key.properties" -Encoding UTF8) |
    ForEach-Object { if ($_ -match '^storeFile=') { "storeFile=$keyFile" } else { $_ } } |
    Set-Content $keyProps -Encoding ASCII

try {
    flutter clean | Out-Null
    flutter pub get | Out-Null
    $buildArgs = @('build', 'appbundle', '--release')
    if ($IapFreemium) {
        $buildArgs += '--dart-define=IAP_FREEMIUM=true'
    }
    flutter @buildArgs
    if ($LASTEXITCODE -ne 0) { throw 'AABのビルドに失敗しました' }
}
finally {
    Remove-Item $keyProps -Force -ErrorAction SilentlyContinue
}

$aab = Join-Path $buildDir 'build\app\outputs\bundle\release\app-release.aab'
if (-not (Test-Path $aab)) {
    throw "出力AABが見つかりません: $aab"
}

# 3. 署名検証（jarsigner）
$jarsigner = if ($env:JAVA_HOME) { Join-Path $env:JAVA_HOME 'bin\jarsigner.exe' } else { 'jarsigner' }
& $jarsigner -verify $aab | Out-Null
if ($LASTEXITCODE -ne 0) { throw 'AABの署名検証に失敗しました' }
Write-Output '署名検証OK（リリース鍵で正しく署名されています）'

# 4. 配布用フォルダへ出力
New-Item -ItemType Directory -Force $outDir | Out-Null
$outAab = Join-Path $outDir "ランバイクタイマー_v${versionName}_GooglePlay.aab"
Copy-Item $aab $outAab -Force
Write-Output ("出力完了: {0} ({1:N1} MB)" -f $outAab, ((Get-Item $outAab).Length / 1MB))
