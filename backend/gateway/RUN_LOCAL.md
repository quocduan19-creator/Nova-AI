# Chạy NOVA AI Gateway trên máy Windows (để index.html chat với AI thật)

Cần: Node.js 20+ (https://nodejs.org) và một Gemini API key (https://aistudio.google.com/apikey).
KHÔNG dán key vào index.html. Key chỉ nằm trong cửa sổ PowerShell của bạn.

```powershell
cd backend\gateway
$env:GEMINI_API_KEY="DÁN_KEY_CỦA_BẠN_VÀO_ĐÂY"
$env:ALLOW_ANONYMOUS="true"      # chỉ cho bản thử nghiệm, không cần đăng nhập
$env:ENABLE_SEARCH="true"        # (tuỳ chọn) bật tìm kiếm Google + nguồn tham khảo
$env:GEMINI_MODEL="gemini-3.8-flash"   # đổi nếu tên model khác trong tài khoản của bạn
node src/index.js
```
Thấy dòng `NOVA gateway listening on :8080` là xong. Mở index.html trong Chrome, vào AI Chat,
gửi tin nhắn, bấm "Set gateway address" và nhập `http://localhost:8080`.

Triển khai thật (Cloud Run + Firebase đăng nhập): bỏ ALLOW_ANONYMOUS, xem backend/SETUP.md.

## Gửi ảnh cho AI (AI Vision)
Gateway nhận ảnh JPG/PNG/WEBP (tối đa 4 ảnh/tin nhắn, 5 MB/ảnh sau khi thu nhỏ, 10 ảnh/yêu cầu) và chuyển cho Gemini.
Model trong `GEMINI_MODEL` phải là model có hỗ trợ ảnh (các model Gemini hiện nay đều có).
Trong AI Chat bấm biểu tượng ảnh cạnh nút Send (hoặc kéo thả / dán ảnh), nhập câu hỏi rồi Send.
