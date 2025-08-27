[BITS 16]            ; Set assembler to 16-bit mode
[ORG 0x7C00]         ; BIOS loads bootloader at memory address 0x7C00

start:
    ; --- Display "BL!" on screen ---
    mov ah, 0x0E     ; BIOS teletype output function
    mov al, 'B'      
    int 0x10         ; Print 'B'
    mov al, 'L'
    int 0x10         ; Print 'L'
    mov al, '!'
    int 0x10         ; Print '!'

    ; --- Load 3 sectors starting from LBA sector 2 into memory at 0x1000:0000 ---
    mov bx, 0x0000   ; Offset in ES:BX to load the data
    mov es, 0x1000   ; Load to segment 0x1000
    mov bx, 0x0000   ; Load at offset 0x0000
    mov ah, 0x02     ; BIOS function: Read sectors from disk
    mov al, 3        ; Number of sectors to read
    mov ch, 0        ; Cylinder number (0)
    mov cl, 2        ; Sector number (starts from sector 2)
    mov dh, 0        ; Head number (0)
    mov dl, 0x80     ; Drive number (first hard disk)
    int 0x13         ; BIOS interrupt to read sectors
    jc error         ; If carry flag is set, jump to error

    ; --- Jump to loaded shell code at 0x1000:0000 ---
    jmp 0x1000:0000  ; Far jump to loaded shell code

error:
    ; --- Display 'E' to indicate error ---
    mov ah, 0x0E
    mov al, 'E'
    int 0x10
    jmp $            ; Infinite loop to halt the system

; --- Pad remaining bytes to make sector size 512 bytes ---
times 510 - ($ - $$) db 0

; --- Boot signature ---
dw 0xAA55            ; Boot sector magic number (must be at offset 511-512)
