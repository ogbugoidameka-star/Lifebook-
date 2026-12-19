# Lifebook Flutter starter
Starter source for Lifebook Android + separate admin dashboard. Not a compiled APK or production-ready release.

## Build
1. Create a Supabase project and run `supabase/schema.sql` in SQL Editor.
2. Install Flutter/Android SDK in a cloud IDE or computer.
3. In `mobile/`, run `flutter create .` then `flutter pub get`.
4. Replace the placeholders in `mobile/lib/config.dart` with Supabase Project URL and anon key.
5. Run `flutter run` or `flutter build apk --release`.

Never put Supabase service-role or Paystack secret keys in app/browser code.
The admin UI is a dashboard shell; real admin actions must go through protected server functions with role checks and audit logs.
Paystack function is a verification skeleton. Add authenticated ownership checks, expected amount/currency validation, replay protection and secure database activation before production.

Included starter features: auth, feed read, text post, like, profile shell, bottom nav, admin web dashboard, SQL schema/RLS, Paystack function skeleton.
Planned screens: Discover, Reels, Chat, Notifications, Premium, tips and advertising. They currently have placeholder UI or database structure, and require further implementation.

Pricing display: Premium ₦2,500/month; advertiser plan ₦20,000/week. Pricing does not activate paid access until backend payment logic is completed.
