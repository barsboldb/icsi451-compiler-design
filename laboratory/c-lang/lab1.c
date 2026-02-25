#include <stdio.h>
#include <string.h>
#include "util.h"

typedef struct tree *T_tree;

typedef struct Binding *Binding;
struct Binding {
  enum { INT, STRING, DOUBLE } kind;
  union {
    int i;
    string s;
    double d;
  } v;
};

struct tree {
  T_tree l;
  string k;
  Binding v;
  T_tree r;
  int height;
};

T_tree Tree(T_tree l, string k, Binding v, T_tree r) {
  T_tree t = checked_malloc(sizeof(*t));
  t->l = l;
  t->k = k;
  t->r = r;
  t->v = v;
  t->height = 1;
  return t;
}

int height(T_tree t) {
  return t ? t->height : 0;
}

int balance_factor(T_tree t) {
  return t ? height(t->l) - height(t->r) : 0;
}

void update_height(T_tree t) {
  if (t) {
    int hl = height(t->l);
    int hr = height(t->r);
    t->height = 1 + (hl > hr ? hl : hr);
  }
}

T_tree rotate_right(T_tree y) {
  T_tree x = y->l;
  T_tree B = x->r;

  x->r = y;
  y->l = B;

  update_height(y);
  update_height(x);

  return x;
}

T_tree rotate_left(T_tree x) {
  T_tree y = x->r;
  T_tree B = y->l;

  y->l = x;
  x->r = B;

  update_height(x);
  update_height(y);

  return y;
}

T_tree rebalance(T_tree t) {
  update_height(t);
  int bf = balance_factor(t);

  if (bf > 1) {
    if (balance_factor(t->l) < 0) {
      t->l = rotate_left(t->l);
    }
    return rotate_right(t);
  }

  if (bf < -1) {
    if (balance_factor(t->r) > 0) {
      t->r = rotate_right(t->r);
    }
    return rotate_left(t);
  }

  return t;
}

T_tree insert(string key, Binding v, T_tree t) {
  if (t == NULL) {
    return Tree(NULL, key, v, NULL);
  }

  int cmp = strcmp(key, t->k);
  if (cmp < 0) {
    t->l = insert(key, v, t->l);
  } else if (cmp > 0) {
    t->r = insert(key, v, t->r);
  } else {
    t->v = v;
    return t;
  }

  return rebalance(t);
}

bool exist(T_tree t, string key) {
  while (t) {
    int cmp = strcmp(key, t->k);
    if (cmp == 0) return TRUE;
    if (cmp < 0) t = t->l;
    else t = t->r;
  }
  return FALSE;
}

int main(void) {
  return 0;
}
