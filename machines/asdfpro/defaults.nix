# macOS settings that differ from the macOS defaults.
{
  system.defaults = {
    NSGlobalDomain = {
      AppleEnableSwipeNavigateWithScrolls = false;
      AppleICUForce24HourTime = true;
      AppleInterfaceStyleSwitchesAutomatically = true;
      AppleMeasurementUnits = "Centimeters";
      AppleMetricUnits = 1;
      AppleTemperatureUnit = "Celsius";
      InitialKeyRepeat = 15;
      KeyRepeat = 1;
      NSAutomaticCapitalizationEnabled = false;
      NSAutomaticSpellingCorrectionEnabled = false;
      "com.apple.trackpad.scaling" = 0.875;
    };

    dock = {
      autohide = true;
      show-recents = false;
      showAppExposeGestureEnabled = true;
      tilesize = 42;
      # Hot corners: bottom left starts the screen saver, bottom right puts the display to sleep.
      wvous-bl-corner = 5;
      wvous-br-corner = 10;
    };

    finder = {
      CreateDesktop = false;
      FXPreferredViewStyle = "Nlsv";
    };

    WindowManager = {
      EnableTiledWindowMargins = false;
      EnableTilingByEdgeDrag = false;
      EnableTilingOptionAccelerator = false;
      EnableTopTilingByEdgeDrag = false;
      HideDesktop = true;
      StageManagerHideWidgets = true;
      StandardHideWidgets = true;
    };

    controlcenter.Sound = true;

    hitoolbox.AppleFnUsageType = "Change Input Source";

    menuExtraClock = {
      Show24Hour = true;
      ShowDate = 2;
    };

    trackpad = {
      Clicking = true;
      TrackpadThreeFingerTapGesture = 0;
    };

    SoftwareUpdate.AutomaticallyInstallMacOSUpdates = false;
  };
}
