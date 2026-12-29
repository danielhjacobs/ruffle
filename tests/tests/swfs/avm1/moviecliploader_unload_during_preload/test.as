trace("MovieClipLoader unload during incremental preload");
stop();

var frame = 0;
var unloadRequested = false;
var completeReceived = false;
var initReceived = false;
var errorReceived = false;
var completeProgressReceived = false;

var target = this.createEmptyMovieClip("target", 1);
var loader = new MovieClipLoader();
var listener = {};

listener.onLoadStart = function(clip) {
    trace("onLoadStart");
};

listener.onLoadProgress = function(clip, loadedBytes, totalBytes) {
    if (!unloadRequested && totalBytes > 0 && loadedBytes < totalBytes) {
        unloadRequested = true;
        trace("onLoadProgress partial");
        if (typeof clip.unloadMovie == "function") {
            clip.unloadMovie();
            trace("unloadMovie returned from partial onLoadProgress");
        } else {
            trace("onLoadProgress target has no unloadMovie method");
        }
    }

    if (!completeProgressReceived && totalBytes > 0 && loadedBytes >= totalBytes) {
        completeProgressReceived = true;
        trace("onLoadProgress complete");
    }
};

listener.onLoadComplete = function(clip, httpStatus) {
    completeReceived = true;
    trace("onLoadComplete");
};

listener.onLoadInit = function(clip) {
    initReceived = true;
    trace("onLoadInit marker=" + clip.childMarker
        + " totalframes=" + clip._totalframes);
};

listener.onLoadError = function(clip, errorCode, httpStatus) {
    errorReceived = true;
    trace("onLoadError " + errorCode + " " + httpStatus);
};

loader.addListener(listener);
loader.loadClip("127.0.0.1/child.swf", target);
trace("loadClip returned");

this.onEnterFrame = function() {
    frame++;

    if (frame == 72) {
        trace("final unload requested=" + unloadRequested);
        trace("final complete progress received=" + completeProgressReceived);
        trace("final complete received=" + completeReceived);
        trace("final init received=" + initReceived);
        trace("final error received=" + errorReceived);
        trace("final target marker=" + target.childMarker);
        trace("final target totalframes=" + target._totalframes);
        trace("MCL_UNLOAD_DURING_PRELOAD_COMPLETE");
        delete this.onEnterFrame;
    }
};
