trace("MovieClipLoader unload during incremental preload test started");

var frame = 0;
var progressAfterUnload = false;
var completeReceived = false;
var initReceived = false;
var errorReceived = false;
var unloadRequested = false;

var target = this.createEmptyMovieClip("target", 1);
target.onUnload = function() {
    trace("target onUnload");
};

var loader = new MovieClipLoader();
var listener = {};

listener.onLoadStart = function(clip) {
    trace("onLoadStart");
};

listener.onLoadProgress = function(clip, loadedBytes, totalBytes) {
    if (!unloadRequested) {
        trace("onLoadProgress before unload");
        unloadRequested = true;
        trace("unload requested from onLoadProgress");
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
    trace("onLoadInit loadedMarker=" + clip.loadedMarker);
};

listener.onLoadError = function(clip, errorCode, httpStatus) {
    errorReceived = true;
    trace("onLoadError " + errorCode + " " + httpStatus);
};

loader.addListener(listener);
loader.loadClip("child.swf", target);
trace("loadClip returned");

this.onEnterFrame = function() {
    frame++;
    if (frame % 30 == 0) {
        trace("poll frame=" + frame);
    }
    if (frame == 210) {
        trace("summary progress callback after unload=" + progressAfterUnload);
        trace("summary complete received=" + completeReceived);
        trace("summary init received=" + initReceived);
        trace("summary error received=" + errorReceived);
        trace("summary unload requested=" + unloadRequested);
        trace("summary target frames=" + target._framesloaded + "/" + target._totalframes);
        trace("summary target loadedMarker=" + target.loadedMarker);
        trace("PRELOAD_PROGRESS_UNLOAD_TRACE_FINISHED");
        delete this.onEnterFrame;
    }
};
