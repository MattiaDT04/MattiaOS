# Roadmap di MattiaOS

Proposta di sviluppo senza scadenze; versioni indicative, non release esistenti. Ogni fase richiede codice, test documentati e revisione dei problemi aperti.

| Versione | Traguardo | Criterio minimo di completamento |
| --- | --- | --- |
| 0.0.1 | BIOS boot sector | QEMU avvia immagine disco originale, mostra messaggio, firma e dimensione verificate. |
| 0.0.2 | BIOS stage 2 e kernel | Stage 2 caricato, mappa memoria, transizione long mode, ingresso C verificato e log seriale. |
| 0.0.3 | UEFI | Loader originale avvia lo stesso kernel in OVMF, passa boot info valida, esce dai boot services. |
| 0.0.4 | Interrupt e timer | Eccezioni controllate, IDT, timer funzionante, panic diagnostico. |
| 0.0.5 | Memoria | Allocazione e rilascio frame, paging, heap, test di collisione e memoria esaurita. |
| 0.0.6 | Multitasking | Thread kernel, context switch, Round Robin, blocco/risveglio e idle; test starvation nei carichi previsti. |
| 0.0.7 | User mode | Processi isolati, system call, terminazione e pulizia; accessi illegali respinti. |
| 0.0.8 | File e shell | VFS, RAM filesystem, descrittori, shell ed esecuzione di programmi nativi; poi storage persistente con test su immagini. |
| 0.0.9 | Rete e multicore | Driver virtuali, stack di rete di base, policy esplicite; SMP con test di sincronizzazione. |
| 0.1.0 | Desktop sperimentale | Framebuffer, input, finestre e applicazioni native di base; servizi grafici separati ove possibile. |
| 0.2.0+ | Compatibilità | Esecuzione verificata di programmi Linux/Windows selezionati; matrice di compatibilità pubblicata. |

## Prossimo sprint: 0.0.1

- Preparare Git, NASM, QEMU, GDB e ambiente di lavoro.
- Studiare real mode, registri di segmento, stack, interrupt BIOS e layout del boot sector.
- Creare `boot/bios/stage1.asm` e scriverlo personalmente.
- Assemblare il settore in formato binario; verificare 512 byte e firma finale 55 AA.
- Costruire un'immagine disco di test avviabile da QEMU; mostrare `MattiaOS booting...` e arrestarsi in modo controllato.
- Salvare il comando utilizzato, il risultato e un test di regressione; commit e tag solo a esito positivo.

Nessun file kernel, GUI o scheduler è necessario per il primo traguardo. Non scrivere immagini su dischi fisici in questa fase.

## Quando passare su hardware reale

Dopo avvio BIOS/UEFI affidabile, gestione memoria ed eccezioni sufficientemente testate e predisposizione di un supporto dedicato. Non usare dischi con dati personali. La compatibilità in QEMU non dimostra compatibilità generale con i PC reali.
