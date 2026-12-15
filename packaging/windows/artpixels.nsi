; ArtPixels Launcher Commercial-Safe Windows Installer Script (NSIS)
; NSIS is open-source (zlib/libpng license) and 100% free for commercial distribution.

!include "MUI2.nsh"
!include "x64.nsh"

!define APP_NAME "ArtPixels Launcher"
!define APP_VERSION "0.10.0"
!define APP_PUBLISHER "ArtPixels / IT BT"
!define APP_URL "https://github.com/itbtdeveloper123-png/ArtPixels"
!define APP_EXE "artpixels.exe"
!define UNINSTALL_KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\ArtPixelsLauncher"

Name "${APP_NAME} ${APP_VERSION}"
OutFile "..\..\RELEASES\ArtPixels-Launcher-Setup-v${APP_VERSION}.exe"
InstallDir "$LOCALAPPDATA\Programs\ArtPixelsLauncher"
InstallDirRegKey HKCU "Software\ArtPixelsLauncher" "InstallDir"
RequestExecutionLevel user
SetCompressor /SOLID lzma
Unicode true

!define MUI_ICON "..\..\assets\app-icon\artcraft-launcher.ico"
!define MUI_UNICON "..\..\assets\app-icon\artcraft-launcher.ico"
!define MUI_ABORTWARNING

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_LICENSE "..\..\LICENSE-MIT"
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!define MUI_FINISHPAGE_RUN "$INSTDIR\${APP_EXE}"
!insertmacro MUI_PAGE_FINISH

!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES

!insertmacro MUI_LANGUAGE "English"

Section "ArtPixels Launcher" SecCore
  SectionIn RO
  SetOutPath "$INSTDIR"

  File "..\..\target\release\${APP_EXE}"
  File "..\..\LICENSE-MIT"
  File "..\..\LICENSE-APACHE"
  File "..\..\NOTICE"
  File "..\..\ATTRIBUTION.md"
  File "..\..\README.md"

  CreateDirectory "$SMPROGRAMS\${APP_NAME}"
  CreateShortcut "$SMPROGRAMS\${APP_NAME}\${APP_NAME}.lnk" "$INSTDIR\${APP_EXE}"
  CreateShortcut "$SMPROGRAMS\${APP_NAME}\Uninstall ${APP_NAME}.lnk" "$INSTDIR\Uninstall.exe"
  CreateShortcut "$DESKTOP\${APP_NAME}.lnk" "$INSTDIR\${APP_EXE}"

  WriteRegStr HKCU "Software\ArtPixelsLauncher" "InstallDir" "$INSTDIR"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayName" "${APP_NAME}"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayVersion" "${APP_VERSION}"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "Publisher" "${APP_PUBLISHER}"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "URLInfoAbout" "${APP_URL}"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayIcon" "$INSTDIR\${APP_EXE}"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  WriteUninstaller "$INSTDIR\Uninstall.exe"
SectionEnd

Section "Uninstall"
  Delete "$DESKTOP\${APP_NAME}.lnk"
  RMDir /r "$SMPROGRAMS\${APP_NAME}"
  Delete "$INSTDIR\${APP_EXE}"
  Delete "$INSTDIR\LICENSE-MIT"
  Delete "$INSTDIR\LICENSE-APACHE"
  Delete "$INSTDIR\NOTICE"
  Delete "$INSTDIR\ATTRIBUTION.md"
  Delete "$INSTDIR\README.md"
  Delete "$INSTDIR\Uninstall.exe"
  RMDir "$INSTDIR"
  DeleteRegKey HKCU "Software\ArtPixelsLauncher"
  DeleteRegKey HKCU "${UNINSTALL_KEY}"
SectionEnd
