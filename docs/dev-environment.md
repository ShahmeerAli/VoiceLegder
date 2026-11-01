# Dev environment

Recorded 1 Nov 2026.

| Item | Value |
|---|---|
| CPU | Core i5 12th gen, integrated graphics, no dedicated GPU |
| RAM | 16 GB (16,108 MB reported by `systeminfo`) |
| OS | Windows 11 Pro, build 26300 |
| Free disk (C:) | 19 GB of 203 GB — enough, since testing is on a physical phone (no emulator images) |
| Flutter | 3.44.6 stable (Dart 3.12.2) |

## Gradle settings

`android/gradle.properties` starts at `-Xmx2g` with `org.gradle.caching=true`.

| Build | Time | Notes |
|---|---|---|
| First debug APK (`flutter build apk --debug`) | ~6 min (366 s) | Cold: includes Gradle/SDK downloads. No memory errors at `-Xmx2g` |

## Tips

- Test on the real phone over USB debugging. No emulator.
- Close Android Studio and extra browser tabs during Gradle builds.
- If memory runs low: `cd android && ./gradlew --stop`.
- Release AABs are built locally: `flutter build appbundle --release` (needs `android/key.properties` for real signing).
