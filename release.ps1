[CmdletBinding()]
param(
    [ValidateSet('ci','patch','release','apk','test')] [string] $Action,
    [ValidateSet('current','major','minor','patch')] [string] $Bump,
    [string] $ReleaseVersion = 'latest',
    [switch] $LocalPatch
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
function Invoke-Checked {
    $Tool = $args[0]
    $Arguments = $args[1..($args.Length - 1)]
    & $Tool @Arguments
    if ($LASTEXITCODE -ne 0) { throw "$Tool gagal ($LASTEXITCODE)." }
}
function Confirm-Action([string] $Prompt) {
    if ((Read-Host "$Prompt [y/N]") -ne 'y') { throw 'Dibatalkan.' }
}
function Get-Branch {
    $branch = git branch --show-current
    if ($LASTEXITCODE -ne 0 -or !$branch) { throw 'Gunakan branch Git aktif.' }
    $origin = Invoke-Checked git remote get-url origin
    Write-Host "Tujuan: $origin ($branch)"
    return $branch
}
function Save-Staged {
    $staged = Invoke-Checked git diff --cached --name-only
    if ($staged) {
        $staged | Out-Host
        $message = Read-Host 'Pesan commit untuk berkas staged'
        if (!$message.Trim()) { throw 'Pesan commit diperlukan.' }
        Invoke-Checked git commit -m $message
    }
    if (Invoke-Checked git status --porcelain) { throw 'Commit atau simpan perubahan yang belum staged sebelum mengirim.' }
}
Push-Location $PSScriptRoot
try {
    if (!$Action) {
        Write-Host '=== LOGIQ ANDROID ===' -ForegroundColor Cyan
        Write-Host '[1] Verifikasi dan push CI'
        Write-Host '[2] Patch OTA Shorebird'
        Write-Host '[3] Rilis APK melalui GitHub'
        Write-Host '[4] APK lokal'
        Write-Host '[5] Hanya tes'
        $Action = @{'1'='ci';'2'='patch';'3'='release';'4'='apk';'5'='test'}[(Read-Host 'Pilih 1-5')]
        if (!$Action) { throw 'Pilihan tidak valid.' }
    }
    if ($Action -ne 'test') { Invoke-Checked flutter analyze }
    Invoke-Checked flutter test
    if ($Action -eq 'test') { return }
    if ($Action -eq 'apk') {
        if (!(Test-Path android/key.properties) -and !$env:LOGIQ_KEYSTORE) { throw 'Atur signing sesuai README.md.' }
        Invoke-Checked flutter build apk --release --target-platform android-arm64
        $apk = 'build/app/outputs/flutter-apk/app-release.apk'
        if (!(Test-Path $apk)) { throw 'APK tidak ditemukan.' }
        Write-Host (Resolve-Path $apk)
        return
    }
    if ($Action -eq 'patch') {
        if (!(Test-Path shorebird.yaml)) { throw 'Inisialisasi Shorebird untuk Logiq terlebih dahulu.' }
        if ($ReleaseVersion -notmatch '^(latest|\d+\.\d+\.\d+\+\d+)$') { throw 'Versi tidak valid.' }
        if (!$LocalPatch) { $LocalPatch = (Read-Host 'Jalankan patch lokal? [y/N]') -eq 'y' }
        if ($LocalPatch) {
            Confirm-Action "Kirim patch Android $ReleaseVersion ke Shorebird?"
            Invoke-Checked shorebird patch android --track=stable "--release-version=$ReleaseVersion"
            return
        }
    }
    $branch = Get-Branch
    Save-Staged
    if ($Action -eq 'release') {
        $file = Join-Path $PSScriptRoot 'pubspec.yaml'
        $source = [IO.File]::ReadAllText($file)
        $pattern = '(?m)^version: *(\d+)\.(\d+)\.(\d+)\+(\d+)(?=\r?$)'
        if ($source -notmatch $pattern) { throw 'Format versi harus x.y.z+build.' }
        $major,$minor,$patch,$build = 1..4 | ForEach-Object { [int]$Matches[$_] }
        if (!$Bump) { $Bump = Read-Host 'Versi current (rilis pertama), major, minor, atau patch' }
        switch ($Bump) {
            'current' {}
            'major' { $major++; $minor=0; $patch=0; $build++ }
            'minor' { $minor++; $patch=0; $build++ }
            'patch' { $patch++; $build++ }
            default { throw 'Pilihan versi tidak valid.' }
        }
        $tag = "v$major.$minor.$patch"
        if ((Invoke-Checked git tag --list $tag) -or (Invoke-Checked git ls-remote --tags origin "refs/tags/$tag")) { throw "Tag $tag sudah ada." }
        Confirm-Action "Kirim $tag build $build dan publikasikan APK?"
        if ($Bump -ne 'current') {
            $updated = $source -replace $pattern,"version: $major.$minor.$patch+$build"
            [IO.File]::WriteAllText($file,$updated,[Text.UTF8Encoding]::new($false))
            Invoke-Checked git add -- pubspec.yaml
            Invoke-Checked git commit -m "chore: release $tag"
        }
        Invoke-Checked git tag -a $tag -m "Logiq $tag"
        Invoke-Checked git push --atomic origin "HEAD:refs/heads/$branch" "refs/tags/$tag"
    } else {
        Confirm-Action "Push $branch untuk ${Action}?"
        Invoke-Checked git push origin "HEAD:refs/heads/$branch"
        if ($Action -eq 'patch') {
            Invoke-Checked gh workflow run ota_patch.yml --ref $branch -f "release_version=$ReleaseVersion"
        }
    }
} finally { Pop-Location }
