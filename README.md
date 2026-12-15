# Siege Lines for iPhone

The iPhone build of Siege Lines (Unity 6000.6.12f1), exported from the game's source in [tgopinath/siege-lines](https://github.com/tgopinath/siege-lines). It's the same game as the Android app (portrait).

Unity's iOS player library is far over GitHub's file limit, so this repo keeps only an editor build script (`IOSBuild.cs`) and `build-ios.sh`; the script generates the Xcode project from the source.

## Build
Needs Unity 6000.6.12f1 with **iOS Build Support**, a signed-in Unity licence, and Xcode.
```
./build-ios.sh            # export and build for iPhone (unsigned)
./build-ios.sh --export   # export only; then open xcode/Unity-iPhone.xcodeproj, pick your team and run it on a device
```
The source is pinned to commit `6f2cb552bc3d305b3c09e6a5cddbff1f694b472c`; pass `SOURCE_REF=main` to build the latest one.

Bundle id: `com.gopinath.siegelines`
