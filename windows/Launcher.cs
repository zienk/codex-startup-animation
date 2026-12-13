using System;
using System.Diagnostics;
using System.IO;
using System.Windows.Forms;

class Launcher {
    [STAThread]
    static int Main() {
        try {
            string root = AppDomain.CurrentDomain.BaseDirectory;
            var info = new ProcessStartInfo(
                Path.Combine(Environment.SystemDirectory, @"WindowsPowerShell\v1.0\powershell.exe"),
                "-NoProfile -NonInteractive -File \"" + Path.Combine(root, @"windows\Launch.ps1") + "\"");
            info.UseShellExecute = false;
            info.CreateNoWindow = true;
            info.WorkingDirectory = root;
            using (var child = Process.Start(info)) {
                child.WaitForExit();
                if (child.ExitCode == 0) return 0;
            }
            MessageBox.Show("Animation unavailable. Fully exit Codex and reopen with the original shortcut to disable local debugging.", "Codex Embedded");
        } catch (Exception ex) { MessageBox.Show(ex.Message, "Codex Embedded"); }
        return 1;
    }
}
