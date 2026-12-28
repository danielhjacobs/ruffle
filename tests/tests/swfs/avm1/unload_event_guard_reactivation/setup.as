trace("UNLOAD_EVENT_GUARD_REACTIVATION_START");

if (_global.guardReactivationPhase == undefined) {
    _global.guardReactivationPhase = 0;
    _global.guardReactivationTicks = 0;
    _global.guardReactivationOldUnloads = 0;
    _global.guardReactivationNewUnloads = 0;
    _global.guardReactivationOriginal = target;
    _global.guardReactivationMarker = "same-movieclip-instance";
    target.fixtureMarker = _global.guardReactivationMarker;

    target.onUnload = function() {
        _global.guardReactivationOldUnloads++;
        trace("first onUnload " + _global.guardReactivationOldUnloads);
    };

    this.onEnterFrame = function() {
        _global.guardReactivationTicks++;
        if (_global.guardReactivationPhase == 2
            && _global.guardReactivationTicks >= 5) {
            trace("old onUnload callbacks="
                + _global.guardReactivationOldUnloads);
            trace("new onUnload callbacks="
                + _global.guardReactivationNewUnloads);

            if (_global.guardReactivationOldUnloads == 1
                && _global.guardReactivationNewUnloads == 1) {
                trace("P2_UNLOAD_EVENT_REACTIVATION_COMPLETE");
            } else {
                trace("P2_UNLOAD_EVENT_REACTIVATION_FAILED");
            }
            delete this.onEnterFrame;
        }
    };
}
