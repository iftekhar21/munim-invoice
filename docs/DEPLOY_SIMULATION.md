# 3 ways to run Munim online
## 1. Web simulation on Vercel (recommended, shareable link)
Same Flutter code compiled to web, shown in phone-size layout.
- Push repo to GitHub -> vercel.com -> Import project -> set env API_BASE=https://your-backend-domain
- vercel.json in repo root already has build command + output dir.
- Note: Vercel build image may not have Flutter; if build fails, use option 2.
## 2. Build web in GitHub Actions, deploy output to Vercel (reliable)
- Push to GitHub, Actions tab runs Build Munim, download munim-web artifact.
- Or connect Vercel to deploy the build/web folder from CI using Vercel CLI token in Actions secrets.
## 3. Real APK in online Android emulator
- Download munim-apk from GitHub Actions artifacts (install on your phone directly), OR
- Upload APK to appetize.io (free tier) -> shareable link running real APK in browser emulator. BrowserStack App Live is paid alternative.
## Backend must be online too
App alone shows login; data needs backend deployed (Render/Railway/VPS Docker) with HTTPS, set API_BASE to it.
Demo mode: OTP_DEV_MODE=true, OTP 123456.
