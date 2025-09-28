# TODO: Fix Auth Issues

## 1. Add Dependencies
- [x] Add google_sign_in and flutter_facebook_auth to pubspec.yaml
- [x] Run flutter pub get

## 2. Implement Social Login
- [x] Update auth_service.dart: Implement signInWithGoogle and signInWithFacebook
- [ ] Update auth_provider.dart: Ensure social methods work and navigate properly

## 3. Add Forgot Password
- [x] Create lib/screens/auth/forgot_password_screen.dart
- [x] Update login_screen.dart: Implement forgot password button to navigate to new screen

## 4. Add Terms and Privacy
- [x] Create lib/screens/auth/terms_screen.dart
- [x] Create lib/screens/auth/privacy_screen.dart
- [x] Update signup_screen.dart: Make terms and privacy checkboxes link to respective screens

## 5. Remove Unused File
- [x] Delete lib/services/createa_ccount_page.dart

## 6. Ensure Auth Navigation
- [ ] Check and fix navigation in login/signup screens after success
- [x] Add auth checks in cart and product screens

## 7. Test
- [ ] Test auth flows, social login, forgot password, terms links
- [ ] Test cart/purchase auth requirement
