stop();

var intervalTicks = 0;
var rootConstructCalls = 0;
var childConstructCalls = 0;

MovieClip.prototype.onConstruct = function() {
    if (this._parent == undefined) {
        rootConstructCalls++;
        trace("root onConstruct");
    } else {
        childConstructCalls++;
        trace("child onConstruct");
    }
};

var child = createEmptyMovieClip("child", 1);

var intervalId;
intervalId = setInterval(function() {
    intervalTicks++;

    if (intervalTicks == 1) {
        trace("requesting root unload");
        _root.unloadMovie();
        trace("root unloadMovie returned");
    }

    if (intervalTicks == 5) {
        trace("root onConstruct calls=" + rootConstructCalls);
        trace("child onConstruct calls=" + childConstructCalls);
        trace("ROOT_UNLOAD_ONCONSTRUCT_COMPLETE");
        clearInterval(intervalId);
        fscommand("quit");
    }
}, 100);
