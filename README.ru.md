# ThinkPad Extras для Omarchy

[English](README.md) · [Тёмная тема](https://github.com/kapatych-be/omarchy-thinkpad-theme) · [Светлая тема](https://github.com/kapatych-be/omarchy-thinkpad-light-theme)

Набор дополнений для Omarchy 4.6.1. Обе темы работают и без него.

![Экран блокировки с автоматическим размещением часов](docs/lock.png)

| Центр настроек | Монитор ThinkPad T14 |
| --- | --- |
| ![Настройки](docs/settings.png) | ![Датчики](docs/dashboard.png) |

## Варианты блокировки

Предпросмотр в Quickshell. Нажми на кадр, чтобы открыть его в полном размере.

| Тёмная | Светлая |
| --- | --- |
| [![Тёмная · Trackpoint](docs/trackpoint-dark.jpg)](docs/trackpoint-dark.jpg) | [![Светлая · Trackpoint](docs/trackpoint-light.jpg)](docs/trackpoint-light.jpg) |
| [![Тёмная · Bonsai](docs/bonsai-dark.jpg)](docs/bonsai-dark.jpg) | [![Светлая · Bonsai](docs/bonsai-light.jpg)](docs/bonsai-light.jpg) |
| [![Тёмная · Coffee](docs/coffee-dark.jpg)](docs/coffee-dark.jpg) | [![Светлая · Coffee](docs/coffee-light.jpg)](docs/coffee-light.jpg) |

## Попробовать без установки

```bash
git clone https://github.com/kapatych-be/omarchy-thinkpad-extras.git
cd omarchy-thinkpad-extras
qs -p "$PWD/studio"
```

Для выхода нажмите Esc или Q. Монитор обновляет показания раз в три секунды. Ёмкость показывает отношение максимального заряда к заводской ёмкости. Если датчик недоступен, вместо значения будет прочерк.

## Установка

Установите обе темы, чтобы переключаться между ними. Нужны Quickshell и Python 3.11+. Рекомендую BlexMono Nerd Font Mono. Запускайте от обычного пользователя.

```bash
python3 setup.py check
python3 setup.py install
omarchy menu refresh
omarchy menu summon thinkpad
```

До установки выберите дополнения. Добавьте одинаковые флаги к обеим командам Python.

- `--widgets` скопирует виджеты и индикатор громкости. Подключайте их отдельно по [инструкции](README.md#bar-and-indicators).
- `--cursors` соберёт два курсора. Потребуются ImageMagick, librsvg, Adwaita и gsettings.

Установщик проверяет конфликты и сохраняет старое меню в `~/.local/state/thinkpad-extras/`. [Горячие клавиши и размер окна](README.md#shortcuts-and-window-size) настраиваются отдельно.

Для трёх обычных вариантов поля пароля достаточно штатной блокировки. Расширенный ThinkPad Lock устанавливается [отдельно](lock/README.md) только на совместимой версии Omarchy. После обновления системы проверьте локальную копию плагина. Предпросмотр и заставки не блокируют сеанс.

![Индикатор громкости](docs/osd.png)

«Загрузка · вид» открывает макет без изменения загрузочного образа. Настройки Fastfetch и Starship лежат в [terminal](terminal).

## Удаление

Отключите подключённые виджеты через `omarchy plugin disable <id>`. Если установлен ThinkPad Lock, сначала верните штатную блокировку по инструкции выше. Удалите вручную добавленные привязки клавиш и правила окон. Из каталога проекта выполните:

```bash
python3 setup.py remove
omarchy menu refresh
```

Изменённые пользователем файлы защищены от перезаписи. Выбранная тема и параметры рабочего стола сохраняются.

Независимый проект на базе [Omarchy](https://github.com/omacom/omarchy). Иллюстрации созданы с помощью ИИ. [Лицензия MIT](LICENSE).
