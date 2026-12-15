# version: 1.0.0
Создание костяка программы
# version: 1.0.1
Добавили в пункт менб о программе версию с датой и временем сборки
## Формирование данных в `lib/core/version/app_version.dart`
- version — версия программы.
- buildNumber — номер сборки.
- buildDate — дата сборки.
- buildTime — время сборки.
## cкрипт сборки `./scripts/build_linux.sh` будет автоматически 
- Получать текущую дату.
- Получать текущее время.
- Передавать значения в Dart.
- Создавать Release-сборку.
## Окно о программе `pages/AboutPage.dart`

Номер сборки меняется в двух местах.
- Файл pubspec.yaml `version: 1.0.0+2`
- Файл `lib/core/version/app_version.dart` в переменной buildNumber

# version:1.0.1 2
Автоматизируем изменение номера версии
- Файл pubspec.yaml `version: 1.0.1+2`
    Программа автоматически покажет:
        - Версия: 1.1.0
        - Сборка: 2
## Добавляем пакет
    `flutter pub add package_info_plus`
    `flutter pub get`
    
    Теперь номер сборки меняется только в файле `pubspec.yaml` в строке version: 1.0.0+2
    а время сборки берется автоматически из файл `lib/core/version/app_version.dart` в переменной  buildDate и buildTime

    для сборки запускаем 
    `./scripts/build_linux.sh`
    для запуска программы 
    `./build/linux/x64/release/bundle/voprosnik`

# version:1.0.1 3




