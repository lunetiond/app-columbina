; App Columbina — skrip Inno Setup 6 untuk setup Windows per pengguna.
; Versi setup dibaca dari pubspec.yaml oleh build-installer.ps1 dan diteruskan
; sebagai definisi AppVersion. AppId di bawah stabil dan tidak pernah berubah
; antar versi agar pembaruan diperlakukan sebagai pemasangan yang sama.

#ifndef AppVersion
  #define AppVersion "1.0.0"
#endif

#define AppName "App Columbina"
#define AppExeName "app_columbina.exe"

[Setup]
; identitas app yang stabil antar versi (jangan diganti setelah rilis pertama)
AppId={{9E2F4C1A-7B3D-4E8A-A5C6-1D2B3F4A5B6C}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher={#AppName}
; pemasangan per pengguna tanpa menuntut hak administrator
DefaultDirName={localappdata}\Programs\App Columbina
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=..\..\build\installer
OutputBaseFilename=AppColumbina-Setup-{#AppVersion}
SetupIconFile=..\..\windows\runner\resources\app_icon.ico
UninstallDisplayIcon={app}\{#AppExeName}
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
LicenseFile=LICENSE.txt
; tutup aplikasi yang sedang berjalan saat pembaruan bila perlu
CloseApplications=yes
RestartApplications=no

[Tasks]
Name: desktopicon; Description: "Create a desktop shortcut"; GroupDescription: "Additional shortcuts:"; Flags: unchecked

[Files]
Source: "..\..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\App Columbina"; Filename: "{app}\{#AppExeName}"; IconFilename: "{app}\{#AppExeName}"
Name: "{autodesktop}\App Columbina"; Filename: "{app}\{#AppExeName}"; IconFilename: "{app}\{#AppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#AppExeName}"; Description: "Launch App Columbina"; Flags: nowait postinstall skipifsilent
