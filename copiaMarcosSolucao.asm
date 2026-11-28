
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

;----------------------------------------------------
; grava_string_arquivo(descritor_arquivo, buffer)
;
; A função percorre a string até encontrar NUL para descobrir o tamanho, depois grava ela no arquivo informado,
; o LF é gravado e o NUL não.
; 
;
; Parâmetros (passados via pilha):
;   [rbp+16] - descritor_arquivo : fd do arquivo aberto onde a string será guardada
;   [rbp+24] - buffer            : endereço do início da string a ser gravada.
;                                   
; Retorno(RAX):
; >= 0: A quantidade de bytes gravados no arquivo
; < 0 : erro na escrita
;--------------------------------------------------------
grava_string_arquivo:
    push rbp ;Coloca o valor atual do RBP no topo da pilha
    mov rbp, rsp ;RBP recebe o endereço do topo da pilha

    mov rcx, 0 ;RCX atuará como contador
    push rbx   ;Coloca o valor atual do RBX no topo da pilha para não alterarmos ele
    mov rbx, [rbp + 24] ; RBX recebe o endereço do buffer
  .loop:    ;Loop para percorrer o buffer e contar o tamanho da string, acaba quando acha o NUL
    mov al, [rbx + rcx] ;AL recebe o byte do endereço deslocado pelo RCX do buffer
    cmp al, 0 ;Verifica se o byte lido é NULL
    jz .fim   ;Encerra o loop caso seja
    inc rcx   ;Incrementa o contador
    jmp .loop
    
  .fim:
    ;Syscall WRITE para escrever a string do buffer no arquivo
    mov rax, 1
    mov rdi, [rbp + 16] ;fd do arquivo aberto
    mov rsi, rbx ;endereço do buffer
    mov rdx, rcx ;Tamanho da string a ser escrita
    syscall

    pop rbx ;Restaura o valor original do RBX
    pop rbp ;Restaura o valor original do RBP
    ret
  
    
