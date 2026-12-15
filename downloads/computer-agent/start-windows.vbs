Set shell = CreateObject("WScript.Shell")
Set files = CreateObject("Scripting.FileSystemObject")
folder = files.GetParentFolderName(WScript.ScriptFullName)
shell.CurrentDirectory = folder
launcher = folder & "\computer-agent\start-windows.bat"
If Not files.FileExists(launcher) Then launcher = folder & "\start-windows.bat"
If files.FileExists(launcher) Then
  shell.Run """" & launcher & """", 0, False
Else
  MsgBox "Extract the Computer Agent ZIP first, then open Start Computer Agent.vbs in the folder that appears.", vbInformation, "Computer Agent"
End If
