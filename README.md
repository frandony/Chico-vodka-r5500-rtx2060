# VODKA otimizado para Ryzen 5 5500 + RTX 2060 (6 GB)

Ajustes e modificações no [VODKA](https://github.com/skuza-oss/vodka) 0.7.6 para rodar melhor em PCs de entrada, testados em:

| Peça | Modelo |
|---|---|
| Processador | AMD Ryzen 5 5500 (6 núcleos / 12 threads, Zen 3) |
| Placa de vídeo | NVIDIA RTX 2060 6 GB |
| Memória | 32 GB DDR4 |
| Tela | 1080p (monitor 144 Hz com G-Sync e TV 60 Hz) |

> Este repositório não contém nenhum arquivo do jogo. É preciso ter a sua própria cópia legítima.

## O problema em PCs assim

O VODKA traduz em tempo real os comandos gráficos escritos para o Xbox Series. Num PC como este, duas coisas seguram o desempenho:

1. **Processador:** a tradução dos comandos ocupa os núcleos, e a base fica em torno de 17 a 22 fps.
2. **VRAM de 6 GB:** o jogo dimensiona o cache de streaming para a memória do console (~4 GB só para isso). Numa placa de 6 GB, ele vai acumulando o que carregou até estourar a VRAM. A placa passa a buscar dados na RAM do PC e aparecem travadas, principalmente depois de 40 a 50 minutos de jogo ou numa cutscene.

## O que foi mudado

### Código (patch em [`patches/`](patches/))

| Mudança | Variável | O que faz |
|---|---|---|
| Limite adaptativo do cache de streaming | `LARP_STREAM_POOL_MB` | Quando a VRAM passa do alvo, segura o cache do jogo no limite dado, para ele descartar o que é velho em vez de acumular. Se o jogo começa a ter carregamentos recusados seguidos (pôsteres, estradas ou iluminação faltando), o limite sobe sozinho, mas só enquanto a VRAM estiver dentro do orçamento da placa. Com a cena calma, ele volta a descer. |
| Prioridade de residência por tipo de memória | `LARP_RESIDENCY_PRIO` | Diz ao Windows o que manter na VRAM primeiro (texturas, geração de quadros) e o que pode ir para a RAM (cópias). |
| Limite das cópias na placa | `LARP_CARD_COPIES_MB`, `LARP_CARD_WINDOWS_MB` | Limita quanto da memória do jogo é copiado para a VRAM. |
| Folga das cópias | `LARP_COPY_SLAB_BOUND` | Devolve antes os blocos de memória que sobram (padrão 200%+64 MB; aqui 110%+16 MB). |
| Redução de textura por distância | `LARP_BAND_DROP` | Reduz mais a qualidade das texturas longe do que perto. |
| Sem compilação de shaders em segundo plano | `LARP_BACKGROUND_WORK=off` | Libera ~2 das 12 threads que o driver ocupava durante o jogo. |
| Reuso de buffers de orçamento | (sempre ligado) | Reaproveita buffers da placa em vez de criar um novo a cada lista de comandos. |
| Diagnóstico das cópias | (log) | A linha `card memory summary` do log passa a detalhar as cópias. |
| Coleta de PGO | (só na compilação instrumentada) | Grava os contadores de perfil a cada 60 s, porque o jogo fecha sem passar pelo encerramento normal. |

O `LARP_UI_PLANE=output` também está no patch, mas **não use**: ele fecha o jogo ao iniciar.

### Compilação

O `vodka.exe` é compilado com **PGO** (otimização guiada por perfil, feita a partir de uma sessão real de jogo) e para **Zen 3** (`target-cpu=znver3`). Isso cortou o tempo de tradução de comandos de ~33 ms para ~10 ms por frame.

## Resultados (fps base, antes da geração de quadros)

| Sessão | fps médio | 10% piores | Travadas/min | VRAM no pior momento |
|---|---|---|---|---|
| VODKA 0.7.6 oficial | 20,1 | 16,5 | 120 | 616 MB acima |
| Ajustes de threads e cópias | 20,9 | 16,8 | 64 | 301 MB acima |
| Sessão longa sem limite do cache (59 min) | 17,6 | 13,9 | 148 | 1.097 MB acima |
| Limite fixo do cache em 2200 MB | **19,3** | **17,6** | **55** | 432 MB acima |

O limite fixo em 2200 MB deixou a VRAM no alvo, mas causou piscadas em pôsteres e estradas e erros de iluminação: o jogo precisava de mais do que isso para a cena. A versão adaptativa resolve as piscadas; a calibração final ainda está em teste.

## Como usar

1. Instale o VODKA 0.7.6 normalmente.
2. Pegue o `vodka.exe` na aba [Releases](../../releases) (ou compile, veja abaixo). Guarde o `vodka.exe` original com outro nome e coloque este no lugar.
   - Use o nome `vodka.exe`: o driver da NVIDIA guarda o cache de shaders pelo nome do executável.
   - O launcher do VODKA se atualiza sozinho e pode sobrescrever o arquivo. Se as variáveis `[build]` pararem de fazer efeito, coloque o exe de novo.
3. Rode [`scripts/aplicar-variaveis.cmd`](scripts/aplicar-variaveis.cmd).
4. **Feche o launcher pela bandeja do Windows** (perto do relógio → Sair) e abra de novo. Ele só lê as variáveis quando inicia.
5. Ajuste as opções do jogo como em [`config/settings-recomendado.ini`](config/settings-recomendado.ini), de preferência pelo menu F10.
6. Antes de jogar, rode [`scripts/fechar-tudo-para-jogar.cmd`](scripts/fechar-tudo-para-jogar.cmd). Ele fecha navegador, Game Bar, widgets e afins, liberando VRAM. Discord, Steam/Epic, Spotify e Logitech só são fechados se você ligar a opção no topo do arquivo.

Para desfazer: [`scripts/remover-variaveis.cmd`](scripts/remover-variaveis.cmd) e volte o `vodka.exe` original.

### Configuração recomendada

- **Limite de fps em 20 + geração de quadros DLSS 2x** (40 fps na tela). Com G-Sync, fica liso.
- **TV de 60 Hz (sem G-Sync/VRR):** use **geração 3x** (20 × 3 = 60 cravado) e ligue o **V-Sync** (opção do launcher, ou Painel NVIDIA → vodka.exe). Com 40 fps numa tela de 60 Hz, cada quadro fica ora 1, ora 2 atualizações na tela e a imagem engasga. Ligue também o Modo Jogo da TV e desligue a suavização de movimento.
- **Mantenha desligados:** Frame Warp (dá listras na imagem na RTX 2060), Ray Reconstruction (pesa na VRAM e dá erro se trocado durante o jogo) e DLSS INT8 (dá ruído colorido).
- **DLSS Balanced** foi o melhor meio-termo entre nitidez e desempenho.
- **Memória RAM:** ligar o DOCP/XMP na BIOS (de 2400 para 3000+ MHz) ajuda o processador.

## Compilar

Requisitos: Visual Studio 2022 Build Tools (C++), Rust 1.98.1 com `llvm-tools`.

```bat
git clone https://github.com/skuza-oss/vodka.git vodka-src
cd vodka-src
git checkout 0f331e0
git apply ..\patches\vodka-0.7.6-rtx2060.patch
```

Depois use [`build/build-pgo.cmd`](build/build-pgo.cmd):
- `plain`: compilação rápida, sem PGO.
- `gen`: exe instrumentado; jogue uns 30 minutos com ele.
- `use`: exe final, a partir dos contadores juntados com `llvm-profdata merge`.

A compilação final leva ~25 minutos numa máquina como esta.

## Licença

O VODKA é software livre sob a [GPLv3](LICENSE); este repositório também. O código completo está no repositório original mais o patch deste.
