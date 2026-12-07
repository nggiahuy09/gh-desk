# GH Deck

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

Lint dùng [very_good_analysis](https://pub.dev/packages/very_good_analysis), cấu hình trong `analysis_options.yaml`.

## Quy ước

- Mỗi task là một PR, tiêu đề bắt đầu bằng ID (`GHD-001 …`), nhánh `feat/GHD-001-<mô-tả-ngắn>`.
- Repo công khai: không commit khóa, token, khóa ghép đôi hay log thật.

## License

[MIT](LICENSE)
