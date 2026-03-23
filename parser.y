%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

void yyerror(const char *s);
extern int yylex();

/* --- 1. THE SYMBOL TABLE --- */
struct Symbol {
    char name[100];
    double val;
} symtab[100];
int sym_count = 0;

double get_sym(char* name) {
    for(int i=0; i<sym_count; i++) {
        if(strcmp(symtab[i].name, name) == 0) return symtab[i].val;
    }
    return 0.0;
}

void set_sym(char* name, double val) {
    for(int i=0; i<sym_count; i++) {
        if(strcmp(symtab[i].name, name) == 0) { 
            symtab[i].val = val; 
            return; 
        }
    }
    strcpy(symtab[sym_count].name, name);
    symtab[sym_count].val = val;
    sym_count++;
}

/* --- 2. AST NODE STRUCTURE --- */
typedef enum {
    N_PROG, N_ASSIGN, N_IF, N_WHILE, N_PRINT,
    N_ADD, N_SUB, N_MUL, N_DIV,
    N_LT, N_GT, N_EQ, N_LE, N_GE, N_NEQ,
    N_ID, N_NUM
} NodeType;

typedef struct ASTNode {
    NodeType type;
    struct ASTNode *left;
    struct ASTNode *right;
    struct ASTNode *cond;
    struct ASTNode *true_branch;
    struct ASTNode *false_branch;
    double val;
    char* strval;
} ASTNode;

ASTNode* root;

/* FIX: Changed malloc to calloc to guarantee zeroed-out memory safety */
ASTNode* makeNode(NodeType type, ASTNode* left, ASTNode* right) {
    ASTNode* node = (ASTNode*)calloc(1, sizeof(ASTNode)); 
    node->type = type; node->left = left; node->right = right;
    return node;
}

ASTNode* makeControlNode(NodeType type, ASTNode* cond, ASTNode* true_b, ASTNode* false_b) {
    ASTNode* node = (ASTNode*)calloc(1, sizeof(ASTNode));
    node->type = type; node->cond = cond; 
    node->true_branch = true_b; node->false_branch = false_b;
    return node;
}

ASTNode* makeLeaf(NodeType type, double val, char* strval) {
    ASTNode* node = (ASTNode*)calloc(1, sizeof(ASTNode));
    node->type = type; node->val = val; node->strval = strval;
    return node;
}

/* --- 3. THE EXECUTION ENGINE --- */
double execute_tree(ASTNode* node) {
    if (!node) return 0.0;

    switch(node->type) {
        case N_PROG: execute_tree(node->left); execute_tree(node->right); return 0.0;
        
        case N_NUM: return node->val;
        case N_ID: return get_sym(node->strval);
        case N_ADD: return execute_tree(node->left) + execute_tree(node->right);
        case N_SUB: return execute_tree(node->left) - execute_tree(node->right);
        case N_MUL: return execute_tree(node->left) * execute_tree(node->right);
        case N_DIV: return execute_tree(node->left) / execute_tree(node->right);
        
        /* FIX: Explicitly cast Relational results to 1.0 or 0.0 to prevent C cast errors */
        case N_LT:  return (execute_tree(node->left) < execute_tree(node->right)) ? 1.0 : 0.0;
        case N_GT:  return (execute_tree(node->left) > execute_tree(node->right)) ? 1.0 : 0.0;
        case N_EQ:  return (execute_tree(node->left) == execute_tree(node->right)) ? 1.0 : 0.0;
        case N_NEQ: return (execute_tree(node->left) != execute_tree(node->right)) ? 1.0 : 0.0;
        case N_LE:  return (execute_tree(node->left) <= execute_tree(node->right)) ? 1.0 : 0.0;
        case N_GE:  return (execute_tree(node->left) >= execute_tree(node->right)) ? 1.0 : 0.0;
        
        case N_ASSIGN: 
            set_sym(node->left->strval, execute_tree(node->right)); 
            return 0.0;
            
        case N_PRINT:
            printf(">> %s = %.2f\n", node->left->strval, get_sym(node->left->strval));
            return 0.0;

        /* FIX: Explicit != 0.0 check ensures C properly triggers the block */
        case N_IF:
            if (execute_tree(node->cond) != 0.0) { execute_tree(node->true_branch); } 
            else if (node->false_branch)         { execute_tree(node->false_branch); }
            return 0.0;
            
        case N_WHILE:
            while (execute_tree(node->cond) != 0.0) { execute_tree(node->true_branch); }
            return 0.0;
    }
    return 0.0;
}
%}

%union {
    double val;
    char* str;
    struct ASTNode* node;
}

%token <str> ID STRING_LIT
%token <val> INT_LIT FLOAT_LIT
%token INT_TYPE FLOAT_TYPE STRING_TYPE IF ELSE WHILE PRINT
%token EQ NEQ LE GE LT GT ADD SUB MUL DIV ASSIGN

%type <node> program statements statement expr rel_expr

%nonassoc LOWER_THAN_ELSE
%nonassoc ELSE
%left ADD SUB
%left MUL DIV

%%

program:
    statements { root = $1; }
    ;

statements:
    statement statements { $$ = makeNode(N_PROG, $1, $2); }
    | /* empty */ { $$ = NULL; }
    ;

statement:
    INT_TYPE ID ASSIGN expr ';' { $$ = makeNode(N_ASSIGN, makeLeaf(N_ID, 0, $2), $4); }
    | FLOAT_TYPE ID ASSIGN expr ';' { $$ = makeNode(N_ASSIGN, makeLeaf(N_ID, 0, $2), $4); }
    | ID ASSIGN expr ';' { $$ = makeNode(N_ASSIGN, makeLeaf(N_ID, 0, $1), $3); }
    | PRINT ID ';' { $$ = makeNode(N_PRINT, makeLeaf(N_ID, 0, $2), NULL); }
    | IF '(' rel_expr ')' '{' statements '}' %prec LOWER_THAN_ELSE { 
        $$ = makeControlNode(N_IF, $3, $6, NULL); 
    }
    | IF '(' rel_expr ')' '{' statements '}' ELSE '{' statements '}' { 
        $$ = makeControlNode(N_IF, $3, $6, $10); 
    }
    | WHILE '(' rel_expr ')' '{' statements '}' { 
        $$ = makeControlNode(N_WHILE, $3, $6, NULL); 
    }
    ;

expr:
    expr ADD expr   { $$ = makeNode(N_ADD, $1, $3); }
    | expr SUB expr { $$ = makeNode(N_SUB, $1, $3); }
    | expr MUL expr { $$ = makeNode(N_MUL, $1, $3); }
    | expr DIV expr { $$ = makeNode(N_DIV, $1, $3); }
    | ID            { $$ = makeLeaf(N_ID, 0, $1); }
    | INT_LIT       { $$ = makeLeaf(N_NUM, $1, NULL); }
    | FLOAT_LIT     { $$ = makeLeaf(N_NUM, $1, NULL); }
    | '(' expr ')'  { $$ = $2; }
    ;

rel_expr:
    expr EQ expr    { $$ = makeNode(N_EQ, $1, $3); }
    | expr NEQ expr { $$ = makeNode(N_NEQ, $1, $3); }
    | expr LT expr  { $$ = makeNode(N_LT, $1, $3); }
    | expr GT expr  { $$ = makeNode(N_GT, $1, $3); }
    | expr LE expr  { $$ = makeNode(N_LE, $1, $3); }
    | expr GE expr  { $$ = makeNode(N_GE, $1, $3); }
    ;

%%

void yyerror(const char *s) { fprintf(stderr, "Syntax Error: %s\n", s); }

int main() {
    printf("--- தமிழ் கம்பைலர் (Tamil Compiler) ---\n");
    yyparse();
    printf("[பகுப்பாய்வு முடிந்தது] நிரல் இயங்குகிறது... (Executing...)\n\n");
    execute_tree(root);
    printf("\n[வெற்றி] நிரல் முடிந்தது! (Finished!)\n");
    return 0;
}