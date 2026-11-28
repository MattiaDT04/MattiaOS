# MattiaOS

**Versione della specifica:** 0.1 — 27 novembre 2026  
**Stato:** progettazione; nessuna implementazione certificata da questi documenti.

MattiaOS è un sistema operativo personale e sperimentale, indipendente, sviluppato da zero per processori Intel e AMD x86-64. Il progetto ha finalità didattiche e di ricerca e mira, nel lungo periodo, a offrire un ambiente desktop moderno, efficiente, rispettoso della privacy e sicuro.

## Obiettivi

- Kernel monolitico modulare, scritto in C e Assembly.
- Bootloader originale, con supporto sia BIOS sia UEFI.
- Nessuna telemetria; controllo locale dei dati e delle comunicazioni.
- Riduzione degli sprechi di CPU e memoria, con prestazioni misurate su carichi riproducibili.
- Isolamento dei processi, permessi ispirati a Linux e stabilità.
- Desktop grafico moderno; compatibilità progressiva con applicazioni Linux e Windows come obiettivo di lungo periodo.
- Distribuzione open source (licenza ancora da scegliere).

## Principi

Correttezza prima dell'ottimizzazione; semplicità prima di astrazioni inutili; sicurezza progettata fin dall'inizio; ogni decisione significativa documentata; test prima di dichiarare una funzionalità completata.

L'autore scrive il codice e può avvalersi di spiegazioni, revisione e assistenza al debugging. Strumenti, compilatori, emulatori, specifiche e librerie compatibili con la futura licenza sono ammessi; non si adotta un kernel o un bootloader preesistente come base del sistema.

## Stato e avvio

Non esistono ancora istruzioni di compilazione validate per questa specifica. Il primo traguardo proposto è avviare in QEMU un boot sector BIOS originale e poi raggiungere un kernel C a 64 bit. Il percorso UEFI sarà sviluppato separatamente; entrambi dovranno caricare lo stesso kernel.

## Documentazione

| Documento | Scopo |
| --- | --- |
| [DESIGN.md](docs/DESIGN.md) | Architettura, contratti e decisioni tecniche |
| [ROADMAP.md](docs/ROADMAP.md) | Traguardi e criteri di completamento |
| [SECURITY.md](SECURITY.md) | Sicurezza, privacy e limiti |
| [BENCHMARKS.md](docs/BENCHMARKS.md) | Protocollo di misurazione |
| [CONTRIBUTING.md](CONTRIBUTING.md) | Metodo di sviluppo e convenzioni |

## Licenza

Il progetto è destinato a diventare open source. La licenza non è ancora stata scelta: non considerare il codice liberamente riutilizzabile in assenza di una licenza esplicita. Scegliere e aggiungere `LICENSE` prima di presentare pubblicamente il repository come open source e prima di accettare contributi esterni.
