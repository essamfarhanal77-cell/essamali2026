# بناء ملف APK لـ «بوابة مسار عصام للخريجين والتوظيف» بدون تثبيت Flutter أو Android Studio

لأنك لا تملك بيئة Flutter أو Android Studio على لابتوبك، تم تضمين ملف أتمتة سحابي جاهز داخل المشروع:
`.github/workflows/build-apk.yml`

## خطوات استخراج ملف `app-release.apk` مجاناً عبر GitHub:
1. أنشئ مستودعاً جديداً على حسابك في **GitHub** (مثلاً `masar-essam-alumni`).
2. ارفع محتويات مجلد `masar_essam_alumni_flutter` بالكامل (بما فيها مجلد `.github/workflows/build-apk.yml`) إلى المستودع.
3. ادخل إلى تبويب **Actions** في المستودع واضغط **Build Release APK (Masar Essam Alumni)** ثم **Run workflow** (أو سيبدأ البناء تلقائياً بعد الرفع).
4. خلال 3 إلى 5 دقائق ستجد في أسفل الصفحة قسماً باسم **Artifacts** يحتوي على الملف الجاهز:
   `masar-essam-alumni-release-apk` — نزّله، فك الضغط عنه، وانقل `app-release.apk` إلى هاتفك الأندرويد لتثبيته مباشرة!
