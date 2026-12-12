# appipairaq V5

The release contains three standalone ARM64 dylibs: `SideloadUiFix.dylib`, `UIRuntime.dylib`, and `AppSupportKit.dylib`. Inject all three into the same main app. Do not mix previous framework builds or inject into extensions. Mutual verification checks loaded image identities and protected metadata. Persistent failures show an integrity warning before termination. No changes to V4 popup layout or media.
