BITS 16                     ; Generiamo istruzioni a 16 bit
ORG 0x7C00                  ; Indirizzo in cui il BIOS carica il bootloader

start:
    mov ax, 0               ; Inseriamo zero nel registro AX
    mov ds, ax              ; Impostiamo il segmento dei dati a zero
    mov si, messaggio       ; Inseriamo in SI l'indirizzo della stringa

stampa:
    mov ah, 0x0E            ; Selezioniamo la funzione video di stampa
    mov al, [si]            ; Leggiamo dalla RAM il carattere puntato da SI

    cmp al, 0               ; Controlliamo se il carattere è zero
    je stop                 ; Se è zero, abbiamo terminato la stringa

    mov bh, 0               ; Selezioniamo la pagina video 0
    mov bl, 0x07            ; Impostiamo il colore (nelle modalità grafiche)
    int 0x10                ; Richiamiamo il servizio video del BIOS

    inc si                  ; Passiamo all'indirizzo del carattere successivo
    jmp stampa              ; Torniamo all'inizio del ciclo di stampa

stop:
    jmp stop                ; Ciclo infinito per impedire di eseguire i dati

messaggio:
    db "Welcome to MattiaOS!", 0  ; Stringa terminata dal byte zero

; Riempiamo con zeri fino a raggiungere 510 byte
times 510 - ($ - $$) db 0

; Firma di avvio richiesta dal BIOS
db 0x55, 0xAA