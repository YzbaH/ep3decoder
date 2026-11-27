
; Esqueleto NASM x86-64 Linux

global _start

section .data
    msg_entrada db "Digite o nome do arquivo de entrada: ", 0
    msg_saida   db "Digite o nome do arquivo de saída: ", 0

section .bss
    nome_entrada resb 256
    nome_saida   resb 256
    byte_arq     resb 1
    buffer_hex   resb 16
    descr_entrada resq 1
    descr_saida   resq 1
    code_point    resq 1

section .text

_start:

fim_programa:
    ;Syscall exit
    mov rax, 60
    xor rdi, rdi
    syscall


;----------------------------------------------------
; Função:
; le_byte_arquivo(descritor_arquivo, byte_arq)
;
; Lê apenas 1 byte de um arquivo aberto e o armazena em byte_arq
; 
;
; Parâmetros (passados via pilha):
;   [rbp+16] - descritor_arquivo : fd do arquivo aberto
;   [rbp+24] - byte_arq          : endereço onde o byte lido será armazenado
;                                   
;
; Retorno (RAX):
;   1        : um byte foi lido
;   0        : fim do arquivo (EOF)
;   < 0      : erro na leitura
;
;--------------------------------------------------------
le_byte_arquivo:
    push rbp     ;Sobe o valor atual do RBP para o topo da pilha, a fim de podermos recuperá-lo.
    mov rbp, rsp ;RBP recebe o endereço do topo da pilha.

    mov rax, 0 ; Syscall READ
    mov rdi, [rbp + 16] ;Pega o valor do primeiro argumento(descritor de arquivo).
    mov rsi, [rbp + 24] ;Pega o endereço guardado no segundo argumento, onde será armazenado o byte lido.
    mov rdx, 1 ; Número de bytes a serem lidos.
    syscall

    pop rbp ;Recupera o valor original de RBP
    ret
