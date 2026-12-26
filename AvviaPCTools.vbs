' Avvia PCTools - Punteggio Hardware (di Tenoreinformatico)
' Portable: usa la cartella in cui si trova questo file, nessuna installazione.
Set sh  = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")
dir = fso.GetParentFolderName(WScript.ScriptFullName)
sh.Run "powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File """ & dir & "\PCScore.ps1""", 0, False