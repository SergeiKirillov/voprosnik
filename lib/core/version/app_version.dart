class AppVersion {
  //- version — версия программы.
  //- buildNumber — номер сборки.
  //- buildDate — дата сборки.
  //- buildTime — время сборки.

  static const String version = '1.0.2';
  static const String buildNumber = '1';

  static const String buildDate = String.fromEnvironment(
    'BUILD_DATE',
    defaultValue: 'Неизвестно',
  );

  static const String buildTime = String.fromEnvironment(
    'BUILD_TIME',
    defaultValue: 'Неизвестно',
  );
}
