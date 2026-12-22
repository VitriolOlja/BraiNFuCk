# Brainfuck Interpreter in C

A Brainfuck interpreter written in C, using [BNFC](https://bnfc.digitalgrammars.com/) to generate the parser.

This project started as an exploration in understanding how BNFC's C backend works, how generated abstract syntax trees are structured in C, and how to use them to implement an interpreter.
It was a small daily side project, after completion of the labs in the Programming Language Technology course where we wrote a Typechecker, Interpreter and Code Generator for C--,
and a Interpreter for a small haskell-like functional language. However the course recommended implementing the backend in Java or Haskell,
but I wanted to test and look into the C backend.

## Dependencies

The project uses:

- **C** — implementation of the interpreter.
- **BNFC** — generates the parser frontend and abstract syntax tree.
- **Flex** — generates the lexer.
- **Bison** — generates the parser.
- **GCC** — compiles the C source files.
- **Make** — builds the project.
- **Bash** — runs the test suite.

## Building

Generate the parser and supporting files:

```bash
bnfc -m -c Brainfuck.cf
```

(Note this will override the MakeFile, 
which specifies how how the Interpreter should be built, 
so restore the MakeFile after building, either with git
or with the generated backup `.bak` file.) 

Build the interpreter:

```bash
make Interpreter
```

## Running

Run a Brainfuck program:

```bash
./Interpreter program.bf
```

Provide input to the interpreted program through stdin:

```bash
./Interpreter program.bf < program.in
```

## Running tests

Run the test suite:

```bash
./testsuite/run.sh
```

The tests use `.bf` files for programs, optional `.in` files for program input, and `.out` files for expected output.


## Implementation process description: (a little messy right now) 
Using the general guide for brainfuck, 
to guide my implementation.


[brainfuck.net](https://brainfuck.net/learn)

First attempt at parsing. 
Justification, a program is a series of instructions, 
and the instructions are not separated by anything, and 
they can be any of the following:

```
PDef. Program ::= [Instruction];

separator Instruction "";


IInc. Instruction ::= "+";
IDec. Instruction ::= "-";
IMovR. Instruction ::= ">";
IMovL. Instruction ::= "<";
IOut. Instruction ::= ".";
ILoop. Instruction ::= "[" [Instruction] "]";
```

to build we run 

```bash
bnfc -m -c Brainfuck.cf
```

Step by step roughly what happens is: 

1. BNFC reads our .cf grammar
2. BNFC generates a `.y` Bison grammar. 
    if we are using Bison for parsing. 
    This describes how to combine the tokens into structures.
3. BNFC generates a Flex Lexer specification `.l`.
     this describes how to recognise tokens in the input. 
4. Bison generates the parser implementation `Parser.c`
5. Flex generates the lexer implementation `Lexer.c`
6. BNFC generates the AST implementation `Absyn.h`, `Absyn.c` .. etc. 




# Creating an Interpreter for brainfuck

We need to create a file for an Interpreter.
Interpreter.c

The names of the the different Rules, and 
abstractions are located in `Absyn.h`. 

We can see that it created the Program, 
as a struct, with two fields.
First an enum, named kind with only one possible type. 
Because a program has only one definition. 

Then it has a union, of the list of instructions.

```c
struct Program_
{
  enum { is_PDef } kind;
  union
  {
    struct { ListInstruction listinstruction_; } pDef_;
  } u;
};
```

This is abstraction without a purpose, but it makes sense
when we look at the instruction struct. 

```c
struct Instruction_
{
  enum { is_IInc, is_IDec, is_IMovR, is_IMovL, is_IOut, is_ILoop } kind;
  union
  {
    struct { ListInstruction listinstruction_; } iLoop_;
  } u;
};
```

An instruction can be any of the types in the enum. 
And inside the union we have a list instruction, 
to hold information for the ILoop instruction.

for example if we remove the ILoop instruction. 
The union inside the `Instruction_` struct will be empty

```c
struct Instruction_
{
  enum { is_IInc, is_IDec, is_IMovR, is_IMovL, is_IOut } kind;
  union
  {
  } u;
};
```

Now for the list of instructions, they seem to be implemented
very 'haskelly', as linked lists. 

```c
struct ListInstruction_
{
  Instruction instruction_;
  ListInstruction listinstruction_;
};

ListInstruction make_ListInstruction(Instruction p1, ListInstruction p2);
```

Essentially lists are created recurively
by taking a list of instructions and adding an element
in front. 

## 

We are a given a file that runs the parser.

It is just constructed from linking the test object file
`Test.o`

So what does `Test.c` do? 

It Takes a file pointer, given as a argument 
to the program, and then it ultimately creates a parse tree
inside the Program struct. 
and ultimately frees the program. 

So we are going to copy the contents of Test.c and use it for 
our interpreter.


We can comment out the printing of the syntax tree
and here is where we will implement our functions.
for interpreting the tree. 




```c
 if (parse_tree)
  {
    //printf("\nParse Successful!\n");
    //if (!quiet) {
    //  printf("\n[Abstract Syntax]\n");
    //  printf("%s\n\n", showProgram(parse_tree));
    //  printf("[Linearized Tree]\n");
    //  printf("%s\n\n", printProgram(parse_tree));
    //}
    
    //here we run it.
    interpret_Program(parse_tree);


    free_Program(parse_tree);
    return 0;
  }
```

The functions already implemented, like `free_Program`, 
takes an argument of type `Program`. This typedeffed 
as a `Program_ *`, a pointer to the struct listed above.


## Implementing the interpret Program function. 

We know inside the function that is a list of instructions, 
because it is the only thing that a program can be. 

So our skeleton now looks something like this: 

```c
void interPret_Instruction(Instruction i) {
  switch(i->kind) {
    case is_IInc:
      return;
    case is_IDec:
      return;
    case is_iMovR:
      return;
    case isIMovL:
      return;
    case isIOut:
      return;
    case isILoop:
      return;
    default:
      return;
  }
}

void interPret_Instructions(ListInstruction l) {
  Instruction top = l->instruction_;
  ListInstruction rest = l->listinstruction_;
  
}

void interpret_Program(Program parse_tree) {
 ListInstruction l = parse_tree->u;

 interPret_Instructions(l);
}

```


But there are some things we need to figure out next. 

* What is the base case for the Instructions recursive call. 

If I would guess, we should not recursively call `interPret_Instruction`
if rest is null. 

So basically: 

```c
void interPret_Instructions(ListInstruction l) {
  if (!l) {
    return;
  }
  Instruction top = l->instruction_;
  ListInstruction rest = l->listinstruction_;
    
  interPret_Instructions(rest);
}

```


## Design choices of the INterpreter State. 

Brainfuck is very simple, it uses a long infinite tape 
as a state. The program is interested in the manipulated
states, we can not simply allocate an infinite tape
of memory and let the program run over it. 
we could check how far the program runs left and right
allocate memory equal to the total spanned area, 
but it would likely waste a lot of memory.
Do we care about this? 

what is the semantics of a program like 

```
>>...(lots of '>')...>>+.
``` 

Should it care about the memory that we just looped by?
or should the backend simply discard it?

If we discard, we can create a hashmap instead
that maps the address to the value. 
Whenever we run a instruction that manipulates the state, 
we update the hashmap.

So we have the state as a pointer to where we are on the tape,
and a pointer to the a Hashmap. 

Our Hashmap, as usual has a list of nodes, a size and a capacity.
and the nodes are the keys (so that we can handle collisions),
and the values themselves.

```c
typedef struct HashNode {
  int64_t key;
  int64_t value;
} HashNode;

typedef struct HashMap {
  HashNode *l;
  uint64_t size;
  uint64_t capacity; 
} HashMap;


typedef struct State {
  int64_t curr;
  HashMap *h;
} State;
```

How large should the HashMap capacity be? 
What is a good hashfunction? 




# Compiling it for a test run: 

Compiling the Test was done using the MakeFile.
So we have to make changes to it, to also compile the Interpreter.

Change the line that takes the targets: 

```make
all : TestBrainFuck Interpreter
```

Then we add a linking rule for the Interpreter: 

```
Interpreter : ${OBJS} Interpreter.o
	@echo "Linking Interpreter..."
	${CC} ${OBJS} Interpreter.o -o Interpreter
```

and also a compilation rule for it: 

```
Interpreter.o : Interpreter.c Parser.h Absyn.h
	${CC} ${CCFLAGS} -c Interpreter.c
```

Notice that I have pretty much just copied the implementation
of the make instructions for the Test. 

# Creating the test harness. 

Allowing the program to also be part from stdin is problematic. 
Right now we can do 

```bash
./Interpreter < testsuite/good/good01.bf
```

However we would like to do

```bash
./Interpreter testsuite/good/good01.bf < testsuite/good/good01.in
```

This will make it easier to script the testing.


Essentially this should only amount to simplifying some code
in the main function. 

```c
if (filename) {
    input = fopen(filename, "r");
    if (!input) {
      usage();
      exit(1);
    }
  }
```

