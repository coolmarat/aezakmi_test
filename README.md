# Artiva - Drawing & Art Gallery App

Мобильное iOS-приложение для рисования и хранения изображений с интеграцией Firebase.

## 📱 Функциональность

### Авторизация
- Вход и регистрация через email/password
- Валидация полей (email формат, пароль 8-16 символов)
- Интеграция с Firebase Auth
- Обработка ошибок Firebase с локализованными сообщениями

### Галерея изображений
- Отображение сетки изображений пользователя
- Real-time синхронизация с Firebase Firestore
- Удаление изображений (long press)
- Кэширование превью

### Редактор
- Холст для рисования с поддержкой:
  - Кисть (выбор цвета, размера)
  - Ластик
  - Палитра цветов
- Импорт изображений из галереи устройства
- Экспорт через нативный Share-попап
- Сохранение в Firebase + автоматический экспорт в галерею
- Локальные уведомления о сохранении

## 🏗 Архитектура

```
lib/
├── core/
│   ├── constants/      # Цвета, строки, константы
│   ├── services/       # AuthService, ImageService, NotificationService
│   ├── theme/          # Темы приложения
│   └── utils/          # Валидаторы
├── features/
│   ├── auth/           # Авторизация (screens, providers, widgets)
│   ├── editor/         # Редактор изображений
│   ├── gallery/        # Галерея
│   └── splash/         # Splash screen
├── models/             # Модели данных (User, Image, DrawingPoint)
├── widgets/            # Общие виджеты
└── main.dart           # Точка входа
```

### Паттерны и подходы
- **State Management**: Provider + ChangeNotifier
- **Архитектура**: Feature-first структура
- **Разделение**: UI / Business Logic / Data Layer

## 🛠 Технологии

| Категория | Технология | Версия |
|-----------|------------|--------|
| Framework | Flutter | 3.x |
| Язык | Dart | 3.x |
| Auth | Firebase Auth | 5.3.4 |
| Database | Cloud Firestore | 5.6.0 |
| State | Provider | 6.1.2 |
| Notifications | flutter_local_notifications | 18.0.1 |
| Images | image_picker, image_gallery_saver | latest stable |

## 🚀 Установка и запуск

### Требования
- Flutter SDK >= 3.0.0
- Xcode (для iOS)
- Firebase проект

### Шаги установки

1. **Клонировать репозиторий**
```bash
git clone <repository-url>
cd artiva
```

2. **Установить зависимости**
```bash
flutter pub get
```

3. **Настроить Firebase**

   a. Создайте проект в [Firebase Console](https://console.firebase.google.com/)
   
   b. Добавьте iOS приложение с Bundle ID: `com.example.artiva`
   
   c. Скачайте `GoogleService-Info.plist` и поместите в `ios/Runner/`
   
   d. Обновите `lib/firebase_options.dart` с вашими данными:
   ```dart
   static const FirebaseOptions ios = FirebaseOptions(
     apiKey: 'YOUR_API_KEY',
     appId: 'YOUR_APP_ID',
     messagingSenderId: 'YOUR_SENDER_ID',
     projectId: 'YOUR_PROJECT_ID',
     storageBucket: 'YOUR_BUCKET',
     iosBundleId: 'com.example.artiva',
   );
   ```

   e. Включите в Firebase Console:
   - Authentication → Email/Password
   - Firestore Database (в test mode для разработки)

4. **Настроить правила Firestore**
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    match /images/{imageId} {
      allow read, write: if request.auth != null && resource.data.userId == request.auth.uid;
      allow create: if request.auth != null;
    }
  }
}
```

5. **Запустить приложение**
```bash
flutter run
```

## 📁 Структура данных Firebase

### Collection: `users`
```json
{
  "email": "user@example.com",
  "name": "User Name",
  "createdAt": Timestamp
}
```

### Collection: `images`
```json
{
  "userId": "uid",
  "authorName": "User Name",
  "title": "Image Title",
  "imageData": "base64_encoded_image",
  "createdAt": Timestamp,
  "updatedAt": Timestamp
}
```

## 🎨 Дизайн

Интерфейс разработан по макетам Figma с использованием:
- Темная тема с градиентным фоном
- Фиолетовая цветовая палитра (#8B5CF6)
- Rounded corners и современный UI

## 📝 Особенности реализации

- **Хранение изображений**: Base64 в Firestore (без Firebase Storage)
- **Проверка интернета**: ConnectivityService с real-time обновлениями
- **Обработка ошибок**: Try/catch с пользовательскими сообщениями
- **Асинхронность**: Future/Stream для Firebase операций
- **Уведомления**: flutter_local_notifications для iOS

## 📄 Лицензия

MIT License
