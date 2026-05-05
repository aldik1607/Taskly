# Taskly — Flutter Task Manager

## Запуск проекта

```bash
# 1. Инициализируй Flutter проект в папке
flutter create . --org com.taskly --project-name taskly

# 2. Установи зависимости
flutter pub get

# 3. Запусти в браузере (для разработки)
flutter run -d chrome
```

## Деплой на GitHub Pages

```bash
# 1. Собери web-билд
flutter build web --release --base-href "/taskly/"

# 2. Скопируй build/web в ветку gh-pages
# (используй gh-pages пакет или вручную)
```

## Структура проекта

```
lib/
  models/        # Task model + Priority enum
  providers/     # TaskProvider (ChangeNotifier)
  screens/       # HomeScreen
  widgets/       # TaskCard, AddTaskDialog
  main.dart
```
