; Uso: printf 'A\xc3\xa7...' | ./teste_decodificador_utf8 ; echo $?
; Sai com 0 se tudo certo; senao com o numero do teste que falhou.
section .data
esperados dd 0x41, 0xE7, 0x3A3, 0x770C, 0x1F60E, 0xA, 0x10FFFF
n_dec equ 7
tam_b  db 0x41, 0x7F, 0x80, 0xC3, 0xDF, 0xE0, 0xE7, 0xEF, 0xF0, 0xF4
tam_e  db 1,    1,    1,    2,    2,    3,    3,    3,    4,    4
n_tam equ 10

section .bss
buf resb 1

section .text
global _start

; le_byte_arquivo PROVISORIA (a oficial e' do Dev 2, mesma convencao)
le_byte_arquivo:
    push rbp
    mov rbp, rsp
    mov rax, 0
    mov rdi, [rbp+16]
    mov rsi, [rbp+24]
    mov rdx, 1
    syscall
    pop rbp
    ret

%include "decodificador_utf8.asm"

_start:
    ; --- testes de identifica_tamanho_utf8 (100..109)
    mov r13, 0
.t1:
    movzx rax, byte [tam_b + r13]
    push rax
    call identifica_tamanho_utf8
    add rsp, 8
    movzx rdx, byte [tam_e + r13]
    cmp rax, rdx
    jne .falha_tam
    inc r13
    cmp r13, n_tam
    jl .t1
    ; --- testes de decodifica_utf8 lendo da stdin (1..7)
    mov r13, 0
.t2:
    push buf
    push 0
    call le_byte_arquivo
    add rsp, 16
    movzx rax, byte [buf]
    push buf
    push rax
    push 0
    call decodifica_utf8
    add rsp, 24
    mov edx, [esperados + r13*4]
    cmp eax, edx
    jne .falha_dec
    inc r13
    cmp r13, n_dec
    jl .t2
    mov rdi, 0
    jmp .sair
.falha_tam:
    lea rdi, [r13 + 100]
    jmp .sair
.falha_dec:
    lea rdi, [r13 + 1]
.sair:
    mov rax, 60
    syscall
