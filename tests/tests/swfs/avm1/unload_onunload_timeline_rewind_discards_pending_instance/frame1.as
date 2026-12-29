if (_global.pendingTimelineRewindInitialized != true) {
    _global.pendingTimelineRewindInitialized = true;
    _global.pendingTimelineRewindUnloads = 0;
    _global.pendingTimelineRewindTicks = 0;

    var target = this["target"];
    target.fixtureMarker = "original-pending-instance";
    target._x = 137;
    target._y = 91;

    var sentinel = target.createEmptyMovieClip("nativeSentinel", 7);
    sentinel.fixtureMarker = "original-nested-child";

    trace("frame 1 initialized target depth=" + target.getDepth());
    trace("original native transform=" + target._x + "," + target._y);

    MovieClip.prototype.onUnload = function() {
        if (this._name == "target") {
            _global.pendingTimelineRewindUnloads++;
            trace("target onUnload " + _global.pendingTimelineRewindUnloads
                + " marker=" + this.fixtureMarker
                + " child="
                + (this.nativeSentinel == undefined
                    ? "missing"
                    : this.nativeSentinel.fixtureMarker)
                + " transform=" + this._x + "," + this._y
                + " depth=" + this.getDepth()
                + " parentFrame=" + this._parent._currentframe);

            if (_global.pendingTimelineRewindUnloads == 1) {
                this._parent.gotoAndStop(2);

                var restoredDuringCallback = this._parent["target"];
                trace("rewind in onUnload returned parentFrame="
                    + this._parent._currentframe);
                trace("target marker while onUnload is running="
                    + (restoredDuringCallback == undefined
                        ? "missing"
                        : restoredDuringCallback.fixtureMarker));
                trace("target child while onUnload is running="
                    + (restoredDuringCallback == undefined
                        || restoredDuringCallback.nativeSentinel == undefined
                        ? "missing"
                        : restoredDuringCallback.nativeSentinel.fixtureMarker));
            }
        }
    };

    this.onEnterFrame = function() {
        _global.pendingTimelineRewindTicks++;

        if (_global.pendingTimelineRewindTicks == 1) {
            this.gotoAndStop(2);
            trace("advanced to persistent frame 2");
        } else if (_global.pendingTimelineRewindTicks == 3) {
            this.gotoAndStop(3);
            trace("requested frame 3 RemoveObject2");
        } else if (_global.pendingTimelineRewindTicks == 7) {
            var current = this["target"];
            var marker = current == undefined ? "missing" : current.fixtureMarker;
            var childMarker = current == undefined || current.nativeSentinel == undefined
                ? "missing"
                : current.nativeSentinel.fixtureMarker;
            var x = current == undefined ? "missing" : current._x;
            var y = current == undefined ? "missing" : current._y;

            trace("after pending removal completed:");
            trace("parent frame=" + this._currentframe);
            trace("target present=" + (current != undefined));
            trace("target marker=" + marker);
            trace("nested child marker=" + childMarker);
            trace("native transform=" + x + "," + y);
            trace("onUnload callbacks=" + _global.pendingTimelineRewindUnloads);
            trace("PENDING_TIMELINE_REWIND_RECREATION_COMPLETE");

            delete this.onEnterFrame;
        }
    };
}
