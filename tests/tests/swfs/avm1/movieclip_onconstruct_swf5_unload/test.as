stop();

var host = this;
if (host.__reviewSwf5UnloadRan != true) {
    host.__reviewSwf5UnloadRan = true;

    var constructCalls = 0;
    var frame = 0;

    MovieClip.prototype.onConstruct = function() {
        constructCalls++;
        trace("onConstruct called for " + this._name);
    };

    trace("unload target exists: " + (host.unloadTarget != undefined));
    host.unloadTarget.unloadMovie();

    host.onEnterFrame = function() {
        frame++;
        if (frame == 3) {
            trace("SWF5 onConstruct calls after unload: " + constructCalls);
            if (constructCalls == 0) {
                trace("SWF5_UNLOAD_ONCONSTRUCT_COMPLETE");
            } else {
                trace("SWF5_UNLOAD_ONCONSTRUCT_UNEXPECTED");
            }
            delete host.onEnterFrame;
        }
    };
}
