SYS_READ:       equ             0
SYS_WRITE:      equ             1
SYS_EXIT:       equ             60

STDIN:          equ             0
STDOUT:         equ             1
STDERR:         equ             2

section         .text
                global          _start
_start:
                xor             r8, r8; mode
                xor             r9, r9; counter

                ; init read syscall
                xor             edi, edi; STDIN
                mov             rsi, buffer
                mov             rdx, BUFFER_SZ
.read_loop:
                xor             eax, eax; SYS_READ
                syscall

                test            eax, eax
                jz              .eof
                js              exit_error

.next_byte:
                dec             rax
                js              .read_loop

                call            comparator
                jmp             .next_byte

.eof:
                call            print

                mov             eax, SYS_EXIT
                xor             edi, edi; zero exit code
                syscall

print:
                lea             rsi, [rsp - 1]; save stack pointer
                mov             rax, r9

                mov             BYTE [rsi], `\n`


                mov             r10d, 10; division base
.next_digit:    
                xor             edx, edx
                div             r10

                add             dl, '0'

                dec             rsi
                mov             [rsi], dl

                test            rax, rax
                jnz             .next_digit
                
                mov             eax, SYS_WRITE
                mov             edi, STDOUT
                ;mov             rsi, rsi

                ; rdx = rsp - rsi
                mov             rdx, rsp
                sub             rdx, rsi

                syscall

                ret

exit_error:
                mov             eax, SYS_WRITE
                mov             edi, STDERR
                mov             rsi, reader_error
                mov             rdx, READER_ERORR_SZ
                syscall

                mov             eax, SYS_EXIT
                mov             edi, 1
                syscall

comparator:
                cmp             r8, 0; lines mode
                je              .lines
.lines:
                cmp             BYTE [buffer + rax], `\n`
                jz              .inc
                jmp             .break
.words:
                cmp             BYTE [buffer + rax], 0x20
                jz              .inc

                cmp             BYTE [buffer + rax], 0x1E; after last space char
                jns             .break

                cmp             BYTE [buffer + rax], 0x09; first space char
                js              .break
                // fall throught
.inc:
                inc             r9
.break:
                ret

section         .bss
buffer:         resb            BUFFER_SZ
BUFFER_SZ:      equ             4096

section         .rodata
reader_error:     db              `read error\n`
READER_ERORR_SZ:  equ             $ - reader_error
