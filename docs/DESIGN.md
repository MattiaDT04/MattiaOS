# Benchmark e prestazioni

Non sono ancora disponibili misure. Gli obiettivi numerici verranno stabiliti dopo aver ottenuto una baseline riproducibile; non dichiarare superiorità rispetto ad altri OS senza dati comparabili.

| Metrica | Misura | Condizione |
| --- | --- | --- |
| Tempo di boot | ms | Definire istante iniziale e traguardo; separare firmware/loader/kernel |
| RAM a riposo | MiB | Distinguere memoria riservata, utilizzata e allocabile |
| CPU a riposo | % | Carico nullo, intervallo fisso; distinguere host e guest |
| Context switch | ns o µs | Passaggi ripetuti tra thread, overhead di misura documentato |
| Scheduler | latenza, throughput, fairness | Carichi CPU-bound, I/O-bound e misti; quantum registrato |
| System call | ns o µs | Chiamata minima e carichi realistici separati |
| File system | MiB/s, IOPS, latenza | Dimensioni blocco, cache, sync, immagine identiche |
| Consumo energetico | W, J | Da misurare su hardware reale con metodo documentato |

## Protocollo proposto

1. Registrare commit, CPU host, RAM, versione QEMU, acceleratore, modello macchina, vCPU, RAM guest, firmware e configurazione.
2. Usare lo stesso ambiente e workload per i confronti; distinguere debug e release, cache calda e fredda.
3. Eseguire riscaldamento quando appropriato e almeno 10 ripetizioni iniziali; aumentare il numero per percentili significativi. Riportare mediana, dispersione, campioni e anomalie.
4. Salvare dati grezzi e script di analisi; non rimuovere campioni senza una motivazione.
5. Valutare prima la correttezza; nessuna ottimizzazione che disattivi protezioni senza analisi e decisione esplicita.

Le misurazioni QEMU sono utili per confronti interni ma non rappresentano automaticamente le prestazioni su hardware fisico, in particolare per temporizzazione ed energia.
