stop();
_global.guardReactivationPhase = 1;

trace("target depth before first remove=" + target.getDepth());
target.removeMovieClip();
trace("target depth after first remove=" + target.getDepth());

// Pending-removal clips are moved to negative depths. Restore the original
// positive depth before rewinding so the timeline can retain this same child.
target.swapDepths(1);
trace("target depth after swapDepths(1)=" + target.getDepth());

this.gotoAndStop(1);

var restored = this["target"];
var samePathReference =
    restored == _global.guardReactivationOriginal;
var markerPreserved =
    restored != undefined
    && restored.fixtureMarker == _global.guardReactivationMarker;
trace("same MovieClip after rewind=" + samePathReference);
trace("marker after rewind="
    + (restored == undefined ? "missing" : restored.fixtureMarker));
trace("restored depth="
    + (restored == undefined ? "missing" : restored.getDepth()));

if (restored != undefined) {
    restored.onUnload = function() {
        _global.guardReactivationNewUnloads++;
        trace("second onUnload " + _global.guardReactivationNewUnloads);
    };
}

_global.guardReactivationPhase = 2;
if (restored != undefined) {
    restored.removeMovieClip();
    trace("target depth after second remove=" + restored.getDepth());
}

if (!samePathReference || !markerPreserved) {
    trace("P2_UNLOAD_EVENT_REACTIVATION_IDENTITY_FAILED");
}
