trace("MovieClipLoader unload during preload progress test started");

var frame = 0;
var progressCount = 0;
var progressAfterUnload = 0;
var completeReceived = false;
var initReceived = false;
var errorReceived = false;
var unloadRequested = false;

var target = this.createEmptyMovieClip("target", 1);
target.onUnload = function() {
    trace("target onUnload");
};

function requestUnload(clip, source, framesLoaded, totalFrames, loadedBytes, totalBytes) {
    if (unloadRequested) {
        return;
    }

    unloadRequested = true;

    trace("unload requested from " + source
        + ": frames=" + framesLoaded + "/" + totalFrames
        + " bytes=" + loadedBytes + "/" + totalBytes);

    clip.unloadMovie();
    trace("unloadMovie returned from " + source);
}

var loader = new MovieClipLoader();
var listener = {};

listener.onLoadStart = function(clip) {
    trace("onLoadStart");
};

listener.onLoadProgress = function(clip, loadedBytes, totalBytes) {
    progressCount++;

    trace("onLoadProgress " + progressCount
        + ": bytes=" + loadedBytes + "/" + totalBytes
        + " frames=" + clip._framesloaded + "/" + clip._totalframes);

    if (!unloadRequested) {
        // This callback follows onLoadStart but precedes onLoadComplete.
        // In Ruffle's baseline, the first callback already has a parsed,
        // partially preloaded MovieClip. Flash's exposed frame counters may
        // still show the initial 1/1 state at this point.
        requestUnload(
            clip,
            "onLoadProgress",
            clip._framesloaded,
            clip._totalframes,
            loadedBytes,
            totalBytes
        );
    } else {
        progressAfterUnload++;
    }
};

listener.onLoadComplete = function(clip, httpStatus) {
    completeReceived = true;
    trace("onLoadComplete status=" + httpStatus
        + " frames=" + clip._framesloaded + "/" + clip._totalframes);
};

listener.onLoadInit = function(clip) {
    initReceived = true;
    trace("onLoadInit loadedMarker=" + clip.loadedMarker
        + " frames=" + clip._framesloaded + "/" + clip._totalframes);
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
        trace("poll frame=" + frame
            + " progress=" + progressCount
            + " progressAfterUnload=" + progressAfterUnload
            + " complete=" + completeReceived
            + " init=" + initReceived
            + " error=" + errorReceived
            + " marker=" + target.loadedMarker
            + " loaded=" + target._framesloaded
            + " totalframes=" + target._totalframes);
    }

    if (frame == 210) {
        trace("summary progress callbacks=" + progressCount);
        trace("summary progress callbacks after unload=" + progressAfterUnload);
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
