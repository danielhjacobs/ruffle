stop();

var host = this;
var unloadCalls = 0;
var frame = 0;

function sameNameOnUnload() {
    unloadCalls++;
    trace("onUnload call " + unloadCalls);
    if (unloadCalls == 1) {
        var replacement = host.createEmptyMovieClip("same", 1);
        trace("replacement created: " + (replacement != undefined));
        replacement.onUnload = sameNameOnUnload;
    }
}

var original = host.createEmptyMovieClip("same", 1);
original.onUnload = sameNameOnUnload;
original.unloadMovie();

host.onEnterFrame = function() {
    frame++;
    if (frame == 3) {
        trace("final onUnload calls: " + unloadCalls);
        trace("REPEATED_ONUNLOAD_COMPLETE");
        delete host.onEnterFrame;
    }
};
