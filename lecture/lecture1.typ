#set page(
  paper: "a4",
  margin: 1.75in,
)

#set text(
  font: "New Computer Modern",
  size: 10pt,
)

#set par(
  leading: 0.55em,
  spacing: 2.55em,
  first-line-indent: 1.8em,
  justify: true,
)

#show heading: set text(font: "New Computer Modern")
#show heading: set block(above: 1.4em, below: 1em)
#show heading.where(level: 1): set text(size: 14pt, weight: "regular")
#show heading.where(level: 2): set text(size: 12pt)
#show heading.where(level: 3): set text(size: 11pt)

#set math.equation(numbering: "(1)")

= Lecture 1: Introduction
== Roadmap
- Overview
- Frontend
- Backend
- 

== Books
- Dragon Book
- Parsing techniques

Compiler construction is a microcosm of computer science.
- artificial intelligence: greedy algorithms, learning algorithms
- algorithms: graph algorithms, union-find, dynamic programming
- theory: DFAs for scanning, parser generators, lattice theory for analysis
- systems: 

What jqualities are important in a compiler?
- Correct code
- Output runs fast
- Compiler runs fast
- Compile time proportional to program size
- Support for separate compilation
- Good diagnostics for syntax error
- Works well with the debugger
- Good diagnostics for flow anomalies
- Cross language calls
- Consistent, predictable optimization

== Frontend

```
source code -> scanner -> tokens -> parser -> IR
                     \_   errors   _/
```                    
- recognize legal code
- reports errors
- produce IR
- preliminary storage map
- shape code for the back end
_Much of front end construction can be automated_

`x = x + y` $-->$ `<id,x> = <id,x> + <id,y>`

== Backend
```
IR -> instruction selection -> register allocation -> machine code
                           \_        errors         _/
```

- produce compact, fast code
- use available addressing modes
- pattern matching problem
  - ad hoc techniques
  - tree pattern matching
  - string pattern
  - dynamic programming

== Register allocation
- have value in a register when used
- limited resources
- changes instruction choices
- can move loads and stores
- optimal allocation is difficult

== Traditional three-pass compiler

```
source code -> frontend -> IR -> middle end -> IR -> backend -> machine code
```

- analyzes and changes IR
- goal is to reduce runtime (optimization)
- must preserve results
