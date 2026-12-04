; Biblex installer (Inno Setup 6). Built by packaging\Build-Installer.ps1,
; which stages the program and its libraries in packaging\stage first.
;
; Per-user install, no administrator rights: the program goes to
; %LOCALAPPDATA%\Programs\Biblex. Biblex keeps settings.txt (font, night mode
; and the two lexicon folders) in the folder it is started from, so the
; shortcuts start it in Documents\Biblex. An update or uninstall replaces the
; program and leaves the settings.
;
; The Greek and Hebrew lexicons ship with it, in {app}\lexicons: read-only
; reference data, so the program folder is their place. A lexicon folder the
; user picks themselves (Edit > Settings) still takes precedence.

#ifndef AppVersion
  #define AppVersion "0.2.0"
#endif

[Setup]
AppId={{0C1D44BE-09F7-45EF-9193-61CE88A17808}
AppName=Biblex
AppVersion={#AppVersion}
AppVerName=Biblex {#AppVersion}
AppPublisher=QTinman
AppPublisherURL=https://github.com/QTinman/biblex
VersionInfoVersion={#AppVersion}
DefaultDirName={localappdata}\Programs\Biblex
DisableDirPage=auto
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=dist
OutputBaseFilename=Biblex-Setup-{#AppVersion}
SetupIconFile=..\b_black.ico
UninstallDisplayIcon={app}\biblex.exe
UninstallDisplayName=Biblex - Biblical Lexicon
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
CloseApplications=yes

[Tasks]
Name: "desktopicon"; Description: "Create a desktop icon"

[Dirs]
; settings stay when Biblex is uninstalled
Name: "{userdocs}\Biblex"; Flags: uninsneveruninstall

[Files]
Source: "stage\*"; DestDir: "{app}"; Flags: recursesubdirs createallsubdirs ignoreversion

[Icons]
Name: "{autoprograms}\Biblex"; Filename: "{app}\biblex.exe"; WorkingDir: "{userdocs}\Biblex"; Comment: "Biblical Lexicon - Greek and Hebrew"
Name: "{autodesktop}\Biblex"; Filename: "{app}\biblex.exe"; WorkingDir: "{userdocs}\Biblex"; Comment: "Biblical Lexicon - Greek and Hebrew"; Tasks: desktopicon

[Run]
Filename: "{app}\biblex.exe"; WorkingDir: "{userdocs}\Biblex"; Description: "Start Biblex"; Flags: nowait postinstall skipifsilent
