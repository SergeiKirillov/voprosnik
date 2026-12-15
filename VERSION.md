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





