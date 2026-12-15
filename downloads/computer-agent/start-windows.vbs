Set shell = CreateObject("WScript.Shell")
Set files = CreateObject("Scripting.FileSystemObject")
folder = files.GetParentFolderName(WScript.ScriptFullName)
shell.CurrentDirectory = folder
launcher = folder & "\computer-agent\start-windows.bat"
If Not files.FileExists(launcher) Then launcher = folder & "\start-windows.bat"
shell.Run """" & launcher & """", 0, False
