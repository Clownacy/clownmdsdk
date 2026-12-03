// Copyright (c) 2026 Clownacy

#include <optional>

// Permission to use, copy, modify, and/or distribute this software for any
// purpose with or without fee is hereby granted.

// THE SOFTWARE IS PROVIDED "AS IS" AND THE AUTHOR DISCLAIMS ALL WARRANTIES WITH
// REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED WARRANTIES OF MERCHANTABILITY
// AND FITNESS. IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR ANY SPECIAL, DIRECT,
// INDIRECT, OR CONSEQUENTIAL DAMAGES OR ANY DAMAGES WHATSOEVER RESULTING FROM
// LOSS OF USE, DATA OR PROFITS, WHETHER IN AN ACTION OF CONTRACT, NEGLIGENCE OR
// OTHER TORTIOUS ACTION, ARISING OUT OF OR IN CONNECTION WITH THE USE OR
// PERFORMANCE OF THIS SOFTWARE.

char* doit(int d0, int d1, char *a0, char *a1, char *a2) __attribute__((noinline));

// This should pass all arguments in the corresponding registers (not the stack), and return the result in A0 (not D0).
char* doit(int d0, int d1, char *a0, char *a1, char *a2)
{
	return a0 + d0 + a2[a1[d1]];
}

long DoDiv(long a, long b) __attribute__((noinline));

// This should pass all arguments in the corresponding registers (not the stack), and return the result in A0 (not D0).
long DoDiv(long a, long b)
{
	// This division should cause a call to '__divsi3' to be emitted, whose arguments should be pushed on the stack.
	return a / b;;
}

std::optional<char*> DoOptional(int d0, int d1, char *a0, char *a1, char *a2) __attribute__((noinline));

// This will return receive an invisible extra argument in A3, which holds a pointer to the returned struct.
std::optional<char*> DoOptional(int d0, int d1, char *a0, char *a1, char *a2)
{
	return a0 + d0 + a2[a1[d1]];
}

extern "C" char _start(int d0, int d1, char *a0, char *a1, char *a2, long a, long b)
{
	return *doit(d0, d1, a0, a1, a2) + DoDiv(a, b) + **DoOptional(d0, d1, a0, a1, a2);
}
