# Design di MattiaOS

Stato: specifica iniziale. Le indicazioni marcate **Proposta** non sono ancora decisioni dell'autore.

## 1. Decisioni confermate

Kernel monolitico modulare; C e Assembly; x86-64; bootloader originale BIOS e UEFI; algoritmi di scheduling esistenti; permessi tradizionali ispirati a Linux; QEMU prima dell'hardware reale; desktop grafico moderno; compatibilità futura Linux e Windows; assenza di telemetria; destinazione open source con licenza da definire.

## 2. Architettura logica

```mermaid
flowchart TD
    A[Applicazioni native e livelli di compatibilità] --> B[API e librerie user space]
    B --> C[System call]
    C --> D[Kernel monolitico modulare]
    D --> E[Processi e scheduler]
    D --> F[Memoria virtuale e fisica]
    D --> G[VFS e driver]
    D --> H[IPC, rete e autorizzazioni]
    E --> I[Architettura x86-64]
    F --> I
    G --> I
    H --> I
    I --> J[Hardware]
```

I moduli interni cooperano tramite interfacce C esplicite e possono risiedere nello stesso spazio privilegiato. Non si assume il supporto al caricamento dinamico dei moduli nella prima versione. Le applicazioni e, in futuro, i servizi desktop operano in user mode. Un errore nel kernel o in un driver privilegiato può compromettere l'intero sistema.

## 3. Bootloader originale

**Proposta:** sviluppare prima BIOS per apprendere la sequenza di avvio, poi UEFI, mantenendo un contratto comune con il kernel. Non sono necessari GRUB o Limine. QEMU può utilizzare SeaBIOS e OVMF come firmware: non fanno parte del bootloader MattiaOS.

### Percorso BIOS

1. Boot sector Assembly di 512 byte, firma 0x55AA nei due byte finali; inizializzare in modo esplicito registri di segmento e stack. Il firmware carica il settore all'indirizzo fisico 0x7C00 nel caso di avvio legacy da disco previsto.
2. Caricare uno stage 2 da un'immagine disco controllata. All'inizio si può usare un layout fisso, da documentare; nessuna pretesa di supporto generale a tutte le unità.
3. Ottenere la mappa della memoria (E820), abilitare A20, controllare le capacità della CPU e predisporre GDT e stack.
4. Caricare e validare il kernel, predisporre page table, attivare PAE, EFER.LME e paging nella sequenza corretta e trasferire il controllo al codice a 64 bit. Non utilizzare le normali chiamate BIOS da long mode.
5. Passare informazioni di avvio al kernel.

### Percorso UEFI

1. Scrivere un'applicazione UEFI x64 in C/Assembly, formato PE/COFF e ABI UEFI x64. Usare un'immagine disco con EFI System Partition FAT; percorso rimovibile standard `EFI/BOOT/BOOTX64.EFI`.
2. Usare i servizi firmware per aprire e caricare il kernel; ottenere informazioni grafiche GOP e tabelle ACPI quando disponibili.
3. Ottenere la mappa di memoria finale e la relativa chiave; invocare `ExitBootServices`, ripetendo l'acquisizione se la chiave è cambiata. Dopo il successo non usare più i boot services.
4. Predisporre il contratto di ingresso, lo stack e le mappature concordate; trasferire il controllo allo stesso kernel x86-64.

UEFI è indipendente da Secure Boot: il supporto iniziale a UEFI non implica firme, chiavi o una catena di avvio verificata.

### Contratto di ingresso (da specificare prima del codice relativo)

Proposta: kernel ELF64, ABI interna System V AMD64, struttura `boot_info` versionata. Definire posizione e proprietà dei buffer, indirizzi fisici/virtuali, mappa di memoria normalizzata, regioni riservate, framebuffer opzionale (base, dimensione, pitch, formato pixel), puntatore ACPI opzionale e stato CPU all'ingresso. Stabilire l'allineamento dello stack e una funzione di ingresso Assembly per normalizzare i due percorsi. L'ABI UEFI non va confusa con quella interna del kernel.

## 4. Sottosistemi

| Modulo | Responsabilità | Prima implementazione proposta |
| --- | --- | --- |
| arch/x86_64 | GDT, IDT, eccezioni, interrupt, timer, context switch | Un core, interrupt e timer di QEMU |
| mm | Allocazione frame, page table, heap | Pagine da 4 KiB, bitmap dei frame; heap semplice |
| sched | Scelta del prossimo thread, preemption | Round Robin con quantum configurabile |
| proc | Processi, thread, stati, risorse, terminazione | Thread kernel, poi processi user mode |
| syscall | Interfaccia controllata user/kernel | Poche chiamate native, ABI documentata |
| security | Credenziali, permessi, controlli | UID/GID e rwx, principio del privilegio minimo |
| ipc | Comunicazione e sincronizzazione | Primitive di base, pipe successivamente |
| fs | VFS, mount, descrittori | RAM filesystem prima di storage persistente |
| drivers | Console, input, timer, disco, rete, grafica | Seriale e hardware virtuale documentato |
| net | Comunicazioni e policy | Nessuna rete nelle prime fasi |

### Scheduling

Proposta: Round Robin preemptive inizialmente. Il timer segnala la scadenza del quantum, lo scheduler seleziona un thread pronto e il context switch salva/ripristina il contesto. I thread bloccati non restano nella coda ready. Thread idle con attesa appropriata invece di busy waiting. Quantum da misurare. Eventuali MLFQ o altre politiche esistenti dopo il funzionamento corretto e i benchmark; nessun algoritmo proprietario richiesto.

### Memoria e isolamento

Separare allocatore fisico e virtuale. Riservare firmware, kernel, boot info e MMIO. Introdurre page fault, pagine utente/kernel, spazi di indirizzamento distinti, validazione dei puntatori utente, protezioni di scrittura ed esecuzione. Gestire memoria esaurita e rilascio delle risorse. L'SMP arriva dopo scheduler e sincronizzazione affidabili su un core; allora introdurre APIC, avvio dei core secondari e sincronizzazione appropriata.

## 5. Interfaccia e compatibilità

La console seriale è il primo canale di debug, non il desktop finale. Proposta: framebuffer, renderer software, input, server grafico in user space, compositing e toolkit in fasi successive. Accelerazione GPU e supporto hardware generalizzato richiedono driver dedicati.

Linux: il formato ELF non basta; servono ABI delle system call, semantica dei file/processi, linker dinamico e librerie o porting appropriati. Windows: PE/COFF non basta; servono API e comportamenti Win32/NT, DLL e sottosistemi grafici. Iniziare con pochi programmi semplici, documentando cosa è realmente compatibile. La strategia (reimplementazione, porting di componenti compatibili con la licenza o virtualizzazione) rimane aperta.

## 6. Struttura proposta del repository

```text
MattiaOS/
  README.md
  CONTRIBUTING.md
  SECURITY.md
  docs/
  boot/
    bios/
    uefi/
    common/
  kernel/
    arch/x86_64/
    core/
    mm/
    sched/
    proc/
    syscall/
    security/
    ipc/
    fs/
    drivers/
    net/
    include/
  userland/
  tests/
  tools/
  Makefile
  .gitignore
```

Creare solo le directory necessarie a ciascun traguardo. Gli artefatti di build vanno esclusi da Git. Gli header condivisi boot/kernel devono descrivere il contratto, non introdurre dipendenze circolari.

## 7. Toolchain proposta

Ambiente Linux nativo o WSL2 se si lavora su Windows; GCC/binutils cross target `x86_64-elf` per il kernel, NASM, Make, QEMU x86-64 e GDB. Per UEFI, toolchain capace di emettere PE/COFF x64 e ABI corretta (da scegliere). C11 freestanding, compilazione esplicita senza red zone per codice kernel, niente dipendenza dalla libc dell'host; linker script e routine runtime necessarie. Versioni degli strumenti e comandi effettivi da registrare quando verificati.

## 8. Riferimenti tecnici

- OSDev, Boot Sequence: https://wiki.osdev.org/Boot_Sequence
- OSDev, System Initialization (x86): https://wiki.osdev.org/System_Initialization_(x86)
- UEFI Specification, Boot Services: https://uefi.org/specs/UEFI/2.10/07_Services_Boot_Services.html
- QEMU, System Emulation: https://www.qemu.org/docs/master/about/emulation.html

Questi riferimenti descrivono i meccanismi, non attestano che MattiaOS li abbia già implementati.
