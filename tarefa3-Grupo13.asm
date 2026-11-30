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
