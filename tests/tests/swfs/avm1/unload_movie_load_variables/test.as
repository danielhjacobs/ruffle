stop();

var host = this;
var target = host.createEmptyMovieClip("target", 1);
var frame = 0;

target.unloadMovie();
target.loadVariables("variables");

host.onEnterFrame = function() {
    frame++;
    if (target.answer != undefined) {
        trace("loaded variable after unload: " + target.answer);
        trace("LOAD_VARIABLES_COMPLETE");
        delete host.onEnterFrame;
    } else if (frame == 35) {
        trace("loadVariables timed out");
        trace("LOAD_VARIABLES_COMPLETE");
        delete host.onEnterFrame;
    }
};
