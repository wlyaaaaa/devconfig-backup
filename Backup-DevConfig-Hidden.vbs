' Hidden launcher for DevConfigBackup-* scheduled tasks.
Dim fso, shell, here, tier, pwsh, exe, command, exitCode, lockWait

Set fso = CreateObject("Scripting.FileSystemObject")
Set shell = CreateObject("WScript.Shell")

here = fso.GetParentFolderName(WScript.ScriptFullName)
tier = "Local"
If WScript.Arguments.Count > 0 Then
    tier = WScript.Arguments(0)
End If

Select Case LCase(tier)
    Case "local", "local,hot", "hot", "drive"
    Case Else
        WScript.Quit 2
End Select

pwsh = shell.ExpandEnvironmentStrings("%ProgramFiles%") & "\PowerShell\7\pwsh.exe"
If fso.FileExists(pwsh) Then
    exe = """" & pwsh & """"
Else
    exe = "powershell.exe"
End If

' The logon trigger also fires for the computer MCP's AI background desktop, a
' loopback RDP session (client name = this computer) that is logged off after
' use and would kill the backup (0x40010004). Skip it; the owner's logon and the
' daily trigger still run the backup.
If InAiChildSession() Then WScript.Quit 0

' Leave at least one hour of the existing task limit for backup work.
lockWait = 3600
If LCase(tier) = "drive" Then lockWait = 7200
command = exe & " -NoProfile -ExecutionPolicy Bypass -File """ & here & "\Backup-DevConfig.ps1"" -Tier " & tier & " -ResourceLockWaitSeconds " & lockWait
' Local/Hot must write its own final receipt before the two-hour Scheduler limit.
If LCase(tier) <> "drive" Then command = command & " -RunBudgetSeconds 6900"
exitCode = shell.Run(command, 0, True)
WScript.Quit exitCode

' The computer MCP's AI background desktop is a loopback RDP session whose client
' name is this computer. Windows runs logon tasks there too and logs it off after
' use, killing whatever started there. Find this script's own process by command
' line (WMI, no extra process) and check its session. Unsure means run.
Function InAiChildSession()
    Dim process, client, seen, i, line, match
    InAiChildSession = False
    seen = False
    On Error Resume Next
    For Each process In GetObject("winmgmts:\\.\root\cimv2").ExecQuery( _
            "SELECT SessionId, CommandLine FROM Win32_Process WHERE Name='wscript.exe' OR Name='cscript.exe'")
        line = LCase(process.CommandLine & "")
        match = InStr(line, LCase(WScript.ScriptFullName)) > 0
        For i = 0 To WScript.Arguments.Count - 1
            If InStr(line, LCase(WScript.Arguments(i))) = 0 Then match = False
        Next
        If match Then
            client = ""
            client = CreateObject("WScript.Shell").RegRead("HKCU\Volatile Environment\" & process.SessionId & "\CLIENTNAME")
            Err.Clear
            If process.SessionId = 0 Or LCase(client) <> LCase(CreateObject("WScript.Network").ComputerName) Then Exit Function
            seen = True
        End If
    Next
    InAiChildSession = seen
End Function
