# Лабораторна робота №7. Native Plugins

Тимоць Пауліна Миколаївна, КБ-408.

**Тема** — розроблення та інтеграція платформозалежних плагінів.

**Мета** — написати власний Android/Kotlin-плагін, надати типізований Flutter API та підключити його до SmartFit Weather як приховану дію.

[Методичка ЛР №7](https://github.com/Berezhnyj/mobile-app-development-labs/blob/lab-07/README.md) · [SmartFit Weather](https://github.com/paylinocka-crypto/mobile-app-development-labs) · [Окремий my_flashlight_plugin](https://github.com/paylinocka-crypto/my_flashlight_plugin)

## Завдання

Реалізувати керування Android-ліхтариком, опублікувати плагін в окремому Git-репозиторії та викликати його довгим натисканням на аватар. Перевірити поведінку на непідтримуваній платформі, перехід у фон і регресії попередніх лабораторних.

## Плагін

У репозиторії плагіна `lib/my_flashlight_plugin.dart` містить Dart API. У `android/src/main/kotlin/` клас `MyFlashlightPlugin` реєструє канал і слухає життєвий цикл, `CameraTorchPort` працює з Android Camera2, а `TorchController` керує чергою запитів та станом. У `ios/` є реєстраційний Swift-клас. `example/` містить мінімальний застосунок, а `test/` і `android/src/test/` — Dart- і Kotlin-тести.

Dart API `MyFlashlightPlugin.toggle()` повертає `FlashlightResult`. Лише Android викликає приватний `MethodChannel`. Kotlin перевіряє `PackageManager.FEATURE_CAMERA_FLASH`, перебирає реальні ID камер і обирає спалах за `FLASH_INFO_AVAILABLE`. Виклик `setTorchMode` виконується на окремому робочому потоці. `TorchCallback` повідомляє поточний стан і підтверджує перемикання. Одночасна друга команда отримує `busy`, а відсутність підтвердження — `timeout`.

Плагін використовує Android API 24+ і не відкриває камеру для зйомки. `setTorchMode` не потребує дозволу `CAMERA`. Маніфест позначає апаратний спалах як необов’язковий. Відмову в доступі, зайнятість камери й відсутність спалаху оброблено окремо. Dart перевіряє `kIsWeb` і `defaultTargetPlatform`, тому iOS, Web і настільні платформи повертають контрольований результат. [Android CameraManager](https://developer.android.com/reference/android/hardware/camera2/CameraManager#setTorchMode(java.lang.String,boolean)) · [Flutter Platform Channels](https://docs.flutter.dev/platform-integration/platform-channels)

## Інтеграція

PR №6 злито у `main` перед створенням гілки `feature/lab-7-native`. `pubspec.yaml` фіксує фактичний SHA віддаленого Git-репозиторію. Профіль уже мав аватар, тому довге натискання додано на нього зі збереженням вигляду екрана. Коротке натискання не має дії.

```text
Аватар → FlashlightCubit → FlashlightService → Dart API плагіна
       → MethodChannel → Kotlin → CameraManager
CameraManager → типізований результат → Cubit → SnackBar
```

`AppDependencies` створює сервіс, `MultiBlocProvider` надає Cubit, а `BlocListener` показує одне повідомлення для завершеної спроби. Стан Cubit містить поточне очікування й повідомлення. Стан лампи не дублюється у віджеті.

## Життєвий цикл

Нативний плагін слухає паузу й від’єднання активності. Він завершує очікувану команду, вимикає ввімкнений ним спалах, якщо ресурс ще доступний, та відписує callback. Після повернення дія відбувається лише за новим жестом. При від’єднанні Flutter Engine плагін звільняє робочий потік. Якщо Android завершує процес примусово, очищення з боку плагіна може не виконатися. За документацією Android ліхтар вимикається, коли завершується останній процес, який його ввімкнув.

## Перевірки й подання

Результати збірок, тестів, реального пристрою та медіа наведено в [протоколі](lab07-verification.md). [Підготовка до захисту й два сценарії відео](LAB7_DEFENSE.md).

## Висновок

SmartFit отримав типізований доступ до Android-ліхтарика через окремий Git-плагін. У профілі збережено архітектуру Cubit і DI. На непідтримуваних платформах застосунок показує повідомлення та дозволяє продовжити роботу. Фізичне перемикання LED і згортання застосунку потрібно продемонструвати на смартфоні.
