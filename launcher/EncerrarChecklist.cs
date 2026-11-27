using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Management;
using System.Windows.Forms;

internal static class EncerrarChecklist
{
    private sealed class Entry { public int Id; public int Parent; public string Command; public string Name; }
    [STAThread]
    private static int Main(string[] args)
    {
        bool quiet = Array.IndexOf(args, "--teste") >= 0;
        try
        {
            string root = AppDomain.CurrentDomain.BaseDirectory;
            var entries = new List<Entry>();
            using (var search = new ManagementObjectSearcher("SELECT ProcessId, ParentProcessId, CommandLine, Name FROM Win32_Process"))
            using (var results = search.Get())
            foreach (ManagementObject item in results)
            {
                entries.Add(new Entry { Id = Convert.ToInt32(item["ProcessId"]), Parent = Convert.ToInt32(item["ParentProcessId"]), Command = Convert.ToString(item["CommandLine"]), Name = Convert.ToString(item["Name"]) });
                item.Dispose();
            }
            var ids = new HashSet<int>();
            foreach (var entry in entries)
            {
                if (!entry.Name.Equals("node.exe", StringComparison.OrdinalIgnoreCase) && !entry.Name.Equals("cmd.exe", StringComparison.OrdinalIgnoreCase)) continue;
                if (Contains(entry.Command, Path.Combine(root, "iniciar-projetos.bat")) ||
                    Contains(entry.Command, Path.Combine(root, "dashboard-frota") + "\\") ||
                    Contains(entry.Command, Path.Combine(root, "frota-app") + "\\")) ids.Add(entry.Id);
            }
            bool changed;
            do { changed = false; foreach (var entry in entries) if (ids.Contains(entry.Parent) && ids.Add(entry.Id)) changed = true; } while (changed);
            var failed = new List<int>();
            foreach (var entry in entries)
            {
                if (!ids.Contains(entry.Id)) continue;
                try { using (var process = Process.GetProcessById(entry.Id)) { process.Kill(); if (!process.WaitForExit(10000)) failed.Add(entry.Id); } }
                catch (ArgumentException) { }
                catch (InvalidOperationException) { }
                catch (System.ComponentModel.Win32Exception) { failed.Add(entry.Id); }
            }
            foreach (int id in failed)
            {
                try { using (var process = Process.GetProcessById(id)) if (!process.WaitForExit(3000)) throw new Exception("Não foi possível encerrar todos os processos do Checklist. Tente novamente."); }
                catch (ArgumentException) { }
                catch (InvalidOperationException) { }
            }
            if (!quiet) MessageBox.Show("Os servidores do Checklist foram encerrados. Você pode fechar as abas do navegador.", "Encerrar Checklist", MessageBoxButtons.OK, MessageBoxIcon.Information);
            return 0;
        }
        catch (Exception error)
        {
            if (!quiet) MessageBox.Show(error.Message, "Encerrar Checklist", MessageBoxButtons.OK, MessageBoxIcon.Error);
            return 1;
        }
    }
    private static bool Contains(string value, string fragment) { return value.IndexOf(fragment, StringComparison.OrdinalIgnoreCase) >= 0; }
}
