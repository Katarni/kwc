SYS_READ:       equ             0
SYS_WRITE:      equ             1
SYS_EXIT:       equ             60

STDIN:          equ             0
STDOUT:         equ             1
STDERR:         equ             2

SPACE_BEGIN:    equ             0x09
SPACE_END:      equ             0x0E
SPACE_CODE:     equ             0x20
NEW_LINE:       equ             0x0A
FLAG_CODE:      equ             0x2D

section         .text
                global          _start
_start:
                xor             bl, bl; mode flags

                pop             QWORD rax
.read_flags:
                dec             rax
               
                pop             QWORD rsi
                cmp             BYTE [rsi], FLAG_CODE
                jne             exit_read_flags
.exit_read_flags:
                push            rsi

                xor             rbp, rbp; max line length
                xor             r12, r12; line cntr
                xor             r13, r13; word cntr
                xor             r14, r14; char cntr (idk how i should do chars)
                xor             r15, r15; byte cntr
                mov             r10, 1; word flag

                ; init read syscall
                xor             edi, edi; STDIN
                mov             rsi, buffer
                mov             rdx, BUFFER_SZ
.read_loop:
                xor             rax, rax; SYS_READ
                syscall

                test            rax, rax
                jz              .eof
                js              exit_error

                add             r15, rax

                xor             r8, r8; iter
.next_byte:
                cmp             r8, rax
                jz              .read_loop

                mov             r11b, BYTE [buffer + r8]  
                
                cmp             BYTE r11b, NEW_LINE
                jnz             .word_cmp        
                inc             r12
.word_cmp:
                cmp             BYTE r11b, SPACE_CODE
                jz              .space

                cmp             BYTE r11b, SPACE_BEGIN
                js              .word

                cmp             BYTE r11b, SPACE_END
                jns             .word
.space:
                mov             r10, 1; set word flag
                jmp             .increase_iter
.word:
                add             r13, r10
                xor             r10, r10

.increase_iter:
                inc             r8
                jmp             .next_byte

.eof:
                mov             rdi, r12 
                mov             rsi, SPACE_CODE
                call            print

                mov             rdi, r13
                mov             rsi, SPACE_CODE
                call            print

                mov             rdi, r15
                mov             rsi, NEW_LINE
                call            print

                mov             eax, SYS_EXIT
                xor             edi, edi; zero exit code
                syscall

; rdi -- number
; rsi -- end char
print:
                lea             r8, [rsp - 1]; save stack pointer
                mov             rax, rdi

                mov             BYTE [r8], sil

                mov             r9d, 10; division base
.next_digit:    
                xor             edx, edx
                div             r9

                add             dl, '0'

                dec             r8
                mov             [r8], dl

                test            rax, rax
                jnz             .next_digit
                
                mov             eax, SYS_WRITE
                mov             edi, STDOUT
                mov             rsi, r8

                ; rdx = rsp - rsi
                mov             rdx, rsp
                sub             rdx, r8

                syscall

                ret

exit_error:
                mov             eax, SYS_WRITE
                mov             edi, STDERR
                mov             rsi, reader_err
                mov             rdx, READER_ERR_SZ
                syscall

                mov             eax, SYS_EXIT
                mov             edi, 1
                syscall
                

section         .bss
buffer:         resb            BUFFER_SZ
BUFFER_SZ:      equ             4096

section         .rodata
reader_err:     db              `read error\n`
READER_ERR_SZ:  equ             $ - reader_err
