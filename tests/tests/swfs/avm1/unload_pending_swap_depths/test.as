stop();

var host = this;
var sibling = host.createEmptyMovieClip("sibling", 2);
sibling.marker = "live-sibling";

var clip = host.createEmptyMovieClip("target", 1);
clip.marker = "pending-removal-instance";

var unloadCalls = 0;
var targetEnterFrames = 0;
clip.onEnterFrame = function() {
    targetEnterFrames++;
};
clip.onUnload = function() {
    unloadCalls++;
    trace("onUnload before target depth=" + this.getDepth());
    trace("onUnload before sibling depth=" + sibling.getDepth());

    // The pending clip swaps with a live sibling rather than specifying a
    // numeric destination depth.
    this.swapDepths(sibling);

    trace("onUnload after target depth=" + this.getDepth());
    trace("onUnload after sibling depth=" + sibling.getDepth());
    trace("onUnload target marker=" + this.marker);
};

clip.removeMovieClip();
trace("removeMovieClip returned");

var frames = 0;
host.onEnterFrame = function() {
    frames++;
    if (frames == 5) {
        var depth1 = host.getInstanceAtDepth(1);
        var depth2 = host.getInstanceAtDepth(2);

        trace("final onUnload calls=" + unloadCalls);
        trace("target enterFrame callbacks=" + targetEnterFrames);
        trace("depth 1 name=" + (depth1 == undefined ? "undefined" : depth1._name));
        trace("depth 2 name=" + (depth2 == undefined ? "undefined" : depth2._name));
        trace("sibling saved reference depth=" + sibling.getDepth());
        trace("sibling marker=" + sibling.marker);
        trace("host.target exists=" + (host.target != undefined));
        trace("P2_PENDING_SIBLING_SWAP_COMPLETE");

        delete this.onEnterFrame;
        fscommand("quit");
    }
};
