# Thiết lập NOVA AI Chat (Windows, từng bước)

Hiện tại **chưa có** khóa Gemini, dự án Firebase, hay AI Gateway đang chạy. Bạn cần làm 5 bước dưới đây. Không bước nào cần dán khóa vào mã Flutter.

> Các lệnh dùng PowerShell. Cần cài sẵn: Flutter, Node.js LTS, Firebase CLI (`npm i -g firebase-tools`), Google Cloud CLI (xem PHASE1_PLAN.md mục 10).

## Bước 1 - Lấy Gemini API key
1. Mở https://aistudio.google.com/apikey và đăng nhập tài khoản Google.
2. Bấm **Create API key**, chọn/ tạo một project, sao chép khóa (bắt đầu bằng `AIza...`).
3. Giữ khóa này bí mật. Không dán vào chat, không commit lên git.
4. Tên model: mặc định gateway dùng `gemini-3.8-flash`. Hãy đối chiếu với danh sách model hiện hành tại https://ai.google.dev/gemini-api/docs/models và đổi bằng biến `GEMINI_MODEL` nếu cần. (`gemini-2.5-flash` hiện chỉ còn mở cho người đã dùng trước đó.)

## Bước 2 - Tạo dự án Firebase
1. https://console.firebase.google.com -> **Add project**.
2. Nâng lên gói **Blaze** (cần cho Cloud Run) và đặt **Budget alert** (ví dụ 5 USD) để tránh phát sinh ngoài ý muốn.
3. **Build -> Authentication -> Get started -> Sign-in method -> Anonymous -> Enable.**
   (Tạm dùng đăng nhập ẩn danh đến Phase 3 làm đăng nhập thật.)
4. **Build -> Firestore Database -> Create database** (chọn Production mode, chọn vùng gần bạn, ví dụ `asia-southeast1`).

## Bước 3 - Kết nối app Flutter với Firebase
Tạo thư mục Android với package **com.novaai.app** bằng script (xem ANDROID_BUILD.md):
```powershell
cd nova_ai
powershell -ExecutionPolicy Bypass -File .\tools\build_apk.ps1
```
(Lần đầu script có thể dừng ở bước analyze/test nếu có lỗi; `android/` đã được tạo trước đó.)
Trong Firebase Console: **Project settings -> Your apps -> Android** -> nhập đúng package name `com.novaai.app` -> tải **google-services.json** -> đặt vào `nova_ai\android\app\`.

Thêm plugin Google Services (làm theo hướng dẫn Firebase hiển thị khi thêm app Android, hoặc dùng `dart pub global activate flutterfire_cli` rồi `flutterfire configure`).

Nếu thiếu file này, app vẫn mở được, nhưng Chat sẽ báo: "Firebase is not configured".

## Bước 4 - Triển khai Firestore rules
```powershell
firebase login
firebase use --add          # chọn dự án vừa tạo
firebase deploy --only firestore:rules,firestore:indexes
```

## Bước 5 - Triển khai AI Gateway lên Cloud Run
```powershell
gcloud auth login
gcloud config set project YOUR_PROJECT_ID
gcloud services enable run.googleapis.com secretmanager.googleapis.com cloudbuild.googleapis.com artifactregistry.googleapis.com

# lưu khóa Gemini vào Secret Manager (tạo file tạm bằng Notepad, KHÔNG xuống dòng cuối, rồi xóa)
gcloud secrets create gemini-api-key --data-file=key.txt
del key.txt

# cho phép Cloud Run đọc secret
$PROJECT_NUMBER = gcloud projects describe YOUR_PROJECT_ID --format="value(projectNumber)"
gcloud secrets add-iam-policy-binding gemini-api-key --member="serviceAccount:$PROJECT_NUMBER-compute@developer.gserviceaccount.com" --role="roles/secretmanager.secretAccessor"

gcloud run deploy nova-gateway --source backend/gateway --region asia-southeast1 --allow-unauthenticated --set-secrets GEMINI_API_KEY=gemini-api-key:latest --set-env-vars GEMINI_MODEL=gemini-3.8-flash
```
`--allow-unauthenticated` là bình thường ở đây: gateway tự kiểm tra Firebase ID token ở từng request và từ chối request không hợp lệ (HTTP 401).

Lệnh trên in ra một URL dạng `https://nova-gateway-xxxx.a.run.app`.

Kiểm tra nhanh: mở `URL/healthz` trên trình duyệt, phải thấy `{"ok":true}`.

## Chạy app
```powershell
flutter pub get
flutter run --dart-define=NOVA_GATEWAY_URL=https://nova-gateway-xxxx.a.run.app
```
Build APK: `flutter build apk --release --dart-define=NOVA_GATEWAY_URL=https://...`

## Kiểm thử (khi đã thiết lập xong)
- Gateway (chạy được ngay, không cần khóa): `cd backend\gateway; npm install; npm test`
- Flutter: `flutter analyze; flutter test`
- Thủ công trên điện thoại: gửi tin nhắn -> chữ hiện dần -> bấm **Stop generating** -> chữ dừng ngay; **Regenerate**; **Copy**; thoát ra, vào **Chat History**, mở lại cuộc trò chuyện và hỏi tiếp một câu phụ thuộc ngữ cảnh.

## Lỗi thường gặp
| Thông báo trong app | Nguyên nhân |
|---|---|
| "Firebase is not configured" | Thiếu `google-services.json` / chưa cấu hình Bước 3 |
| "Could not sign in to NOVA" | Chưa bật Anonymous ở Bước 2.3, hoặc không có mạng |
| "AI Gateway address is not configured" | Chưa truyền `--dart-define=NOVA_GATEWAY_URL=...` |
| "not set up correctly on the server" | Khóa Gemini sai/hết hạn, hoặc `GEMINI_MODEL` không tồn tại |
| "Could not save this conversation" | Chưa deploy Firestore rules (Bước 4) hoặc rules từ chối |
