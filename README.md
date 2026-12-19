# Mega Man X: The Maverick Zero

[![Jogar Agora - Alpha 1.0](https://img.shields.io/badge/%E2%96%B6%20Jogar%20Agora-Alpha%201.0-red?style=for-the-badge)](https://avlissuetham.github.io/Mega-Man-X-The-Maverick-Zero/)

Jogo de plataforma e ação 2D no estilo **Mega Man X** (SNES), em que você joga como **Zero**. Feito em **GameMaker**, com foco em movimentação fluida, combate corpo a corpo com o Z-Saber e o buster com tiros carregados.

> ⚠️ **Projeto de fã, sem fins lucrativos.** *Mega Man X* e seus personagens pertencem à Capcom. Este projeto não é afiliado nem endossado pela Capcom.

> 🚧 **Em desenvolvimento.** Mecânicas e sprites ainda estão mudando.

---

## Controles

| Ação | Tecla |
|---|---|
| Mover | ← → |
| Agachar / descer escada | ↓ |
| Subir escada | ↑ |
| Pular | **S** |
| Dash | **A** |
| Espada (Z-Saber) | **D** |
| Buster (tiro) | **E** |

---

## Moveset

### Movimentação
- Andar, com animação de arranque (*prewalk*)
- Agachar
- Pulo duplo, com *coyote time*
- **Wall slide** e **wall kick**
- **Escadas**, com transição pelo topo (subir e descer)
- Pouso com animação própria

### Dash
- Dash no chão e no ar (1 dash aéreo por pulo, recarrega ao tocar o chão)
- **Dash jump**: pular durante o dash mantém a velocidade
- **Dash shoot**: dá para atirar durante o arranque, o loop e a freada do dash
- Rastro visual durante o dash

### Espada (Z-Saber)
- **Combo no chão:** A → B → C (aperte **D** na segunda metade da animação para encadear)
- Golpes específicos: agachado, no ar, no pouso e na parede
- **Sword cancel:** segurando o dash (**A**) e apertando **D** repetidamente, o slash_a sai acelerado, em spam
- Os golpes destroem inimigos pela hitbox ativa de cada animação

### Buster
Segure **E** para carregar. A cor da aura indica o nível:

| Nível | Carga | Cor | Efeito |
|---|---|---|---|
| 1 | toque rápido | — | Tiro normal |
| 2 | média | 🟦 azul | Tiro carregado médio |
| 3 | total | 🟥 rosa/vermelho | Tiro carregado total |
| 4 | dupla | 🟪 roxo | **Tiro duplo** (só parado no chão) |

**Tiro duplo (nível 4)**, ao estilo do MMX3:
1. Solta o primeiro tiro nível 3 e **pausa** a animação.
2. Aperte **E** de novo para retomar a animação e soltar o segundo tiro.
3. Depois dos dois tiros, aperte **D** ou **E** para emendar um **slash_c**.
4. Com `lv4_slash_shoot = true`, esse slash_c também dispara um `obj_shot4`.

### Vida
- Barra de vida vertical que cresce com *heart tanks*
- Parte vermelha "drenando" no dano
- Barra amarela e som de alerta em vida baixa
- Contador de continues
- Sprite de idle diferente com pouca vida

---

## Estrutura do código

O player é controlado por uma **máquina de estados** (`state`):

| Estado | O que faz |
|---|---|
| `player_state_free` | Movimento, pulo, parede, agachar, tiro |
| `player_state_dash` / `player_state_dash_end` | Dash e freada |
| `player_state_slash` | Combo de espada, hitboxes e sword cancel |
| `player_state_ladder` | Escadas |
| `player_state_damage` | Recuo ao levar dano |
| `player_state_double_shot` | Tiro duplo (nível 4) |

Scripts principais:
- `scr_player.gml`: todas as funções e estados do player
- `draw_player.gml`: Draw do player (rastro do dash, aura de carga, shader do black armor)

Objetos importantes: `obj_player`, `obj_wall`, `obj_ladder`, `obj_enemy_parent`, `obj_enemy_01`, `obj_shot1` a `obj_shot4`.

### Ajustes rápidos
A maioria das mecânicas tem variáveis no `player_init()`, por exemplo:

| Variável | O que controla |
|---|---|
| `move_spd_max`, `jump_height`, `jump_max` | Movimento e pulo |
| `dash_force`, `dash_distance`, `air_dash_max` | Dash |
| `charge_mid`, `charge_full`, `charge_double` | Frames de carga de cada nível |
| `shot_x`, `shot_y`, `shot_y_dash` | Onde o tiro sai |
| `sword_cancel`, `sword_cancel_speed` | Sword cancel |
| `lv4_slash_shoot` | Slash_c do nível 4 também atira |
| `double_*` | Frames-chave e tempos do tiro duplo |

---

## Como rodar

1. Instale o **GameMaker** (IDE da YoYo Games).
2. Clone ou baixe este repositório.
3. Abra o arquivo `.yyp` no GameMaker.
4. Pressione **F5** para rodar.

---

## Roadmap

- [ ] Morte e game over (hoje há só um `TODO` no `player_damage`)
- [ ] Mais inimigos e chefes
- [ ] Fases e sistema de estágios
- [ ] Mais armaduras e upgrades (black armor já tem shader e rastro roxo)
- [ ] Menus, opções e configuração de controles

---

## Créditos

- **Desenvolvimento:** Matheus
- Personagens e universo originais: **Capcom**

---

## Licença

Projeto de fã, apenas para fins de estudo e entretenimento.