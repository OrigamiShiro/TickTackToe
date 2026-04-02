# UML — Tic-Tac-Toe Architecture

## Class Diagram (Mermaid)

```mermaid
classDiagram
    class BoardController {
        <<gui_script>>
        +init(self)
        +on_input(self, action_id, action)
        -make_move(self, cell_index)
        -on_game_end(self, result)
    }

    class GameState {
        <<module>>
        +new() State
        +reset(state) State
        +apply_move(state, cell_index) bool
        +switch_player(state)
        +current_player_name(state) string
        +current_player_tex(state) string
        +winner_moves(state, result) number
    }

    class State {
        <<data>>
        board: table[1..9]
        current_player: number
        move_count: number
        x_moves: number
        o_moves: number
        game_over: bool
    }

    class Checker {
        <<module>>
        +check(board, move_count) string|nil
    }

    class Scoring {
        <<module>>
        +star_count(winner_moves) number
    }

    class BoardAnim {
        <<module>>
        +play_cell(cell_index, player_tex)
        +collapse(on_complete)
        +show_result(result_text, star_count)
        +reset_visuals()
    }

    BoardController --> GameState : manages state
    BoardController --> Checker : checks win/draw
    BoardController --> Scoring : calculates stars
    BoardController --> BoardAnim : delegates visuals
    GameState --> State : creates/mutates
    Checker ..> State : reads board
```

## Sequence Diagram — Player Move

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
        Anim->>Anim: scale up → scale down
        Anim->>Anim: show_result(text, stars)
    else Game continues
        Check-->>Controller: nil
        Controller->>State: switch_player(state)
    end
```

## Component Diagram

```mermaid
graph TD
    subgraph Scene["board.gui (Scene)"]
        cells["cells 1..9"]
        lines["lines v1-h2"]
        stars["stars 1..3"]
        btn["btn/text restart"]
    end

    Scene -->|"gui.*"| Controller["board.gui_script\n(Controller)"]

    Controller --> game_state["game_state.lua\n---\nnew()\nreset()\napply_move()\nPure Lua"]
    Controller --> checker["checker.lua\n---\ncheck()\nPure Lua"]
    Controller --> board_anim["board_anim.lua\n---\nplay_cell()\ncollapse()\nshow_result()\nreset_visuals()\ngui.*"]
    Controller --> scoring["scoring.lua\n---\nstar_count()\nPure Lua"]
```
