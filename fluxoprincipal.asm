extern escreve_string
extern le_string
extern abre_arquivo
extern fecha_arquivo
extern le_byte_arquivo
extern decodifica_utf8
extern gera_string_hexadecimal
extern grava_string_arquivo

section .data
    prompt_ent      db "Digite o nome do arquivo de entrada: ", 0
    prompt_sai      db "Digite o nome do arquivo de saida: ", 0
    msg_erro_ent    db "Erro ao abrir o arquivo de entrada.", 10, 0
    msg_erro_sai    db "Erro ao abrir/criar o arquivo de saida.", 10, 0

section .bss
    nome_entrada    resb 256
    nome_saida      resb 256
    fd_entrada      resq 1
    fd_saida        resq 1
    byte_arq        resb 1
    buffer_hex      resb 16     

section .text
    global _start

_start:

    push prompt_ent
    call escreve_string
    add rsp, 8

    push 256
    push nome_entrada
    call le_string
    add rsp, 16

    ;solicitar e ler nome do arquivo de saída
    push prompt_sai
    call escreve_string
    add rsp, 8

    push 256
    push nome_saida
    call le_string
    add rsp, 16

    ;abrir arquivo de entrada 
    push 0
    push nome_entrada
    call abre_arquivo
    add rsp, 16
    cmp rax, 0
    jl .erro_abertura_entrada
    mov [fd_entrada], rax

    ;abrir/criar arquivo de saída 
    push 577
    push nome_saida
    call abre_arquivo
    add rsp, 16
    cmp rax, 0
    jl .erro_abertura_saida
    mov [fd_saida], rax

.loop_processamento:
    ;ler próximo byte do arquivo de entrada
    push byte_arq
    push qword [fd_entrada]
    call le_byte_arquivo
    add rsp, 16

    cmp rax, 0                  
    je .fim_processamento
    jl .fim_processamento       
    ; decodificar o caractere UTF-8 completo
    xor rax, rax
    mov al, [byte_arq]          

    push byte_arq
    push rax
    push qword [fd_entrada]
    call decodifica_utf8
    add rsp, 24                 
    

    ;converter code point para string hexadecimal
    push buffer_hex
    push rax
    call gera_string_hexadecimal
    add rsp, 16

    ;gravar string hexadecimal no arquivo de saída
    push buffer_hex
    push qword [fd_saida]
    call grava_string_arquivo
    add rsp, 16

    jmp .loop_processamento

.fim_processamento:
    ;fechar ambos os arquivos
    push qword [fd_entrada]
    call fecha_arquivo
    add rsp, 8

    push qword [fd_saida]
    call fecha_arquivo
    add rsp, 8

   
    mov rax, 60
    xor rdi, rdi
    syscall



.erro_abertura_entrada:
    push msg_erro_ent
    call escreve_string
    add rsp, 8
    jmp .encerrar_erro

.erro_abertura_saida:
    ; Fecha o arquivo de entrada que já havia sido aberto
    push qword [fd_entrada]
    call fecha_arquivo
    add rsp, 8

    push msg_erro_sai
    call escreve_string
    add rsp, 8

.encerrar_erro:
    mov rax, 60
    mov rdi, 1                  
    syscall

