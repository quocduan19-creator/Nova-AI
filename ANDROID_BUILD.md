# Build APK cho NOVA AI (Windows)

Package ID: **com.novaai.app**. Tên hiển thị: **NOVA AI**.

> Trạng thái: script và hướng dẫn này **chưa được chạy thử** (môi trường của tác giả không có Flutter/Android SDK và không tải được chúng). Nếu có lỗi, gửi lại 40 dòng cuối của cửa sổ lệnh.

## Cách nhanh (một lệnh)
Đã cài Flutter + Android Studio (xem PHASE1_PLAN.md mục 10) và chạy `flutter doctor --android-licenses`.

```powershell
cd nova_ai
powershell -ExecutionPolicy Bypass -File .\tools\build_apk.ps1 -GatewayUrl https://nova-gateway-xxxx.a.run.app
```
Chưa có gateway? Bỏ `-GatewayUrl`: APK vẫn build và mở được, nhưng Chat sẽ báo thiếu cấu hình.

Script làm: tạo thư mục `android/` (chỉ khi chưa có) với package `com.novaai.app`, đặt tên app, thêm quyền INTERNET, nâng minSdk lên >= 23 (Firebase cần), nối cấu hình ký, rồi chạy `pub get -> analyze -> test -> build apk --release`. Cuối cùng tạo **NOVA_AI.apk** ở thư mục dự án, in đường dẫn đầy đủ, dung lượng, SHA-256 và kiểm tra chữ ký.

Script **không bao giờ** tạo/ghi đè keystore và không ghi mật khẩu vào đâu.

## Ký APK (an toàn)
Không có `android\key.properties` -> APK ký bằng khóa debug: **cài thử trên điện thoại được**, nhưng không đưa lên Google Play.

Muốn APK ký bằng khóa của bạn (làm một lần, tự bạn nhập mật khẩu):
```powershell
keytool -genkeypair -v -keystore C:\Users\TEN_BAN\keys\nova-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias nova
```
- Nếu file `.jks` đã tồn tại, **đừng chạy lại lệnh này** (sẽ hỏi ghi đè). Dùng lại file cũ.
- **Sao lưu file .jks và mật khẩu** ở nơi an toàn (USB/trình quản lý mật khẩu). Mất khóa = không cập nhật được app trên Play.
- Để file ngoài thư mục dự án.

Tạo file `android\key.properties` (đã nằm trong `.gitignore`, không commit):
```
storePassword=MAT_KHAU_CUA_BAN
keyPassword=MAT_KHAU_CUA_BAN
keyAlias=nova
storeFile=C:\\Users\\TEN_BAN\\keys\\nova-release.jks
```
Rồi chạy lại script.

Nếu script báo "Could not patch ... add the signing block by hand", thêm vào `android\app\build.gradle.kts`:
```kotlin
import java.util.Properties
import java.io.FileInputStream

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) { keystoreProperties.load(FileInputStream(keystorePropertiesFile)) }

android {
    signingConfigs {
        create("release") {
            if (keystorePropertiesFile.exists()) {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }
    buildTypes {
        release {
            signingConfig = if (keystorePropertiesFile.exists()) signingConfigs.getByName("release") else signingConfigs.getByName("debug")
        }
    }
}
```

## Firebase cho Android
Package name khi thêm app Android trong Firebase Console phải là **com.novaai.app**. Sau khi script tạo `android/`, chạy:
```powershell
dart pub global activate flutterfire_cli
flutterfire configure --platforms=android --android-package-name=com.novaai.app
```
Lệnh này tải `google-services.json` và tự thêm plugin vào Gradle. Xem `backend\SETUP.md`.

## Cài lên điện thoại
Chép `NOVA_AI.apk` sang điện thoại (cáp/Zalo/Drive) -> mở file -> cho phép "Cài đặt ứng dụng không rõ nguồn". Hoặc: `adb install NOVA_AI.apk`.

## Kiểm tra sau khi cài
1. App mở ra, thấy splash NOVA, rồi onboarding, Home.
2. Vào Chat, gửi tin. Nếu hiện thông báo thiếu cấu hình, đối chiếu bảng lỗi trong `backend\SETUP.md`.
3. Kiểm tra giao diện giống bản thiết kế (ảnh chụp trước đó).
