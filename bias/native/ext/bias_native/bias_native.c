// A small native extension for the Bias workflow: identical machine
// code, loaded by both versions, must compare even (see
// docs/hosted-runners.md). A reply parser like a Redis client's, and a
// checksum: short, hot loops whose speed depends on where their code
// sits in memory.
#include <ruby.h>
#include <stdint.h>

static long read_number(const char *s, long len, long *pos) {
  long n = 0;
  while (*pos < len && s[*pos] != '\r') {
    n = n * 10 + (s[*pos] - '0');
    (*pos)++;
  }
  *pos += 2;
  return n;
}

// The array of bulk strings in a RESP reply ("*2\r\n$3\r\nfoo\r\n...").
static VALUE parse(VALUE self, VALUE reply) {
  StringValue(reply);
  const char *s = RSTRING_PTR(reply);
  long len = RSTRING_LEN(reply);
  if (len < 1 || s[0] != '*') rb_raise(rb_eArgError, "not an array reply");
  long pos = 1;
  long count = read_number(s, len, &pos);
  VALUE out = rb_ary_new_capa(count);
  for (long i = 0; i < count; i++) {
    if (pos >= len || s[pos] != '$') rb_raise(rb_eArgError, "not a bulk string");
    pos++;
    long n = read_number(s, len, &pos);
    if (n < 0 || pos + n + 2 > len) rb_raise(rb_eArgError, "a bulk string past the reply's end");
    rb_ary_push(out, rb_utf8_str_new(s + pos, n));
    pos += n + 2;
  }
  return out;
}

// The string's FNV-1a hash.
static VALUE checksum(VALUE self, VALUE data) {
  StringValue(data);
  const unsigned char *s = (const unsigned char *)RSTRING_PTR(data);
  long len = RSTRING_LEN(data);
  uint64_t hash = 14695981039346656037ULL;
  for (long i = 0; i < len; i++) {
    hash ^= s[i];
    hash *= 1099511628211ULL;
  }
  return ULL2NUM(hash);
}

void Init_bias_native(void) {
  VALUE mod = rb_define_module("BiasNative");
  rb_define_module_function(mod, "parse", parse, 1);
  rb_define_module_function(mod, "checksum", checksum, 1);
}
