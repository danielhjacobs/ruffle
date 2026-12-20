stop();

var host = this;
var target = host.createEmptyMovieClip("target", 1);
var frame = 0;

target.customValue = "before unload";
target.unloadMovie();
target.loadMovie("missing-review-test.swf");
target.unloadMovie();

host.onEnterFrame = function() {
    frame++;
    if (frame == 4) {
        trace("customValue after retry unload: " + typeof(target.customValue));
        trace("MISSING_LOAD_UNLOAD_COMPLETE");
        delete host.onEnterFrame;
    }
};
