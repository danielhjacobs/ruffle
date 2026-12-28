if (_global.p2OnUnloadRewindTargetInitialized != true) {
    _global.p2OnUnloadRewindTargetInitialized = true;

    var target = this["target"];
    target.fixtureMarker = "original-target-state";

    var sentinel = target.createEmptyMovieClip("nativeSentinel", 7);
    sentinel.fixtureMarker = "original-child-state";

    trace("frame 2 target initialized depth=" + target.getDepth());
}
