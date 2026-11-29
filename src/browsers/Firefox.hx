package browsers;

import Browsers.BrowserName;
import CookieJar.Cookie;
import Utils;
import haxe.Exception;
import haxe.Json;
import haxe.ds.Option;
import haxe.io.Path;
import sqlite.Database;
import sys.io.File;

using StringTools;


typedef RawIdentity = 
{
    name:String,
    icon:String,
    color:String,
    l10nId:String,
    l10nID:String,
    userContextId:Int
}

class Firefox
{
    public static function loadCookies(browser:BrowserName, profile:String = "", container= null, domain:String = ""):CookieJar
    {
        var cookies = new CookieJar();
        var path = getCookiesDatabase(browser, profile, container);
        var containerIdOpt = getContainerId(path, browser, container);

        var sql = " SELECT name, value, host, path, isSecure, expiry ";
        sql += "FROM moz_cookies";


        var conditions = new Array<String>();
        var parameters = [];

        switch (containerIdOpt)
        {
            case None: conditions.push("NOT INSTR(originAttributes,'userContextId=')");
            case Some(containerId):
            {
                var uid = '%userContextId=$containerId';
                conditions.push("originAttributes LIKE ? OR originAttributes LIKE ?");
                parameters.push(uid);
                parameters.push('$uid&%');
            }
        }

        if (domain != "")
        {
            if (domain.charAt(0) == ".")
            {
                conditions.push("host == ? OR host LIKE ?");
                parameters.push(domain.substr(1));
                parameters.push ('%$domain');
            }
            else
            {
                conditions.push("host == ? OR host == ?");
                parameters.push(domain);
                parameters.push('.$domain');
            }
        }


        if (conditions.length > 0)
        {
            var combinnedConditions = conditions.join("' ) AND (");
            sql = '$sql WHERE ( ($combinnedConditions) )';
        }

        var db = new Database(path);
        db.open();

        var jar = new CookieJar();

        var res = db.all(sql,parameters);
        switch (res)
        {
            case Success(result):
                for(dough in (result.data))
                {
                    var cookie = new Cookie();
                    cookie.name = dough.name;
                    cookie.value = dough.value;
                    cookie.domain = dough.host;
                    cookie.expires = dough.expiry;
                    cookie.secure = dough.isSecure;
                    cookie.path = dough.path;
                    cookie.domainInitialDot = cookie.domain.startsWith(".")? true : false;
                    
                    jar.cookies.push(cookie);
                }
            case Fail(error): trace(error.name + " : " + error.message);
        }

        trace('Extracted ${jar.cookies.length} cookies from ${browser}');
        return jar;
    }

    /** Returns path to the Firefox-style browser's cookies.sqlite file**/
    static function getCookiesDatabase(browser:BrowserName, profile:String, container:String):String
    {
        var searchRoots = new Array<String>();

        if (profile == "")
            searchRoots = browserDirectories(browser);
        else if (Utils.isPath(profile)) //if profile is a path...
            searchRoots = [profile];
        else
        {
            searchRoots = browserDirectories(browser);
            for (root in searchRoots)
                root = Path.join([root, profile]);
        }

        var path = Utils.findMostRecentlyUsedFile(searchRoots, "cookies.sqlite");
        if (path == "")
            throw new Exception('Unable to find $browser cookies database');

        trace('Extracting cookies from $path');
        return path;
    }

    /**
        Return ID to specific Firefox `container` to extract cookies from.
    **/
    static function getContainerId(path:String, browser:BrowserName, container:String):Option<Int>
    {
        var identities:Array<RawIdentity>;
        var contextId = null;

        if (container == null)
        {
            trace("Only loading cookies not belonging to any container");
            return None;
        }

        if (container == "all")
            return None;


        var containersPath = Path.join([Path.directory(path), "containers.json"]);

        try
        {
            var json = Json.parse(File.getContent(containersPath));
            identities = json.identities;
            
        }
        catch (e)
        {
            trace(e);
            identities = null;
        }

        for (context in identities)
        {
            if (context.name != null)
                if (context.name == container)
                {
                    trace('Only loading cookies from container "$container" (ID ${context.userContextId})');
                    contextId = context.userContextId;
                    break;
                }
            else if (context.l10nId != null)
            {
                var c:String = context.l10nId;
                if (c.startsWith("user-context-") && c.substr(13) == container)
                {
                    trace('Only loading cookies from container "$container" (ID ${context.userContextId})');
                    contextId = context.userContextId;
                    break;
                }
                if (c.split("-")[2] == container)
                {
                    trace('Only loading cookies from container "$container" (ID ${context.userContextId})');
                    contextId = context.userContextId;
                    break;
                }
            }
            else if (context.l10nID != null)
            {
                var reg = ~/userContext(.*)\.label/i;
                reg.match(context.l10nID);
                if(reg.matched(1) == container)
                {
                    trace('Only loading cookies from container "$container" (ID ${context.userContextId})');
                    contextId = context.userContextId;
                    break;
                }
            }
        }

        if (contextId == null)
            throw new Exception('Unable to find Firefox container ${container}');

        return Some(contextId);
    }

    /**
        Returns all valid directory paths for `browserName` that could have the cookies storage file.
    **/
    static function browserDirectories(browser:BrowserName):Array<String>
    {
        #if windows
        var appData = Sys.getEnv("%APPDATA%");
        var browName:String;
        switch (browser)
        {
            case FIREFOX: browName = "Mozilla/Firefox";
            case LIBREWOLF: browName = "librewolf";
            case ZEN: browName = "zen";
            case FLOORP: browName = "Floorp";
            default: browName = "";
        }
        return [Path.join([appData, browName, "/Profiles"])];
        #elseif mac
        var homeDir = Sys.getEnv("HOME");
        var browName:String;
        switch (browser)
        {
            case FIREFOX: browName = "Firefox";
            case LIBREWOLF: browName = "librewolf";
            case ZEN: browName = "zen";
            case FLOORP: browName = "Floorp";
            default: browName = "";
        }
        return [Path.join([homeDir, "/Library/Application Support", browName, "/Profiles"])];
        #else //linux
        var homeDir = Sys.getEnv("HOME");
        var configDir = (Sys.getEnv("XDG_CONFIG_HOME") != null) ? Sys.getEnv("XDG_CONFIG_HOME") : Path.join([homeDir, "/.config"]);
        var paths = new Array<Path>();

        switch (browser)
        {
            case FIREFOX:
                return 
                [
                    // versions >= 147
                    Path.join([configDir, "mozilla/firefox"]),
                    // versions <= 146
                    Path.join([homeDir, "/.mozilla/firefox"]),
                    // Flatpak
                    Path.join([homeDir, "/.var/app/org.mozzila.firefox/config/mozilla/firefox"]),
                    Path.join([homeDir, "/.var/app/org.mozzila.firefox/.mozilla/firefox"]),
                    // Snap
                    Path.join([homeDir, "/snap/firefox/common/.mozilla/firefox"]),
                ];
            case LIBREWOLF, ZEN, FLOORP:
                return [Path.join([configDir, cast(browser)]), Path.join([homeDir, '.$browser'])];
            default: return [];
        }
        #end
    }
}
