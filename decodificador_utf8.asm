section .text

; int identifica_tamanho_utf8(int primeiro_byte)
; Retorna em RAX: 1, 2, 3 ou 4 (quantidade de bytes da sequencia).
; Byte invalido como inicio (10xxxxxx) -> retorna 1 (entrada e' valida
; por enunciado, isto so evita travar).

identifica_tamanho_utf8:
    push rbp
    mov rbp, rsp
    mov rax, [rbp+16]        ; rax = primeiro_byte
    and rax, 0xFF            ; garante so os 8 bits de baixo

    mov rcx, rax
    and rcx, 0x80            ; bit 7
    cmp rcx, 0
    je .um                   ; 0xxxxxxx

    mov rcx, rax
    and rcx, 0xE0
    cmp rcx, 0xC0
    je .dois                 ; 110xxxxx

    mov rcx, rax
    and rcx, 0xF0
    cmp rcx, 0xE0
    je .tres                 ; 1110xxxx

    mov rcx, rax
    and rcx, 0xF8
    cmp rcx, 0xF0
    je .quatro               ; 11110xxx

.um:                         ; tambem cai aqui em byte invalido
    mov rax, 1
    jmp .fim
.dois:
    mov rax, 2
    jmp .fim
.tres:
    mov rax, 3
    jmp .fim
.quatro:
    mov rax, 4
.fim:
    pop rbp
    ret

; int decodifica_utf8(int descritor_entrada, int primeiro_byte, char* byte_arq)
; Reconstroi o code point. Le os bytes de continuacao com le_byte_arquivo.
; Retorna o code point em RAX.

decodifica_utf8:
    push rbp
    mov rbp, rsp
    push rbx                 ; rbx = acumulador (code point)
    push r12                 ; r12 = continuacoes que faltam ler

    push qword [rbp+24]      ; arg: primeiro_byte
    call identifica_tamanho_utf8
    add rsp, 8
    mov r12, rax             ; r12 = tamanho total (1..4)

    mov rbx, [rbp+24]
    and rbx, 0xFF            ; rbx = primeiro byte
    cmp r12, 1
    je .pronto               ; ASCII: code point = o proprio byte

    ; mascara do primeiro byte = 0x7F >> tamanho  (2->0x1F, 3->0x0F, 4->0x07)
    mov rcx, r12
    mov rax, 0x7F
    shr rax, cl
    and rbx, rax

    dec r12                  ; agora = numero de bytes de continuacao
.laco:
    cmp r12, 0
    je .pronto
    push qword [rbp+32]      ; arg2: byte_arq
    push qword [rbp+16]      ; arg1: descritor_entrada
    call le_byte_arquivo
    add rsp, 16
    cmp rax, 1
    jne .pronto              ; EOF inesperado: para (nao trava)
    mov rax, [rbp+32]
    movzx rax, byte [rax]    ; rax = byte lido
    and rax, 0x3F            ; so os 6 bits uteis
    shl rbx, 6               ; abre espaco
    or  rbx, rax             ; encaixa os 6 bits
    dec r12
    jmp .laco

.pronto:
    mov rax, rbx
    pop r12
    pop rbx
    pop rbp
    ret
