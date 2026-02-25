/* This file is intentionally empty.  You should fill it in with your
   solution to the programming exercise. */
#include "slp.h"
#include "prog1.h"
#include <stdio.h>
#include <string.h>
#include <stdlib.h>

#define MAX(a,b) (((a) > (b)) ? (a) : (b))

typedef struct Table_ *Table;
struct Table_ {
  string id;
  int value;
  Table tail;
};

Table Table_new(string id, int value, Table tail) {
  Table t = malloc(sizeof(struct Table_));
  t->id = id;
  t->value = value;
  t->tail = tail;
  return t;
}

int lookup(Table t, string id) {
  while (t) {
    if (strcmp(t->id, id) == 0) return t->value;
    t = t->tail;
  }
  return -1;
}

int maxargs(A_stm s);

int maxargs_exp(A_exp e) {
  switch (e->kind) {
    case A_idExp:
    case A_numExp: return 0;
    case A_opExp: return MAX(maxargs_exp(e->u.op.left), maxargs_exp(e->u.op.right));
    case A_eseqExp: return MAX(maxargs(e->u.eseq.stm), maxargs_exp(e->u.eseq.exp));
  }
}

int maxargs_expList(A_expList el) {
  int count = 0, nested = 0;
  while (el->kind == A_pairExpList) {
    count++;
    nested = MAX(nested, maxargs_exp(el->u.pair.head));
    el = el->u.pair.tail;
  }

  count++;
  nested = MAX(nested, maxargs_exp(el->u.last));
  return MAX(count, nested);
}

int maxargs(A_stm s) {
  switch (s->kind) {
    case A_compoundStm:
      return MAX(maxargs(s->u.compound.stm1), maxargs(s->u.compound.stm2));
    case A_assignStm:
      return maxargs_exp(s->u.assign.exp);
    case A_printStm:
      return maxargs_expList(s->u.print.exps);
  }
}

typedef struct { int i; Table t; } IntAndTable;

Table interp(A_stm s, Table t);

IntAndTable interpExp(A_exp e, Table t) {
  switch (e->kind) {
    case A_numExp:  return (IntAndTable){ e->u.num, t };
    case A_idExp:   return (IntAndTable){ lookup(t, e->u.id), t };
    case A_eseqExp: {
      Table t1 = interp(e->u.eseq.stm, t);
      return interpExp(e->u.eseq.exp, t1);
    }
    case A_opExp: {
      IntAndTable left  = interpExp(e->u.op.left, t);
      IntAndTable right = interpExp(e->u.op.right, left.t);
      int result;
      switch (e->u.op.oper) {
        case A_plus:  result = left.i + right.i; break;
        case A_minus: result = left.i - right.i; break;
        case A_times: result = left.i * right.i; break;
        case A_div:   result = left.i / right.i; break;
      }
      return (IntAndTable){ result, right.t };
    }
  }
}

Table interp(A_stm s, Table t) {
  switch (s->kind) {
    case A_compoundStm: {
      Table t1 = interp(s->u.compound.stm1, t);
      return interp(s->u.compound.stm2, t1);
    }
    case A_assignStm: {
      IntAndTable it = interpExp(s->u.assign.exp, t);
      return Table_new(s->u.assign.id, it.i, it.t);
    }
    case A_printStm: {
      A_expList el = s->u.print.exps;
      while (el->kind == A_pairExpList) {
        IntAndTable it = interpExp(el->u.pair.head, t);
        printf("%d ", it.i);
        t = it.t;
        el = el->u.pair.tail;
      }
      IntAndTable it = interpExp(el->u.last, t);
      printf("%d\n", it.i);
      return it.t;
    }
  }
}

int main(void) {
  A_stm p = prog();
  printf("maxargs = %d\n", maxargs(p));
  interp(p, NULL);
  return 0;
}
