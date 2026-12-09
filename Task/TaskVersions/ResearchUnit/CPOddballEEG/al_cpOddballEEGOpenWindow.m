function display = al_cpOddballEEGOpenWindow(display, ptbScreen, windowRect, backgroundCol)
%AL_CPODDBALLEEGOPENWINDOW This function opens the Psychtoolbox window
% on Windows, Linux, and macOS, also with several monitors
%
%   The shared function al_display.openWindow expects a single screen
%   rectangle from get(0,'MonitorPositions'). With two monitors, this is a
%   2 x 4 matrix, so that Screen('OpenWindow') fails ("rect argument not
%   4 elements in size"). This function instead uses Psychtoolbox's own
%   screen numbers:
%
%       Windows (two monitors): screen 0 = whole desktop,
%                               screen 1 = DISPLAY1, screen 2 = DISPLAY2
%       Linux (one X screen per monitor): screen 0, screen 1
%       Linux (one X screen across both monitors): screen 0 only
%                               -> set windowRect to the participant's
%                                  monitor, e.g., [1920 0 3840 1080]
%       macOS: screen 0 = main display, screen 1 = second display
%
%   Input
%       display: Display-object instance
%       ptbScreen: Psychtoolbox screen number (see above)
%       windowRect: [] for full screen, or [left top right bottom] in pixels
%       backgroundCol: Background color
%
%   Output
%       display: Display-object instance with opened window

% Open window: full screen of ptbScreen or in specified rectangle
if isempty(windowRect)
    [display.window.onScreen, display.windowRect] = Screen('OpenWindow', ptbScreen, backgroundCol);
else
    [display.window.onScreen, display.windowRect] = Screen('OpenWindow', ptbScreen, backgroundCol, windowRect);
end

% Window size and center (as in al_display.openWindow)
[display.window.screenX, display.window.screenY] = Screen('WindowSize', display.window.onScreen);
display.screensize = [0, 0, display.window.screenX, display.window.screenY];
display.screensizePart = display.screensize(3:4);
display.zero = display.screensizePart / 2;
display.window.centerX = display.window.screenX * 0.5;
display.window.centerY = display.window.screenY * 0.5;
display.window.centerXL = floor(mean([0 display.window.centerX]));
display.window.centerXR = floor(mean([display.window.centerX display.window.screenX]));

end
