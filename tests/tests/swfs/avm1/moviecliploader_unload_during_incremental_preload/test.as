trace("MovieClipLoader unload from progress callback");
stop();

var frame = 0;
var progressAfterUnload = false;
var unloadRequested = false;
var completeReceived = false;
var initReceived = false;
var errorReceived = false;
var unloadReceived = false;

var target = this.createEmptyMovieClip("target", 1);
target.onUnload = function() {
    unloadReceived = true;
    trace("target onUnload");
};

var loader = new MovieClipLoader();
var listener = {};

listener.onLoadStart = function(clip) {
    trace("onLoadStart");
};

listener.onLoadProgress = function(clip, loadedBytes, totalBytes) {
    if (!unloadRequested) {
        unloadRequested = true;
        trace("onLoadProgress before unload");
        clip.unloadMovie();
        trace("unloadMovie returned from onLoadProgress");
    } else if (!progressAfterUnload) {
        progressAfterUnload = true;
        trace("onLoadProgress after unload");
    }
};

listener.onLoadComplete = function(clip, httpStatus) {
    completeReceived = true;
    trace("onLoadComplete status=" + httpStatus);
};

listener.onLoadInit = function(clip) {
    initReceived = true;
    trace("onLoadInit marker=" + clip.loadedMarker);
};

listener.onLoadError = function(clip, errorCode, httpStatus) {
    errorReceived = true;
    trace("onLoadError " + errorCode + " " + httpStatus);
};

loader.addListener(listener);
loader.loadClip("127.0.0.1/child.swf?debug-chunk-size=16", target);
trace("loadClip returned");

this.onEnterFrame = function() {
    frame++;
    if (frame == 24) {
        trace("summary progress after unload=" + progressAfterUnload);
        trace("summary complete received=" + completeReceived);
        trace("summary init received=" + initReceived);
        trace("summary error received=" + errorReceived);
        trace("summary unload received=" + unloadReceived);
        trace("summary target marker=" + target.loadedMarker);
        trace("summary target frames=" + target._framesloaded + "/" + target._totalframes);
        trace("MCL_PROGRESS_ONCE_COMPLETE");
        delete this.onEnterFrame;
    }
};
