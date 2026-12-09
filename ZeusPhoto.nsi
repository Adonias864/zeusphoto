Target amd64-unicode
!include "MUI2.nsh"
!include "x64.nsh"
Name "ZeusPhoto"
OutFile "ZeusPhoto-Instalador-Windows-x64.exe"
InstallDir "$LOCALAPPDATA\Programs\ZeusPhoto"
RequestExecutionLevel user
SetCompressor zlib
CRCCheck force
BrandingText "ZeusPhoto | Editor de imagens"
VIProductVersion "0.24.6.0"
VIAddVersionKey "ProductName" "ZeusPhoto"
VIAddVersionKey "ProductVersion" "0.24.6.0"
VIAddVersionKey "LegalCopyright" "Licenças e créditos acompanham a instalação."
VIAddVersionKey "FileDescription" "Instalador do ZeusPhoto"
VIAddVersionKey "FileVersion" "0.24.6.0"
!define MUI_ICON "upstream/assets/app-icon/photocraft.ico"
!define MUI_UNICON "upstream/assets/app-icon/photocraft.ico"
!define MUI_WELCOMEFINISHPAGE_BITMAP "welcome.bmp"
!define MUI_HEADERIMAGE
!define MUI_HEADERIMAGE_RIGHT
!define MUI_HEADERIMAGE_BITMAP "header.bmp"
!define MUI_WELCOMEPAGE_TITLE "Instalar ZeusPhoto"
!define MUI_WELCOMEPAGE_TEXT "Edite fotos e artes em camadas. A instalação cria um atalho na área de trabalho e mantém seus outros editores como estão."
!define MUI_FINISHPAGE_RUN "$INSTDIR\ZeusPhoto.exe"
!define MUI_FINISHPAGE_RUN_TEXT "Abrir ZeusPhoto"
!define MUI_FINISHPAGE_RUN_NOTCHECKED
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "PortugueseBR"
Function .onInit
 ${IfNot} ${RunningX64}
  MessageBox MB_OK|MB_ICONSTOP "Este instalador precisa do Windows de 64 bits."
  Abort
 ${EndIf}
FunctionEnd
Section
 SetShellVarContext current
 SetOutPath "$INSTDIR"
 ClearErrors
 File "payload/ZeusPhoto.exe"
 File "payload/LEIA-ME.txt"
 File "payload/Licencas-e-creditos.zip"
 IfErrors failure
 WriteUninstaller "$INSTDIR\Desinstalar.exe"
 IfErrors failure
 CreateDirectory "$SMPROGRAMS\ZeusPhoto"
 CreateShortCut "$DESKTOP\ZeusPhoto.lnk" "$INSTDIR\ZeusPhoto.exe"
 CreateShortCut "$SMPROGRAMS\ZeusPhoto\ZeusPhoto.lnk" "$INSTDIR\ZeusPhoto.exe"
 CreateShortCut "$SMPROGRAMS\ZeusPhoto\ZeusPhoto (compatibilidade).lnk" "$INSTDIR\ZeusPhoto.exe" "--safe-gpu"
 IfErrors failure
 WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ZeusPhoto" "DisplayName" "ZeusPhoto"
 WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ZeusPhoto" "DisplayVersion" "0.24.6"
 WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ZeusPhoto" "InstallLocation" "$INSTDIR"
 WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ZeusPhoto" "DisplayIcon" "$INSTDIR\ZeusPhoto.exe"
 WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ZeusPhoto" "UninstallString" '"$INSTDIR\Desinstalar.exe"'
 IfErrors failure
 Goto done
failure:
 MessageBox MB_OK|MB_ICONSTOP "Não foi possível concluir a instalação."
 Abort
done:
SectionEnd
Section "Uninstall"
 SetShellVarContext current
 Delete "$DESKTOP\ZeusPhoto.lnk"
 Delete "$SMPROGRAMS\ZeusPhoto\ZeusPhoto.lnk"
 Delete "$SMPROGRAMS\ZeusPhoto\ZeusPhoto (compatibilidade).lnk"
 RMDir "$SMPROGRAMS\ZeusPhoto"
 Delete "$INSTDIR\ZeusPhoto.exe"
 Delete "$INSTDIR\LEIA-ME.txt"
 Delete "$INSTDIR\Licencas-e-creditos.zip"
 Delete "$INSTDIR\Desinstalar.exe"
 RMDir "$INSTDIR"
 DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ZeusPhoto"
SectionEnd
