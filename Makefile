TARGET = tarefa3-Grupo13

all: $(TARGET)

$(TARGET): $(TARGET).o
	ld $(TARGET).o -o $(TARGET)

$(TARGET).o: $(TARGET).asm
	nasm -f elf64 $(TARGET).asm -o $(TARGET).o

clean:
	rm -f $(TARGET).o $(TARGET)
