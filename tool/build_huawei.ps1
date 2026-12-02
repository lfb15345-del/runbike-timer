# 華為（AppGallery・中国本土向け）の版を作る
# 使い方（PowerShell）:
#   powershell -ExecutionPolicy Bypass -File tool\build_huawei.ps1                    … GitHub の最新（origin/master）で作る
#   powershell -ExecutionPolicy Bypass -File tool\build_huawei.ps1 -FromWorkingTree   … まだ GitHub に上げていない手元の変更も入れて作る（試し用）
#
# ・いつもの Android（tool\build_android.ps1）との違い
#   1) --dart-define=STORE=huawei を付ける → 最初の同意画面・カメラの説明・アプリ内プライバシーポリシーが入る
#   2) 本番の鍵（C:\rb_keystore\runbike_release.jks）で署名する（お店に出すため。作り終わったら鍵の設定ファイルは消す）
#   3) AAB と APK の両方を作る
# ・日本語を含むパスではAndroidのビルドが失敗するため、英語パスの C:\rb_build で作る
# ・できたものは 配布用\中国向け\華為\ に置く（Googleドライブには置かない）

param([switch]$FromWorkingTree)

$ErrorActionPreference = 'Stop'
$srcDir   = 'C:\Users\jien0\Documents\ランバイク\runbike_app'
$buildDir = 'C:\rb_build'
$outDir   = 'C:\Users\jien0\Documents\ランバイク\配布用\中国向け\華為'
$keyFile  = 'C:/rb_keystore/runbike_release.jks'

# 1. ビルド用フォルダを GitHub の最新に揃える
Set-Location $buildDir
git fetch -q origin
git reset -q --hard origin/master

# 手元のまだ上げていない変更も入れるとき: アプリの中身（lib・Androidの画面の文字など）を手元と同じにする
if ($FromWorkingTree) {
    Write-Output '手元の変更（まだ GitHub に上げていないもの）も入れて作ります'
    foreach ($sub in @('lib', 'android\app\src\main\res', 'assets')) {
        robocopy "$srcDir\$sub" "$buildDir\$sub" /MIR /NFL /NDL /NJH /NJS /NP | Out-Null
        # robocopy は「コピーした」ときも 0 以外を返すので、8 未満なら成功
        if ($LASTEXITCODE -ge 8) { throw "手元のファイルのコピーに失敗しました: $sub" }
    }
    Copy-Item "$srcDir\pubspec.yaml" "$buildDir\pubspec.yaml" -Force
    Copy-Item "$srcDir\l10n.yaml" "$buildDir\l10n.yaml" -Force
}

$wanted = (Select-String -Path pubspec.yaml -Pattern '^version:\s*([0-9.]+)\+(\d+)').Matches[0]
$versionName = $wanted.Groups[1].Value
$versionCode = $wanted.Groups[2].Value
Write-Output "ビルドするバージョン: $versionName ($versionCode) 華為版"

# 2. 本番の鍵の設定ファイルを一時的に置く（鍵の場所だけ英語のパスに書き換える）
$keyProps = Join-Path $buildDir 'android\key.properties'
(Get-Content "$srcDir\android\key.properties" -Encoding UTF8) |
    ForEach-Object { if ($_ -match '^storeFile=') { "storeFile=$keyFile" } else { $_ } } |
    Set-Content $keyProps -Encoding ASCII

try {
    # 3. ビルド（前回の残りが混ざらないよう、毎回まっさらにしてから）
    flutter clean | Out-Null
    flutter build appbundle --release --dart-define=STORE=huawei
    if ($LASTEXITCODE -ne 0) { throw 'AABのビルドに失敗しました' }
    flutter build apk --release --dart-define=STORE=huawei
    if ($LASTEXITCODE -ne 0) { throw 'APKのビルドに失敗しました' }
}
finally {
    # 鍵の設定ファイルは必ず消す（ふだんの配布用ビルドは開発用の鍵で作るため）
    Remove-Item $keyProps -Force -ErrorAction SilentlyContinue
}

$aab = Join-Path $buildDir 'build\app\outputs\bundle\release\app-release.aab'
$apk = Join-Path $buildDir 'build\app\outputs\flutter-apk\app-release.apk'

# 4. 中身の確認: バージョン・アプリ名・署名・華為版の印
$sdkDir = if ($env:ANDROID_HOME -and (Test-Path $env:ANDROID_HOME)) { $env:ANDROID_HOME } else { "$env:LOCALAPPDATA\Android\Sdk" }
$bt = Get-ChildItem "$sdkDir\build-tools" -Directory | Sort-Object Name -Descending | Select-Object -First 1
$aapt = Get-ChildItem "$($bt.FullName)\aapt*.exe" | Select-Object -First 1
$badging = & $aapt.FullName dump badging $apk
$first = $badging | Select-Object -First 1
if ($first -notmatch "versionCode='$versionCode'" -or $first -notmatch "versionName='$versionName'") {
    throw "APKの中身のバージョンが違います: $first"
}
Write-Output "確認OK: $first"
$badging | Select-String "application-label-zh" | ForEach-Object { Write-Output "  $_" }
& "$($bt.FullName)\apksigner.bat" verify --print-certs $apk | Select-String 'DN|SHA-256' | ForEach-Object { Write-Output "  $_" }

# 華為版の印（同意画面の保存名）がアプリ本体に入っているか
Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip = [System.IO.Compression.ZipFile]::OpenRead($apk)
try {
    $entry = $zip.Entries | Where-Object { $_.FullName -eq 'lib/arm64-v8a/libapp.so' } | Select-Object -First 1
    $ms = New-Object System.IO.MemoryStream
    $s = $entry.Open(); $s.CopyTo($ms); $s.Close()
    $text = [System.Text.Encoding]::ASCII.GetString($ms.ToArray())
}
finally { $zip.Dispose() }
if ($text.Contains('privacy_consent_v1')) {
    Write-Output '  華為版の印あり（同意画面が入っている）'
} else {
    throw '華為版の印が見つかりません（--dart-define=STORE=huawei が効いていない）'
}

# 5. 配布用フォルダへ
New-Item -ItemType Directory -Force $outDir | Out-Null
Copy-Item $aab (Join-Path $outDir "平衡车计时器_v${versionName}_huawei.aab") -Force
Copy-Item $apk (Join-Path $outDir "平衡车计时器_v${versionName}_huawei.apk") -Force
Write-Output "出力先: $outDir"
Get-ChildItem $outDir -Filter "平衡车计时器_v${versionName}_huawei.*" | ForEach-Object { Write-Output ("  {0}  {1:N1} MB" -f $_.Name, ($_.Length / 1MB)) }
