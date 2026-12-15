Set shell = CreateObject("WScript.Shell")
Set files = CreateObject("Scripting.FileSystemObject")
scriptPath = WScript.ScriptFullName
zipPosition = InStr(1, scriptPath, ".zip\", vbTextCompare)
If zipPosition > 0 Then
  zipPath = Left(scriptPath, zipPosition + 3)
  folder = shell.ExpandEnvironmentStrings("%LOCALAPPDATA%") & "\Computer Agent"
  Set shellApp = CreateObject("Shell.Application")
  Set zipContents = shellApp.NameSpace(zipPath)
  If zipContents Is Nothing Then
    MsgBox "Open the downloaded ZIP and choose Extract All, then start Computer Agent from the folder that appears.", vbInformation, "Computer Agent"
    WScript.Quit 1
  End If
  If Not files.FolderExists(folder) Then files.CreateFolder folder
  Set destination = shellApp.NameSpace(folder)
  destination.CopyHere zipContents.Items, 16
  started = Timer
  Do While Not files.FileExists(folder & "\computer-agent\start-windows.bat") Or Not files.FileExists(folder & "\computer-agent\install-python.ps1")
    WScript.Sleep 500
    If Timer - started > 120 Then
      MsgBox "Computer Agent could not unpack its files. Use Extract All on the ZIP and try again.", vbExclamation, "Computer Agent"
      WScript.Quit 1
    End If
  Loop
Else
  folder = files.GetParentFolderName(scriptPath)
End If
shell.CurrentDirectory = folder
launcher = folder & "\computer-agent\start-windows.bat"
If Not files.FileExists(launcher) Then launcher = folder & "\start-windows.bat"
If files.FileExists(launcher) Then
  shell.Run """" & launcher & """", 0, False
Else
  MsgBox "Extract the Computer Agent ZIP first, then open Start Computer Agent.vbs in the folder that appears.", vbInformation, "Computer Agent"
End If
