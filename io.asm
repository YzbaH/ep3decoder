section .text
global escreve_string, le_string, abre_arquivo, fecha_arquivo

; escreve string terminada em nul na stdout (char* buffer)
escreve_string:
    push rbp
    mov rbp, rsp
    mov rsi, [rbp + 16]
    xor rdx, rdx
.calc_len:
    cmp byte [rsi + rdx], 0
    je .escrever
    inc rdx
    jmp .calc_len
.escrever:
    test rdx, rdx
    jz .fim
    mov rax, 1
    mov rdi, 1
    syscall
.fim:
    pop rbp
    ret

; le linha da stdin ate enter ou tam_max e retorna tamanho em rax (char* buffer, int tam_max)
le_string:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    mov rbx, [rbp + 16]
    mov r12, [rbp + 24]
    xor r13, r13
    cmp r12, 1
    jl .erro_tam
    je .termina_nul
    dec r12
.loop_leitura:
    cmp r13, r12
    jge .termina_nul
    mov rax, 0
    mov rdi, 0
    lea rsi, [rbx + r13]
    mov rdx, 1
    syscall
    cmp rax, 0
    jle .termina_nul
    mov al, byte [rbx + r13]
    cmp al, 10
    je .termina_nul
    inc r13
    jmp .loop_leitura
.termina_nul:
    mov byte [rbx + r13], 0
    mov rax, r13
    jmp .sair
.erro_tam:
    xor rax, rax
.sair:
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

; abre arquivo com sys_open e retorna descritor em rax (char* nome_arquivo, int modo_abertura)
abre_arquivo:
    push rbp
    mov rbp, rsp
    mov rax, 2
    mov rdi, [rbp + 16]
    mov rsi, [rbp + 24]
    mov rdx, 438
    syscall
    pop rbp
    ret
; fecha arquivo aberto com sys_close (int descritor_arquivo)
fecha_arquivo:
    push rbp
    mov rbp, rsp
    mov rax, 3
    mov rdi, [rbp + 16]
    syscall
    pop rbp
    ret
