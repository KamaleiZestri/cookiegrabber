
enum abstract BrowserName(String)
{
    var FIREFOX = "firefox";
    var LIBREWOLF = "librewolf";
    var ZEN = "zen";
    var FLOORP = "floorp";
    var BRAVE = "brave";
    var CHROME = "chrome";
    var CHROMIUM = "chromium";
    var EDGE = "edge";
    var OPERA = "opera";
    var THORIUM = "thorium";
    var VIVALDI = "vivaldi";
    var SAFARI = "safari";
    var ORION = "orion";
}

enum BrowserType
{
    CHROMIUM;
    FIREFOX;
    WEBKIT;
}

class Browsers
{
    /**
        Parses given `name` into a valid browser.
        Defaults to "Chrome" if non are applicable.
    **/
    public static function getBrowserName(name:String):BrowserName
    {
        switch (name.toLowerCase())
        {
            case "firefox": return BrowserName.FIREFOX;
            case "librewolf": return BrowserName.LIBREWOLF;
            case "zen": return BrowserName.ZEN;
            case "floorp": return BrowserName.FLOORP;
            case "brave": return BrowserName.BRAVE;
            case "chrome": return BrowserName.CHROME;
            case "chromium": return BrowserName.CHROMIUM;
            case "edge": return BrowserName.EDGE;
            case "opera": return BrowserName.OPERA;
            case "thorium": return BrowserName.THORIUM;
            case "vivaldi": return BrowserName.VIVALDI;
            case "safari": return BrowserName.SAFARI;
            case "orion": return BrowserName.ORION;

            default: return BrowserName.CHROME;
        }
    }

    public static function getType(browser:BrowserName):BrowserType
    {
        switch (browser)
        {
            case FIREFOX, LIBREWOLF, FLOORP, ZEN: return FIREFOX;
            case CHROME, CHROMIUM, BRAVE, EDGE, OPERA, THORIUM, VIVALDI: return CHROMIUM;
            case SAFARI, ORION: return WEBKIT;
        }
    }
}
