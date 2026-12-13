# Захист ЛР №7. Native Plugins

Тимоць Пауліна Миколаївна, КБ-408.

## Промова

Я реалізувала Native Plugin (нейтів плагін) для ліхтарика Android. У SmartFit Weather довге натискання на аватар викликає FlashlightCubit (флешлайт к’юбіт). Він звертається до сервісу й публікує повідомлення. Коротке натискання нічого не перемикає.

Dart API плагіна викликає MethodChannel (метод ченел). Kotlin перевіряє, чи пристрій має спалах, знаходить потрібну камеру й на окремому потоці викликає CameraManager (камера менеджер). Плагін очікує TorchCallback (торч колбек) і повертає підтверджений результат. На Web та iOS той самий API дає контрольоване повідомлення про відсутність підтримки. Коли застосунок іде у фон, плагін звільняє спалах, який увімкнув.

## Де показувати код

| Шлях і рядок | Блок | Що пояснити |
|---|---|---|
| [pubspec.yaml, 45](../pubspec.yaml#L45) | Git-залежність | URL окремого репозиторію та зафіксований коміт |
| [lib/app/app_dependencies.dart](../lib/app/app_dependencies.dart#L14) | `AppDependencies` | Сервіс створюється один раз і підміняється у тесті |
| [lib/widgets/profile_details.dart](../lib/widgets/profile_details.dart#L34) | `onLongPress` | Секретний жест на наявному аватарі |
| [lib/screens/profile_screen.dart](../lib/screens/profile_screen.dart#L48) | `BlocListener` | Завершений стан дає один SnackBar (снекбар) |
| [lib/logic/flashlight/flashlight_cubit.dart](../lib/logic/flashlight/flashlight_cubit.dart#L11) | `FlashlightCubit` | Захист від паралельної дії й переклад результату |
| [lib/my_flashlight_plugin.dart, 33](https://github.com/paylinocka-crypto/my_flashlight_plugin/blob/main/lib/my_flashlight_plugin.dart#L33) | `MyFlashlightPlugin` | Перевірка платформи й приватний канал |
| [MyFlashlightPlugin.kt, 14](https://github.com/paylinocka-crypto/my_flashlight_plugin/blob/main/android/src/main/kotlin/com/example/my_flashlight_plugin/MyFlashlightPlugin.kt#L14) | Реєстрація Android-плагіна | Прив’язка до Flutter Engine, активності й робочого потоку |
| [CameraTorchPort.kt, 18](https://github.com/paylinocka-crypto/my_flashlight_plugin/blob/main/android/src/main/kotlin/com/example/my_flashlight_plugin/CameraTorchPort.kt#L18) | `open` | Перевірка фічі, пошук ID і підписка на callback |
| [TorchController.kt, 35](https://github.com/paylinocka-crypto/my_flashlight_plugin/blob/main/android/src/main/kotlin/com/example/my_flashlight_plugin/TorchController.kt#L35) | `setForeground`, `toggle` на 44 | Політика фону, timeout і відповідь на запит |
| [AndroidManifest.xml, 2](https://github.com/paylinocka-crypto/my_flashlight_plugin/blob/main/android/src/main/AndroidManifest.xml#L2) | `uses-feature` | Встановлення на пристроях без спалаху |

Основний проєкт розташовано у `C:/FlutterLabs/lab_02`, плагін — у `C:/FlutterLabs/my_flashlight_plugin`. Kotlin-файли лежать у `android/src/main/kotlin/com/example/my_flashlight_plugin/` другого репозиторію.

## Команди та результати

```powershell
Set-Location C:\FlutterLabs\my_flashlight_plugin
flutter pub get
flutter analyze
flutter test --coverage
Set-Location example
flutter build apk --debug
Set-Location android
.\gradlew.bat :my_flashlight_plugin:testDebugUnitTest

Set-Location C:\FlutterLabs\lab_02
flutter pub get
flutter analyze
flutter test --coverage
py scripts/check_loc.py
flutter build apk --release
flutter build web --no-wasm-dry-run
$adb = "$env:LOCALAPPDATA/Android/Sdk/platform-tools/adb.exe"
& $adb devices -l
```

`All tests passed` підтверджує автоматизовані сценарії. `No issues found` означає чистий аналіз. Рядок `Built … app-release.apk` підтверджує збірку APK. `feature:android.hardware.camera.flash` в ADB описує фічу пристрою. Для емулятора це може бути віртуальна камера, тому оцінку фізичного світла робимо на смартфоні.

## Відео №1. Фізичний смартфон

Релізний APK зібрано та перевірено. Під’єднайте смартфон із фізичним спалахом, щоб виконати сценарій.

1. У налаштуваннях смартфона відкрийте відомості про пристрій і кілька разів натисніть номер збірки. У параметрах розробника увімкніть USB debugging (ю-ес-бі дебаґінг).
2. Під’єднайте телефон кабелем із передаванням даних, підтвердьте ключ комп’ютера та виконайте `adb devices -l`. Для телефону має бути стан `device`.
3. Встановіть збірку через `& $adb -s SERIAL install -r C:/FlutterLabs/lab_02/build/app/outputs/flutter-apk/app-release.apk`, підставивши серійний номер замість `SERIAL`.
4. Увійдіть або створіть локальний навчальний акаунт. Почніть запис після входу й приховайте адресу у профілі.
5. Другим телефоном одночасно зніміть екран і місце, куди спрямований спалах. Покажіть коротке натискання на аватар, потім довге. У кадрі має бути видно світло.
6. Довго натисніть ще раз і покажіть вимкнення. Увімкніть знову, згорніть застосунок і покажіть, що світло згасло. Поверніться та перевірте, що воно лишилося вимкненим.

## Відео №2. Непідтримувана платформа

Перевірений запис Chrome збережено локально у `C:/FlutterLabs/lab07-evidence/web-fallback.mp4`. У ньому видно повідомлення після довгого натискання та перехід до екрана «Мої тренування».

Запустіть `flutter run -d chrome --web-hostname localhost --web-port 8087`. Увійдіть під навчальним акаунтом, відкрийте профіль і почніть запис. Натисніть і тримайте аватар. Покажіть попередження про відсутність підтримки. Закрийте профіль та відкрийте список тренувань, щоб показати, що застосунок продовжує працювати. Збережіть MP4 за межами Git і перегляньте його перед передаванням. На емуляторі цей сценарій доречний лише коли Android повідомляє про відсутність апаратного спалаху.

## Контрольні питання

**Platform Channels (платформ ченелз).** Це повідомлення між Dart і платформою. MethodChannel виконує виклик з однією відповіддю. EventChannel (івент ченел) потрібен для потоку подій. У цьому плагіні Android callback внутрішній і підтверджує окрему команду.

**Потік Android.** Нативний обробник MethodChannel за замовчуванням викликається на платформному головному потоці. Метод лише ставить команду в чергу `HandlerThread` (хендлер трид). Пошук камери, перемикання, callback і тайм-аут працюють на цьому окремому потоці.

**FFI (еф-еф-ай).** `dart:ffi` викликає нативні функції за C ABI (сі ей-бі-ай). Тут потрібні Android API та Kotlin lifecycle, тому простіше користуватися MethodChannel. Для готової C-бібліотеки без залежності від Android UI природним вибором була б FFI.

**Фоновий режим.** На паузі `TorchController` скасовує запит, вимикає спалах, який увімкнув плагін, якщо Android ще надає доступ, і відписується від `TorchCallback`. Після повернення потрібне нове довге натискання.

**Фоновий режим.** Callback паузи активності завершує очікування і ставить вимкнення належного плагіну спалаху в ту саму чергу. Повернення у foreground (форґраунд) лише дозволяє нові команди. Плагін не вмикає ліхтарик після повернення самостійно.

[Flutter Platform Channels](https://docs.flutter.dev/platform-integration/platform-channels) · [Огляд Dart FFI](https://dart.dev/interop/c-interop)
