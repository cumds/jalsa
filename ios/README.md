# الجلسة على الآيفون

مشروع Xcode يشغّل اللعبة كتطبيق آيفون. ملفات اللعبة تنحط داخل التطبيق، فيشتغل بدون نت من أول مرة، بالعربي والإنجليزي.

- المعرّف (Bundle ID): `io.github.cumds.jalsa`
- النسخة: 1.0.0، رقم البناء (Build): 2
- يشتغل على iOS 15 أو أحدث، آيفون فقط، بالطول.

## وش تحتاج
- ماك عليه Xcode 26 أو أحدث من App Store. Apple ما تقبل رفع أقدم منه. (Xcode 27 يحتاج معالج Apple و macOS 26.6 أو أحدث)
- للرفع على TestFlight: اشتراك Apple Developer المدفوع.

## ١. افتح المشروع وشغّله
1. فك الضغط وافتح `ios/Jalsa.xcodeproj`. لا تنقل مجلد `ios` لحاله، لأن المشروع ياخذ اللعبة من المجلد اللي فوقه.
2. من Xcode ‏> Settings ‏> Accounts (أو Apple Accounts) أضف حساب Apple اللي فيه الاشتراك.
3. اضغط `Jalsa` (الأيقونة الزرقاء فوق يسار)، ثم **Signing & Capabilities**، ومن **Team** اختر فريقك المدفوع، مو اللي مكتوب جنبه (Personal Team).
4. اختر من قائمة الأجهزة فوق أي محاكي iPhone، واضغط ▶︎. لازم تطلع شاشة الدلة وتقدر تلعب.

## ٢. ارفعه على TestFlight
1. من قائمة الأجهزة فوق اختر **Any iOS Device (arm64)**.
2. من القائمة: **Product ‏> Archive**، وانتظر لين تفتح نافذة Organizer.
3. اضغط **Distribute App**، اختر **App Store Connect**، ثم **Distribute**.
4. إذا ما أضفت التطبيق في App Store Connect من قبل، Xcode يطلب بياناته وقتها: الاسم «الجلسة - ألعاب الاستراحة»، و SKU ‏`jalsa-ios`.
5. بعد الرفع تعالج Apple النسخة. بعدها افتح التطبيق في [App Store Connect](https://appstoreconnect.apple.com/apps) ‏> **TestFlight**، سوّ مجموعة في Internal Testing، وأضف نفسك.
6. نزّل تطبيق TestFlight على الآيفون، واقبل الدعوة، وثبّت اللعبة.

كل رفعة جديدة تحتاج رقم Build أكبر: Jalsa ‏> General ‏> Identity ‏> Build.

## تجربة مجانية بدون اشتراك
غيّر Bundle Identifier إلى `io.github.cumds.jalsa.dev`، واختر (Personal Team)، ووصّل الآيفون بالكيبل، واضغط ▶︎. أول مرة شغّل «وضع المطور» من الإعدادات > الخصوصية والأمن، ثم وثّق حسابك من الإعدادات > عام > VPN وإدارة الجهاز. التطبيق يوقف بعد ٧ أيام وترجّعه بضغطة ▶︎. رجّع المعرّف قبل الرفع على المتجر.

## تحديث اللعبة
عدّل `index.html` أو `en/index.html` في جذر المستودع كالعادة. ما فيه نسخة ثانية من اللعبة داخل `ios/`. عكس نسخة الموقع، التطبيق ما يتحدّث لحاله، وكل تحديث للعبة يحتاج رفعة جديدة.

المصادر، بتاريخ 2026-12-30: [الرفع من Xcode](https://developer.apple.com/documentation/xcode/distributing-your-app-for-beta-testing-and-releases)، [متطلبات الرفع](https://developer.apple.com/news/upcoming-requirements/)، [متطلبات Xcode](https://developer.apple.com/xcode/system-requirements)، [حدود الحساب المجاني](https://developer.apple.com/support/compare-memberships).
