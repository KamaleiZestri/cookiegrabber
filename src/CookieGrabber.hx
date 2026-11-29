package;

import Browsers.BrowserName;
// import browsers.Chromium;
import browsers.Firefox;
// import browsers.Webkit;
import haxe.exceptions.NotImplementedException;


class CookieGrabber
{
    /**
        Grabs all cookies from a specific browser.
        @return Cookiejar: all cookiese from `selectedBrowser`
    **/
    public static function grabCookies(selectedBrowser:BrowserName):CookieJar
    {
		switch (Browsers.getType(selectedBrowser))
		{
			// case CHROMIUM: return Chromium.loadCookies(selectedBrowser);
			case FIREFOX: return Firefox.loadCookies(selectedBrowser);
			// case WEBKIT: return Webkit.loadCookies(selectedBrowser);
            default: throw new NotImplementedException();
		}
    }
}
