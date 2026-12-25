param([switch]$InitializeKey, [switch]$DeviceUpdate)
$ErrorActionPreference = 'Stop'
if($InitializeKey -and $DeviceUpdate){ throw 'Choose one signing mode.' }
$base = Join-Path $env:LOCALAPPDATA 'ChavashChelkhi\Signing'
$key = Join-Path $base 'release.p12'
$protected = Join-Path $base 'password.dpapi'
$keytool = Join-Path $env:ProgramFiles 'Android\Android Studio\jbr\bin\keytool.exe'
if(!(Test-Path $keytool)) { $keytool = (Get-Command keytool.exe).Source }
try {
    if($DeviceUpdate){
        $env:CHELKHE_DEVICE_UPDATE = '1'
        flutter build apk --release --target-platform android-arm64 --no-pub
    } else {
        Remove-Item Env:CHELKHE_DEVICE_UPDATE -ErrorAction SilentlyContinue
        if($InitializeKey){
            if((Test-Path $key) -or (Test-Path $protected)){ throw 'An existing signing identity will not be overwritten.' }
            New-Item -ItemType Directory -Force -Path $base | Out-Null
            $rng = [Security.Cryptography.RandomNumberGenerator]::Create()
            $random = New-Object byte[] 36
            try { $rng.GetBytes($random) } finally { $rng.Dispose() }
            $env:CHELKHE_RELEASE_PASSWORD = [Convert]::ToBase64String($random)
            [Array]::Clear($random,0,$random.Length)
            $secure = ConvertTo-SecureString $env:CHELKHE_RELEASE_PASSWORD -AsPlainText -Force
            $secure | ConvertFrom-SecureString | Set-Content -LiteralPath $protected -Encoding Ascii
            & $keytool -genkeypair -keystore $key -alias chelkhe -storetype PKCS12 -keyalg RSA -keysize 3072 -validity 12000 -dname 'CN=Chavash Chelkhi' -storepass:env CHELKHE_RELEASE_PASSWORD -noprompt
            if ($LASTEXITCODE) { throw 'Signing identity creation failed.' }
        }
        if(!(Test-Path $key) -or !(Test-Path $protected)){ throw 'Initialize a new key or restore the existing identity first.' }
        $secure = Get-Content -LiteralPath $protected | ConvertTo-SecureString
        $env:CHELKHE_RELEASE_PASSWORD = ([PSCredential]::new('signing',$secure)).GetNetworkCredential().Password
        $env:CHELKHE_RELEASE_STORE = $key
        flutter build apk --release --split-per-abi --no-pub
    }
    if($LASTEXITCODE) { throw 'Android release build failed.' }
} finally {
    Remove-Item Env:CHELKHE_RELEASE_PASSWORD,Env:CHELKHE_RELEASE_STORE,Env:CHELKHE_DEVICE_UPDATE -ErrorAction SilentlyContinue
    if ($secure) { $secure.Dispose() }
}
