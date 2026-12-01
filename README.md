# Decodificador UTF-8 em Assembly (x86-64 Linux)
 
Programa em Assembly NASM para Linux de 64 bits que lê um arquivo de texto codificado em UTF-8 e grava, em outro arquivo, o **code point Unicode de cada caractere em hexadecimal**, um por linha.
 
## Exemplo
 
Para um arquivo de entrada contendo `ABç` seguido de uma quebra de linha, a saída é:
 
```
0x41
0x42
0xE7
0xA
```
 
Cada code point é escrito com o prefixo `0x`, dígitos hexadecimais em maiúsculas e sem zeros à esquerda. A quebra de linha (LF) também é processada e gera `0xA`.
 
## Como funciona
 
O UTF-8 usa de 1 a 4 bytes por caractere. O primeiro byte indica o tamanho da sequência:
 
| Primeiro byte | Tamanho | Bits de dados do code point |
|---|---|---|
| `0xxxxxxx` | 1 byte | 7 |
| `110xxxxx` | 2 bytes | 5 + 6 |
| `1110xxxx` | 3 bytes | 4 + 6 + 6 |
| `11110xxx` | 4 bytes | 3 + 6 + 6 + 6 |
 
Os bytes seguintes (`10xxxxxx`) são bytes de continuação. O programa:
 
1. lê os nomes dos arquivos de entrada e de saída;
2. abre a entrada para leitura e cria (ou sobrescreve) a saída;
3. lê um byte, identifica quantos bytes formam o caractere e lê os bytes de continuação;
4. reconstrói o code point combinando os bits de dados;
5. converte o code point para texto hexadecimal e o grava no arquivo de saída;
6. repete até o fim do arquivo e, por fim, fecha os dois arquivos.
## Requisitos
 
- Linux x86-64
- [NASM]
- `make`

No terminal, rode:
 
```bash
sudo apt install nasm binutils make
```
 
## Compilação e execução
 
```bash
make            # monta e liga, gerando o executável decodificador_utf8
./decodificador_utf8
```
 
O programa pede os nomes dos arquivos:
 
```
Digite o nome do arquivo de entrada: testes/teste1_ascii.txt
Digite o nome do arquivo de saida: minha_saida.txt
```
 
Para comparar com a saída esperada:
 
```bash
diff testes/teste1_ascii_saida.txt minha_saida.txt
```
 
Se o `diff` não imprimir nada, os arquivos são iguais.
 
### Alvos do Makefile
 
| Alvo | O que faz |
|---|---|
| `make` / `make all` | monta `tarefa3-Grupo13.asm` com `nasm -f elf64` e liga com `ld`, gerando `decodificador_utf8` |
| `make test` | executa os 7 testes da pasta `testes/`, compara cada saída com `diff` e testa o erro de arquivo inexistente (8 verificações no total; cada uma imprime `OK!`) |
| `make clean` | apaga o objeto, o executável e as saídas geradas pelos testes |
 
### Código de saída
 
| Código | Significado |
|---|---|
| `0` | execução concluída com sucesso |
| `1` | erro ao abrir o arquivo de entrada ou ao criar o arquivo de saída |
 
## Testes
 
A pasta `testes/` contém pares de entrada (`*.txt`) e saída esperada (`*_saida.txt`):
 
| Arquivo | O que testa |
|---|---|
| `teste1_ascii.txt` | letras, espaços, pontuação e quebra de linha |
| `teste2_multibyte.txt` | caracteres de 2, 3 e 4 bytes |
| `teste3_misto.txt` | texto com acentos, pontuação, símbolos e várias linhas |
| `teste4_vazio.txt` | arquivo vazio (saída vazia) |
| `teste5_so_nl.txt` | arquivo contendo apenas quebras de linha (3 LF) |
| `teste6_limites_utf8.txt` | valores-limite de cada tamanho de sequência UTF-8 |
| `teste7_linha_longa.txt` | linha longa |
 
O `make test` também verifica o tratamento de erro ao informar um arquivo de entrada inexistente.
 
## Convenção de chamada
 
Todas as funções obrigatórias seguem o mesmo contrato:
 
- parâmetros passados **pela pilha**, cada um com 8 bytes, empilhados da direita para a esquerda;
- dentro da função, após `push rbp` / `mov rbp, rsp`, o 1º parâmetro está em `[rbp+16]` e o 2º em `[rbp+24]`;
- quem chama remove os parâmetros da pilha (`add rsp, 8 * n` após o `call`);
- retorno em `RAX`;
- os registradores `rbx`, `rbp` e `r12`–`r15` são preservados, conforme a convenção.
## Funções
 
| Função | Descrição |
|---|---|
| `escreve_string(buffer)` | escreve na saída padrão uma string terminada em NUL |
| `le_string(buffer, tam_max)` | lê uma linha da entrada padrão, remove o LF, termina em NUL e devolve a quantidade de caracteres lidos |
| `abre_arquivo(nome_arquivo, modo_abertura)` | abre um arquivo (`0` = leitura; `577` = escrita, criação e truncamento) e devolve o descritor |
| `fecha_arquivo(descritor_arquivo)` | fecha um arquivo aberto |
| `le_byte_arquivo(descritor_arquivo, byte_arq)` | lê 1 byte do arquivo; devolve 1 se leu e 0 no fim do arquivo |
| `grava_string_arquivo(descritor_arquivo, buffer)` | grava uma string terminada em NUL, incluindo o LF e excluindo o NUL |
| `gera_string_hexadecimal(valor, buffer)` | converte um valor para `0x` + dígitos hexadecimais maiúsculos + LF + NUL |
| `identifica_tamanho_utf8(primeiro_byte)` | *(auxiliar)* devolve em `RAX` o tamanho da sequência UTF-8 (1 a 4 bytes) a partir do primeiro byte |
| `decodifica_utf8(descritor_entrada, primeiro_byte, byte_arq)` | *(auxiliar)* lê os bytes de continuação e devolve em `RAX` o code point reconstruído |
 
## Estrutura do repositório
 
```
.
├── tarefa3-Grupo13.asm      # arquivo-fonte completo
├── Makefile                 # montagem, ligação, testes e limpeza
├── Tarefa3.pdf              # enunciado
├── relatorio/
│   ├── relatorio.tex
│   └── relatorio.pdf
└── testes/                  # entradas (*.txt) e saídas esperadas (*_saida.txt)
```
 
O arquivo `tarefa3-Grupo13.asm` está organizado em blocos, um por módulo: fluxo principal, E/S de terminal e arquivos, dados em arquivo e conversão hexadecimal, e decodificador UTF-8. Durante o desenvolvimento, cada módulo foi escrito e testado isoladamente em um arquivo próprio e depois integrado no arquivo final; esses arquivos intermediários podem ser consultados no histórico do Git.
 
 
O relatório completo, com testes, dificuldades e a contribuição de cada integrante, está em [`relatorio/relatorio.pdf`](relatorio/relatorio.pdf).
