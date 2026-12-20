stop();

var host = this;
var target = host.createEmptyMovieClip("target", 1);
var frame = 0;

target.loadMovie("loaded.swf");

host.onEnterFrame = function() {
    frame++;
    if (host.missingUnloadSequenceStarted == true && frame == 5) {
        var customType = typeof(target.customValue);
        trace("customValue after retry unload: " + customType);
        if (customType == "undefined") {
            trace("MISSING_LOAD_UNLOAD_COMPLETE");
        } else {
            trace("MISSING_LOAD_UNLOAD_UNEXPECTED");
        }
        delete host.onEnterFrame;
    } else if (frame == 55 && host.missingUnloadSequenceStarted != true) {
        trace("loaded movie timed out");
        trace("MISSING_LOAD_UNLOAD_TIMEOUT");
        delete host.onEnterFrame;
    }
};
