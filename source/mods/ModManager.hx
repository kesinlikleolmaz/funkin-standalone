package mods;

#if sys
import sys.FileSystem;
import sys.io.File;
#end
import haxe.Http;
import haxe.Json;
import haxe.io.Bytes;
import haxe.io.BytesInput;
import haxe.zip.Reader;
import haxe.zip.Entry;
import haxe.ds.StringMap;
import haxe.io.Path;

/** Safe ZIP mod installer. Installs data only; it never executes scripts from a downloaded archive. */
class ModManager {
    public static inline var GAMEBANANA_GAME_ID:Int = 8694;
    public static inline var MAX_ARCHIVE_BYTES:Int = 250 * 1024 * 1024;
    public static inline var MAX_UNPACKED_BYTES:Int = 700 * 1024 * 1024;
    public static inline var MAX_FILES:Int = 12000;

    public static function modsDirectory():String {
        #if android
        var base = lime.system.System.applicationStorageDirectory;
        #else
        var base = Sys.getCwd();
        #end
        var path = Path.join([base, "mods"]);
        #if sys
        if (!FileSystem.exists(path)) FileSystem.createDirectory(path);
        #end
        return path;
    }

    public static function listInstalled():Array<String> {
        #if sys
        var root = modsDirectory();
        return FileSystem.readDirectory(root).filter(function(n) return FileSystem.isDirectory(Path.join([root, n])));
        #else
        return [];
        #end
    }

    static function cleanName(value:String):String {
        var n = value == null ? "DownloadedMod" : value;
        n = ~/[^A-Za-z0-9 _.-]/g.replace(n, "_");
        n = StringTools.trim(n);
        if (n.length == 0) n = "DownloadedMod";
        if (n.length > 64) n = n.substr(0, 64);
        return n;
    }

    static function safeRelative(raw:String):String {
        var name = StringTools.replace(raw, "\\", "/");
        while (StringTools.startsWith(name, "./")) name = name.substr(2);
        if (name.length == 0 || StringTools.startsWith(name, "/") || ~/^[A-Za-z]:/.match(name)) return null;
        var parts = name.split("/");
        for (p in parts) if (p == ".." || p == "") return null;
        return parts.join("/");
    }

    public static function installZip(bytes:Bytes, requestedName:String, done:Bool->String->Void):Void {
        if (bytes == null || bytes.length < 22 || bytes.length > MAX_ARCHIVE_BYTES) {
            done(false, "Archive is empty or exceeds the 250 MB download limit."); return;
        }
        #if sys
        try {
            var entries = Reader.readZip(new BytesInput(bytes));
            if (Lambda.count(entries) > MAX_FILES) throw "ZIP contains too many files.";
            var root = modsDirectory();
            var folder = cleanName(requestedName);
            var destination = Path.join([root, folder]);
            var suffix = 2;
            while (FileSystem.exists(destination)) {
                folder = cleanName(requestedName) + "_" + suffix++;
                destination = Path.join([root, folder]);
            }
            var total = 0;
            var staged:Array<{path:String, data:Bytes}> = [];
            for (entry in entries) {
                if (StringTools.endsWith(entry.fileName, "/")) continue;
                var relative = safeRelative(entry.fileName);
                if (relative == null) throw "ZIP contains an unsafe path; installation cancelled.";
                if (entry.fileSize < 0 || entry.fileSize > MAX_UNPACKED_BYTES) throw "ZIP entry exceeds the extraction limit.";
                total += entry.fileSize;
                if (total > MAX_UNPACKED_BYTES) throw "Unpacked mod exceeds the 700 MB safety limit.";
                var unpacked = Reader.unzip(entry);
                if (unpacked == null || unpacked.length != entry.fileSize) throw "A ZIP entry failed its size check.";
                staged.push({path:relative, data:unpacked});
            }
            if (staged.length == 0) throw "ZIP contains no files.";
            FileSystem.createDirectory(destination);
            for (item in staged) {
                var target = Path.join([destination, item.path]);
                var parent = Path.directory(target);
                makeDirectories(parent);
                File.saveBytes(target, item.data);
            }
            File.saveContent(Path.join([destination, "installed_by_funkin_standalone.txt"]), "Installed by Funkin Standalone. Scripts are not executed automatically.\n");
            done(true, "Installed to mods/" + folder + " (disabled until you enable it).");
        } catch (e:Dynamic) {
            done(false, Std.string(e));
        }
        #else
        done(false, "Filesystem installation is unavailable on this target.");
        #end
    }

    #if sys
    static function makeDirectories(path:String):Void {
        if (path == null || path == "." || path == "") return;
        if (!FileSystem.exists(path)) {
            makeDirectories(Path.directory(path));
            FileSystem.createDirectory(path);
        }
    }
    #end

    public static function browsePopular(onResult:Array<Dynamic>->String->Void):Void {
        var url = "https://gamebanana.com/apiv11/Mod/Index?_nPage=1&_nPerpage=25&_aFilters%5BGeneric_Game%5D=" + GAMEBANANA_GAME_ID + "&_sSort=Generic_MostDownloaded";
        var req = new Http(url);
        req.onData = function(data) {
            try {
                var json:Dynamic = Json.parse(data);
                var rows:Array<Dynamic> = json._aRecords == null ? [] : cast json._aRecords;
                onResult(rows, "");
            } catch (e:Dynamic) onResult([], "Could not read GameBanana's response: " + Std.string(e));
        };
        req.onError = function(error) onResult([], "GameBanana request failed: " + error);
        req.request(false);
    }

    public static function downloadMod(modId:Int, suggestedName:String, done:Bool->String->Void):Void {
        var req = new Http("https://gamebanana.com/apiv11/Mod/" + modId + "/DownloadPage");
        req.onData = function(data) {
            try {
                var json:Dynamic = Json.parse(data);
                var files:Array<Dynamic> = json._aFiles == null ? [] : cast json._aFiles;
                var chosen:Dynamic = null;
                for (f in files) {
                    var filename:String = f._sFile == null ? "" : f._sFile;
                    if (~/\.zip$/i.match(filename)) { chosen = f; break; }
                }
                if (chosen == null) { done(false, "No ZIP file was listed for this mod."); return; }
                var url:String = chosen._sDownloadUrl;
                if (url == null || url == "") url = "https://gamebanana.com/dl/" + chosen._idRow;
                fetchZip(url, suggestedName, done);
            } catch (e:Dynamic) done(false, "Could not read mod download details: " + Std.string(e));
        };
        req.onError = function(error) done(false, "Could not reach GameBanana: " + error);
        req.request(false);
    }

    static function fetchZip(url:String, name:String, done:Bool->String->Void):Void {
        var req = new Http(url);
        req.onBytes = function(data:Bytes) installZip(data, name, done);
        req.onError = function(error) done(false, "Download failed: " + error + ". You can open the mod page and import its ZIP manually.");
        req.request(false);
    }
}
