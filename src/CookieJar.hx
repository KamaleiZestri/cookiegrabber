package;

import haxe.ds.Option;

/**
    Emulates python's implementation
    https://docs.python.org/3/library/http.cookiejar.html#http.cookiejar.Cookie
**/
class Cookie
{
    public var version:Int;
    public var name:String;
    public var value:String;
    public var port:String;
    public var domain:String;
    public var path:String;
    public var secure:Bool;
    public var expires:Int;
    public var discard:Bool;
    public var comment:String;
    public var commentUrl:String;
    public var rfc2019:Bool;
    public var portSpecified:Bool;
    public var domainSpecified:Bool;
    public var domainInitialDot:Bool;
    public var nonStandardAttr:Map<String,String>;

    public function new() 
    {
        nonStandardAttr = new Map<String,String>();
    }

    public function toString():String
    {
        return name;
    }

    public function isExpired(?time:Date)
    {
        if(time == null)
            time = Date.now();

        if(DateTools.delta(Date.fromTime(DateTools.seconds(expires)), time.getTime()).getTime() > 0 )
            return false;
        else 
            return true;
//TODO True if cookie has passed the time at which the server requested it should expire. 
// If now is given (in seconds since the epoch), return whether the cookie has expired at the specified time.

//TODO test this func
    }
}

/**
    Emulates python's implementation 
    https://docs.python.org/3/library/http.cookiejar.html
**/
class CookieJar
{
    public var cookies:Array<Cookie>; 

    public function new()
    {
        cookies = new Array<Cookie>();
    }

    /** Returns all cookies from a specific domain **/
    public function getDomain(domain:String):Array<Cookie>
    {
        var domCookies:Array<Cookie> = [];

        for(cookie in cookies)
        {
            if (cookie.domain == domain)
                domCookies.push(cookie);
        }

        return domCookies;
    }

    public function getCookie(name:String, ?domain:String = ""):Option<Cookie>
    {
        for(cookie in cookies)
        {
            if (cookie.name == name)
            {
                if (domain == "" || cookie.domain == domain)
                    return Some(cookie);
            }
        }

        return None;
    }

    public function toNetscapeString():String
    {
        var header = "";
        return "# Netscape HTTP Cookie File\n
            # https://curl.haxx.se/rfc/cookie_spec.html\n
            # This is a generated file! Do not edit.\n" 
            + toString();
    }

    public static function parseNetScapeString(netscapeStr:String):CookieJar
    {
        var jar = new CookieJar();

        //TODO parse string into cookies in the jar
        for (line in netscapeStr.split("\n"))
        {
            var tokens = line.split("\t");
            if (tokens.length < 7)
                continue;

            var cookie = new Cookie();
            cookie.domain = tokens[0];
            cookie.domainInitialDot = tokens[1] == "TRUE"? true : false;
            cookie.path = tokens[2];
            cookie.secure = tokens[3] == "TRUE"? true : false;
            cookie.expires = Std.parseInt(tokens[4]);
            cookie.name = tokens[5];
            cookie.value = tokens[6];

            jar.cookies.push(cookie);
        }

        return jar;
    }


    public function toString():String
    {
        var ret = "";

        for (cookie in cookies)
        {
            var line = new StringBuf();
            line.add(cookie.domain);
            line.add("\t");
            line.add(Std.string(cookie.domainInitialDot).toUpperCase());
            line.add("\t");
            line.add(cookie.path);
            line.add("\t");
            line.add(Std.string(cookie.secure).toUpperCase());
            line.add("\t");
            line.add(cookie.expires);
            line.add("\t");
            line.add(cookie.name);
            line.add("\t");
            line.add(cookie.value);
            line.add("\n");
            ret += line.toString();
        }

        return ret;
    }
    //TODO save to file in netscape format

    //TODO load from netscape format

}
