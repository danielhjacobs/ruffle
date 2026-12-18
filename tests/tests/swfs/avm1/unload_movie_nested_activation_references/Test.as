stop();

var host = this;
var target = host.createEmptyMovieClip("target", 1);
var savedTarget = target;
var frame = 0;

target.marker = "old";

function readSavedTarget(label) {
    trace(label + " savedMarker=" + savedTarget.marker);
}

target.onUnload = function() {
    // Renaming makes path-based fallback miss the clip while its unload
    // handler is running. The cached reference must remain usable.
    this._name = "renamed";

    trace("handler direct savedMarker=" + savedTarget.marker);
    readSavedTarget("nested function");

    try {
        throw "expected";
    } catch (error) {
        readSavedTarget("catch activation");
    }

    trace("UNLOAD_NESTED_ACTIVATION_COMPLETE");
};

host.onEnterFrame = function() {
    frame++;

    if (frame == 2) {
        trace("before unload savedMarker=" + savedTarget.marker);
        target.unloadMovie();
    }
};
