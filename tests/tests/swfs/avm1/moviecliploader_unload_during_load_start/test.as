trace("moviecliploader unload test started");

var target = this.createEmptyMovieClip("target", 1);
var loader = new MovieClipLoader();
var listener = {};

listener.onLoadStart = function(clip) {
    trace("start");
    clip.unloadMovie();
    trace("unloadMovie returned from onLoadStart");
};

listener.onLoadProgress = function(clip, loadedBytes, totalBytes) {
    trace("progress");
};

listener.onLoadComplete = function(clip, httpStatus) {
    trace("complete");
};

listener.onLoadInit = function(clip) {
    trace("init");
    trace("MOVIECLIPLOADER_UNLOAD_IN_LOAD_START_COMPLETE");
    fscommand("quit");
};

listener.onLoadError = function(clip, errorCode, httpStatus) {
    trace("error " + errorCode + " " + httpStatus);
};

loader.addListener(listener);
loader.loadClip("child.swf", target);
trace("loadClip returned");
stop();
