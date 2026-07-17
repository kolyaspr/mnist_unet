<div align="center">

<img src="docs/images/app_icon.png" alt="Kolyas MNIST U-Net icon" width="260">

# Kolyas MNIST U-Net

### Мобильное Flutter-приложение для классификации цифр и сегментации изображений

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)
![TensorFlow Lite](https://img.shields.io/badge/TensorFlow%20Lite-on--device%20AI-FF6F00?logo=tensorflow&logoColor=white)
![Android](https://img.shields.io/badge/Platform-Android-3DDC84?logo=android&logoColor=white)
![Status](https://img.shields.io/badge/status-ready-success)

</div>

---

## О проекте

**Kolyas MNIST U-Net** — мобильное приложение, разработанное в рамках **практической работы №4** по предмету **«Основы разработки мобильных приложений»**.

Цель проекта — развернуть модели глубокого обучения в среде Flutter и объединить в одном приложении два сценария компьютерного зрения:

- **классификацию рукописных цифр** с помощью модели **MNIST / TensorFlow Lite**;
- **сегментацию изображений** с помощью **U-Net**.

Приложение позволяет:

- загружать изображение цифры из галереи;
- делать фото цифры на камеру;
- рисовать цифру вручную на холсте;
- распознавать цифру и выводить вероятности по всем классам 0–9;
- выполнять **U-Net обработку** изображений;
- сравнивать **оригинал** и **обработанный результат**;
- делиться результатом сегментации.

---

## Главный экран

<div align="center">
  <img src="docs/screens/home.png" alt="Главный экран приложения" width="320">
</div>

---

## Классификация цифр

<div align="center">
<table>
  <tr>
    <td align="center">
      <img src="docs/screens/classification_gallery.png" alt="Распознавание цифры из галереи" width="220"><br>
      <b>Из галереи</b>
    </td>
    <td align="center">
      <img src="docs/screens/classification_draw.png" alt="Рисование цифры MNIST" width="220"><br>
      <b>Нарисовать</b>
    </td>
    <td align="center">
      <img src="docs/screens/classification_camera.png" alt="Распознавание цифры с камеры" width="220"><br>
      <b>Сделать фото</b>
    </td>
  </tr>
</table>
</div>

---

## Сегментация (U-Net обработка)

<div align="center">
<table>
  <tr>
    <td align="center">
      <img src="docs/screens/unet_camera.png" alt="U-Net обработка фото с камеры" width="220"><br>
      <b>U-Net обработка — сделать фото</b>
    </td>
    <td align="center">
      <img src="docs/screens/unet_gallery.png" alt="U-Net обработка изображения из галереи" width="220"><br>
      <b>U-Net обработка — из галереи</b>
    </td>
  </tr>
</table>
</div>

---

## Основные возможности

- **MNIST-классификация** изображений цифр через TensorFlow Lite;
- **Рисование цифры вручную** на собственном холсте;
- **Предсказание класса** и отображение **уверенности модели**;
- **Список результатов распознавания** для всех цифр 0–9;
- **Инвертирование изображения** для случая «тёмная цифра на светлом фоне»;
- **U-Net сегментация** с палитрой классов;
- **Сравнение оригинала и результата** на одном экране;
- **Выбор изображения** из галереи или камеры;
- **Поделиться результатом** сегментации;
- **Адаптивный интерфейс** с поддержкой ориентации экрана.

---

## Архитектура проекта

После оформления репозитория проект разделён на несколько основных папок:

```text
kolyas_mnist_unet/
├── app/                              # основной Flutter-проект
│   ├── android/                      # Android-конфигурация приложения
│   ├── assets/                       # модели .tflite, изображения и ресурсы
│   ├── lib/
│   │   ├── main.dart                 # точка входа в приложение
│   │   ├── models/
│   │   │   ├── tflite_model.dart     # загрузка и запуск MNIST-модели
│   │   │   └── unet_model.dart       # загрузка и запуск U-Net модели
│   │   ├── screens/
│   │   │   ├── home_screen.dart      # главный экран с разделами приложения
│   │   │   ├── image_screen.dart     # распознавание цифры по фото/изображению
│   │   │   ├── drawing_screen.dart   # экран рисования цифры вручную
│   │   │   └── unet_screen.dart      # экран сегментации изображения
│   │   ├── utils/
│   │   │   ├── drawing_converter.dart # перевод рисунка в формат MNIST
│   │   │   ├── image_processor.dart   # подготовка изображения для модели
│   │   │   └── image_utils.dart       # сохранение и обработка изображений
│   │   └── widgets/
│   │       ├── drawing_canvas.dart    # холст для рисования
│   │       ├── image_comparison.dart  # сравнение оригинала и результата
│   │       └── result_display.dart    # отображение результатов распознавания
│   ├── pubspec.yaml                  # зависимости Flutter-проекта
│   └── pubspec.lock
├── docs/                             # иконка и скриншоты для README
│   ├── images/
│   └── screens/
├── platforms/                        # дополнительные платформы Flutter
│   ├── ios/
│   ├── linux/
│   ├── macos/
│   ├── web/
│   ├── windows/
│   └── test/
├── README.md                         # описание проекта
├── .gitignore                        # исключения для Git
└── app-release.apk                   # готовый APK, если добавлен в репозиторий
```

Основной код приложения находится в папке **`app/lib/`**, поэтому все Flutter-команды нужно выполнять из папки **`app/`**.

---

## Используемые технологии

- **Flutter**
- **Dart**
- **TensorFlow Lite** (`tflite_flutter`)
- **image_picker**
- **share_plus**
- **image**
- **canvas / custom drawing**
- **Material Design**

---

## Как запустить проект

### 1. Клонировать репозиторий

```bash
git clone https://github.com/kolyaspr/kolyas_mnist_unet.git
cd kolyas_mnist_unet/app
```

Если репозиторий будет создан под другим аккаунтом или названием, замените ссылку на свою.

---

### 2. Установить зависимости

```bash
flutter pub get
```

---

### 3. Проверить доступные устройства

```bash
flutter devices
```

---

### 4. Запустить приложение

```bash
flutter run -d emulator-5554
```

Если идентификатор эмулятора другой, возьмите его из вывода команды `flutter devices`.

Обычный запуск на выбранном устройстве:

```bash
flutter run
```

---

## Как собрать APK

Так как Flutter-проект находится в папке **`app/`**, команды сборки нужно выполнять из неё:

```bash
cd app
flutter clean
flutter pub get
flutter build apk --release
```

Если вы уже находитесь в папке `app/`, команду `cd app` выполнять не нужно.

Готовый APK будет находиться по пути:

```text
app/build/app/outputs/flutter-apk/app-release.apk
```

Если нужно положить APK в корень репозитория рядом с README, выполните из папки `app/`:

```bash
copy build\app\outputs\flutter-apk\app-release.apk ..\app-release.apk
```

На macOS/Linux аналогичная команда:

```bash
cp build/app/outputs/flutter-apk/app-release.apk ../app-release.apk
```

---

## Как скачать и установить APK на Android

### Способ 1. Скачать готовый APK из репозитория

Если в корне репозитория есть файл **`app-release.apk`**, его можно скачать прямо с GitHub:

1. Откройте репозиторий `kolyas_mnist_unet`.
2. Нажмите на файл `app-release.apk`.
3. Нажмите **Download raw file**.
4. Передайте APK на Android-устройство.
5. Откройте файл на телефоне.
6. Разрешите установку из неизвестных источников, если Android попросит.
7. Установите приложение.

---

### Способ 2. Собрать APK самостоятельно

1. Клонируйте репозиторий и перейдите в папку проекта:

   ```bash
   git clone https://github.com/kolyaspr/kolyas_mnist_unet.git
   cd kolyas_mnist_unet/app
   ```

2. Соберите APK:

   ```bash
   flutter clean
   flutter pub get
   flutter build apk --release
   ```

3. Готовый файл будет находиться здесь:

   ```text
   app/build/app/outputs/flutter-apk/app-release.apk
   ```

---

### Способ 3. Через ADB

Если вы находитесь в корне репозитория:

```bash
adb install app/build/app/outputs/flutter-apk/app-release.apk
```

При повторной установке:

```bash
adb install -r app/build/app/outputs/flutter-apk/app-release.apk
```

Если вы уже находитесь в папке `app/`, используйте путь без `app/` в начале:

```bash
adb install build/app/outputs/flutter-apk/app-release.apk
```

---

## Команды для разработки

Основные команды выполняются из папки **`app/`**:

```bash
cd app
flutter clean
flutter pub get
flutter run -d emulator-5554
flutter build apk --release
```

Команды для публикации изменений в GitHub выполняются из корня репозитория:

```bash
git add .
git commit -m "Update project structure and README"
git push
```

---

## Автор

**Колясинский Степан Александрович**  
Практическая работа №4  
Предмет: **Основы разработки мобильных приложений**  
МИИГАиК, 2026

---

<div align="center">

**Kolyas MNIST U-Net**  
Flutter, TensorFlow Lite, MNIST и U-Net в одном мобильном приложении

</div>
