trace("moviecliploader unload test started");

var frame = 0;
var loadStartTime = -1;
var progressCount = 0;
var completeReceived = false;
var initReceived = false;
var errorReceived = false;
var initFrame = -1;
var finished = false;

var target = this.createEmptyMovieClip("target", 1);
var loader = new MovieClipLoader();
var listener = {};

this.onEnterFrame = function() {
    frame++;

    if (finished) {
        return;
    }

    // The response arrived before the deferred unload.
    // Verify that the target was eventually unloaded anyway.
    if (initFrame >= 0 && frame - initFrame >= 20) {
        finished = true;

        var loaded = target.loaded;
        var totalFrames = target._totalframes;
        var targetUnloaded =
            loaded == undefined && totalFrames == 0;

        trace("progress callbacks: " + progressCount);
        trace("complete received: " + completeReceived);
        trace("init received: " + initReceived);
        trace("error received: " + errorReceived);

        trace("after 20 frames: loaded=" + loaded
            + " totalframes=" + totalFrames);
        trace("target unloaded: " + targetUnloaded);

        if (targetUnloaded) {
            trace("MOVIECLIPLOADER_UNLOAD_IN_LOAD_START_COMPLETE");
        } else {
            trace("MOVIECLIPLOADER_UNLOAD_IN_LOAD_START_FAILED");
        }

        delete this.onEnterFrame;
    }

    // No onLoadInit: check the result after the delayed-response window.
    else if (
        initFrame < 0
        && loadStartTime >= 0
        && getTimer() - loadStartTime >= 5000
    ) {
        finished = true;

        var loadedAfterDelay = target.loaded;
        var totalFramesAfterDelay = target._totalframes;
        var targetUnloadedAfterDelay =
            loadedAfterDelay == undefined
            && totalFramesAfterDelay == 0;

        trace("progress callbacks: " + progressCount);
        trace("complete received: " + completeReceived);
        trace("init received: " + initReceived);
        trace("error received: " + errorReceived);

        trace("after delayed response: loaded=" + loadedAfterDelay
            + " totalframes=" + totalFramesAfterDelay);
        trace("target unloaded: " + targetUnloadedAfterDelay);

        if (
            targetUnloadedAfterDelay
            && progressCount == 0
            && !completeReceived
            && !initReceived
            && !errorReceived
        ) {
            trace("MOVIECLIPLOADER_UNLOAD_DELAYED_RESPONSE_COMPLETE");
        } else {
            trace("MOVIECLIPLOADER_UNLOAD_DELAYED_RESPONSE_FAILED");
        }

        delete this.onEnterFrame;
    }
};

listener.onLoadStart = function(clip) {
    loadStartTime = getTimer();

    trace("start");

    clip.unloadMovie();

    trace("unloadMovie returned from onLoadStart");
};

listener.onLoadProgress = function(clip, loadedBytes, totalBytes) {
    progressCount++;
    trace("progress");
};

listener.onLoadComplete = function(clip, httpStatus) {
    completeReceived = true;
    trace("complete");
};

listener.onLoadInit = function(clip) {
    initFrame = frame;
    initReceived = true;

    trace("init");
    trace("loaded during onLoadInit: " + clip.loaded);
};

listener.onLoadError = function(clip, errorCode, httpStatus) {
    errorReceived = true;
    trace("error " + errorCode + " " + httpStatus);
};

loader.addListener(listener);
loader.loadClip("child.swf", target);

trace("loadClip returned");
stop();
