using System;
using System.Diagnostics;
using System.IO;
using System.Net;
using System.Net.Sockets;
using System.Threading;
using System.Threading.Tasks;
using System.Windows.Forms;

internal static class IniciarChecklist
{
    private static readonly string Root = AppDomain.CurrentDomain.BaseDirectory;

    [STAThread]
    private static int Main()
    {
        using (var mutex = new Mutex(false, "Local\\ChecklistIniciarProjetos"))
        {
            if (!mutex.WaitOne(0)) return 0;
            try
            {
                Application.EnableVisualStyles();
                string script = Path.Combine(Root, "iniciar-projetos.bat");
                if (!File.Exists(script) || !Directory.Exists(Path.Combine(Root, "dashboard-frota")) ||
                    !Directory.Exists(Path.Combine(Root, "frota-app")))
                    throw new Exception("Mantenha o executável na pasta Checklist, junto de iniciar-projetos.bat, dashboard-frota e frota-app.");

                using (var window = new Form())
                {
                    window.Text = "Iniciar Checklist";
                    window.Width = 550;
                    window.Height = 165;
                    window.StartPosition = FormStartPosition.CenterScreen;
                    window.FormBorderStyle = FormBorderStyle.FixedDialog;
                    window.MaximizeBox = false;
                    var status = new Label { Left = 20, Top = 20, Width = 490, Height = 80,
                        Text = "Iniciando o painel administrativo e a tela dos motoristas...\nAs telas abrirão automaticamente no navegador." };
                    window.Controls.Add(status);
                    window.Shown += async delegate
                    {
                        try
                        {
                            await Task.WhenAll(StartAndOpen(script, "painel", 3210), StartAndOpen(script, "app", 8081));
                            window.Close();
                        }
                        catch (Exception error)
                        {
                            status.Text = error.Message;
                            MessageBox.Show(window, error.Message, "Checklist", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                            window.Close();
                        }
                    };
                    Application.Run(window);
                }
                return 0;
            }
            catch (Exception error)
            {
                MessageBox.Show(error.Message, "Checklist", MessageBoxButtons.OK, MessageBoxIcon.Error);
                return 1;
            }
            finally { mutex.ReleaseMutex(); }
        }
    }

    private static async Task StartAndOpen(string script, string role, int port)
    {
        string url = "http://127.0.0.1:" + port + "/";
        if (!await Task.Run(() => IsListening(port)))
        {
            if (!OnPath("node.exe") || !OnPath("npm.cmd"))
                throw new Exception("Instale o Node.js com npm e abra o executável novamente.");
            Process.Start(new ProcessStartInfo
            {
                FileName = Environment.GetEnvironmentVariable("ComSpec") ?? "cmd.exe",
                Arguments = "/d /k \"\"" + script + "\" " + role + "\"",
                WorkingDirectory = Root,
                UseShellExecute = true,
                WindowStyle = ProcessWindowStyle.Minimized
            });
        }
        // A primeira instalação e a compilação do aplicativo podem levar alguns minutos.
        var timeout = Stopwatch.StartNew();
        while (timeout.Elapsed < TimeSpan.FromMinutes(5))
        {
            if (await Task.Run(() => IsReady(url)))
            {
                Process.Start(new ProcessStartInfo(url) { UseShellExecute = true });
                return;
            }
            await Task.Delay(1000);
        }
        throw new Exception("A tela " + role + " não respondeu em " + url +
            ". Abra a janela minimizada do servidor para conferir a mensagem e tente novamente.");
    }

    private static bool IsListening(int port)
    {
        try
        {
            using (var client = new TcpClient())
            {
                var pending = client.ConnectAsync("127.0.0.1", port);
                return pending.Wait(700) && client.Connected;
            }
        }
        catch { return false; }
    }

    private static bool IsReady(string url)
    {
        try
        {
            var request = (HttpWebRequest)WebRequest.Create(url);
            request.Timeout = 3000;
            request.ReadWriteTimeout = 3000;
            request.Proxy = null;
            using (var response = (HttpWebResponse)request.GetResponse())
                return (int)response.StatusCode >= 200 && (int)response.StatusCode < 400;
        }
        catch { return false; }
    }

    private static bool OnPath(string file)
    {
        foreach (string directory in (Environment.GetEnvironmentVariable("PATH") ?? "").Split(';'))
        {
            try { if (File.Exists(Path.Combine(directory.Trim('"'), file))) return true; }
            catch (ArgumentException) { }
        }
        return false;
    }
}
