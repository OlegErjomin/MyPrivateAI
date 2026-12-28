param(
    [Parameter(Mandatory = $true)][string]$Adapter,
    [Parameter(ValueFromRemainingArguments = $true)][string[]]$AdapterArgs
)

# Starts vipDA.exe with .NET's pipes and copies bytes between it and this process.
#
# vipDA.exe reads its standard input with a plain ReadFile and does not work with the overlapped
# named pipes Node creates for a child process; the pipes .NET creates for Process.Start are
# ordinary ones and work. The bridge in the extension translates the DAP framing on the Node side.

$ErrorActionPreference = 'Stop'

Add-Type -TypeDefinition @"
using System;
using System.Diagnostics;
using System.IO;
using System.Text;
using System.Threading;

public static class VipDapPipe
{
    public static int Run(string adapter, string[] args, string cwd)
    {
        var psi = new ProcessStartInfo(adapter);
        psi.UseShellExecute = false;
        psi.RedirectStandardInput = true;
        psi.RedirectStandardOutput = true;
        psi.RedirectStandardError = true;
        psi.CreateNoWindow = true;
        psi.WorkingDirectory = cwd;
        psi.Arguments = JoinArguments(args);
        var process = Process.Start(psi);

        var input = Console.OpenStandardInput();
        var output = Console.OpenStandardOutput();
        var error = Console.OpenStandardError();

        var toAdapter = new Thread(() => Copy(input, process.StandardInput.BaseStream, true));
        var fromAdapter = new Thread(() => Copy(process.StandardOutput.BaseStream, output, false));
        var fromErrors = new Thread(() => Copy(process.StandardError.BaseStream, error, false));
        toAdapter.IsBackground = true;
        fromAdapter.IsBackground = true;
        fromErrors.IsBackground = true;
        toAdapter.Start();
        fromAdapter.Start();
        fromErrors.Start();

        process.WaitForExit();
        fromAdapter.Join(2000);
        fromErrors.Join(2000);
        return process.ExitCode;
    }

    private static void Copy(Stream from, Stream to, bool closeDestination)
    {
        try
        {
            var buffer = new byte[65536];
            int read;
            while ((read = from.Read(buffer, 0, buffer.Length)) > 0)
            {
                to.Write(buffer, 0, read);
                to.Flush();
            }
        }
        catch
        {
        }
        if (closeDestination)
        {
            try { to.Close(); } catch { }
        }
    }

    private static string JoinArguments(string[] args)
    {
        if (args == null || args.Length == 0) return string.Empty;
        var result = new StringBuilder();
        foreach (var arg in args)
        {
            if (result.Length > 0) result.Append(' ');
            if (arg.Length > 0 && arg.IndexOfAny(new[] { ' ', '\t', '"' }) < 0)
            {
                result.Append(arg);
            }
            else
            {
                result.Append('"');
                var backslashes = 0;
                foreach (var c in arg)
                {
                    if (c == '\\') { backslashes++; }
                    else if (c == '"') { result.Append('\\', backslashes * 2 + 1); result.Append('"'); backslashes = 0; }
                    else { result.Append('\\', backslashes); result.Append(c); backslashes = 0; }
                }
                result.Append('\\', backslashes * 2);
                result.Append('"');
            }
        }
        return result.ToString();
    }
}
"@

exit ([VipDapPipe]::Run($Adapter, $AdapterArgs, [Environment]::CurrentDirectory))
