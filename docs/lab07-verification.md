# ЛР №7. Протокол приймання

## База ЛР №6

На коміті `aa17646` пройшли 101 Flutter-тест і 12 Flask-тестів, Flutter Analyze завершився без зауважень. Покриття рядків становило 86,69% (1081 із 1247). Перевірка довжини охопила 103 файли, максимум — 149 рядків. Після дозволу власниці PR №6 без конфліктів злито в `main` комітом `53d664c`. Гілка `feature/lab-7-native` створена від цього коміту. [PR №6](https://github.com/paylinocka-crypto/mobile-app-development-labs/pull/6) · [GitHub Actions №14](https://github.com/paylinocka-crypto/mobile-app-development-labs/actions/runs/48182013676)

## Автоматизовані перевірки ЛР №7

| Перевірка | Результат |
|---|---|
| SmartFit Flutter | 108 тестів пройшли. Покриття Dart 87,00% (1118 із 1285 рядків) |
| Flask | 12 тестів пройшли |
| Плагін | 16 Dart-тестів, 100% покриття Dart API (20 із 20 рядків), один widget-тест example |
| Android example і Kotlin | GitHub Actions зібрав debug APK і виконав сім Kotlin-тестів |
| Flutter Analyze | SmartFit і плагін завершили аналіз без зауважень |
| Форматування | SmartFit і плагін пройшли перевірку |
| Android SmartFit | Релізний універсальний APK зібрано, `apksigner verify` завершився успішно. Артефакт `C:/FlutterLabs/lab_02/build/app/outputs/flutter-apk/app-release.apk` (50,9 МБ) |
| Web SmartFit | `flutter build web --no-pub --no-wasm-dry-run` зібрав `build/web`. Перевірено JavaScript-збірку в Chrome |
| Архітектура | 27 із 28 віджетів StatelessWidget (96,43%), 0 викликів `setState`. LOC SmartFit — 107 файлів, максимум 149 рядків, порушень 0. Максимум Dart, Kotlin, Swift та Gradle-файлів плагіна — 129 рядків |
| Git | Версія `v1.0.0` вказує на `f6cbeaee91893a7b53c8ad2b873b77a7fbc3d0ec`. Той самий SHA отримано через Git у `pubspec.lock` |

Регресійний набір перевіряє реєстрацію, вхід, авторизаційну сесію, вихід, профіль, MQTT, стан мережі, REST CRUD, локальний кеш, офлайн-поведінку, реактивний UI та DI. [GitHub Actions плагіна](https://github.com/paylinocka-crypto/my_flashlight_plugin/actions/runs/48616546397)

Перший CI для гілки SmartFit пройшов на коміті реалізації `fbdebc7`. Тег плагіна окремо пройшов той самий workflow. [PR №7](https://github.com/paylinocka-crypto/mobile-app-development-labs/pull/7) · [CI SmartFit](https://github.com/paylinocka-crypto/mobile-app-development-labs/actions/runs/48619734701) · [CI тегу плагіна](https://github.com/paylinocka-crypto/my_flashlight_plugin/actions/runs/48618861697)

SHA-256 релізного APK `B14F181333332A55069A7E5E57CFC58DB7C6CE06476203377BE743A1EFBC1E7A`.

## Критерії методички

| Критерій | Вага | Статус | Доказ і наступна дія |
|---|---:|---|---|
| Android/Kotlin, CameraManager, апаратні перевірки | 30% | PENDING | [CameraTorchPort.kt](https://github.com/paylinocka-crypto/my_flashlight_plugin/blob/v1.0.0/android/src/main/kotlin/com/example/my_flashlight_plugin/CameraTorchPort.kt#L18), [TorchController.kt](https://github.com/paylinocka-crypto/my_flashlight_plugin/blob/v1.0.0/android/src/main/kotlin/com/example/my_flashlight_plugin/TorchController.kt#L35), сім Kotlin-тестів. Потрібно підтвердити LED і згортання на телефоні |
| Окремий плагін та Git-залежність | 20% | PASS | [Окремий публічний репозиторій і тег](https://github.com/paylinocka-crypto/my_flashlight_plugin/tree/v1.0.0), [pubspec.yaml](../pubspec.yaml) і [pubspec.lock](../pubspec.lock). `flutter pub get` отримав віддалений ref |
| Graceful Degradation | 25% | PASS | [FlashlightCubit](../lib/logic/flashlight/flashlight_cubit.dart#L11), [тести профілю](../test/flashlight_profile_widget_test.dart). Попередження підтверджено вручну у Chrome. Відсутність спалаху, зайнятість, помилки доступу й тайм-аут покриті тестами |
| Easter egg | 15% | PASS | [Аватар](../lib/widgets/profile_details.dart#L34) і [widget-тести жестів](../test/flashlight_profile_widget_test.dart). Перевірено коротке й довге натискання, повідомлення для двох перемикань |
| Звітність і відеодемонстрація | 10% | PENDING | [Звіт](lab07.md), [матеріали захисту](LAB7_DEFENSE.md), два сценарії та перевірений запис Web. Потрібно додати запис із фізичного Android-смартфона |

Категорії зі статусом PASS становлять 60% ваги методички. Інші 40% припадають на дві категорії з виконаною реалізацією та відкритими вимогами до перевірки на фізичному пристрої і відеодоказів.

## Ручні докази

Під час попередньої сесії `emulator-5554` повідомив `feature:android.hardware.camera.flash`. Після відновлення роботи ADB бачив емулятор у стані `offline`, зокрема після повторного підключення ADB. Ручне перемикання на релізному APK лишається непідтвердженим. Фізичний смартфон через ADB недоступний. [Інструкція встановлення та запису](LAB7_DEFENSE.md).

У Chrome створено ізольований локальний демонстраційний акаунт і виконано вхід. Коротке натискання на аватар лишило профіль без повідомлення. Довге натискання показало «Ліхтарик недоступний. Ваш пристрій або платформа не підтримує цю функцію». Після цього відкрився екран «Мої тренування». Chrome не зафіксував необроблених винятків у цьому сценарії. Дані основного Android-акаунта не використовувалися у відео.

Локальний запис `C:/FlutterLabs/lab07-evidence/web-fallback.mp4` триває 13,83 с. Перевірено декодування всіх 332 кадрів і переглянуто кадри з попередженням та екраном тренувань. У тій самій папці збережено `web-fallback.png` і `web-workouts.png`.
