@echo off
rem Remove as variaveis gravadas por aplicar-variaveis.cmd (volta ao padrao do VODKA).
for %%V in (LARP_THIN_THREADS LARP_INFLATE_CACHE_MB LARP_BACKGROUND_WORK LARP_RESIDENCY_PRIO LARP_CARD_COPIES_MB LARP_CARD_WINDOWS_MB LARP_COPY_SLAB_BOUND LARP_BAND_DROP LARP_STREAM_POOL_MB) do (
  reg delete HKCU\Environment /v %%V /f >nul 2>&1
)
echo Variaveis removidas. Feche o launcher pela bandeja e abra de novo.
pause
