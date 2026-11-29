<div align="center">

# Cristalis

**Aventura 2D de exploração e mineração, com visão de cima, feita em Godot.**

![Godot](https://img.shields.io/badge/Godot-4.7-478CBF?logo=godotengine&logoColor=white)
![GDScript](https://img.shields.io/badge/linguagem-GDScript-355570)

<img src="docs/screenshots/mapa.png" alt="Mapa das quatro ilhas" width="100%">

</div>

## Sobre o jogo

Quatro gemas estão escondidas nas cavernas de um arquipélago. Explore as ilhas, quebre geodos para encontrá-las e tome cuidado: algumas pedras despertam orcs. Você não tem armas, então a saída é fugir. Com as quatro gemas, volte à ilha central e abra o portal.

Projeto final da disciplina **Fundamentos de Desenvolvimento de Jogos**, do curso de Sistemas de Informação, inspirado no artigo *“Geonde?”*, do Prof. Vlander Signoretti.

## Capturas de tela

| Menu principal | Introdução |
|:---:|:---:|
| ![Menu principal](docs/screenshots/menu.png) | ![Introdução](docs/screenshots/introducao.png) |
| **Ilha central** | **Mineração na caverna** |
| ![Ilha central](docs/screenshots/ilha_central.png) | ![Mineração](docs/screenshots/caverna.png) |
| **Orc despertado** | **Portal ativado** |
| ![Orc](docs/screenshots/orc.png) | ![Portal](docs/screenshots/portal.png) |
| **Vitória** | |
| ![Vitória](docs/screenshots/vitoria.png) | |

## Funcionalidades

- Quatro ilhas ligadas por pontes e por uma passagem de água rasa
- Quatro cavernas com interiores próprios e transições de entrada e saída
- 80 geodos mineráveis, com a posição das gemas sorteada a cada partida
- Orcs com três comportamentos: caçador, emboscada e andarilho
- Sistema de vida, com dano, desmaio e renascimento
- Sistema de pontuação
- Introdução, objetivo na tela e avisos durante a partida

## Como jogar

1. Escolha uma ilha e entre na caverna.
2. Aproxime-se dos geodos e aperte **E** para minerá-los.
3. Encontre a gema escondida em cada uma das quatro cavernas.
4. Volte à ilha central e entre no portal aceso.

### Controles

| Tecla | Ação |
|---|---|
| Setas | Mover o personagem |
| `E` | Minerar |
| `Enter` ou `Espaço` | Avançar a introdução |

### Regras

| Situação | Efeito |
|---|---|
| Quebrar um geodo (3 golpes) | +10 pontos, com 15% de chance de surgir um orc |
| Coletar uma gema | +100 pontos |
| Ser atingido por um orc | −0,5 de vida (máximo de 3,0) |
| Perder toda a vida | Renasce na ilha central, mantém as gemas e perde 50 pontos |

A pontuação nunca fica negativa. Cada caverna tem no máximo 3 orcs ao mesmo tempo.

## Como executar

**Pré-requisito:** [Godot Engine 4.7](https://godotengine.org/download).

```bash
git clone https://github.com/thiagoeduardoolimpio/oMapaPerdido.git
```

1. No Godot, importe o arquivo `project.godot` da pasta clonada.
2. Abra o projeto e execute com `F5` (no macOS, `Cmd+B`).

## Estrutura do projeto

| Arquivo | Responsabilidade |
|---|---|
| `menu.tscn` | Menu principal |
| `mundo.tscn` | Cena principal da partida |
| `ilha_*.tscn`, `ligacoes.tscn` | Ilhas e ligações |
| `cavernas.tscn` | Interiores e transições |
| `geodos.gd` | Mineração e sorteio das gemas |
| `jogo.gd` | Orcs, vida, renascimento, portal e vitória |
| `orc.gd` | Comportamento dos orcs |
| `guia.gd` | Orientação ao jogador |
| `Globals.gd` | Estado global da partida |
| `scripts/player/jogador.gd` | Movimento e animações |

## Equipe

- [Thiago Eduardo](https://github.com/thiagoeduardoolimpio)
- Raphael Oliveira

## Créditos

- Fonte **Nico**, de Emily Huo, sob a SIL Open Font License 1.1
- **Pixel UI HUD: Fantasy RPG Kit** (versão demo), de [IndigoLay](https://indigolay.itch.io/pixel-hud-ui)

Os recursos de terceiros mantêm as licenças de seus respectivos autores.
