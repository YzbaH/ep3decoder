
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
  
; ------------------------------------------------------------
; gera_string_hexadecimal(valor, buffer)
;
; Converte um valor inteiro para texto hexadecimal e o escreve
; no buffer, no formato "0x" + dígitos + LF + NUL.
; Os dígitos são maiúsculos (A–F) e não há zeros à esquerda,
; o valor 0 gera 0x0.
;
; Cada dígito hexadecimal corresponde a 4 bits do valor: os
; dígitos são extraídos com shr + and, do mais significativo
; para o menos significativo
;
; Parâmetros:
;   [rbp+16] -> valor  : número a ser convertido
;   [rbp+24] -> buffer : endereço onde a string será escrita
;
; ------------------------------------------------------------
gera_string_hexadecimal:
    push rbp ; Empilha o valor atual de RBP para não ser perdido
    mov rbp, rsp ; Recebe o endereço do topo da pilha
    
    mov r8, [rbp + 16] ; Armazena o valor do primeiro argumento
    mov r9, [rbp + 24] ; Armzena o valor do segundo argumento

    mov byte [r9], '0' ; Insere o 0 na primeira posição do buffer
    inc r9  ; Incrementa R9 para atualizar o ponteiro de onde se deve guardar o próximo caractere
    mov byte [r9], 'x' ; Insere o caractere x na segunda posição do buffer.
    inc r9

    cmp r8, 0 ; Se o valor informado for zero, pula direto para o .zero para inserir o 0 em caractere após o x
    jz .zero

    
    ;Loop para pular todos os zeros a esquerda do número
    mov rcx, 64 ; Começa em 64 pois o primeiro sub leva para 60
    .loopzeros: 
    sub rcx, 4 ; Passa para o próximo dígito
    mov rax, r8 ; RAX atua como cópia do valor original para este não ser modificado durante a execução
    shr rax, cl ; Leva o dígito atual para os 4 bits menos significativos
    and rax, 0xF ; Isola os 4 bits menos significativos
    cmp rax, 0   ; Se eles forem zero, volta para o começo do loop
    jnz .naozero ; Primeiro dígito não nulo
    jmp .loopzeros
    
    .naozero:
    add rcx, 4 ; Desfaz o último sub para que não seja perdido o primeiro dígito não nulo durante a execução abaixo

    ; Loop para gravar todos os dígitos a partir do primeiro dígito não nulo
    .loopnaozero:
    sub rcx, 4 ; Deslocamento do dígito atual
    mov rax, r8 ; Copia o valor original
    shr rax, cl ; Leva o dígito atual para os 4 bits menos significativos
    and rax, 0xF ; Isola os 4 bits menos significativos

    cmp rax, 10 ; O número é maior ou igual a 10?
    jge .maior10 ; Se sim, vai para maior10
    add rax, '0'; Caso contrário, caractere ASCII '0'–'9'

    .grava_buffer:
    mov [r9], al ; Grava o caractere no buffer
    inc r9       ;Avança o ponteiro de onde será gravado o próximo caractere
    
    cmp rcx, 0   ;Verifica terminou de gravar o último dígito
    je .fim      ; Caso sim, vai para o fim
    jmp .loopnaozero ; Caso não, processa o próximo dígito

    .maior10:
    add rax, 'A' - 10 ;Converte para caractere ASCII
    jmp .grava_buffer ;Volta para o loop e grava o dígito

 .zero:
   mov byte[r9], '0' ; único dígito do valor zero para ficar na forma 0x0
   inc r9            ;Avança o ponteiro para guardar o próximo caractere

 .fim:
   mov byte [r9], 10 ;Insere a quebra de linha
   inc r9 ;Incrementa para atualizar o ponteiro
   mov byte [r9], 0 ;Insere NULL na posição final do buffer
   pop rbp ;Restaura o valor de RBP
   ret

