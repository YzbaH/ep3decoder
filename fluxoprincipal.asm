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
    mov rax, 60
    xor rdi, rdi
    syscall