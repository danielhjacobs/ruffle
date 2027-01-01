trace("MovieClipLoader unload/failure ordering test started");

var goodProgress = 0;
var goodComplete = 0;
var goodError = 0;
var unknownProgress = 0;
var unknownComplete = 0;
var unknownError = 0;
var missingProgress = 0;
var missingComplete = 0;
var missingError = 0;
var frame = 0;

var goodTarget = this.createEmptyMovieClip("goodTarget", 1);
var unknownTarget = this.createEmptyMovieClip("unknownTarget", 2);
var missingTarget = this.createEmptyMovieClip("missingTarget", 3);

var goodLoader = new MovieClipLoader();
var goodListener = {};
goodListener.onLoadStart = function(clip) {
    trace("valid onLoadStart");
};
goodListener.onLoadProgress = function(clip, loaded, total) {
    goodProgress++;
    trace("valid onLoadProgress " + loaded + "/" + total);
    clip.unloadMovie();
    trace("valid unloadMovie returned from progress");
};
goodListener.onLoadComplete = function(clip, status) {
    goodComplete++;
    trace("valid onLoadComplete " + status);
};
goodListener.onLoadInit = function(clip) {
    trace("valid onLoadInit");
};
goodListener.onLoadError = function(clip, code, status) {
    goodError++;
    trace("valid onLoadError " + code + " " + status);
};
goodLoader.addListener(goodListener);
goodLoader.loadClip("child.swf", goodTarget);

var unknownLoader = new MovieClipLoader();
var unknownListener = {};
unknownListener.onLoadStart = function(clip) {
    trace("unknown onLoadStart");
};
unknownListener.onLoadProgress = function(clip, loaded, total) {
    unknownProgress++;
    trace("unknown onLoadProgress " + loaded + "/" + total);
    clip.unloadMovie();
    trace("unknown unloadMovie returned from progress");
};
unknownListener.onLoadComplete = function(clip, status) {
    unknownComplete++;
    trace("unknown onLoadComplete " + status);
};
unknownListener.onLoadInit = function(clip) {
    trace("unknown onLoadInit");
};
unknownListener.onLoadError = function(clip, code, status) {
    unknownError++;
    trace("unknown onLoadError " + code + " " + status);
};
unknownLoader.addListener(unknownListener);
unknownLoader.loadClip("bad.swf", unknownTarget);

var missingLoader = new MovieClipLoader();
var missingListener = {};
missingListener.onLoadStart = function(clip) {
    trace("missing onLoadStart");
};
missingListener.onLoadProgress = function(clip, loaded, total) {
    missingProgress++;
    trace("missing onLoadProgress " + loaded + "/" + total);
};
missingListener.onLoadComplete = function(clip, status) {
    missingComplete++;
    trace("missing onLoadComplete " + status);
};
missingListener.onLoadInit = function(clip) {
    trace("missing onLoadInit");
};
missingListener.onLoadError = function(clip, code, status) {
    missingError++;
    trace("missing onLoadError " + code + " " + status);
    clip.unloadMovie();
    trace("missing unloadMovie returned from error");
};
missingLoader.addListener(missingListener);
missingLoader.loadClip("missing.swf", missingTarget);

this.onEnterFrame = function() {
    frame++;
    if (frame == 40) {
        trace("summary valid progress=" + goodProgress
            + " complete=" + goodComplete + " error=" + goodError);
        trace("summary unknown progress=" + unknownProgress
            + " complete=" + unknownComplete + " error=" + unknownError);
        trace("summary missing progress=" + missingProgress
            + " complete=" + missingComplete + " error=" + missingError);
        trace("MOVIECLIPLOADER_PROGRESS_FAILURE_ORDER_COMPLETE");
        delete this.onEnterFrame;
    }
};
stop();
