trace("MovieClipLoader unload during incremental preload");
stop();

var frame = 0;
var progressCount = 0;
var unloadRequested = false;
var completeReceived = false;
var initReceived = false;
var errorReceived = false;
var initFrame = -1;

var target = this.createEmptyMovieClip("target", 1);
var loader = new MovieClipLoader();
var listener = {};

listener.onLoadStart = function(clip) {
    trace("onLoadStart frame=" + frame);
};

listener.onLoadProgress = function(clip, loadedBytes, totalBytes) {
    progressCount++;
    if (progressCount == 1 || loadedBytes >= totalBytes) {
        trace("onLoadProgress frame=" + frame
            + " loadedBytes=" + loadedBytes
            + " totalBytes=" + totalBytes
            + " clipLoaded=" + clip.loaded
            + " totalframes=" + clip._totalframes);
    }

    if (!unloadRequested && loadedBytes < totalBytes) {
        unloadRequested = true;
        trace("onLoadProgress is partial: " + loadedBytes + " < " + totalBytes);
        if (typeof clip.unloadMovie == "function") {
            clip.unloadMovie();
            trace("unloadMovie invoked from partial onLoadProgress frame=" + frame);
        } else {
            trace("onLoadProgress target has no unloadMovie method");
        }
    }
};

listener.onLoadComplete = function(clip, httpStatus) {
    completeReceived = true;
    trace("onLoadComplete frame=" + frame
        + " loaded=" + clip.loaded
        + " totalframes=" + clip._totalframes
        + " marker=" + clip.childMarker);
};

listener.onLoadInit = function(clip) {
    initReceived = true;
    initFrame = frame;
    trace("onLoadInit frame=" + frame
        + " loaded=" + clip.loaded
        + " totalframes=" + clip._totalframes
        + " marker=" + clip.childMarker);
};

listener.onLoadError = function(clip, errorCode, httpStatus) {
    errorReceived = true;
    trace("onLoadError " + errorCode + " " + httpStatus);
};

loader.addListener(listener);
loader.loadClip(
    "127.0.0.1/child.swf",
    target
);
trace("loadClip returned");

this.onEnterFrame = function() {
    frame++;

    if (frame % 12 == 0) {
        trace("poll frame=" + frame
            + " progress=" + progressCount
            + " complete=" + completeReceived
            + " init=" + initReceived
            + " error=" + errorReceived
            + " marker=" + target.childMarker
            + " loaded=" + target.loaded
            + " totalframes=" + target._totalframes);
    }

    if (frame == 72) {
        trace("final progress observed=" + (progressCount > 0));
        trace("final unload requested=" + unloadRequested);
        trace("final complete received=" + completeReceived);
        trace("final init received=" + initReceived);
        trace("final error received=" + errorReceived);
        trace("final init frame=" + initFrame);
        trace("final target marker=" + target.childMarker);
        trace("final target loaded=" + target.loaded);
        trace("final target totalframes=" + target._totalframes);
        trace("MCL_UNLOAD_DURING_PRELOAD_COMPLETE");
        delete this.onEnterFrame;
    }
};
