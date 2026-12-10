// RomCleaner.exe: a small host for the window version.
//
// It does not contain any ROM logic. It carries two text files inside itself
// (RomCleaner-GUI.ps1 and Clean-Roms.bat), starts the PowerShell that comes with
// Windows inside this process (no powershell.exe window, no execution-policy
// switch) and runs the window script with the folder this .exe sits in as the
// working folder (where _dats, _clean, the console folders and igir.exe live).
//
// Build with build\Build-Exe.ps1. Extra command-line options are passed to the
// window script, e.g.  RomCleaner.exe -Select gba
using System;
using System.Collections.Generic;
using System.IO;
using System.Management.Automation;
using System.Management.Automation.Runspaces;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Security.Cryptography;
using System.Text;
using System.Threading;
using System.Windows.Forms;

static class RomCleanerHost
{
    [DllImport("kernel32.dll")] static extern bool AllocConsole();
    [DllImport("kernel32.dll")] static extern IntPtr GetConsoleWindow();
    [DllImport("user32.dll")] static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);

    static string ReadResource(string name)
    {
        using (var s = Assembly.GetExecutingAssembly().GetManifestResourceStream(name))
        using (var r = new StreamReader(s, Encoding.UTF8)) return r.ReadToEnd();
    }

    static void Fail(string message)
    {
        MessageBox.Show(message, "ROM Cleaner", MessageBoxButtons.OK, MessageBoxIcon.Error);
    }

    [STAThread]
    static int Main(string[] args)
    {
        try
        {
            string exeDir = AppDomain.CurrentDomain.BaseDirectory.TrimEnd('\\');

            // Programs we start (igir, chdman...) inherit a console. Give them a hidden
            // one, or Windows would open a black window for each.
            if (GetConsoleWindow() == IntPtr.Zero)
            {
                AllocConsole();
                IntPtr h = GetConsoleWindow();
                if (h != IntPtr.Zero) ShowWindow(h, 0);
            }

            string gui = ReadResource("GUI.ps1");
            string core = ReadResource("Core.bat");

            // Clean-Roms.bat goes to a temp folder named after its content, once.
            string hash;
            using (var sha = SHA256.Create())
                hash = BitConverter.ToString(sha.ComputeHash(Encoding.UTF8.GetBytes(core))).Replace("-", "").Substring(0, 12);
            string appDir = Path.Combine(Path.GetTempPath(), "RomCleaner-" + hash);
            Directory.CreateDirectory(appDir);
            string corePath = Path.Combine(appDir, "Clean-Roms.bat");
            if (!File.Exists(corePath)) File.WriteAllText(corePath, core, new UTF8Encoding(false));

            var iss = InitialSessionState.CreateDefault();
            iss.ExecutionPolicy = Microsoft.PowerShell.ExecutionPolicy.Bypass;   // this process only
            using (var rs = RunspaceFactory.CreateRunspace(iss))
            {
                rs.ApartmentState = ApartmentState.STA;
                rs.ThreadOptions = PSThreadOptions.UseCurrentThread;
                rs.Open();
                using (var ps = PowerShell.Create())
                {
                    ps.Runspace = rs;
                    ps.AddScript(gui);
                    ps.AddParameter("Root", exeDir);
                    ps.AddParameter("Core", corePath);

                    // "-Name value" and "-Switch" pairs from the command line go to the script.
                    for (int i = 0; i < args.Length; i++)
                    {
                        if (!args[i].StartsWith("-") || args[i].Length < 2) continue;
                        string name = args[i].TrimStart('-');
                        if (name.Equals("Root", StringComparison.OrdinalIgnoreCase) || name.Equals("Core", StringComparison.OrdinalIgnoreCase)) { i++; continue; }
                        if (i + 1 < args.Length && !args[i + 1].StartsWith("-")) { ps.AddParameter(name, args[i + 1]); i++; }
                        else ps.AddParameter(name);
                    }

                    ps.Invoke();
                    if (ps.HadErrors)
                    {
                        var sb = new StringBuilder();
                        foreach (var e in ps.Streams.Error) sb.AppendLine(e.ToString());
                        Fail("ROM Cleaner stopped with an error:\r\n\r\n" + sb);
                        return 1;
                    }
                }
            }
            return 0;
        }
        catch (Exception ex)
        {
            Fail("ROM Cleaner could not start:\r\n\r\n" + ex.Message);
            return 1;
        }
    }
}
