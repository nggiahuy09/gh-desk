# GH Deck

[![CI](https://github.com/nggiahuy09/gh-desk/actions/workflows/ci.yml/badge.svg)](https://github.com/nggiahuy09/gh-desk/actions/workflows/ci.yml)

GH Deck biến điện thoại Android cũ thành màn hình phụ đặt trên bàn: giờ, thời tiết, pin, nhắc nhở, quota Claude (ước tính), thông báo điện thoại và dữ liệu đẩy từ máy tính qua Bluetooth. Phase 1 chạy hoàn toàn local, không cần server.

- Android trước (thiết bị chính: OnePlus Ace 3, ColorOS), iOS sau với tập tính năng hẹp hơn.
- Màn hình ngang, luôn sáng, theme tối thuần đen.
- Mỗi tính năng là một module bật/tắt được trong Settings.

## Yêu cầu

- [FVM](https://fvm.app) — phiên bản Flutter được ghim trong `.fvmrc` (hiện là 3.35.6).
- Android SDK; Xcode nếu build iOS.

## Chạy

```bash
fvm install
fvm flutter pub get
fvm flutter run
```

## Kiểm tra

```bash
fvm flutter analyze
fvm flutter test
```

Test chạy trên máy Android thật (gọi Pigeon sang Kotlin), lấy id máy từ `fvm flutter devices`:

```bash
fvm flutter test integration_test -d <id máy>
```

Workflow [Device tests](.github/workflows/device-tests.yml) chạy các test này trên emulator Android (API 34) khi PR đổi code native, schema Pigeon hoặc test trong `integration_test/`.

CI ([.github/workflows/ci.yml](.github/workflows/ci.yml)) chạy đúng các bước trên cộng `dart format --set-exit-if-changed` và build APK debug cho mỗi PR và mỗi push lên `main`; phiên bản Flutter đọc từ `.fvmrc`. APK chỉ được upload làm artifact khi chạy tay (tab Actions → CI → Run workflow). File sinh tự động (Drift, Pigeon, lockfile) được đánh dấu trong `.gitattributes` để thu gọn trong diff trên GitHub; GitHub vẫn đếm chúng trong "Files changed", nhưng theo quy ước của plan thì không tính vào ngân sách file của PR.

Lint dùng [very_good_analysis](https://pub.dev/packages/very_good_analysis), cấu hình trong `analysis_options.yaml`.

## Kiến trúc

Clean Architecture theo feature, BLoC (flutter_bloc), go_router:

```text
lib/
  main.dart, app.dart
  base/          contract và hạ tầng dùng chung: bootstrap, logging, routes, domain, gateway (database, platform, ble, api)
  di/            get_it (thêm cùng repository đầu tiên)
  src/features/  {feature}/data | domain | presentation
  src/shared/    widget, helper, feature registry dùng chung
```

Quy ước code và quy tắc từng lớp nằm trong [CLAUDE.md](CLAUDE.md) và [.ai/rules/](.ai/rules); đọc trước khi viết code.

## Quy ước

- Mỗi task là một PR, tiêu đề bắt đầu bằng ID (`GHD-001 …`), nhánh `task/GHD-001` tạo từ `main` mới nhất.
- Repo công khai: không commit khóa, token, khóa ghép đôi hay log thật.

## License

[MIT](LICENSE)
