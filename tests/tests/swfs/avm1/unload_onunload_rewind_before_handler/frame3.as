trace("frame 3 DoAction before rewind; parentFrame=" + this._currentframe);
var before = this["target"];
trace("before rewind target depth="
    + (before == undefined ? "missing" : before.getDepth()));
this.gotoAndStop(2);
var after = this["target"];
trace("frame 3 DoAction after rewind; parentFrame=" + this._currentframe);
trace("after rewind target present=" + (after != undefined));
trace("after rewind target depth="
    + (after == undefined ? "missing" : after.getDepth()));
trace("after rewind target marker="
    + (after == undefined ? "missing" : after.fixtureMarker));
trace("after rewind child marker="
    + (after == undefined || after.nativeSentinel == undefined
        ? "missing"
        : after.nativeSentinel.fixtureMarker));
trace("onLoad callbacks after rewind=" + _global.p2PreCallbackRewindLoads);
trace("onConstruct callbacks after rewind=" + _global.p2PreCallbackRewindConstructs);
