stop();

var constructCalls = 0;

MovieClip.prototype.onConstruct = function() {
    constructCalls++;
    trace("onConstruct called for " + this._name);
};

// The source clip is already on the timeline. duplicateMovieClip is available
// in SWF5 and constructs a new AVM1 MovieClip after the handler is installed.
var duplicated = source.duplicateMovieClip("duplicated", 2);
trace("duplicateMovieClip returned: " + (duplicated != undefined));

var host = this;
var frame = 0;
host.onEnterFrame = function() {
    frame++;
    if (frame == 3) {
        trace("SWF5 onConstruct calls: " + constructCalls);
        if (constructCalls == 0) {
            trace("SWF5_ONCONSTRUCT_COMPLETE");
        } else {
            trace("SWF5_ONCONSTRUCT_UNEXPECTED");
        }
        delete host.onEnterFrame;
    }
};
