
ASM = nasm
ASMFLAGS = -f elf64 -g -F dwarf
LD = ld
TARGET = decodificador_utf8
SRC = Solucao_esqueleto.asm
OBJ = Solucao_esqueleto.o


all: $(TARGET)

$(TARGET): $(OBJ)
	$(LD) -o $(TARGET) $(OBJ)

$(OBJ): $(SRC)
	$(ASM) $(ASMFLAGS) $(SRC) -o $(OBJ)


clean:
	rm -f $(OBJ) $(TARGET) saida_teste*.txt


test: $(TARGET)
	@echo "=== Testando teste1_ascii.txt ==="
	@printf "entradas/teste1_ascii.txt\nsaida_teste1.txt\n" | ./$(TARGET) > /dev/null
	@diff -u saidas_esperadas/teste1_ascii_saida.txt saida_teste1.txt && echo "OK!"

	@echo "=== Testando teste2_multibyte.txt ==="
	@printf "entradas/teste2_multibyte.txt\nsaida_teste2.txt\n" | ./$(TARGET) > /dev/null
	@diff -u saidas_esperadas/teste2_multibyte_saida.txt saida_teste2.txt && echo "OK!"

	@echo "=== Testando teste3_misto.txt ==="
	@printf "entradas/teste3_misto.txt\nsaida_teste3.txt\n" | ./$(TARGET) > /dev/null
	@diff -u saidas_esperadas/teste3_misto_saida.txt saida_teste3.txt && echo "OK!"

.PHONY: all clean test