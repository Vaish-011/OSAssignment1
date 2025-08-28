CC=gcc
CFLAGS=-Wall -O2
TARGET=process_tree

all: $(TARGET)

$(TARGET): process_tree.c
	$(CC) $(CFLAGS) -o $(TARGET) process_tree.c

clean:
	rm -f $(TARGET) process_log.txt

.PHONY: all clean
