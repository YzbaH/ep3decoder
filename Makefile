ASM = nasm
ASMFLAGS = -f elf64 -g -F dwarf
LD = ld
TARGET = decodificador_utf8
SRC = tarefa3-Grupo13.asm
OBJ = tarefa3-Grupo13.o


all: $(TARGET)

$(TARGET): $(OBJ)
	$(LD) -o $(TARGET) $(OBJ)

$(OBJ): $(SRC)
	$(ASM) $(ASMFLAGS) $(SRC) -o $(OBJ)


clean:
	rm -f $(OBJ) $(TARGET) saida_teste*.txt


test: $(TARGET)
	@echo "=== [1/8] Testando teste1_ascii.txt ==="
	@printf "testes/teste1_ascii.txt\nsaida_teste1.txt\n" | ./$(TARGET) > /dev/null
	@diff -u testes/teste1_ascii_saida.txt saida_teste1.txt && echo "OK!"

	@echo "=== [2/8] Testando teste2_multibyte.txt ==="
	@printf "testes/teste2_multibyte.txt\nsaida_teste2.txt\n" | ./$(TARGET) > /dev/null
	@diff -u testes/teste2_multibyte_saida.txt saida_teste2.txt && echo "OK!"

	@echo "=== [3/8] Testando teste3_misto.txt ==="
	@printf "testes/teste3_misto.txt\nsaida_teste3.txt\n" | ./$(TARGET) > /dev/null
	@diff -u testes/teste3_misto_saida.txt saida_teste3.txt && echo "OK!"

	@echo "=== [4/8] Testando teste4_vazio.txt ==="
	@printf "testes/teste4_vazio.txt\nsaida_teste4.txt\n" | ./$(TARGET) > /dev/null
	@diff -u testes/teste4_vazio_saida.txt saida_teste4.txt && echo "OK!"

	@echo "=== [5/8] Testando teste5_so_nl.txt ==="
	@printf "testes/teste5_so_nl.txt\nsaida_teste5.txt\n" | ./$(TARGET) > /dev/null
	@diff -u testes/teste5_so_nl_saida.txt saida_teste5.txt && echo "OK!"

	@echo "=== [6/8] Testando teste6_limites_utf8.txt ==="
	@printf "testes/teste6_limites_utf8.txt\nsaida_teste6.txt\n" | ./$(TARGET) > /dev/null
	@diff -u testes/teste6_limites_utf8_saida.txt saida_teste6.txt && echo "OK!"

	@echo "=== [7/8] Testando teste7_linha_longa.txt ==="
	@printf "testes/teste7_linha_longa.txt\nsaida_teste7.txt\n" | ./$(TARGET) > /dev/null
	@diff -u testes/teste7_linha_longa_saida.txt saida_teste7.txt && echo "OK!"

	@echo "=== [8/8] Testando tratamento de erro (arquivo inexistente) ==="
	@printf "testes/nao_existe.txt\nsaida_teste8.txt\n" | ./$(TARGET) > /dev/null ; test $$? -eq 1 && echo "OK!"

.PHONY: all clean test