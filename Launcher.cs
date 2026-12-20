using System;
using System.IO;
using System.IO.Compression;
using System.Diagnostics;
using System.Reflection;
using System.Text;
using System.Windows.Forms;
using System.Collections.Generic;
using System.Web.Script.Serialization;

class Launcher {
    static readonly Encoding Utf8 = new UTF8Encoding(false);
    static Dictionary<string,object> Section(Dictionary<string,object> parent, string key) {
        if (!parent.ContainsKey(key)) parent[key] = new Dictionary<string,object>();
        return (Dictionary<string,object>)parent[key];
    }

    static void Configure() {
        string dir = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.MyDocuments), "My Games", "vcmi", "config");
        Directory.CreateDirectory(dir);
        string path = Path.Combine(dir, "settings.json");
        var json = new JavaScriptSerializer();
        bool exists = File.Exists(path);
        var cfg = exists ? json.Deserialize<Dictionary<string,object>>(File.ReadAllText(path)) : new Dictionary<string,object>();
        var general = Section(cfg, "general");
        general["language"] = general["gameDataLanguage"] = "chinese";
        var video = Section(cfg, "video");
        video["showIntro"] = false;
        if (!video.ContainsKey("resolution")) {
            var screen = Screen.PrimaryScreen.Bounds;
            var res = Section(video, "resolution");
            res["width"] = screen.Width;
            res["height"] = screen.Height;
            res["scaling"] = screen.Width >= 2560 && screen.Height >= 1440 ? 200 : 0;
            video["fullscreen"] = true;
        }
        string tmp = path + "." + Guid.NewGuid().ToString("N");
        File.WriteAllText(tmp, json.Serialize(cfg), Utf8);
        if (exists) File.Replace(tmp, path, path + ".bak-" + DateTime.UtcNow.Ticks);
        else File.Move(tmp, path);
    }

    [System.Runtime.InteropServices.DllImport("user32.dll")]
    static extern bool SetProcessDPIAware();

    [STAThread]
    static void Main(string[] args) {
        try {
            SetProcessDPIAware();
            bool test = args.Length == 1 && args[0] == "--verify";
            string root = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "Heroes3_VCMI", "BUILD_ID");
            string exe = Path.Combine(root, "VCMI_client.exe");
            if (!File.Exists(exe)) {
                string staging = root + "-" + Guid.NewGuid().ToString("N");
                using (var stream = Assembly.GetExecutingAssembly().GetManifestResourceStream("game.zip"))
                using (var archive = new ZipArchive(stream, ZipArchiveMode.Read))
                    archive.ExtractToDirectory(staging);
                Directory.Move(staging, root);
            }
            foreach (var file in new[]{"VCMI_client.exe","Data/H3bitmap.lod","Data/H3sprite.lod","MP3/MAINMENU.MP3","config/fonts.json"})
                if (!File.Exists(Path.Combine(root,file))) throw new IOException(file);
            if (test) return;
            string marker = Path.Combine(root, ".configured");
            if (!File.Exists(marker)) {
                Configure();
                File.WriteAllText(marker, "1");
            }
            Process.Start(new ProcessStartInfo(exe) { WorkingDirectory = root, UseShellExecute = false });
        } catch(Exception ex) {
            Environment.ExitCode = 1;
            if (args.Length == 0) MessageBox.Show(ex.Message, "Heroes III - VCMI", MessageBoxButtons.OK, MessageBoxIcon.Error);
        }
    }
}
