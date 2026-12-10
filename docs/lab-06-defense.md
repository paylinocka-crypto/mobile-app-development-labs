# Підготовка до захисту ЛР №6

## Промова

У ЛР №6 я винесла State Management (стейт менеджмент) із віджетів у чотири Cubit (к’юбіт). Авторизація, тренування, мережа та MQTT мають власні стани. Екран передає команду Cubit, той звертається до репозиторію або сервісу й публікує Immutable State (ім’ютабл стейт). BlocBuilder (блок білдер) перебудовує список, а BlocListener (блок лісенер) виконує перехід після входу, реєстрації або виходу.

Dependency Injection (діпенденсі інжекшн) налаштовано в корені. Один HTTP-клієнт і одна локальна SQLite працюють у межах графа застосунку. Перевірка мережі для нового входу використовує той самий сервіс, що й банер. Замість контейнера зі статичним доступом залежності передаються конструкторами. Після перезапуску без мережі можна відновити локальну сесію й читати останню синхронізовану копію. Якщо підтвердження запису не надійшло, попередня колекція лишається доступною.

## Що відкрити в редакторі

Шляхи подано від кореня `C:/FlutterLabs/lab_02`. Номери вказують на початок ключових декларацій.

| Повний шлях у репозиторії | Рядок і символ | Що показати |
|---|---|---|
| [lib/main.dart](../lib/main.dart#L22) | 22 `SmartFitApp` | Граф залежностей, провайдери, реакція на зміну ID сесії |
| [lib/app/app_routes.dart](../lib/app/app_routes.dart#L9) | 9 `AppRoutes` | Іменовані маршрути й захист трьох екранів |
| [lib/app/app_dependencies.dart](../lib/app/app_dependencies.dart#L13) | 13 `AppDependencies`, 61 `close` | Один комплект інстансів і підміна в тестах |
| [lib/data/workout_runtime.dart](../lib/data/workout_runtime.dart#L11) | 11 `WorkoutRuntime` | Спільний HTTP-клієнт, SQLite та перенесення старих записів |
| [lib/logic/workouts/workout_cubit.dart](../lib/logic/workouts/workout_cubit.dart#L18) | 18 `selectUser`, 29 `refresh`, 35 `add`, 47 `edit`, 59 `delete` | Асинхронна команда, захист від старої відповіді, повторний GET |
| [lib/logic/workouts/workout_state.dart](../lib/logic/workouts/workout_state.dart#L8) | 8 `WorkoutState` | Захищений список, джерело, час, помилка й рівність |
| [lib/widgets/workout_manager.dart](../lib/widgets/workout_manager.dart#L10) | 10 `WorkoutManager` | Діалог повертає ввід, а BlocBuilder читає стан |
| [lib/widgets/workout_collection_view.dart](../lib/widgets/workout_collection_view.dart#L8) | 8 `WorkoutCollectionView` | Різниця між завантаженням, помилкою й порожньою копією |
| [lib/logic/auth/auth_cubit.dart](../lib/logic/auth/auth_cubit.dart#L10) | 10 `AuthCubit`, 16 `restore`, 22 `signIn`, 31 `register`, 40 `signOut` | Єдине джерело стану профілю та локальний автологін |
| [lib/screens/profile_screen.dart](../lib/screens/profile_screen.dart#L7) | 7 `ProfileScreen` | Підтвердження діалогу, реакція на успішний вихід |
| [lib/screens/login_screen.dart](../lib/screens/login_screen.dart#L8) | 8 `LoginScreen` | Поля, помилка входу й навігація після успіху |
| [lib/screens/registration_screen.dart](../lib/screens/registration_screen.dart#L11) | 11 `RegistrationScreen` | Валідація форми, створення акаунта, повернення до входу |
| [lib/screens/dashboard_screen.dart](../lib/screens/dashboard_screen.dart#L6) | 6 `DashboardScreen` | Головний екран із банером, MQTT і реактивним списком |
| [lib/data/network_aware_auth_repository.dart](../lib/data/network_aware_auth_repository.dart#L5) | 5 `NetworkAwareAuthRepository` | Перевірка інтерфейсу лише для нового входу |
| [lib/widgets/session_guard.dart](../lib/widgets/session_guard.dart#L7) | 7 `SessionGuard` | Перевірка доступу за станом, зчитування сховища відбувається в Cubit |
| [lib/logic/network/network_cubit.dart](../lib/logic/network/network_cubit.dart#L6) | 6 `NetworkCubit`, 17 `close` | Підписка один раз і показ банера після зміни стану |
| [lib/logic/mqtt/mqtt_cubit.dart](../lib/logic/mqtt/mqtt_cubit.dart#L13) | 13 `MqttCubit`, 41 `connect`, 60 `close` | Підключення, температура та скасування двох підписок |
| [lib/services/network_status_service.dart](../lib/services/network_status_service.dart#L5) | 5 `NetworkStatusService` | Спільна перевірка інтерфейсу й потік змін |
| [lib/services/mqtt_temperature_service.dart](../lib/services/mqtt_temperature_service.dart#L8) | 8 `MqttTemperatureService` | MQTT-клієнт, потоки температури та статусу |
| [lib/widgets/form_controllers.dart](../lib/widgets/form_controllers.dart#L10) | 10 `FormControllers`, 24 `_FormControllersState` | Єдиний локальний StatefulWidget і закриття контролерів |
| [test/architecture_test.dart](../test/architecture_test.dart) | `_ArchitectureAudit` | Підрахунок віджетів, заборонені імпорти та конструктори через AST |

## Контрольні питання

| Питання | Коротко | Розгорнута відповідь |
|---|---|---|
| 1. Що таке State Management (стейт менеджмент)? | Керування станом UI та бізнес-процесів. | Компонент визначає стан, дозволені переходи й джерела даних. UI читає стан і надсилає команди. |
| 2. Чим Cubit (к’юбіт) відрізняється від BLoC (блок)? | Cubit має методи, BLoC отримує події. | Cubit викликає emit у методі. BLoC реєструє обробники окремих типів подій і дозволяє задавати їхню обробку. |
| 3. Чому Cubit? | Для невеликого набору команд достатньо методів. | Додавання, повтор і вхід легко назвати та тестувати. Немає потреби дублювати ці наміри класами подій. |
| 4. Чим StatelessWidget (стейтлес віджет) відрізняється від StatefulWidget (стейтфул віджет)? | StatefulWidget має окремий State (стейт). | StatelessWidget може перебудовуватися за зовнішніми даними. State має локальний життєвий цикл для контролерів і підписок. |
| 5. Чому бізнес-логіка має бути поза віджетом? | Її можна перевірити без дерева UI. | Віджет відповідає за показ і події. Cubit визначає поведінку під час тайм-ауту, паралельних дій та зміни акаунта. |
| 6. Що таке Dependency Injection (діпенденсі інжекшн)? | Передавання готових залежностей. | Корінь створює реалізації. Cubit приймає контракт у конструкторі, а тести передають контрольовану реалізацію. |
| 7. Що таке Singleton (сінґлтон)? | Один інстанс у визначеній області життя. | Тут область — змонтований застосунок. Provider повертає той самий об’єкт усім екранам і закриває його при демонтажі. |
| 8. Де створюються залежності? | У AppDependencies і WorkoutRuntime. | Корінь надає репозиторії й сервіси. Runtime володіє HTTP, кешем і репозиторієм. |
| 9. Що таке Immutable State (ім’ютабл стейт)? | Знімок, який не змінюється після публікації. | Список копіюється у захищену колекцію. Наступний результат утворює новий стан, рівність за значеннями допомагає відфільтрувати дублікати. |
| 10. Як працює Unidirectional Data Flow (юнідірекшнл дейта флоу)? | Дія → Cubit → стан → UI. | Кнопка ініціює метод. Репозиторій виконує операцію, а екран реагує на опублікований знімок. |
| 11. Які проблеми створює Two-way data binding (ту-вей дейта байндінг)? | Обидві сторони можуть змінити одне значення. | Циклічні оновлення й неявна послідовність ускладнюють пошук причини помилки, особливо при асинхронних відповідях. |
| 12. BlocBuilder (блок білдер) і BlocListener (блок лісенер)? | Builder малює, Listener запускає ефект. | Builder формує список або індикатор. Listener підходить для одноразової навігації та SnackBar (снекбар). |
| 13. BlocBuilder і FutureBuilder (ф’ючер білдер)? | FutureBuilder стежить за одним Future. | BlocBuilder відображає послідовність станів однієї бізнес-функції, включно з повтором, зміною користувача й записом. |
| 14. Як додається тренування? | Форма викликає add, стан оновлює список. | Cubit фіксує сесію, репозиторій виконує POST, а після підтвердження Cubit знову завантажує колекцію. |
| 15. Як працює офлайн-кеш? | GET має резервне читання SQLite. | Валідна мережева відповідь атомарно зберігається. Якщо сервер недоступний, читається копія конкретного користувача, навіть коли вона порожня. |
| 16. Що таке AOT (ей-оу-ті) і JIT (джей-ай-ті)? | AOT компілює наперед, JIT під час роботи. | AOT оптимізує готовий нативний код. JIT дозволяє швидко компілювати зміни під час розробки. |
| 17. Яка компіляція в Debug (дебаґ) і Release (реліз)? | На Android Debug використовує JIT, Release — AOT. | Debug має підтримку налагодження і швидкого оновлення. Release оптимізовано для розгортання. |
| 18. Як тестується Cubit? | Команда, контрольована залежність, очікувані стани. | Completer (комплітер) визначає порядок відповідей і перевіряє пізні запити, зміну сесії та закриття. |
| 19. Як забезпечено ізоляцію бізнес-логіки? | UI залежить від станів і моделей. | Cubit приймає репозиторій конструктором. AST-тест перевіряє, що презентація не викликає джерела даних і не створює сервіси. |
| 20. Які обмеження? | Потрібні правила переходів і керування підписками. | Граф провайдерів слід тестувати при заміні залежностей. Офлайн-запис не підтримується, а автентифікація залишається локальною. |

[Режими збірки Flutter](https://docs.flutter.dev/testing/build-modes) · [Концепції BLoC](https://bloclibrary.dev/bloc-concepts/)

## Live Coding (лайв кодінг)

Для кожного прикладу створіть окремий тимчасовий Flutter-проєкт. Виконайте `flutter create cubit_counter_demo` або `flutter create cubit_theme_demo`, перейдіть у створений каталог, виконайте `flutter pub add flutter_bloc`, замініть `lib/main.dart` відповідним прикладом і запустіть `flutter run`.

### Лічильник

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CounterCubit extends Cubit<int> {
  CounterCubit() : super(0);
  void increment() => emit(state + 1);
}

void main() => runApp(
  BlocProvider(
    create: (_) => CounterCubit(),
    child: MaterialApp(
      home: BlocBuilder<CounterCubit, int>(
        builder: (context, count) => Scaffold(
          body: Center(child: Text('$count')),
          floatingActionButton: FloatingActionButton(
            onPressed: context.read<CounterCubit>().increment,
            child: const Icon(Icons.add),
          ),
        ),
      ),
    ),
  ),
);
```

Число живе в Cubit, кнопка викликає метод, а builder показує нове число.

### Перемикач теми

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit() : super(ThemeMode.light);

  void toggle() {
    emit(state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light);
  }
}

void main() => runApp(
  BlocProvider(
    create: (_) => ThemeCubit(),
    child: BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (context, mode) => MaterialApp(
        theme: ThemeData.light(),
        darkTheme: ThemeData.dark(),
        themeMode: mode,
        home: Scaffold(
          body: Center(
            child: FilledButton(
              onPressed: context.read<ThemeCubit>().toggle,
              child: const Text('Змінити тему'),
            ),
          ),
        ),
      ),
    ),
  ),
);
```

Cubit змінює ThemeMode (сім моуд), а MaterialApp застосовує іншу тему. Для демонстрації поясніть, чому вибір у Cubit можна тестувати без запуску UI.

## Сценарій відеодемонстрації

1. Показати старт застосунку, автологін, профіль і список. Приховати реальну пошту та пароль.
2. Створити, змінити та видалити одне тимчасове тренування. Показати реактивне оновлення списку та рядки HTTP зі статусами в терміналі Flask.
3. Вимкнути мережу в Android, повністю завершити процес і запустити застосунок. Показати профіль, банер, збережений список і помилку запису.
4. Увімкнути мережу, натиснути повторне завантаження, підключити MQTT та показати надходження температури.
5. Відкрити корінь DI, стан тренувань, Cubit і тест пізньої відповіді. Завершити результатами аналізатора й LOC. [Інструкція запису](lab05-demo.md)
