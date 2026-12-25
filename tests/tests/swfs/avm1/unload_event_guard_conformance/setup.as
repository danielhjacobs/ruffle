var phase = 0;
var unloadCalls = 0;
var ticks = 0;

MovieClip.prototype.onUnload = function() {
    if (this._name == "target") {
        unloadCalls++;
        trace("target onUnload " + unloadCalls);
    }
};

this.onEnterFrame = function() {
    ticks++;

    if (phase == 0 && this._currentframe == 2) {
        phase = 1;
        trace("first unloadMovie");
        target.unloadMovie();
    } else if (phase == 1 && target._totalframes == 0) {
        phase = 2;
        trace("first unload completed; rewinding");
        this.gotoAndStop(1);
    } else if (phase == 2 && this._currentframe == 1) {
        phase = 3;
        trace("after rewind; target totalframes=" + target._totalframes);
        target.unloadMovie();
    } else if (phase == 3 && unloadCalls >= 2) {
        phase = 4;
        trace("UNLOAD_EVENT_GUARD_COMPLETE");
        fscommand("quit");
        delete this.onEnterFrame;
    } else if (ticks == 15) {
        trace("UNLOAD_EVENT_GUARD_UNEXPECTED unloadCalls=" + unloadCalls
            + " phase=" + phase
            + " frame=" + this._currentframe
            + " target totalframes=" + target._totalframes);
        fscommand("quit");
        delete this.onEnterFrame;
    }
};
