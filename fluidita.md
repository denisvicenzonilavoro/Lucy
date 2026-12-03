### Fluidità · commit 9cb0556

Tempi del thread principale. Mediana e massimo = aggiornamento (mediana e massimo su 3 giri, 2 con le app pesanti, dopo un giro di riscaldamento) + un disegno per azione. Aggiornamento = azione, run loop e impaginazione; disegno = cacheDisplay completo; prima volta = aggiornamento del giro di riscaldamento; corpi = body rivalutati delle viste che leggono StatoShell (con Observation, al posto degli objectWillChange di prima); avvisi StatoFinestre = proprietà osservate di StatoFinestre cambiate (shell, dock, barra, pannelli) durante l'azione.

| Scenario | Azione | Mediana | Massimo | Aggiornamento | Disegno | Prima volta | Corpi rivalutati | Avvisi StatoFinestre |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| 5 clienti | avvio (stato, dati e primo disegno) | 957 ms | 3916 ms | 957 ms | — | — | — | — |
| 5 clienti | apri Clienti | 773 ms | 914 ms | 773 ms | — | 2847 ms | 24 | 3 |
| 5 clienti | chiudi Clienti | 243 ms | 352 ms | 243 ms | — | 174 ms | 6 | 2 |
| 5 clienti | apri Posizioni | 911 ms | 960 ms | 911 ms | — | 1419 ms | 15 | 3 |
| 5 clienti | chiudi Posizioni | 161 ms | 172 ms | 161 ms | — | 164 ms | 6 | 2 |
| 5 clienti | apri Analisi 360 | 329 ms | 497 ms | 329 ms | — | 860 ms | 11 | 3 |
| 5 clienti | chiudi Analisi 360 | 105 ms | 134 ms | 105 ms | — | 116 ms | 6 | 2 |
| 5 clienti | apri Incontri | 403 ms | 448 ms | 403 ms | — | 496 ms | 14 | 3 |
| 5 clienti | chiudi Incontri | 138 ms | 204 ms | 138 ms | — | 107 ms | 6 | 2 |
| 5 clienti | apri Agenda | 427 ms | 623 ms | 427 ms | — | 474 ms | 15 | 3 |
| 5 clienti | chiudi Agenda | 133 ms | 142 ms | 133 ms | — | 133 ms | 6 | 2 |
| 5 clienti | apri Messaggi | 252 ms | 321 ms | 252 ms | — | 429 ms | 16 | 3 |
| 5 clienti | chiudi Messaggi | 172 ms | 200 ms | 172 ms | — | 108 ms | 6 | 2 |
| 5 clienti | apri Pratiche | 248 ms | 268 ms | 248 ms | — | 324 ms | 13 | 3 |
| 5 clienti | chiudi Pratiche | 118 ms | 121 ms | 118 ms | — | 112 ms | 6 | 2 |
| 5 clienti | apri Prospetti e report | 426 ms | 452 ms | 426 ms | — | 814 ms | 10 | 3 |
| 5 clienti | chiudi Prospetti e report | 136 ms | 155 ms | 136 ms | — | 153 ms | 6 | 2 |
| 5 clienti | apri Sala | 424 ms | 459 ms | 424 ms | — | 425 ms | 16 | 3 |
| 5 clienti | chiudi Sala | 133 ms | 138 ms | 133 ms | — | 120 ms | 7 | 2 |
| 5 clienti | apri Biblioteca | 170 ms | 172 ms | 170 ms | — | 346 ms | 10 | 3 |
| 5 clienti | chiudi Biblioteca | 109 ms | 109 ms | 109 ms | — | 111 ms | 6 | 2 |
| 5 clienti | apri Mercato | 215 ms | 229 ms | 215 ms | — | 329 ms | 26 | 3 |
| 5 clienti | chiudi Mercato | 133 ms | 142 ms | 133 ms | — | 115 ms | 6 | 2 |
| 5 clienti | apri Studio | 273 ms | 296 ms | 273 ms | — | 351 ms | 12 | 3 |
| 5 clienti | chiudi Studio | 111 ms | 149 ms | 111 ms | — | 116 ms | 6 | 2 |
| 5 clienti | apri Lucy | 291 ms | 350 ms | 291 ms | — | 392 ms | 15 | 3 |
| 5 clienti | chiudi Lucy | 140 ms | 150 ms | 140 ms | — | 127 ms | 6 | 2 |
| 5 clienti | apri Impostazioni | 319 ms | 435 ms | 319 ms | — | 640 ms | 8 | 3 |
| 5 clienti | chiudi Impostazioni | 123 ms | 145 ms | 123 ms | — | 140 ms | 6 | 2 |
| 5 clienti | passa all'app sotto (2 aperte) | 112 ms | 116 ms | 112 ms | — | 299 ms | 8 | 2 |
| 5 clienti | riduci Posizioni | 287 ms | 487 ms | 287 ms | — | 513 ms | 8 | 3 |
| 5 clienti | ripristina Posizioni | 322 ms | 500 ms | 322 ms | — | 413 ms | 8 | 3 |
| 5 clienti | riduci a finestra Clienti | 198 ms | 225 ms | 198 ms | — | 304 ms | 4 | 3 |
| 5 clienti | ingrandisci Clienti | 119 ms | 125 ms | 119 ms | — | 90 ms | 4 | 2 |
| 5 clienti | blocca (schermata di benvenuto) | 48 ms | 52 ms | 48 ms | — | 126 ms | 7 | 2 |
| 5 clienti | sblocca | 25 ms | 47 ms | 25 ms | — | 30 ms | 5 | 2 |
| 5 clienti | apri il centro notifiche | 300 ms | 336 ms | 300 ms | — | 367 ms | 1 | 1 |
| 5 clienti | chiudi il centro notifiche | 41 ms | 48 ms | 41 ms | — | 69 ms | 0 | 1 |
| 5 clienti | apri la ricerca (⌘K) | 112 ms | 315 ms | 112 ms | — | 247 ms | 2 | 1 |
| 5 clienti | chiudi la ricerca (⌘K) | 68 ms | 77 ms | 68 ms | — | 89 ms | 0 | 1 |
| 5 clienti | aspetto scuro | 1150 ms | 1179 ms | 1150 ms | — | 1120 ms | 9 | 0 |
| 5 clienti | aspetto chiaro | 868 ms | 1297 ms | 868 ms | — | 930 ms | 9 | 0 |
| 5 clienti | modifica una nota (un tasto) | 43 ms | 47 ms | 43 ms | — | 60 ms | 1 | 0 |
| 5 clienti | annulla la modifica | 65 ms | 70 ms | 65 ms | — | 55 ms | 1 | 0 |
| 5 clienti | mostra la scrivania | 444 ms | 508 ms | 444 ms | — | 452 ms | 9 | 4 |
| 5 clienti | riapri le app (2) | 416 ms | 467 ms | 416 ms | — | 409 ms | 9 | 6 |
| 5 clienti | sposta Clienti (un passo) | 28 ms | 31 ms | 28 ms | — | 73 ms | 4 | 1 |
| 5 clienti | Luce · apri la Sala | 366 ms | 485 ms | 366 ms | — | 355 ms | 15 | 3 |
| 5 clienti | Luce · chiudi la Sala | 113 ms | 134 ms | 113 ms | — | 134 ms | 6 | 2 |
| 5 clienti | Luce · apri il sole del piano | 205 ms | 225 ms | 205 ms | — | 271 ms | 17 | 3 |
| 5 clienti | Luce · chiudi il sole del piano | 407 ms | 543 ms | 407 ms | — | 410 ms | 15 | 2 |
| 5 clienti | Luce · apri Pratiche | 211 ms | 249 ms | 211 ms | — | 199 ms | 12 | 3 |
| 5 clienti | Luce · chiudi Pratiche | 100 ms | 103 ms | 100 ms | — | 94 ms | 5 | 2 |
| 5 clienti | apri gli spazi di lavoro | 101 ms | 113 ms | 101 ms | — | 491 ms | 1 | 1 |
| 5 clienti | chiudi gli spazi di lavoro | 23 ms | 35 ms | 23 ms | — | 45 ms | 0 | 1 |
| 5 clienti | apri il menu delle app | 47 ms | 53 ms | 47 ms | — | 81 ms | 1 | 1 |
| 5 clienti | chiudi il menu delle app | 13 ms | 15 ms | 13 ms | — | 9 ms | 0 | 1 |
| 5 clienti | apri «Le tue app aperte» | 58 ms | 63 ms | 58 ms | — | 95 ms | 5 | 1 |
| 5 clienti | chiudi «Le tue app aperte» | 26 ms | 27 ms | 26 ms | — | 24 ms | 0 | 1 |
| 200 clienti | avvio (stato, dati e primo disegno) | 2657 ms | 2960 ms | 2657 ms | — | — | — | — |
| 200 clienti | apre 4 app pesanti (prima volta) | 3083 ms | 3083 ms | 3083 ms | — | — | 229 | 12 |
| 200 clienti | chiudi Clienti | 117 ms | 121 ms | 117 ms | — | 53 ms | 8 | 2 |
| 200 clienti | apri Clienti | 442 ms | 445 ms | 442 ms | — | 415 ms | 17 | 3 |
| 200 clienti | chiudi Posizioni | 110 ms | 122 ms | 110 ms | — | 112 ms | 8 | 2 |
| 200 clienti | apri Posizioni | 452 ms | 453 ms | 452 ms | — | 517 ms | 14 | 3 |
| 200 clienti | apri Analisi 360 | 150 ms | 171 ms | 150 ms | — | 120 ms | 12 | 3 |
| 200 clienti | chiudi Analisi 360 | 100 ms | 117 ms | 100 ms | — | 125 ms | 9 | 2 |
| 200 clienti | apri Incontri | 1465 ms | 1768 ms | 1465 ms | — | 3305 ms | 17 | 3 |
| 200 clienti | chiudi Incontri | 348 ms | 399 ms | 348 ms | — | 491 ms | 9 | 2 |
| 200 clienti | chiudi Agenda | 194 ms | 203 ms | 194 ms | — | 126 ms | 8 | 2 |
| 200 clienti | apri Agenda | 1271 ms | 1337 ms | 1271 ms | — | 1124 ms | 212 | 3 |
| 200 clienti | apri Messaggi | 461 ms | 540 ms | 461 ms | — | 1316 ms | 16 | 3 |
| 200 clienti | chiudi Messaggi | 102 ms | 114 ms | 102 ms | — | 440 ms | 6 | 2 |
| 200 clienti | apri Pratiche | 234 ms | 249 ms | 234 ms | — | 786 ms | 13 | 3 |
| 200 clienti | chiudi Pratiche | 72 ms | 79 ms | 72 ms | — | 67 ms | 6 | 2 |
| 200 clienti | chiudi Prospetti e report | 81 ms | 82 ms | 81 ms | — | 58 ms | 5 | 2 |
| 200 clienti | apri Prospetti e report | 150 ms | 188 ms | 150 ms | — | 116 ms | 8 | 3 |
| 200 clienti | apri Sala | 157 ms | 194 ms | 157 ms | — | 144 ms | 16 | 3 |
| 200 clienti | chiudi Sala | 69 ms | 70 ms | 69 ms | — | 81 ms | 6 | 2 |
| 200 clienti | apri Biblioteca | 170 ms | 173 ms | 170 ms | — | 248 ms | 10 | 3 |
| 200 clienti | chiudi Biblioteca | 129 ms | 149 ms | 129 ms | — | 98 ms | 6 | 2 |
| 200 clienti | apri Mercato | 229 ms | 251 ms | 229 ms | — | 301 ms | 26 | 3 |
| 200 clienti | chiudi Mercato | 120 ms | 124 ms | 120 ms | — | 182 ms | 6 | 2 |
| 200 clienti | apri Studio | 324 ms | 383 ms | 324 ms | — | 292 ms | 12 | 3 |
| 200 clienti | chiudi Studio | 122 ms | 141 ms | 122 ms | — | 92 ms | 6 | 2 |
| 200 clienti | apri Lucy | 293 ms | 343 ms | 293 ms | — | 289 ms | 15 | 3 |
| 200 clienti | chiudi Lucy | 96 ms | 99 ms | 96 ms | — | 131 ms | 6 | 2 |
| 200 clienti | apri Impostazioni | 298 ms | 329 ms | 298 ms | — | 319 ms | 8 | 3 |
| 200 clienti | chiudi Impostazioni | 111 ms | 126 ms | 111 ms | — | 103 ms | 6 | 2 |
| 200 clienti | passa all'app sotto (4 aperte) | 135 ms | 151 ms | 135 ms | — | 159 ms | 12 | 2 |
| 200 clienti | riduci Posizioni | 173 ms | 201 ms | 173 ms | — | 113 ms | 9 | 3 |
| 200 clienti | ripristina Posizioni | 156 ms | 172 ms | 156 ms | — | 186 ms | 9 | 3 |
| 200 clienti | riduci a finestra Clienti | 126 ms | 127 ms | 126 ms | — | 453 ms | 9 | 3 |
| 200 clienti | ingrandisci Clienti | 110 ms | 120 ms | 110 ms | — | 110 ms | 6 | 2 |
| 200 clienti | blocca (schermata di benvenuto) | 76 ms | 82 ms | 76 ms | — | 91 ms | 7 | 2 |
| 200 clienti | sblocca | 49 ms | 54 ms | 49 ms | — | 55 ms | 5 | 2 |
| 200 clienti | apri il centro notifiche | 625 ms | 788 ms | 625 ms | — | 579 ms | 1 | 1 |
| 200 clienti | chiudi il centro notifiche | 92 ms | 98 ms | 92 ms | — | 78 ms | 0 | 1 |
| 200 clienti | apri la ricerca (⌘K) | 252 ms | 399 ms | 252 ms | — | 123 ms | 5 | 1 |
| 200 clienti | chiudi la ricerca (⌘K) | 80 ms | 109 ms | 80 ms | — | 136 ms | 0 | 1 |
| 200 clienti | aspetto scuro | 1236 ms | 1399 ms | 1236 ms | — | 3346 ms | 11 | 0 |
| 200 clienti | aspetto chiaro | 1286 ms | 1565 ms | 1286 ms | — | 3081 ms | 11 | 0 |
| 200 clienti | modifica una nota (un tasto) | 5 ms | 6 ms | 5 ms | — | 6 ms | 0 | 0 |
| 200 clienti | annulla la modifica | 4 ms | 4 ms | 4 ms | — | 5 ms | 0 | 0 |
| 200 clienti | mostra la scrivania | 417 ms | 425 ms | 417 ms | — | 373 ms | 13 | 4 |
| 200 clienti | riapri le app (4) | 391 ms | 427 ms | 391 ms | — | 344 ms | 13 | 12 |
| 200 clienti | sposta Clienti (un passo) | 49 ms | 52 ms | 49 ms | — | 81 ms | 6 | 1 |
| 200 clienti | Luce · apri la Sala | 172 ms | 186 ms | 172 ms | — | 172 ms | 19 | 3 |
| 200 clienti | Luce · chiudi la Sala | 103 ms | 106 ms | 103 ms | — | 119 ms | 9 | 2 |
| 200 clienti | Luce · apri il sole del piano | 222 ms | 226 ms | 222 ms | — | 2616 ms | 19 | 3 |
| 200 clienti | Luce · chiudi il sole del piano | 415 ms | 425 ms | 415 ms | — | 45 ms | 17 | 2 |
| 200 clienti | Luce · apri Pratiche | 249 ms | 260 ms | 249 ms | — | 272 ms | 14 | 3 |
| 200 clienti | Luce · chiudi Pratiche | 112 ms | 119 ms | 112 ms | — | 112 ms | 7 | 2 |
| 200 clienti | apri gli spazi di lavoro | 193 ms | 202 ms | 193 ms | — | 155 ms | 1 | 1 |
| 200 clienti | chiudi gli spazi di lavoro | 56 ms | 57 ms | 56 ms | — | 58 ms | 0 | 1 |
| 200 clienti | apri il menu delle app | 89 ms | 89 ms | 89 ms | — | 112 ms | 1 | 1 |
| 200 clienti | chiudi il menu delle app | 38 ms | 41 ms | 38 ms | — | 38 ms | 0 | 1 |
| 200 clienti | apri «Le tue app aperte» | 154 ms | 157 ms | 154 ms | — | 193 ms | 9 | 1 |
| 200 clienti | chiudi «Le tue app aperte» | 62 ms | 64 ms | 62 ms | — | 58 ms | 0 | 1 |

Disegno non disponibile sul server di build: misurato solo l'aggiornamento.
Memoria: all'inizio: 117 MB residenti, 104 MB di impronta · 5 clienti, dopo l'avvio: 212 MB residenti, 212 MB di impronta · 5 clienti, dopo il giro delle app: 268 MB residenti, 216 MB di impronta · 5 clienti, alla fine (shell aperta): 359 MB residenti, 293 MB di impronta · dopo lo scenario con 5 clienti (shell chiusa): 277 MB residenti, 191 MB di impronta · 200 clienti, dopo l'avvio: 334 MB residenti, 291 MB di impronta · 200 clienti, dopo il giro delle app: 443 MB residenti, 319 MB di impronta · 200 clienti, alla fine (shell aperta): 458 MB residenti, 330 MB di impronta · dopo lo scenario con 200 clienti (shell chiusa): 404 MB residenti, 262 MB di impronta.

Memoria alla fine: 404 MB residenti, 262 MB di impronta · durata della prova: 186.8 s.
