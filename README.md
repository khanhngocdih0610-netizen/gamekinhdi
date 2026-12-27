# Đêm 11 Tháng 12 (Godot 4.3)
## Thư mục
main.tscn (scene gốc; menu và phòng dựng bằng code, chưa dùng prefab)
scripts/  GameManager (StateMachine, Clue, Ending) · Main (Intro, Menu, Settings, Pause, Notes, thoại) · InputController (HUD) · PlayerController · InteractionSystem · AudioManager (âm thanh tổng hợp) · SaveSystem · SettingsManager
shaders/vhs.gdshader (grain, CRT, VHS, aberration, vignette); dấu ngày là Label đỏ trong Main.gd
ios/ExportOptions.plist · build_ipa.sh · .github/workflows/ios-ipa.yml

## Build
- Không có Mac: đẩy lên GitHub, chạy workflow ios-ipa, tải artifact (IPA CHƯA KÝ). Phải ký bằng Sideloadly/AltStore với Apple ID của bạn mới cài được; tài khoản miễn phí hết hạn sau 7 ngày.
- Có Mac: đổi bundle ID trong export_presets.cfg và ios/ExportOptions.plist, rồi `TEAM_ID=XXXX ./build_ipa.sh`. TestFlight cần Apple Developer trả phí, đổi method thành app-store-connect.

## Cốt truyện
5 chương, 12 mục tiêu (đèn đỏ chỉ chỗ), 3 trang rách ẩn, 3 kết thúc.
## Model / texture
assets/models/*.glb và assets/textures/*.png, tạo bằng tools/gen_assets.py; mở được bằng Blender, thay thế tự do. Trong IPA chúng nằm trong file .pck (dạng đã chuyển đổi), lấy ra bằng GDRE Tools.
