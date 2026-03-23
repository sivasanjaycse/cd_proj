all: compiler

compiler: lex.yy.c y.tab.c
	gcc lex.yy.c y.tab.c -o tamil_compiler

lex.yy.c: lexer.l
	flex lexer.l

y.tab.c: parser.y
	yacc -d parser.y

clean:
	rm -f lex.yy.c y.tab.c y.tab.h tamil_compiler
