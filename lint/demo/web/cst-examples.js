// Starter code snippets and S-expression queries for all 35 grammars.

export const examples = {
  moonbit: {
    code: `///|
pub fn fib(n : Int) -> Int {
  match n {
    0 | 1 => n
    _ => fib(n - 1) + fib(n - 2)
  }
}

///|
fn main {
  let nums = [0, 1, 2, 5, 8]
  for x in nums {
    println("fib(\\{x}) = \\{fib(x)}")
  }
}
`,
    query: `(function_definition
  (function_identifier) @function)
(string_literal) @string
(integer_literal) @number
`,
  },
  ocaml: {
    code: `type 'a tree =
  | Leaf of 'a
  | Node of 'a tree * 'a tree

let rec sum = function
  | Leaf n -> n
  | Node (l, r) -> sum l + sum r

let result = sum (Node (Leaf 20, Leaf 22))
`,
    query: `(type_binding name: (type_constructor) @type)
(value_name) @variable
(constructor_name) @constructor
(number) @number
`,
  },
  ocaml_interface: {
    code: `type 'a t

val empty : 'a t
val push : 'a -> 'a t -> 'a t
val pop : 'a t -> ('a * 'a t) option
`,
    query: `(value_specification (value_name) @function)
(type_constructor) @type
`,
  },
  ocaml_type: {
    code: `('a -> 'b) -> 'a list -> 'b list`,
    query: `(type_variable) @type.var
(type_constructor) @type
`,
  },
  rust: {
    code: `#[derive(Debug)]
struct Point<T> {
    x: T,
    y: T,
}

impl Point<f64> {
    fn distance(&self) -> f64 {
        (self.x * self.x + self.y * self.y).sqrt()
    }
}

fn main() {
    let p = Point { x: 3.0, y: 4.0 };
    println!("d = {}", p.distance());
}
`,
    query: `(function_item name: (identifier) @function)
(struct_item name: (type_identifier) @type)
(string_literal) @string
(float_literal) @number
`,
  },
  python: {
    code: `from dataclasses import dataclass

@dataclass
class Point:
    x: float
    y: float

    def norm(self) -> float:
        return (self.x ** 2 + self.y ** 2) ** 0.5

def greet(name: str) -> str:
    return f"Hello, {name}!"
`,
    query: `(class_definition name: (identifier) @type)
(function_definition name: (identifier) @function)
(decorator) @attribute
(string) @string
`,
  },
  javascript: {
    code: `export async function fetchUsers(endpoint) {
  const response = await fetch(endpoint);
  if (!response.ok) {
    throw new Error(\`HTTP \${response.status}\`);
  }
  const users = await response.json();
  return users.filter(u => u.active).map(u => u.name);
}
`,
    query: `(function_declaration name: (identifier) @function)
(call_expression function: (_) @call)
(template_string) @string
`,
  },
  typescript: {
    code: `interface TreeNode<T> {
  readonly kind: string;
  value: T;
  children: TreeNode<T>[];
}

function countNodes<T>(root: TreeNode<T>): number {
  return 1 + root.children.reduce((acc, c) => acc + countNodes(c), 0);
}
`,
    query: `(interface_declaration name: (type_identifier) @type)
(function_declaration name: (identifier) @function)
(type_annotation) @type.annotation
`,
  },
  tsx: {
    code: `type BadgeProps = { label: string; count: number };

export function Badge({ label, count }: BadgeProps) {
  return (
    <span className="badge" data-count={count}>
      <strong>{label}</strong>: {count}
    </span>
  );
}
`,
    query: `(jsx_opening_element name: (_) @tag)
(jsx_attribute (property_identifier) @attribute)
(function_declaration name: (identifier) @function)
`,
  },
  go: {
    code: `package main

import "fmt"

type Counter struct {
	Value int
}

func (c *Counter) Inc(delta int) int {
	c.Value += delta
	return c.Value
}

func main() {
	c := &Counter{Value: 10}
	fmt.Println(c.Inc(5))
}
`,
    query: `(type_spec name: (type_identifier) @type)
(method_declaration name: (field_identifier) @method)
(function_declaration name: (identifier) @function)
(interpreted_string_literal) @string
`,
  },
  c: {
    code: `#include <stdio.h>

typedef struct {
    int x;
    int y;
} Point;

int dot(Point a, Point b) {
    return a.x * b.x + a.y * b.y;
}

int main(void) {
    Point p = { 3, 4 };
    printf("dot = %d\\n", dot(p, p));
    return 0;
}
`,
    query: `(function_definition
  declarator: (function_declarator
    declarator: (identifier) @function))
(type_identifier) @type
(string_literal) @string
(number_literal) @number
`,
  },
  cpp: {
    code: `#include <vector>
#include <numeric>

template <typename T>
T sum(const std::vector<T>& xs) {
    return std::accumulate(xs.begin(), xs.end(), T{});
}

int main() {
    std::vector<int> v{1, 2, 3, 4};
    return sum(v);
}
`,
    query: `(function_definition
  declarator: (function_declarator
    declarator: (identifier) @function))
(template_parameter_list) @template
(number_literal) @number
`,
  },
  c_sharp: {
    code: `using System;

public record Point(double X, double Y)
{
    public double Distance() => Math.Sqrt(X * X + Y * Y);
}

public static class Program
{
    public static void Main()
    {
        var p = new Point(3, 4);
        Console.WriteLine($"d = {p.Distance()}");
    }
}
`,
    query: `(record_declaration name: (identifier) @type)
(method_declaration name: (identifier) @method)
(interpolated_string_expression) @string
`,
  },
  java: {
    code: `import java.util.List;

public class Greeter {
    private final String prefix;

    public Greeter(String prefix) {
        this.prefix = prefix;
    }

    public List<String> greetAll(List<String> names) {
        return names.stream().map(n -> prefix + " " + n).toList();
    }
}
`,
    query: `(class_declaration name: (identifier) @type)
(method_declaration name: (identifier) @method)
(string_literal) @string
`,
  },
  zig: {
    code: `const std = @import("std");

const Point = struct {
    x: f64,
    y: f64,

    pub fn length(self: Point) f64 {
        return @sqrt(self.x * self.x + self.y * self.y);
    }
};

pub fn main() void {
    const p = Point{ .x = 3.0, .y = 4.0 };
    _ = p.length();
}
`,
    query: `(function_declaration name: (identifier) @function)
(builtin_identifier) @builtin
(string) @string
(float) @number
`,
  },
  haskell: {
    code: `module Main where

data Tree a = Leaf a | Branch (Tree a) (Tree a)
  deriving (Show, Eq)

treeSum :: Num a => Tree a -> a
treeSum (Leaf x)     = x
treeSum (Branch l r) = treeSum l + treeSum r

main :: IO ()
main = print (treeSum (Branch (Leaf 10) (Leaf 32)))
`,
    query: `(signature name: (variable) @function)
(constructor) @constructor
(integer) @number
`,
  },
  scala: {
    code: `enum Expr:
  case Lit(value: Int)
  case Add(lhs: Expr, rhs: Expr)

def eval(expr: Expr): Int = expr match
  case Expr.Lit(v)    => v
  case Expr.Add(a, b) => eval(a) + eval(b)
`,
    query: `(enum_definition name: (identifier) @type)
(function_definition name: (identifier) @function)
(type_identifier) @type.ref
`,
  },
  ruby: {
    code: `class Counter
  attr_reader :value

  def initialize(start = 0)
    @value = start
  end

  def increment(step = 1)
    @value += step
  end
end

c = Counter.new(10)
puts "value = #{c.increment(5)}"
`,
    query: `(class name: (constant) @type)
(method name: (identifier) @method)
(instance_variable) @ivar
(string) @string
`,
  },
  php: {
    code: `<?php

function greet(string $name, int $times = 1): array {
    $out = [];
    for ($i = 0; $i < $times; $i++) {
        $out[] = "Hello, {$name}!";
    }
    return $out;
}

var_dump(greet("Tree-sitter", 2));
`,
    query: `(function_definition name: (name) @function)
(variable_name) @variable
(encapsed_string) @string
`,
  },
  php_only: {
    code: `class Pair {
    public function __construct(
        public readonly string $key,
        public readonly int $value,
    ) {}
}

$pair = new Pair("answer", 42);
`,
    query: `(class_declaration name: (name) @type)
(method_declaration name: (name) @method)
(string) @string
(integer) @number
`,
  },
  lua: {
    code: `local function fib(n)
  if n <= 1 then
    return n
  end
  return fib(n - 1) + fib(n - 2)
end

local results = {}
for i = 1, 6 do
  results[i] = fib(i)
end
`,
    query: `(function_declaration name: (_) @function)
(number) @number
(for_numeric_clause) @loop
`,
  },
  julia: {
    code: `struct Point{T<:Real}
    x::T
    y::T
end

function norm(p::Point)
    sqrt(p.x^2 + p.y^2)
end

pts = [Point(3.0, 4.0), Point(5.0, 12.0)]
println(map(norm, pts))
`,
    query: `(struct_definition) @struct
(function_definition) @function
(float_literal) @number
`,
  },
  bash: {
    code: `#!/usr/bin/env bash
set -euo pipefail

greet() {
  local name="$1"
  echo "Hello, \${name}!"
}

for lang in moonbit rust ocaml; do
  greet "$lang"
done
`,
    query: `(function_definition name: (word) @function)
(command_name) @command
(string) @string
(variable_name) @variable
`,
  },
  json: {
    code: `{
  "name": "moonbit-community/treesitter",
  "version": "0.1.4",
  "pureMoonBit": true,
  "targets": ["native", "js", "wasm", "wasm-gc"],
  "stats": {
    "grammars": 35,
    "externalScanners": 26
  }
}
`,
    query: `(pair
  key: (string) @key
  value: (_) @value)
(number) @number
`,
  },
  yaml: {
    code: `name: treesitter-playground
version: 0.1.4
targets:
  - native
  - js
  - wasm
features:
  cst: true
  queries: true
`,
    query: `(block_mapping_pair
  key: (_) @key
  value: (_) @value)
`,
  },
  toml: {
    code: `[package]
name = "treesitter"
version = "0.1.4"
targets = ["native", "js", "wasm"]

[features]
cst_explorer = true
queries = true
`,
    query: `(table (bare_key) @section)
(pair (bare_key) @key)
(string) @string
`,
  },
  html: {
    code: `<!DOCTYPE html>
<html lang="en">
  <head>
    <title>Tree-sitter CST</title>
  </head>
  <body>
    <main class="container">
      <h1>Hello, MoonBit!</h1>
      <p>Parsed in the browser.</p>
    </main>
  </body>
</html>
`,
    query: `(start_tag (tag_name) @tag)
(attribute (attribute_name) @attr (quoted_attribute_value) @value)
`,
  },
  css: {
    code: `:root {
  --accent: #0b6478;
  --radius: 6px;
}

.panel > .header:hover {
  background: var(--accent);
  border-radius: var(--radius);
  padding: 0.5rem 1rem;
}
`,
    query: `(class_selector) @selector
(property_name) @property
(color_value) @color
`,
  },
  markdown: {
    code: `# Tree-sitter in MoonBit

A pure MoonBit port supporting:

- Generic untyped **CST**
- Incremental parsing
- S-expression queries

\`\`\`moonbit
fn main { println("hi") }
\`\`\`
`,
    query: `(atx_heading) @heading
(list_item) @item
(fenced_code_block) @code
`,
  },
  markdown_inline: {
    code: `Inspect **bold**, *italic*, \`inline_code\`, and [links](https://moonbitlang.com).`,
    query: `(strong_emphasis) @bold
(emphasis) @italic
(code_span) @code
(inline_link) @link
`,
  },
  make: {
    code: `CC := clang
CFLAGS := -O2 -Wall

all: app

app: main.o util.o
\t$(CC) $(CFLAGS) -o $@ $^

clean:
\trm -f *.o app
`,
    query: `(variable_assignment name: (word) @var)
(targets) @target
(recipe_line) @recipe
`,
  },
  verilog: {
    code: `module counter #(parameter WIDTH = 8) (
    input  logic clk,
    input  logic rst,
    output logic [WIDTH-1:0] count
);
    always_ff @(posedge clk or posedge rst) begin
        if (rst)
            count <= '0;
        else
            count <= count + 1'b1;
    end
endmodule
`,
    query: `(module_header (simple_identifier) @module)
(simple_identifier) @ident
`,
  },
  jsdoc: {
    code: `/**
 * Parse source code into a Concrete Syntax Tree.
 * @param {string} source - UTF-8 source text
 * @param {boolean} [namedOnly] - filter anonymous tokens
 * @returns {SyntaxTree}
 */`,
    query: `(tag_name) @tag
(type) @type
(identifier) @param
`,
  },
  embedded_template: {
    code: `<ul>
  <% items.each do |item| %>
    <li><%= item.name %></li>
  <% end %>
</ul>
`,
    query: `(code) @code
(content) @content
`,
  },
  regex: {
    code: `^(?<scheme>https?)://(?<host>[a-zA-Z0-9.-]+)(?::(?<port>\\d+))?(?<path>/[^\\s]*)?$`,
    query: `(named_capturing_group (group_name) @group)
(character_class) @class
`,
  },
};
