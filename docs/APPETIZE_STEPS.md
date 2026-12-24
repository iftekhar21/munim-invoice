# Option 3: Real APK on Appetize.io
1. github.com -> New repository "munim" -> Create.
2. Unzip package, upload all files (Add file -> Upload files) -> Commit.
3. Create workflow file manually: Add file -> Create new file -> name: .github/workflows/build.yml -> paste content of github-workflows/build.yml from package -> Commit.
4. Actions tab -> Build Munim -> wait 5-8 min -> Artifacts -> download munim-apk -> unzip -> app-release.apk.
5. appetize.io -> free signup -> Upload APK -> Android -> get shareable link.
6. Login: any mobile, OTP 123456. Demo data built in, no backend needed.
Same APK installs on your phone too. For real data later: rebuild with API_BASE and DEMO off.
