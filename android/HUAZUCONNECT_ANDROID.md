# huazuConnect Android branding

This branch contains the Android branding recipe for a human-operated RustDesk client.

The recipe keeps the RustDesk connection protocol and replaces the Android product identity with huazuConnect:

- app label: huazuConnect
- application ID: online.huazu.huazuconnect
- launcher artwork: huazuCon
- Android Kotlin package: online.huazu.huazuconnect
- the ffi package remains separate for JNI compatibility

Run `android/apply-branding.sh /path/to/rustdesk` after cloning the RustDesk source. The resulting Android source is built with the RustDesk Android GitHub Actions workflow. The full edited source archive is also available in the saved files for this chat.

The project remains RustDesk-derived and must retain AGPL-3.0 notices.
