stop();

var host = this;
var constructCalls = 0;
var frame = 0;

MovieClip.prototype.onConstruct = function() {
    constructCalls++;
    trace("onConstruct called for " + this._name);
};

var clip = host.createEmptyMovieClip("clip", 1);
clip.unloadMovie();

host.onEnterFrame = function() {
    frame++;
    if (frame == 3) {
        trace("SWF5 onConstruct calls: " + constructCalls);
        trace("SWF5_ONCONSTRUCT_COMPLETE");
        delete host.onEnterFrame;
    }
};
