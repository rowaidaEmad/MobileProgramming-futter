$tools = 'C:\Users\Eng.Rowaida\Documents\Codex\tools'
$env:Path = "$tools\flutter\bin;C:\Program Files\Git\cmd;C:\Program Files\nodejs;" + $env:Path
$env:ANDROID_HOME = "$tools\android-sdk"
$env:ANDROID_SDK_ROOT = $env:ANDROID_HOME
$env:ANDROID_AVD_HOME = "$tools\avd"
$env:ANDROID_USER_HOME = "$tools\android-user"
$env:JAVA_HOME = "$tools\android-studio\jbr"
if (!(Test-Path "$env:JAVA_HOME\bin\java.exe")) {
    $env:JAVA_HOME = "$env:ProgramFiles\Android\Android Studio\jbr"
}
$env:PUB_CACHE = "$tools\pub-cache"
$env:GRADLE_USER_HOME = "$tools\gradle-cache"
$env:APPDATA = "$tools\appdata"
$env:LOCALAPPDATA = "$tools\localappdata"
$env:FLUTTER_SKIP_UPDATE_CHECK = 'true'
$env:CI = 'true'

$env:Path = "$env:JAVA_HOME\bin;" + $env:Path
$env:FIREBASE_EMULATORS_PATH = "$tools\firebase-emulators"
$env:NODE_PATH = "$tools\firebase-runtime\node_modules"

