stop();

var host = this;
var target = host.createEmptyMovieClip("target", 1);
var frame = 0;
var started = false;
var framesSinceUnload = 0;

target.loadMovie("loaded.swf");

host.onEnterFrame = function() {
    frame++;

    if (!started && target.loadedReady == true) {
        started = true;
        trace("loaded movie ready");

        // Exercise the stale queued-unload case with a real loaded movie:
        // the missing load supersedes the first unload, then a second unload
        // is requested in the same frame.
        target.unloadMovie();
        target.loadMovie("missing-review-test.swf");
        target.unloadMovie();
    } else if (started) {
        framesSinceUnload++;
        if (framesSinceUnload == 3) {
            var customType = typeof(target.customValue);
            trace("customValue after retry unload: " + customType);
            if (customType == "undefined") {
                trace("MISSING_LOAD_UNLOAD_COMPLETE");
            } else {
                trace("MISSING_LOAD_UNLOAD_UNEXPECTED");
            }
            delete host.onEnterFrame;
        }
    }

    if (!started && frame == 60) {
        trace("loaded movie timed out");
        trace("MISSING_LOAD_UNLOAD_TIMEOUT");
        delete host.onEnterFrame;
    }
};
