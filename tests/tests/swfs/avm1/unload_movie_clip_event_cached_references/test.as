stop();
trace("UNLOAD_REFERENCE_TEST_STARTED");

var host = this;

// Keep the referenced clip outside the two clips being unloaded. Descendants
// of an unloaded clip receive their own unload handlers first, so using a
// descendant here would test that separate ordering behavior instead.
var survivor = host.createEmptyMovieClip("survivor", 10);
var savedGrandchild = survivor.createEmptyMovieClip("savedGrandchild", 1);
savedGrandchild.marker = "cached nested value";
survivor.savedGrandchild = savedGrandchild;

var clipEventTarget = this.clipEventTarget;
var methodTarget = this.methodTarget;

clipEventTarget.savedChild = survivor;
methodTarget.savedChild = survivor;

trace("initial clipEvent marker="
    + clipEventTarget.savedChild.savedGrandchild.marker);
trace("initial method marker="
    + methodTarget.savedChild.savedGrandchild.marker);

methodTarget.onUnload = function() {
    trace("method onUnload nested marker="
        + this.savedChild.savedGrandchild.marker);
};

var frame = 0;

this.onEnterFrame = function() {
    frame++;

    if (frame == 2) {
        trace("unloading targets");
        clipEventTarget.unloadMovie();
        methodTarget.unloadMovie();
    }

    if (frame == 5) {
        trace("UNLOAD_CLIP_EVENT_REFERENCE_COMPLETE");
        delete this.onEnterFrame;
    }
};
