# 中国本土向けの直接配布APK（10回無料体験＋オフライン解除コード付き）を作る
# 使い方（PowerShell）:
#   powershell -ExecutionPolicy Bypass -File tool\build_china_direct.ps1
#   powershell -ExecutionPolicy Bypass -File tool\build_china_direct.ps1 -FromWorkingTree
#
# 事前準備（初回のみ）:
#   runbike_app\china_direct_secret.env（Git管理外）に以下を記入:
#     UNLOCK_SECRET=あなたの32文字以上の秘密鍵
#     CHECKOUT_URL=https://runbike-china-checkout.あなたのID.workers.dev

#   中国で開けるURLにして、今どきのスマホ（arm64）用だけの軽いAPKを作る例:
#   powershell -ExecutionPolicy Bypass -File tool\build_china_direct.ps1 -FromWorkingTree `
#     -OverrideCheckoutUrl https://runbike.hrv-research.com -TargetPlatform android-arm64

param(
    [switch]$FromWorkingTree,
    # 購入ボタンで開くURLを env の CHECKOUT_URL から差し替える（workers.dev は中国本土で開けないため）
    # ※PowerShellの変数は大文字小文字を区別しないので、下の $checkoutUrl と別の名前にしてある
    [string]$OverrideCheckoutUrl = '',
    # 'android-arm64' を指定すると、そのスマホ用だけの軽いAPKになる（空なら全部入り）
    [ValidateSet('', 'android-arm64', 'android-arm', 'android-x64')]
    [string]$TargetPlatform = ''
)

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
if (-not [string]::IsNullOrWhiteSpace($OverrideCheckoutUrl)) {
    $checkoutUrl = $OverrideCheckoutUrl.Trim()
}
Write-Output "購入ボタンで開くURL: $checkoutUrl"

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
    foreach ($sub in @('lib', 'android\app\src\main\res', 'android\app\src\direct', 'assets')) {
        robocopy "$srcDir\$sub" "$buildDir\$sub" /MIR /NFL /NDL /NJH /NJS /NP | Out-Null
        if ($LASTEXITCODE -ge 8) { throw "コピーに失敗しました: $sub" }
    }
    Copy-Item "$srcDir\pubspec.yaml" "$buildDir\pubspec.yaml" -Force
    Copy-Item "$srcDir\l10n.yaml" "$buildDir\l10n.yaml" -Force
    # arm64だけの軽い版の設定（rb-only-arm64）が入っている
    Copy-Item "$srcDir\android\app\build.gradle.kts" "$buildDir\android\app\build.gradle.kts" -Force
}
if ($TargetPlatform -eq 'android-arm64' -and
    -not (Select-String -Path "$buildDir\android\app\build.gradle.kts" -Pattern 'rb-only-arm64' -Quiet)) {
    throw 'android\app\build.gradle.kts に rb-only-arm64 の設定がありません（-FromWorkingTree を付けるか、設定をコミットしてください）'
}
# 新しい版のお知らせに使うネットの許可（rb-direct-apk）が入っているか
if (-not (Select-String -Path "$buildDir\android\app\build.gradle.kts" -Pattern 'rb-direct-apk' -Quiet) -or
    -not (Test-Path "$buildDir\android\app\src\direct\AndroidManifest.xml")) {
    throw '新しい版のお知らせの設定（rb-direct-apk・src\direct）がありません（-FromWorkingTree を付けるか、設定をコミットしてください）'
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
    $buildArgs = @(
        'build', 'apk', '--release',
        '--dart-define=STORE=china_direct',
        "--dart-define=UNLOCK_SECRET=$unlockSecret",
        "--dart-define=CHECKOUT_URL=$checkoutUrl",
        # 新しい版が出たかを確かめるためにネットを使う許可を足す（build.gradle.kts を参照）
        '-P', 'rb-direct-apk=true'
    )
    # --split-per-abi は versionCode を書き換えてしまう（後の更新で入れ直せなくなる）ので使わない
    if ($TargetPlatform -ne '') { $buildArgs += @('--target-platform', $TargetPlatform) }
    # ほかのCPU用の部品を外す（入れたままだと古い32ビットのスマホに入ってしまい、起動時に落ちる）
    if ($TargetPlatform -eq 'android-arm64') { $buildArgs += @('-P', 'rb-only-arm64=true') }
    flutter @buildArgs
    if ($LASTEXITCODE -ne 0) { throw 'APKのビルドに失敗しました' }
}
finally {
    Remove-Item $keyProps -Force -ErrorAction SilentlyContinue
}

$apk = Join-Path $buildDir 'build\app\outputs\flutter-apk\app-release.apk'

# ネットの許可が入ったか確かめる（無いと新しい版のお知らせが出ない）
$bt = Get-ChildItem "$env:ANDROID_HOME\build-tools" -Directory | Sort-Object Name -Descending | Select-Object -First 1
$aapt = Get-ChildItem "$($bt.FullName)\aapt*.exe" | Select-Object -First 1
if (-not ((& $aapt.FullName dump permissions $apk) -match 'android.permission.INTERNET')) {
    throw 'APKにネットの許可（INTERNET）が入っていません'
}
New-Item -ItemType Directory -Force $outDir | Out-Null
$suffix = if ($TargetPlatform -ne '') { '_' + ($TargetPlatform -replace '^android-', '') } else { '' }
$outApk = Join-Path $outDir "平衡车计时器_v${versionName}_china${suffix}.apk"
Copy-Item $apk $outApk -Force
Write-Output ("出力完了: {0} ({1:N1} MB)" -f $outApk, ((Get-Item $outApk).Length / 1MB))
