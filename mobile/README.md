## 啟動方式

```bash
cd mobile
flutter pub get
flutter run
```

> Android 模擬器連接後端：`10.0.2.2:8080`
> 實機開發：修改 `lib/services/api_service.dart` 中的 `_baseUrl` 為電腦的區域網路 IP
