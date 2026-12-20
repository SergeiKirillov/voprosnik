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

# version:1.0.1 x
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

# version:1.1.1
## Запуск программы - первый экран - выбор теста для тестирования
При запуске приложения:
1. Определяем каталог хранения тестов.
2. Сканируем каталог на наличие файлов .json.
3. Читаем найденные JSON-файлы.
4. Получаем название группы из поля title.
5. Получаем название теста из поля description.
6. Отображаем найденные тесты на стартовом экране.

Меню стартового экрана
В правом верхнем углу разместим кнопку меню.
Меню будет содержать:
- Загрузить файл тестов.
- Обновить список тестов.
- О программе.

При загрузке файла:
1. Открываем системный выбор файлов.
2. Пользователь выбирает JSON-файл.
3. Проверяем структуру JSON.
4. Проверяем обязательные поля.
5. Копируем файл в каталог тестов.
6. Обновляем список на экране.


Добавляем два пакета:
- file_picker — выбор JSON-файла.
- path_provider — получение каталога документов приложения.

```
flutter pub add file_picker path_provider
flutter pub get
```

### lib/services/test_storage.dart 
Что делает этот код
1. Создаёт каталог tests, если его нет.
2. Находит файлы с расширением .json.
3. Читает содержимое файлов.
4. Получает title и description.
5. Пропускает файлы с ошибками.
6. Сортирует тесты по названию группы.

### lib/app/app.dart 
стартовый экран

### lib/services/test_storage.dart 

# version:1.1.2
## Добавим проверку структуры вопросов и ответов. Это позволит отклонять некорректные тесты до импорта.
- в importTestFile внесём проверку 
    ```
     for (final question in questions) {
      if (question is! Map<String, dynamic>) {
        throw const FormatException('Неверная структура вопроса');
      }

      final id = question['id'];
      final text = question['question'];
      final answers = question['answers'];

      if (id is! int ||
          text is! String ||
          text.trim().isEmpty ||
          answers is! List ||
          answers.length < 2) {
        throw const FormatException('Некоректные данные вопроса');
      }
      
    }
    ```
# version:1.2.1
Алгоритм работы:
1. Пользователь выбирает тест.
2. Открывается окно ввода идентификатора.
3. Программа проверяет наличие файла пользователя.
4. Если файл найден, программа загружает данные пользователя.
5. Если файл не найден, программа создаёт нового пользователя.
6. После загрузки или создания открывается выбранный тест.

Имя файла совпадает с идентификатором пользователя.
Например: 019261.json.

Структура данных:
```
    {
    "name": "019261",
    "total_tests": 0,
    "total_questions": 0,
    "total_correct": 0,
    "total_wrong": 0,
    "questions_per_session": 10,
    "topics": {
        "electrical": {
        "questions_per_session": 10,
        "question_stats": [
            1,
            4
        ]
        }
    }
    }
```
### Файл авторизации 
lib/pages/login_page.dart
Подключение его в окно 
    ```
        onTap: () {
            //Переход к тесту
            Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => LoginPage(test: test)),
            );
        },
    ```
### Хранилище пользователей
В каталоге lib/services/ создаём файл user_storage.dart
Что делает код:
1. Получает каталог документов приложения.
2. Создаёт каталог tests/user, если его нет.
3. Возвращает каталог пользователей.
Итоговый путь:`Документы/tests/user/`
4. getUser(String userId) 
    - если файл с именем пользователя есть то читаем его и возвращаем 'Map<String, dynamic>'
    - если  нету то возвращаем null
5. createUser(String userId)
    - Проверяет наличие файла пользователя.
    - Создаёт начальные данные.
    - Записывает данные в JSON.
    - Возвращает созданные данные.
    Подключим авторизацию к кнопке.
    ```
    SizedBox(
        width: double.infinity,
        child: ElevatedButton(
        onPressed: _authorize,
        child: const Text('Продолжить'),
        ),
    ),
    ```

    
