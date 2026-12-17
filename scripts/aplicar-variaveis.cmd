@echo off
rem ==================================================================
rem  Grava as variaveis de ambiente recomendadas (usuario atual).
rem  Depois FECHE o launcher pela bandeja (perto do relogio -> Sair)
rem  e abra de novo: ele so le as variaveis quando inicia.
rem
rem  As marcadas [build] so funcionam com o vodka.exe deste repositorio;
rem  no oficial sao ignoradas.
rem ==================================================================

rem Threads que traduzem as listas de comandos (Ryzen 5 5500: 6)
setx LARP_THIN_THREADS 6 >nul
rem Cache em RAM da descompressao (o maximo aceito e 2048)
setx LARP_INFLATE_CACHE_MB 2048 >nul
rem Sem compilacao de shaders do driver em segundo plano (libera nucleos)
setx LARP_BACKGROUND_WORK off >nul
rem [build] Prioridade de residencia na VRAM por tipo de memoria
setx LARP_RESIDENCY_PRIO textures=high,fedheap=high,framegen=high,copies=low >nul
rem [build] Limites das copias de memoria do jogo na placa
setx LARP_CARD_COPIES_MB 128 >nul
setx LARP_CARD_WINDOWS_MB 384 >nul
setx LARP_COPY_SLAB_BOUND 110,16 >nul
rem [build] Reducao de textura por distancia (perto, meio, longe, muito longe)
setx LARP_BAND_DROP 2,2,1,1 >nul
rem [build] Limite adaptativo do cache de streaming do jogo (MB)
setx LARP_STREAM_POOL_MB 2400 >nul

echo Variaveis gravadas. Feche o launcher pela bandeja e abra de novo.
pause
