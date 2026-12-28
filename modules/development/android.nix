{ lib, pkgs, ... }:

# Android SDK for command-line builds (Gradle + adb), without Android Studio.
#
# The SDK lives in the read-only Nix store, so Gradle cannot download missing
# parts by itself: when a project needs another compileSdk or Build Tools
# version, add it here and rebuild.
#
# No emulator or system images: they are too heavy for this WSL VM. Use a
# physical device over wireless debugging (`adb pair`, then `adb connect`).

let
  android = pkgs.androidenv.composeAndroidPackages {
    # compileSdk. Independent of a project's minSdk / targetSdk.
    # nixpkgs 26.05 stops at 37.0; Compose 1.13+ needs 37.1, so use Compose 1.12.x.
    platformVersions = [ "37.0" ];

    # Default Build Tools of Android Gradle Plugin 9.0 - 9.5 (9.6 needs 37.0.0).
    buildToolsVersions = [ "36.0.0" ];

    # Obsolete "tools" package, replaced by cmdline-tools.
    toolsVersion = null;

    # Only needed for native (C/C++) code.
    includeCmake = false;
    includeNDK = false;
  };
in
{
  nixpkgs.config = {
    # Accepts the Android SDK licence: https://developer.android.com/studio/terms
    android_sdk.accept_license = true;

    # The SDK is unfree; allow only its packages, not every unfree package.
    # Each part is two packages: the download ("platforms") and the installed
    # result ("android-sdk-platforms").
    allowUnfreePredicate =
      pkg:
      builtins.elem (lib.removePrefix "android-sdk-" (lib.getName pkg)) [
        "cmdline-tools"
        "platform-tools"
        "build-tools"
        "platforms"
      ];
  };

  environment.systemPackages = [
    # adb, fastboot, sdkmanager
    android.androidsdk

    # Only to create a project's wrapper; builds use ./gradlew.
    pkgs.gradle_9
  ];

  environment.variables.ANDROID_HOME = "${android.androidsdk}/libexec/android-sdk";
}
