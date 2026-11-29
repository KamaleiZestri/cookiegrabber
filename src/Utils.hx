import haxe.io.Path;
import sys.FileSystem;

using StringTools;

class Utils
{
    /**
        Returns path to `fileName` that is most recently used in the directories of `searchRoots`
        Returns empty string on nothing found.
    **/
    public static function findMostRecentlyUsedFile(searchRoots:Array<String>, fileName:String):String
    {
        //if only 1 path provided, it must be correct?
        // if (searchRoots.length == 1 && !FileSystem.isDirectory(searchRoots[0]))
        // {
        //     var firstChoice = Path.join([searchRoots[0], fileName]);
        //     if(FileSystem.exists(firstChoice)) 
        //         return firstChoice;
        //     else
        //         return "";
        
        // }

        //find all existing `fileName`s in all existing `searchRoots` 
        var paths = new Array<String>();
        for (root in searchRoots)
        {
            if (!FileSystem.exists(root))
                continue;

            for (currDir in walkDirectory(root))
            {
                try 
                {
                    for (currfile in FileSystem.readDirectory(currDir))
                    {
                        if(currfile == fileName)
                            paths.push(Path.join([currDir, currfile])); 
                    }
                }catch (e) {/**read directory fails sometimes **/}
            }
        }

        if (paths.length == 0)
            return "";

        //return most recently used file
        paths.sort((a,b) -> Std.int(FileSystem.stat(a).mtime.getTime() - FileSystem.stat(b).mtime.getTime()));
        return paths[0];
    }

    public static function isPath(possiblePath:String):Bool
    {
        #if windows
        return possiblePath.contains("\\");
        #else
        return possiblePath.contains("/");
        #end
    }

    /**
        Returns ALL subdirectories of a directory recursively. 
    **/
    public static function walkDirectory(root:String):Array<String>
    {
        if(FileSystem.exists(root))
        {
            var dirs = [];
            try
            {
                for (path in FileSystem.readDirectory(root))
                {
                    path = Path.join([root, path]);
                    if (FileSystem.isDirectory(path))
                    {
                        dirs.concat(walkDirectory(path));
                        dirs.push(path);
                    }
                }
            }catch (e) {/*sometimes throws if dir is unreadable*/}

            return dirs;
        }
        else
            return [];
    }
}
