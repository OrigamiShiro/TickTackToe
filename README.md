# Tic-Tac-Toe — Defold

Простая игра «Крестики-нолики» на двоих, разработанная на движке **Defold** с использованием AI-агентов (Claude Code).

## Геймплей

- Два игрока по очереди ставят X и O на поле 3×3
- Победа при заполнении линии (строка, столбец, диагональ)
- Система оценки по звёздам:
  - ⭐⭐⭐ — победа за минимальное количество ходов (3)
  - ⭐⭐ — победа за 4–5 ходов
  - ⭐ — победа за 6+ ходов
- Анимации: bounce при постановке фигуры, схлопывание доски, staggered-появление звёзд
- Кнопка рестарта с анимацией появления

## Архитектура

Проект следует принципу **Single Responsibility** — каждый модуль отвечает за одну задачу:

```
main/
├── board.gui_script   — Контроллер: init, input routing, оркестрация
├── board.gui          — GUI-сцена: ячейки, линии, звёзды, кнопки
├── game_state.lua     — Состояние игры: доска, ходы, счётчики
├── checker.lua        — Проверка победы/ничьей (DeckChecker)
├── scoring.lua        — Подсчёт звёзд по количеству ходов
├── board_anim.lua     — Анимации: bounce, collapse, result screen
└── main.collection    — Корневая коллекция
```

## UML-диаграммы

### Class Diagram

```mermaid
classDiagram
    class BoardController {
        +init(self)
        +on_input(self, action_id, action)
        -make_move(self, cell_index)
        -on_game_end(self, result)
    }

    class GameState {
        +new() State
        +reset(state) State
        +apply_move(state, cell_index) bool
        +switch_player(state)
        +current_player_name(state) string
        +current_player_tex(state) string
        +winner_moves(state, result) number
    }

    class Checker {
        +check(board, move_count) string
    }

    class Scoring {
        +star_count(winner_moves) number
    }

    class BoardAnim {
        +play_cell(cell_index, player_tex)
        +collapse(on_complete)
        +show_result(result_text, star_count)
        +reset_visuals()
    }

    BoardController --> GameState : manages state
    BoardController --> Checker : checks win
    BoardController --> Scoring : calculates stars
    BoardController --> BoardAnim : delegates visuals
```

### Sequence Diagram — Player Move

```mermaid
sequenceDiagram
    participant Player
    participant Controller as board.gui_script
    participant State as game_state
    participant Anim as board_anim
    participant Check as checker
    participant Score as scoring

    Player->>Controller: on_input(touch)
    Controller->>State: apply_move(state, cell)
    State-->>Controller: true
    Controller->>Anim: play_cell(cell, tex)
    Controller->>Check: check(board, move_count)

    alt Win detected
        Check-->>Controller: "X" / "O"
        Controller->>Score: star_count(winner_moves)
        Score-->>Controller: 1-3
        Controller->>Anim: collapse(callback)
        Anim->>Anim: show_result(text, stars)
    else Game continues
        Check-->>Controller: nil
        Controller->>State: switch_player(state)
    end
```

### Component Diagram

```mermaid
graph TD
    subgraph Scene["board.gui (Scene)"]
        cells["cells 1..9"]
        lines["lines v1-h2"]
        stars["stars 1..3"]
        btn["btn/text restart"]
    end

    Scene -->|"gui.*"| Controller["board.gui_script\n(Controller)"]

    Controller --> game_state["game_state.lua\nnew() reset() apply_move()\nPure Lua"]
    Controller --> checker["checker.lua\ncheck()\nPure Lua"]
    Controller --> board_anim["board_anim.lua\nplay_cell() collapse()\nshow_result() reset_visuals()\ngui.*"]
    Controller --> scoring["scoring.lua\nstar_count()\nPure Lua"]
```

## Workflow: от планирования до реализации

### 1. Планирование
Начал с описания архитектуры: DeckManager (управление полем), Item (X/O), DeckChecker (проверка победы). Claude Code создал детальный план реализации на 6 тасков с оценкой ~55 минут, включая TDD-подход и конкретные шаги.

План прошёл через **автоматический ревью** — ревьюер нашёл 2 критических бага (неправильные имена текстур в `gui.play_flipbook` и некорректная настройка атласа), которые были исправлены до начала кода.

### 2. Настройка сцены
Defold-специфичная работа: создание проекта, input bindings, атлас спрайтов. AI помогал с Protobuf Text Format разметкой `.gui` файлов — генерировал ноды (9 ячеек, линии сетки, UI элементы) напрямую в текстовом формате.

### 3. Реализация логики
Субагенты параллельно написали:
- `checker.lua` — модуль проверки победы
- `board.gui_script` — основную игровую логику + привязку к GUI

### 4. Добавление фич
Итеративно добавлены: bounce-анимация фигур, система звёзд, collapse-анимация доски, кнопка рестарта со спрайтом.

### 5. Рефакторинг (SRP)
Code reviewer выявил 5 ответственностей в god object `board.gui_script` (163 строки). Декомпозиция на 5 модулей → контроллер сократился до 62 строк.

## AI-агенты

- **Claude Code (Opus)** — основной агент: планирование, код, ревью
- **Субагенты-кодеры** — параллельное написание модулей
- **Code Reviewer** — анализ SRP-нарушений и архитектуры
- **Search-агент** — исследование Defold API и паттернов

## Примеры промптов

### Промпт 1: Планирование архитектуры
**Вход:**
> Надо запланировать реализацию простой игры: крестики-нолики на движке Defold. Архитектура: DeckManager — имеет сетку, куда игрок тыкает и появляется крестик или нолик. DeckChecker — после пятого хода начинает чекать линии.

**Результат:** Детальный план на 6 тасков с конкретными файлами, кодом, командами и таймингами. План автоматически прошёл ревью, где были найдены и исправлены баги с именами текстур в Defold GUI API.

---

### Промпт 2: Генерация GUI-сцены через текстовый формат
**Вход:**
> Каждый компонент имеет свою текстовую разметку, разбираешься в этом? [скриншот Protobuf формата]
> Давай, запусти агента, пусть напишет

**Результат:** Агент сгенерировал полный `board.gui` файл в Protobuf Text Format — 9 ячеек с позициями, текст статуса, кнопку рестарта. Всё корректно отобразилось в Defold Editor без ручной правки.

---

### Промпт 3: Добавление анимаций и механик
**Вход:**
> 1. На кнопку рестарта добавить спрайт кнопки
> 2. При завершении игры поле схлопывается: сначала чуть расширяется, потом схлопывается в центр
> 3. Счётчик ходов для каждого игрока
> 4. В конце игры появляются звёзды с анимацией баунса. 3 звезды за минимум ходов, 2 за минималку+2, 1 в остальных

**Результат:** Два агента параллельно обновили GUI (новые ноды звёзд, текстуры кнопки) и переписали скрипт с collapse-анимацией, staggered-звёздами и per-player счётчиками. Потребовалась одна итерация фикса — спрайты оказались слишком большие (SIZE_MODE_AUTO → SIZE_MODE_MANUAL).

---

### Промпт 4: Рефакторинг по SRP
**Вход:**
> Запусти ревьюера. Задача — упростить и декомпозировать код. Нельзя допустить god object скриптов, нужно следовать SRP.

**Результат:** Ревьюер проанализировал `board.gui_script` и нашёл 5 ответственностей. Предложил конкретную декомпозицию на модули с сигнатурами функций. Три агента параллельно создали `game_state.lua`, `scoring.lua`, `board_anim.lua`, затем контроллер был переписан с 163 до 62 строк.

---

### Промпт 5: Итеративные фиксы
**Вход:**
> [скриншот ошибки] ERROR:SCRIPT: Animation 'X' invalid for node 'cell_1' (no animation set)

**Результат:** Мгновенная диагностика — ячейки без привязанного атласа, `play_flipbook` не знает где искать анимацию. Фикс: добавлен `gui.set_texture(node, "main")` перед `play_flipbook`. Одна строка, проблема решена.

## Что пришлось править вручную

Ничего — весь код написан AI-агентами. Ручная работа ограничилась настройкой Defold Editor (создание проекта, импорт спрайтов, input bindings) и тестированием билдов.

## Tech Stack

- **Движок:** Defold 1.9+
- **Язык:** Lua 5.1
- **AI:** Claude Code (Opus) + субагенты
- **Ассеты:** Сгенерированы через AI (text2img) + remove.bg
