Target amd64-unicode
!include "MUI2.nsh"
!include "x64.nsh"
!include "FileFunc.nsh"
Var UpdateMode
Var OldPid
Var SafeGpu
Name "ZeusPhoto"
OutFile "ZeusPhoto-Instalador-Windows-x64.exe"
InstallDir "$LOCALAPPDATA\Programs\ZeusPhoto"
RequestExecutionLevel user
SetCompressor zlib
CRCCheck force
BrandingText "ZeusPhoto | Editor de imagens"
VIProductVersion "0.24.8.0"
VIAddVersionKey "ProductName" "ZeusPhoto"
VIAddVersionKey "ProductVersion" "0.24.8.0"
VIAddVersionKey "LegalCopyright" "Licenças e créditos acompanham a instalação."
VIAddVersionKey "FileDescription" "Instalador do ZeusPhoto"
VIAddVersionKey "FileVersion" "0.24.8.0"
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
 ${GetParameters} $0
 ClearErrors
 ${GetOptions} $0 "/ZeusUpdate" $1
 IfErrors init_done
 StrCpy $UpdateMode 1
 StrCpy $INSTDIR "$LOCALAPPDATA\Programs\ZeusPhoto"
 IfFileExists "$INSTDIR\ZeusPhoto.exe" 0 update_abort
 IfFileExists "$INSTDIR\Desinstalar.exe" 0 update_abort
 ClearErrors
 ${GetOptions} $0 "/OldPid=" $OldPid
 IfErrors update_abort
 IntCmp $OldPid 0 update_abort update_abort 0
 ClearErrors
 ${GetOptions} $0 "/SafeGpu" $1
 IfErrors +2
 StrCpy $SafeGpu "--safe-gpu"
 System::Call 'kernel32::OpenProcess(i 0x00100000, i 0, i $OldPid) p.r2'
 StrCmp $2 0 init_done
 System::Call 'kernel32::WaitForSingleObject(p r2, i 60000) i.r3'
 System::Call 'kernel32::CloseHandle(p r2)'
 IntCmp $3 0 init_done update_abort update_abort
update_abort:
 SetErrorLevel 1
 Abort
init_done:
FunctionEnd
Section
 SetShellVarContext current
 StrCmp $UpdateMode 1 0 manual_path
 SetOutPath "$EXEDIR\Stage"
 Goto extract
manual_path:
 SetOutPath "$INSTDIR"
extract:
 ClearErrors
 File "payload/ZeusPhoto.exe"
 File "payload/LEIA-ME.txt"
 File "payload/Licencas-e-creditos.zip"
 IfErrors failure
 StrCmp $UpdateMode 1 apply_update
 WriteUninstaller "$INSTDIR\Desinstalar.exe"
 IfErrors failure
 CreateDirectory "$SMPROGRAMS\ZeusPhoto"
 CreateShortCut "$DESKTOP\ZeusPhoto.lnk" "$INSTDIR\ZeusPhoto.exe"
 CreateShortCut "$SMPROGRAMS\ZeusPhoto\ZeusPhoto.lnk" "$INSTDIR\ZeusPhoto.exe"
 CreateShortCut "$SMPROGRAMS\ZeusPhoto\ZeusPhoto (compatibilidade).lnk" "$INSTDIR\ZeusPhoto.exe" "--safe-gpu"
 IfErrors failure
 WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ZeusPhoto" "DisplayName" "ZeusPhoto"
 WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ZeusPhoto" "DisplayVersion" "0.24.8"
 WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ZeusPhoto" "InstallLocation" "$INSTDIR"
 WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ZeusPhoto" "DisplayIcon" "$INSTDIR\ZeusPhoto.exe"
 WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ZeusPhoto" "UninstallString" '"$INSTDIR\Desinstalar.exe"'
 IfErrors failure
 Goto done
apply_update:
 ; Keep the previous editor as a fallback and put the new image in place in one operation.
 IfFileExists "$INSTDIR\ZeusPhoto.exe" 0 failure
 StrCpy $2 "$INSTDIR\ZeusPhoto.exe"
 StrCpy $3 "$EXEDIR\Stage\ZeusPhoto.exe"
 StrCpy $4 "$EXEDIR\Stage\ZeusPhoto.previous.exe"
 System::Call 'kernel32::ReplaceFileW(w r2, w r3, w r4, i 0, p 0, p 0) i.r5'
 IntCmp $5 0 restore
 CopyFiles /SILENT "$EXEDIR\Stage\Licencas-e-creditos.zip" "$INSTDIR"
 Delete "$INSTDIR\Falha-na-atualizacao.txt"
 WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\ZeusPhoto" "DisplayVersion" "0.24.8"
 SetOutPath "$INSTDIR"
 ClearErrors
 Exec '"$INSTDIR\ZeusPhoto.exe" $SafeGpu'
 IfErrors restore
 Delete "$EXEDIR\Stage\ZeusPhoto.previous.exe"
 Delete "$EXEDIR\Stage\Licencas-e-creditos.zip"
 Delete "$EXEDIR\Stage\LEIA-ME.txt"
 RMDir "$EXEDIR\Stage"
 Goto done
restore:
 IfFileExists "$EXEDIR\Stage\ZeusPhoto.previous.exe" 0 failure
 System::Call 'kernel32::MoveFileExW(w r4, w r2, i 9) i.r5'
failure:
 StrCmp $UpdateMode 1 update_failure
 MessageBox MB_OK|MB_ICONSTOP "Não foi possível concluir a instalação."
 Abort
update_failure:
 FileOpen $0 "$INSTDIR\Falha-na-atualizacao.txt" w
 IfErrors +3
 FileWrite $0 "A atualização não pôde ser concluída. Abra o ZeusPhoto e tente novamente."
 FileClose $0
 SetErrorLevel 1
 SetOutPath "$INSTDIR"
 IfFileExists "$INSTDIR\ZeusPhoto.exe" 0 +2
 Exec '"$INSTDIR\ZeusPhoto.exe" $SafeGpu'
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
