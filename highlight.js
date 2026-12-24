/*
MIT License

Copyright (C) 2017 by Marijn Haverbeke <marijn@haverbeke.berlin> and others
Copyright (C) 2026 the codemirror.mbt contributors (MoonBit port)

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in
all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
THE SOFTWARE.
*/
var $reinterpret_view = new DataView(new ArrayBuffer(8));
function $i64_reinterpret_f64(a) {
  $reinterpret_view.setBigUint64(0, BigInt.asUintN(64, a), false);
  return $reinterpret_view.getFloat64(0, false);
}
function _M0TP48bobzhang17codemirror_2dlang6syntax7moonbit5State(param0) {
  this.inject = param0;
}
function _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Inject3Off() {}
_M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Inject3Off.prototype.$tag = 0;
var _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Inject3Off__ = new _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Inject3Off();
function _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Inject7Pending(param0) {
  this._0 = param0;
}
_M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Inject7Pending.prototype.$tag = 1;
function _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Inject6Active(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Inject6Active.prototype.$tag = 2;
function _M0TPC16string10StringView(param0, param1, param2) {
  this.str = param0;
  this.start = param1;
  this.end = param2;
}
function _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Expect7Nothing() {}
_M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Expect7Nothing.prototype.$tag = 0;
var _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Expect7Nothing__ = new _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Expect7Nothing();
function _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Expect12FunctionName() {}
_M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Expect12FunctionName.prototype.$tag = 1;
var _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Expect12FunctionName__ = new _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Expect12FunctionName();
function _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Expect8Generics(param0) {
  this._0 = param0;
}
_M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Expect8Generics.prototype.$tag = 2;
function _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Expect11BindingName() {}
_M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Expect11BindingName.prototype.$tag = 3;
var _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Expect11BindingName__ = new _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Expect11BindingName();
function _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Expect12ConstantName() {}
_M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Expect12ConstantName.prototype.$tag = 4;
var _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Expect12ConstantName__ = new _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Expect12ConstantName();
function _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Expect8TypeName() {}
_M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Expect8TypeName.prototype.$tag = 5;
var _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Expect8TypeName__ = new _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Expect8TypeName();
function _M0DTP38bobzhang17codemirror_2dlang6syntax8FoldRule8Brackets(param0) {
  this._0 = param0;
}
_M0DTP38bobzhang17codemirror_2dlang6syntax8FoldRule8Brackets.prototype.$tag = 0;
function _M0DTP38bobzhang17codemirror_2dlang6syntax8FoldRule13BlockComments(param0, param1, param2) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
}
_M0DTP38bobzhang17codemirror_2dlang6syntax8FoldRule13BlockComments.prototype.$tag = 1;
function _M0DTP38bobzhang17codemirror_2dlang6syntax8FoldRule12LineComments(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTP38bobzhang17codemirror_2dlang6syntax8FoldRule12LineComments.prototype.$tag = 2;
function _M0DTP38bobzhang17codemirror_2dlang6syntax8FoldRule7Regions(param0, param1, param2) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
}
_M0DTP38bobzhang17codemirror_2dlang6syntax8FoldRule7Regions.prototype.$tag = 3;
function _M0DTP38bobzhang17codemirror_2dlang6syntax8FoldRule11Indentation() {}
_M0DTP38bobzhang17codemirror_2dlang6syntax8FoldRule11Indentation.prototype.$tag = 4;
var _M0DTP38bobzhang17codemirror_2dlang6syntax8FoldRule11Indentation__ = new _M0DTP38bobzhang17codemirror_2dlang6syntax8FoldRule11Indentation();
function _M0DTP38bobzhang17codemirror_2dlang6syntax8FoldRule8Headings() {}
_M0DTP38bobzhang17codemirror_2dlang6syntax8FoldRule8Headings.prototype.$tag = 5;
function _M0DTP38bobzhang17codemirror_2dlang6syntax8FoldRule7Outline(param0) {
  this._0 = param0;
}
_M0DTP38bobzhang17codemirror_2dlang6syntax8FoldRule7Outline.prototype.$tag = 6;
function _M0TPB9ArrayViewGUsRP38bobzhang17codemirror_2dlang6syntax9TokenizerEE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function $oob() {
  throw new Error("Index out of bounds");
}
class $PanicError extends Error {}
function $panic(message) {
  throw new $PanicError(message);
}
function _M0TPB13StringBuilder(param0) {
  this.val = param0;
}
var _M0FPB12random__seed = () => {
  const cryptoObj = globalThis.crypto;
  if (cryptoObj != null && typeof cryptoObj.getRandomValues === "function") {
    try {
      const array = new Uint32Array(1);
      cryptoObj.getRandomValues(array);
      return array[0] | 0; // Convert to signed 32
    } catch (_) {
      // The host refuses Web Crypto here, e.g. Workers at module load
    }
  }
  return Math.floor(Math.random() * 0x100000000) | 0; // Fallback to Math.random
};
function _M0TPB6Hasher(param0) {
  this.acc = param0;
}
var _M0FPB19int__to__string__js = (x, radix) => {
  return x.toString(radix);
};
function _M0TPB4IterGUsRPC14json4JsonEE(param0, param1) {
  this.f = param0;
  this.size_hint = param1;
}
function _M0TPB5ArrayGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function $make_array_len_and_init(a, b) {
  const arr = new Array(a);
  arr.fill(b);
  return arr;
}
function _M0TPB5ArrayGUsWRPC16string10StringViewEbEE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax9TokenTypeE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB3MapGsiE(param0, param1, param2, param3, param4, param5, param6) {
  this.entries = param0;
  this.size = param1;
  this.capacity = param2;
  this.capacity_mask = param3;
  this.grow_at = param4;
  this.head = param5;
  this.tail = param6;
}
function _M0TPB3MapGsRP38bobzhang17codemirror_2dlang6syntax9TokenizerE(param0, param1, param2, param3, param4, param5, param6) {
  this.entries = param0;
  this.size = param1;
  this.capacity = param2;
  this.capacity_mask = param3;
  this.grow_at = param4;
  this.head = param5;
  this.tail = param6;
}
function _M0TPB3MapGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateiE(param0, param1, param2, param3, param4, param5, param6) {
  this.entries = param0;
  this.size = param1;
  this.capacity = param2;
  this.capacity_mask = param3;
  this.grow_at = param4;
  this.head = param5;
  this.tail = param6;
}
function _M0TPB3MapGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateiE(param0, param1, param2, param3, param4, param5, param6) {
  this.entries = param0;
  this.size = param1;
  this.capacity = param2;
  this.capacity_mask = param3;
  this.grow_at = param4;
  this.head = param5;
  this.tail = param6;
}
function _M0TPB3MapGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateiE(param0, param1, param2, param3, param4, param5, param6) {
  this.entries = param0;
  this.size = param1;
  this.capacity = param2;
  this.capacity_mask = param3;
  this.grow_at = param4;
  this.head = param5;
  this.tail = param6;
}
function _M0TPB5EntryGsiE(param0, param1, param2, param3, param4, param5) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
  this.value = param5;
}
function _M0TPB5EntryGsRP38bobzhang17codemirror_2dlang6syntax9TokenizerE(param0, param1, param2, param3, param4, param5) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
  this.value = param5;
}
function _M0TPB5EntryGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateiE(param0, param1, param2, param3, param4, param5) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
  this.value = param5;
}
function _M0TPB5EntryGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateiE(param0, param1, param2, param3, param4, param5) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
  this.value = param5;
}
function _M0TPB5EntryGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateiE(param0, param1, param2, param3, param4, param5) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
  this.value = param5;
}
function _M0TPB8MutLocalGORPB5EntryGsRPC14json4JsonEE(param0) {
  this.val = param0;
}
function _M0TPB8MutLocalGiE(param0) {
  this.val = param0;
}
function _M0TPB9ArrayViewGUiiEE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0DTPB6ResultGiiE3Err(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGiiE3Err.prototype.$tag = 0;
function _M0DTPB6ResultGiiE2Ok(param0) {
  this._0 = param0;
}
_M0DTPB6ResultGiiE2Ok.prototype.$tag = 1;
function _M0DTPC14json4Json4Null() {}
_M0DTPC14json4Json4Null.prototype.$tag = 0;
function _M0DTPC14json4Json4True() {}
_M0DTPC14json4Json4True.prototype.$tag = 1;
function _M0DTPC14json4Json5False() {}
_M0DTPC14json4Json5False.prototype.$tag = 2;
function _M0DTPC14json4Json6Number(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTPC14json4Json6Number.prototype.$tag = 3;
function _M0DTPC14json4Json6String(param0) {
  this._0 = param0;
}
_M0DTPC14json4Json6String.prototype.$tag = 4;
function _M0DTPC14json4Json5Array(param0) {
  this._0 = param0;
}
_M0DTPC14json4Json5Array.prototype.$tag = 5;
function _M0DTPC14json4Json6Object(param0) {
  this._0 = param0;
}
_M0DTPC14json4Json6Object.prototype.$tag = 6;
function _M0TPB5ArrayGsE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGRPC14json10WriteFrameE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0DTPC14json10WriteFrame5Array(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTPC14json10WriteFrame5Array.prototype.$tag = 0;
function _M0DTPC14json10WriteFrame6Object(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTPC14json10WriteFrame6Object.prototype.$tag = 1;
function _M0TPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax3TagE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TP38bobzhang17codemirror_2dlang6syntax7WordMapGRP38bobzhang17codemirror_2dlang6syntax3TagE(param0, param1, param2, param3, param4) {
  this.filter = param0;
  this.slots = param1;
  this.hashes = param2;
  this.words = param3;
  this.values = param4;
}
function _M0TPB9ArrayViewGsE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TPB9ArrayViewGRP38bobzhang17codemirror_2dlang6syntax3TagE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TPB5ArrayGRP48bobzhang17codemirror_2dlang6syntax6mllike4WordE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TP38bobzhang17codemirror_2dlang6syntax7WordMapGRP48bobzhang17codemirror_2dlang6syntax6mllike4WordE(param0, param1, param2, param3, param4) {
  this.filter = param0;
  this.slots = param1;
  this.hashes = param2;
  this.words = param3;
  this.values = param4;
}
function _M0TPB9ArrayViewGRP48bobzhang17codemirror_2dlang6syntax6mllike4WordE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TPB5ArrayGuE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TP38bobzhang17codemirror_2dlang6syntax7WordMapGuE(param0, param1, param2, param3, param4) {
  this.filter = param0;
  this.slots = param1;
  this.hashes = param2;
  this.words = param3;
  this.values = param4;
}
function _M0TPB9ArrayViewGuE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TPB5ArrayGRP48bobzhang17codemirror_2dlang6syntax7moonbit6ExpectE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TP38bobzhang17codemirror_2dlang6syntax7WordMapGRP48bobzhang17codemirror_2dlang6syntax7moonbit6ExpectE(param0, param1, param2, param3, param4) {
  this.filter = param0;
  this.slots = param1;
  this.hashes = param2;
  this.words = param3;
  this.values = param4;
}
function _M0TPB9ArrayViewGRP48bobzhang17codemirror_2dlang6syntax7moonbit6ExpectE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TP38bobzhang17codemirror_2dlang6syntax7WordSet(param0) {
  this.words = param0;
}
function _M0TP38bobzhang17codemirror_2dlang6syntax9TokenSink(param0, param1, param2, param3, param4, param5, param6, param7, param8, param9, param10, param11) {
  this.tokens = param0;
  this.base = param1;
  this.limit = param2;
  this.own = param3;
  this.line_end = param4;
  this.next_line = param5;
  this.on_mistake = param6;
  this.mistakes = param7;
  this.embedded = param8;
  this.embeddings = param9;
  this.record = param10;
  this.embedding = param11;
}
function _M0TPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TP38bobzhang17codemirror_2dlang6syntax5Token(param0, param1, param2) {
  this.start = param0;
  this.end = param1;
  this.tag = param2;
}
function _M0TP38bobzhang17codemirror_2dlang6syntax9Embedding(param0, param1, param2, param3) {
  this.start = param0;
  this.end = param1;
  this.depth = param2;
  this.tokenizer = param3;
}
function _M0TPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax9EmbeddingE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGUiiEE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGRPC16string10StringViewE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGkE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TP38bobzhang17codemirror_2dlang6syntax8Electric(param0, param1, param2) {
  this.chars = param0;
  this.words = param1;
  this.patterns = param2;
}
function _M0TP38bobzhang17codemirror_2dlang6syntax11IndentRulesGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateE(param0, param1, param2, param3, param4, param5, param6, param7, param8, param9, param10, param11, param12, param13, param14, param15, param16, param17, param18, param19) {
  this.openers = param0;
  this.closers = param1;
  this.structural = param2;
  this.indent_after = param3;
  this.indent_next = param4;
  this.continues = param5;
  this.continued = param6;
  this.inside = param7;
  this.statement_blocks = param8;
  this.continuing = param9;
  this.literal = param10;
  this.stars = param11;
  this.joins = param12;
  this.lines_up = param13;
  this.hang = param14;
  this.assigns = param15;
  this.aside = param16;
  this.header = param17;
  this.flat = param18;
  this.electric = param19;
}
function _M0TP38bobzhang17codemirror_2dlang6syntax11IndentRulesGRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateE(param0, param1, param2, param3, param4, param5, param6, param7, param8, param9, param10, param11, param12, param13, param14, param15, param16, param17, param18, param19) {
  this.openers = param0;
  this.closers = param1;
  this.structural = param2;
  this.indent_after = param3;
  this.indent_next = param4;
  this.continues = param5;
  this.continued = param6;
  this.inside = param7;
  this.statement_blocks = param8;
  this.continuing = param9;
  this.literal = param10;
  this.stars = param11;
  this.joins = param12;
  this.lines_up = param13;
  this.hang = param14;
  this.assigns = param15;
  this.aside = param16;
  this.header = param17;
  this.flat = param18;
  this.electric = param19;
}
function _M0TP38bobzhang17codemirror_2dlang6syntax5Piece(param0, param1, param2) {
  this.start = param0;
  this.end = param1;
  this.kind = param2;
}
function _M0TPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5PieceE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TP38bobzhang17codemirror_2dlang6syntax4ModeGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateE(param0, param1, param2, param3, param4, param5) {
  this.name = param0;
  this.initial = param1;
  this.lookahead = param2;
  this.tokenize_line = param3;
  this.rules = param4;
  this.folding = param5;
}
function _M0TP38bobzhang17codemirror_2dlang6syntax4ModeGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateE(param0, param1, param2, param3, param4, param5) {
  this.name = param0;
  this.initial = param1;
  this.lookahead = param2;
  this.tokenize_line = param3;
  this.rules = param4;
  this.folding = param5;
}
function _M0TPB9ArrayViewGURP48bobzhang17codemirror_2dlang6syntax4yaml5StateiEE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TPB5ArrayGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TP38bobzhang17codemirror_2dlang6syntax9Tokenizer(param0, param1, param2, param3, param4, param5, param6) {
  this.name = param0;
  this.lookahead = param1;
  this.initial = param2;
  this.run = param3;
  this.count = param4;
  this.rules = param5;
  this.folding = param6;
}
function _M0TPB9ArrayViewGURP48bobzhang17codemirror_2dlang6syntax6mllike5StateiEE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TPB5ArrayGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB9ArrayViewGURP48bobzhang17codemirror_2dlang6syntax7moonbit5StateiEE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TPB5ArrayGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TP38bobzhang17codemirror_2dlang6syntax7Outline(param0, param1) {
  this.name = param0;
  this.find = param1;
}
function _M0TP38bobzhang17codemirror_2dlang6syntax4ModeGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateE(param0, param1, param2, param3, param4, param5) {
  this.name = param0;
  this.initial = param1;
  this.lookahead = param2;
  this.tokenize_line = param3;
  this.rules = param4;
  this.folding = param5;
}
function _M0DTP48bobzhang17codemirror_2dlang6syntax6mllike5State4Code() {}
_M0DTP48bobzhang17codemirror_2dlang6syntax6mllike5State4Code.prototype.$tag = 0;
var _M0DTP48bobzhang17codemirror_2dlang6syntax6mllike5State4Code__ = new _M0DTP48bobzhang17codemirror_2dlang6syntax6mllike5State4Code();
function _M0DTP48bobzhang17codemirror_2dlang6syntax6mllike5State7Comment(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTP48bobzhang17codemirror_2dlang6syntax6mllike5State7Comment.prototype.$tag = 1;
function _M0DTP48bobzhang17codemirror_2dlang6syntax6mllike5State4Text() {}
_M0DTP48bobzhang17codemirror_2dlang6syntax6mllike5State4Text.prototype.$tag = 2;
var _M0DTP48bobzhang17codemirror_2dlang6syntax6mllike5State4Text__ = new _M0DTP48bobzhang17codemirror_2dlang6syntax6mllike5State4Text();
function _M0DTP48bobzhang17codemirror_2dlang6syntax6mllike5State6Quoted(param0) {
  this._0 = param0;
}
_M0DTP48bobzhang17codemirror_2dlang6syntax6mllike5State6Quoted.prototype.$tag = 3;
function _M0DTP48bobzhang17codemirror_2dlang6syntax6mllike5State6Triple() {}
_M0DTP48bobzhang17codemirror_2dlang6syntax6mllike5State6Triple.prototype.$tag = 4;
var _M0DTP48bobzhang17codemirror_2dlang6syntax6mllike5State6Triple__ = new _M0DTP48bobzhang17codemirror_2dlang6syntax6mllike5State6Triple();
function _M0DTP48bobzhang17codemirror_2dlang6syntax6mllike5State8Verbatim() {}
_M0DTP48bobzhang17codemirror_2dlang6syntax6mllike5State8Verbatim.prototype.$tag = 5;
var _M0DTP48bobzhang17codemirror_2dlang6syntax6mllike5State8Verbatim__ = new _M0DTP48bobzhang17codemirror_2dlang6syntax6mllike5State8Verbatim();
function _M0DTP48bobzhang17codemirror_2dlang6syntax6mllike4Step4Skip() {}
_M0DTP48bobzhang17codemirror_2dlang6syntax6mllike4Step4Skip.prototype.$tag = 0;
var _M0DTP48bobzhang17codemirror_2dlang6syntax6mllike4Step4Skip__ = new _M0DTP48bobzhang17codemirror_2dlang6syntax6mllike4Step4Skip();
function _M0DTP48bobzhang17codemirror_2dlang6syntax6mllike4Step4Next(param0) {
  this._0 = param0;
}
_M0DTP48bobzhang17codemirror_2dlang6syntax6mllike4Step4Next.prototype.$tag = 1;
function _M0DTP48bobzhang17codemirror_2dlang6syntax6mllike4Step4Stop(param0) {
  this._0 = param0;
}
_M0DTP48bobzhang17codemirror_2dlang6syntax6mllike4Step4Stop.prototype.$tag = 2;
function _M0DTP48bobzhang17codemirror_2dlang6syntax6mllike4Step7EndLine() {}
_M0DTP48bobzhang17codemirror_2dlang6syntax6mllike4Step7EndLine.prototype.$tag = 3;
var _M0DTP48bobzhang17codemirror_2dlang6syntax6mllike4Step7EndLine__ = new _M0DTP48bobzhang17codemirror_2dlang6syntax6mllike4Step7EndLine();
function _M0DTP38bobzhang17codemirror_2dlang6syntax11OutlineFold4Body(param0, param1, param2) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
}
_M0DTP38bobzhang17codemirror_2dlang6syntax11OutlineFold4Body.prototype.$tag = 0;
function _M0DTP38bobzhang17codemirror_2dlang6syntax11OutlineFold8Comments(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTP38bobzhang17codemirror_2dlang6syntax11OutlineFold8Comments.prototype.$tag = 1;
function _M0DTP38bobzhang17codemirror_2dlang6syntax11OutlineFold7Strings(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTP38bobzhang17codemirror_2dlang6syntax11OutlineFold7Strings.prototype.$tag = 2;
function _M0TPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax11OutlineFoldE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGiE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB8MutLocalGRP48bobzhang17codemirror_2dlang6syntax7moonbit6ExpectE(param0) {
  this.val = param0;
}
function _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit3Lex4Code() {}
_M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit3Lex4Code.prototype.$tag = 0;
var _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit3Lex4Code__ = new _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit3Lex4Code();
function _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit3Lex4Text(param0) {
  this._0 = param0;
}
_M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit3Lex4Text.prototype.$tag = 1;
function _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit3Lex13MultilineText() {}
_M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit3Lex13MultilineText.prototype.$tag = 2;
var _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit3Lex13MultilineText__ = new _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit3Lex13MultilineText();
function _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit3Lex13Interpolation() {}
_M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit3Lex13Interpolation.prototype.$tag = 3;
var _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit3Lex13Interpolation__ = new _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit3Lex13Interpolation();
function _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit3Lex18InterpolationBrace() {}
_M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit3Lex18InterpolationBrace.prototype.$tag = 4;
var _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit3Lex18InterpolationBrace__ = new _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit3Lex18InterpolationBrace();
function _M0DTPC14list4ListGRP48bobzhang17codemirror_2dlang6syntax7moonbit3LexE5Empty() {}
_M0DTPC14list4ListGRP48bobzhang17codemirror_2dlang6syntax7moonbit3LexE5Empty.prototype.$tag = 0;
var _M0DTPC14list4ListGRP48bobzhang17codemirror_2dlang6syntax7moonbit3LexE5Empty__ = new _M0DTPC14list4ListGRP48bobzhang17codemirror_2dlang6syntax7moonbit3LexE5Empty();
function _M0DTPC14list4ListGRP48bobzhang17codemirror_2dlang6syntax7moonbit3LexE4More(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTPC14list4ListGRP48bobzhang17codemirror_2dlang6syntax7moonbit3LexE4More.prototype.$tag = 1;
function _M0TP48bobzhang17codemirror_2dlang6syntax7moonbit9Languages(param0, param1, param2) {
  this.resolve = param0;
  this.names = param1;
  this.tokenizers = param2;
}
function _M0TPB9ArrayViewGUsiEE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax9TokenizerE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TP48bobzhang17codemirror_2dlang6syntax4yaml5State(param0, param1) {
  this.block = param0;
  this.flow = param1;
}
function _M0DTP48bobzhang17codemirror_2dlang6syntax4yaml5Block5Plain() {}
_M0DTP48bobzhang17codemirror_2dlang6syntax4yaml5Block5Plain.prototype.$tag = 0;
var _M0DTP48bobzhang17codemirror_2dlang6syntax4yaml5Block5Plain__ = new _M0DTP48bobzhang17codemirror_2dlang6syntax4yaml5Block5Plain();
function _M0DTP48bobzhang17codemirror_2dlang6syntax4yaml5Block6Scalar(param0) {
  this._0 = param0;
}
_M0DTP48bobzhang17codemirror_2dlang6syntax4yaml5Block6Scalar.prototype.$tag = 1;
function _M0DTP48bobzhang17codemirror_2dlang6syntax4yaml5Block6Quoted(param0) {
  this._0 = param0;
}
_M0DTP48bobzhang17codemirror_2dlang6syntax4yaml5Block6Quoted.prototype.$tag = 2;
function _M0TP48bobzhang17codemirror_2dlang6syntax4yaml4Line(param0, param1, param2, param3, param4) {
  this.text = param0;
  this.sink = param1;
  this.pos = param2;
  this.flow = param3;
  this.parent = param4;
}
function _M0TPB5ArrayGRPC14json4JsonE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB9ArrayViewGRPC16string10StringViewE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
var _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger = { method_0: _M0IPB13StringBuilderPB6Logger13write__string, method_1: _M0IP016_24default__implPB6Logger16write__substringGRPB13StringBuilderE, method_2: _M0IPB13StringBuilderPB6Logger11write__view, method_3: _M0IPB13StringBuilderPB6Logger11write__char, method_4: _M0IP016_24default__implPB6Logger28write__string__interpolationGRPB13StringBuilderE, method_5: _M0IP016_24default__implPB6Logger5writeGRPB13StringBuilderE };
var _M0FPB18double__max__value = $i64_reinterpret_f64(9218868437227405311n);
var _M0FPB18double__min__value = $i64_reinterpret_f64(18442240474082181119n);
var _M0MPB4Iter4nextN6constrS752GUsRPC14json4JsonEE = 0;
var _M0MPB4Iter4nextN6constrS753GUsRPC14json4JsonEE = 0;
var _M0MPB4Iter4IterN6constrS762GUsRPC14json4JsonEE = 0;
var _M0FP38bobzhang17codemirror_2dlang6syntax12token__types = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22];
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike16shared__keywords = ["as", "do", "else", "end", "fun", "functor", "if", "in", "include", "of", "open", "struct", "then", "while", "with", "true", "false"];
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit5plain = new _M0TP48bobzhang17codemirror_2dlang6syntax7moonbit5State(_M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Inject3Off__);
var _M0FPB4seed = _M0FPB12random__seed();
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit6string = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3new(5);
var _M0MPC16string10StringView4trimN6recordS1321 = new _M0TPC16string10StringView("\t\n\r ", 0, 4);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit7keyword = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3new(0);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit6number = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3new(6);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit8variable = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3new(1);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit8property = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3new(4);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit6type__ = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3new(3);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit13builtin__type = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3add(_M0FP48bobzhang17codemirror_2dlang6syntax7moonbit6type__, 1);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17builtin__variable = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3add(_M0FP48bobzhang17codemirror_2dlang6syntax7moonbit8variable, 1);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit8builtinsN13readonlyarrayS3040 = ["Int", "Int8", "Int16", "Int32", "Int64", "UInt", "UInt8", "UInt16", "UInt32", "UInt64", "Byte", "Bool", "Char", "Double", "Float", "String", "StringView", "Bytes", "BytesView", "Unit", "Array", "ArrayView", "FixedArray", "ReadOnlyArray", "Map", "Set", "Option", "Result", "Ref", "Iter", "Iter2", "Json", "BigInt", "Error", "Self", "Some", "None", "Ok", "Err"];
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit8builtinsN13readonlyarrayS3041 = ["self"];
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit8builtins = _M0MP38bobzhang17codemirror_2dlang6syntax7WordMap3newGRP38bobzhang17codemirror_2dlang6syntax3TagE([{ _0: _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit8builtinsN13readonlyarrayS3040, _1: _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit13builtin__type }, { _0: _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit8builtinsN13readonlyarrayS3041, _1: _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17builtin__variable }]);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit8function = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3new(2);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit16keyword__expectsN13readonlyarrayS3042 = ["fn"];
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit16keyword__expectsN13readonlyarrayS3043 = ["let", "letrec"];
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit16keyword__expectsN13readonlyarrayS3044 = ["const"];
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit16keyword__expectsN13readonlyarrayS3045 = ["struct", "enum", "enumview", "extenum", "trait", "type", "suberror"];
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit16keyword__expectsN13readonlyarrayS3046 = ["and", "as", "async", "break", "catch", "continue", "declare", "defer", "derive", "else", "errdefer", "extend", "extern", "for", "guard", "if", "impl", "import", "in", "is", "lexmatch", "lexscan", "loop", "match", "mut", "nobreak", "nocancel", "noraise", "package", "priv", "proof_assert", "proof_let", "pub", "raise", "readonly", "return", "test", "throw", "try", "using", "var", "where", "while", "with", "true", "false", "_"];
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit16keyword__expects = _M0MP38bobzhang17codemirror_2dlang6syntax7WordMap3newGRP48bobzhang17codemirror_2dlang6syntax7moonbit6ExpectE([{ _0: _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit16keyword__expectsN13readonlyarrayS3042, _1: _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Expect12FunctionName__ }, { _0: _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit16keyword__expectsN13readonlyarrayS3043, _1: _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Expect11BindingName__ }, { _0: _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit16keyword__expectsN13readonlyarrayS3044, _1: _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Expect12ConstantName__ }, { _0: _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit16keyword__expectsN13readonlyarrayS3045, _1: _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Expect8TypeName__ }, { _0: _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit16keyword__expectsN13readonlyarrayS3046, _1: _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Expect7Nothing__ }]);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit9attribute = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3new(11);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit6escape = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3new(13);
var _M0MPC16string10StringView11trim__startN6recordS1336 = new _M0TPC16string10StringView("\t\n\r ", 0, 4);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit9directiveN6recordS3462 = new _M0TPC16string10StringView("language", 0, 8);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit11punctuation = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3new(9);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit6regexp = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3new(12);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit8operator = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3new(8);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit4meta = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3new(14);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit7comment = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3new(7);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit12doc__comment = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3add(_M0FP48bobzhang17codemirror_2dlang6syntax7moonbit7comment, 2);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17lex__line_2einnerN25_2atransition__table__234S3519 = [4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 118, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 177, 4307, 4307, 4307, 4307, 4307, 177, 177, 4307, 177, 4307, 4307, 4307, 4307, 4307, 177, 177, 177, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 177, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 2596, 2596, 2596, 2596, 2596, 2596, 2596, 2596, 2596, 2596, 2596, 4307, 4307, 4307, 2596, 2596, 2596, 2596, 4307, 2655, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 2537, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 3599, 3599, 3599, 3599, 3599, 3599, 4307, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3658, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3717, 3717, 3717, 3717, 3717, 3717, 3717, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 2360, 4307, 2419, 2419, 2419, 2419, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 177, 4307, 4307, 4307, 4307, 4307, 177, 177, 4307, 2183, 4307, 4307, 4307, 4307, 4307, 177, 177, 177, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 177, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 1652, 4307, 708, 708, 708, 708, 4307, 4307, 4307, 4307, 4307, 4307, 4012, 4307, 1711, 4307, 1711, 1711, 4071, 4307, 1770, 4130, 4307, 4307, 4307, 708, 4012, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 1652, 4307, 708, 708, 708, 708, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 1711, 4307, 1711, 1711, 4307, 4307, 1770, 4307, 4307, 4307, 4307, 708, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 177, 4307, 4307, 4307, 4307, 4307, 177, 177, 3835, 177, 4307, 4307, 4307, 4307, 4307, 177, 1593, 177, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 177, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 1534, 1534, 1534, 1534, 1534, 1534, 1534, 1534, 1534, 1534, 1534, 4307, 4307, 4307, 1534, 1534, 1534, 1534, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 944, 944, 944, 944, 4307, 4307, 4307, 4307, 4307, 944, 944, 944, 944, 944, 944, 944, 944, 944, 944, 944, 4307, 4307, 4307, 944, 944, 944, 944, 4307, 4307, 4307, 944, 4307, 4307, 944, 3245, 3304, 3363, 3422, 3481, 944, 944, 944, 944, 944, 944, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 236, 4307, 4307, 3540, 4307, 4307, 4307, 4307, 4307, 944, 944, 944, 944, 4307, 4307, 4307, 4307, 4307, 944, 944, 944, 944, 944, 944, 944, 944, 944, 944, 944, 4307, 4307, 4307, 944, 944, 944, 944, 4307, 4307, 4307, 944, 4307, 4307, 2891, 3245, 3304, 3363, 3422, 3481, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 944, 944, 944, 944, 4307, 4307, 4307, 4307, 4307, 944, 944, 944, 944, 944, 944, 944, 944, 944, 944, 944, 4307, 4307, 4307, 944, 944, 1416, 944, 4307, 4307, 4307, 944, 4307, 4307, 2891, 3245, 3304, 3363, 3422, 3481, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 236, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 944, 944, 944, 944, 4307, 4307, 4307, 4307, 4307, 944, 944, 944, 944, 944, 944, 944, 944, 944, 944, 944, 4307, 4307, 4307, 944, 944, 944, 944, 4307, 4307, 4307, 944, 4307, 4307, 2891, 3245, 3304, 3363, 3422, 3481, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 1534, 4307, 3776, 1534, 1534, 1534, 1534, 4307, 4307, 4307, 4307, 4307, 1534, 1534, 1534, 1534, 1534, 1534, 1534, 1534, 1534, 1534, 1534, 4307, 4307, 4307, 1534, 1534, 1534, 1534, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 177, 4307, 4307, 4307, 4307, 4307, 177, 177, 3835, 177, 4307, 4307, 4307, 4307, 4307, 177, 177, 177, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 177, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 1652, 1652, 1652, 1652, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 3894, 1829, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 1652, 4307, 3894, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 1711, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 1888, 1888, 1888, 1888, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 1829, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 1888, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 2006, 4307, 1947, 1947, 1947, 1947, 4307, 4307, 4307, 4307, 4307, 1947, 1947, 1947, 1947, 4307, 1711, 1711, 4307, 4307, 1770, 4307, 4307, 4307, 4307, 1947, 1947, 1947, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 2006, 2006, 2006, 2006, 4307, 4307, 4307, 4307, 4307, 2006, 2006, 2006, 2006, 4307, 4307, 4307, 4307, 3894, 4307, 4307, 4307, 4307, 4307, 2006, 2006, 2006, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 2065, 2065, 2065, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 1711, 4307, 1711, 1711, 4307, 4307, 1770, 4307, 4307, 4307, 4307, 2065, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 2124, 2124, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 1711, 4307, 1711, 1711, 4307, 4307, 1770, 4307, 4307, 4307, 4307, 2124, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2301, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 4189, 4189, 4189, 4189, 4189, 4189, 4189, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 2242, 4307, 4307, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 2301, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 1357, 4307, 4307, 4307, 4307, 4307, 4307, 2478, 1357, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 2419, 2419, 2419, 2419, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 1357, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4248, 4307, 2596, 2596, 2596, 2596, 4307, 4307, 4307, 4307, 4307, 2596, 2596, 2596, 2596, 2596, 2596, 2596, 2596, 2596, 2596, 2596, 4307, 4307, 4307, 2596, 2596, 2596, 2596, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 2655, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 2714, 2714, 2714, 2714, 4307, 4307, 4307, 4307, 4307, 2714, 2714, 2714, 2714, 2714, 2714, 2714, 2714, 2714, 2714, 2714, 4307, 4307, 4307, 2714, 2714, 2714, 2714, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 0, 59, 118, 177, 236, 295, 354, 413, 472, 177, 177, 531, 590, 649, 708, 708, 708, 767, 177, 177, 826, 885, 944, 944, 944, 944, 944, 944, 944, 944, 944, 944, 944, 1003, 59, 1062, 944, 1121, 944, 1180, 1239, 177, 1298, 944, 1357, 2832, 2891, 2950, 3009, 3068, 3127, 3186, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 59, 59, 59, 59, 59, 59, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 944, 944, 944, 944, 944, 944, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 944, 944, 944, 59, 944, 944, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 944, 944, 944, 944, 944, 59, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 944, 944, 59, 59, 59, 59, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 944, 944, 944, 944, 59, 59, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 59, 944, 59, 59, 59, 59, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 944, 944, 944, 4307, 944, 944, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 944, 944, 944, 944, 944, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 944, 944, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 944, 944, 944, 944, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 944, 4307, 4307, 4307, 4307, 4307, 4307, 3599, 3599, 3599, 3599, 3599, 3599, 4307, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3658, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3717, 3717, 3717, 3717, 3717, 3717, 3717, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 3599, 3599, 3599, 3599, 3599, 3599, 1475, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3658, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 4307, 4307, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3599, 3717, 3717, 3717, 3717, 3717, 3717, 3717, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 3599, 3599, 3599, 3599, 3599, 3599, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 1534, 1534, 1534, 1534, 1534, 1534, 1534, 1534, 1534, 1534, 1534, 4307, 4307, 4307, 1534, 1534, 1534, 1534, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 1357, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 3953, 3953, 4307, 4307, 1888, 1888, 1888, 1888, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 1888, 1888, 1888, 1888, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 2124, 2124, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 2065, 2065, 2065, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 1947, 1947, 1947, 1947, 4307, 4307, 4307, 4307, 4307, 1947, 1947, 1947, 1947, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 1947, 1947, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 2242, 2242, 2242, 2242, 2242, 2242, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 2714, 2714, 2714, 2714, 2714, 2714, 2714, 2714, 2714, 2714, 2714, 4307, 4307, 4307, 2714, 2714, 2714, 2714, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307, 4307];
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17lex__line_2einnerN6recordS3520 = new _M0TPC16string10StringView(".", 0, 1);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17lex__line_2einnerN6recordS3521 = new _M0TPC16string10StringView(".", 0, 1);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17lex__line_2einnerN6recordS3522 = new _M0TPC16string10StringView("extend", 0, 6);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17lex__line_2einnerN6recordS3523 = new _M0TPC16string10StringView("mut", 0, 3);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17lex__line_2einnerN6recordS3524 = new _M0TPC16string10StringView("re\"", 0, 3);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17lex__line_2einnerN6constrS3525 = new _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Expect8Generics(1);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17ends__with__matchN6recordS3076 = new _M0TPC16string10StringView("match", 0, 5);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit20starts__continuationN6recordS3172 = new _M0TPC16string10StringView("(", 0, 1);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit10constructsN13readonlyarrayS3036 = ["if", "else", "while", "for", "guard", "let", "const", "return", "raise", "match", "try", "loop", "defer"];
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit10constructs = _M0MP38bobzhang17codemirror_2dlang6syntax7WordSet3new(_M0FP48bobzhang17codemirror_2dlang6syntax7moonbit10constructsN13readonlyarrayS3036);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit4hangN6recordS3137 = new _M0TPC16string10StringView("while", 0, 5);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit5rulesN6constrS3189 = _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit16ends__unfinished;
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit5rulesN6constrS3190 = _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit20starts__continuation;
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit5rulesN6constrS3191 = _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit21ends__with__condition;
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit5rulesN6constrS3192 = _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit21starts__block__string;
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit5rulesN6constrS3193 = _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit4hang;
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit5rulesN6constrS3194 = _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22ends__with__assignment;
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit45moonbit__line__ends__with__continuation__wordN6recordS3251 = new _M0TPC16string10StringView("is", 0, 2);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit45moonbit__line__ends__with__continuation__wordN6recordS3252 = new _M0TPC16string10StringView("as", 0, 2);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit45moonbit__line__ends__with__continuation__wordN6recordS3253 = new _M0TPC16string10StringView("with", 0, 4);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit45moonbit__line__ends__with__continuation__wordN6recordS3254 = new _M0TPC16string10StringView("else", 0, 4);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit45moonbit__line__ends__with__continuation__wordN6recordS3255 = new _M0TPC16string10StringView("try", 0, 3);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit45moonbit__line__ends__with__continuation__wordN6recordS3256 = new _M0TPC16string10StringView("match", 0, 5);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit45moonbit__line__ends__with__continuation__wordN6recordS3257 = new _M0TPC16string10StringView("if", 0, 2);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit45moonbit__line__ends__with__continuation__wordN6recordS3258 = new _M0TPC16string10StringView("in", 0, 2);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit45moonbit__line__ends__with__continuation__wordN6recordS3259 = new _M0TPC16string10StringView("catch", 0, 5);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit33is__moonbit__plain__comment__lineN6recordS3247 = new _M0TPC16string10StringView("//", 0, 2);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit33is__moonbit__plain__comment__lineN6recordS3248 = new _M0TPC16string10StringView("///", 0, 3);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit40is__moonbit__leading__continuation__lineN6recordS3199 = new _M0TPC16string10StringView("else", 0, 4);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit40is__moonbit__leading__continuation__lineN6recordS3200 = new _M0TPC16string10StringView("catch", 0, 5);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit40is__moonbit__leading__continuation__lineN6recordS3201 = new _M0TPC16string10StringView("noraise", 0, 7);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit40is__moonbit__leading__continuation__lineN6recordS3202 = new _M0TPC16string10StringView("raise", 0, 5);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit40is__moonbit__leading__continuation__lineN6recordS3203 = new _M0TPC16string10StringView("is", 0, 2);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit40is__moonbit__leading__continuation__lineN6recordS3204 = new _M0TPC16string10StringView("as", 0, 2);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit40is__moonbit__leading__continuation__lineN6recordS3205 = new _M0TPC16string10StringView("with", 0, 4);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit40is__moonbit__leading__continuation__lineN6recordS3206 = new _M0TPC16string10StringView("derive", 0, 6);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__foldsN6recordS3310 = new _M0TPC16string10StringView("extern", 0, 6);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__foldsN6recordS3311 = new _M0TPC16string10StringView("declare", 0, 7);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__foldsN6recordS3312 = new _M0TPC16string10StringView("fn", 0, 2);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__foldsN6recordS3313 = new _M0TPC16string10StringView("pub", 0, 3);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__foldsN6recordS3314 = new _M0TPC16string10StringView("priv", 0, 4);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__foldsN6recordS3315 = new _M0TPC16string10StringView("all", 0, 3);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__foldsN6recordS3316 = new _M0TPC16string10StringView("open", 0, 4);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__foldsN6recordS3317 = new _M0TPC16string10StringView("async", 0, 5);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__foldsN6recordS3318 = new _M0TPC16string10StringView("pub", 0, 3);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__foldsN6recordS3319 = new _M0TPC16string10StringView("priv", 0, 4);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__foldsN6recordS3320 = new _M0TPC16string10StringView("async", 0, 5);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__foldsN6recordS3321 = new _M0TPC16string10StringView("all", 0, 3);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__foldsN6recordS3322 = new _M0TPC16string10StringView("open", 0, 4);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__foldsN6recordS3323 = new _M0TPC16string10StringView("impl", 0, 4);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__foldsN6recordS3324 = new _M0TPC16string10StringView("with", 0, 4);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__foldsN6recordS3325 = new _M0TPC16string10StringView("async", 0, 5);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__foldsN6recordS3326 = new _M0TPC16string10StringView("fn", 0, 2);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__foldsN6recordS3327 = new _M0TPC16string10StringView("let", 0, 3);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__foldsN6recordS3328 = new _M0TPC16string10StringView("const", 0, 5);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__foldsN6recordS3329 = new _M0TPC16string10StringView("fn", 0, 2);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__foldsN6recordS3330 = new _M0TPC16string10StringView("extern", 0, 6);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit7outline = _M0MP38bobzhang17codemirror_2dlang6syntax7Outline3new("moonbit", _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__folds);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit7foldingN6constrS3037 = new _M0DTP38bobzhang17codemirror_2dlang6syntax8FoldRule8Brackets("{}[]()");
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit7foldingN6constrS3038 = "///";
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit7foldingN6constrS3039 = new _M0DTP38bobzhang17codemirror_2dlang6syntax8FoldRule12LineComments("//", _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit7foldingN6constrS3038);
var _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit7folding = [_M0FP48bobzhang17codemirror_2dlang6syntax7moonbit7foldingN6constrS3037, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit7foldingN6constrS3039, new _M0DTP38bobzhang17codemirror_2dlang6syntax8FoldRule7Outline(_M0FP48bobzhang17codemirror_2dlang6syntax7moonbit7outline)];
var _M0FP48bobzhang17codemirror_2dlang6syntax4yaml10is__numberN24_2atransition__table__12S3893 = [680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 140, 160, 180, 200, 200, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 660, 200, 200, 200, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 380, 380, 380, 680, 680, 680, 680, 400, 420, 680, 680, 680, 440, 460, 680, 680, 680, 0, 680, 220, 200, 200, 200, 680, 680, 240, 680, 680, 680, 200, 680, 680, 680, 680, 300, 320, 680, 0, 680, 220, 200, 200, 200, 680, 680, 240, 680, 680, 680, 200, 680, 680, 680, 680, 680, 680, 680, 0, 680, 680, 220, 220, 220, 680, 680, 240, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 260, 680, 280, 280, 280, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 280, 280, 280, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 0, 680, 680, 280, 280, 280, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 360, 360, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 340, 340, 340, 340, 340, 340, 340, 680, 680, 680, 340, 340, 680, 680, 680, 680, 680, 20, 680, 680, 340, 340, 340, 340, 340, 340, 340, 680, 680, 680, 340, 340, 680, 680, 680, 680, 680, 40, 680, 680, 360, 360, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 100, 680, 680, 380, 380, 380, 680, 680, 600, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 580, 680, 680, 680, 680, 520, 680, 680, 680, 680, 680, 680, 680, 680, 680, 560, 680, 680, 680, 680, 680, 680, 560, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 520, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 480, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 500, 680, 680, 680, 60, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 540, 680, 680, 680, 680, 680, 80, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 500, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 540, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 620, 680, 640, 640, 640, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 640, 640, 640, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 100, 680, 680, 640, 640, 640, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 680, 380, 380, 380, 680, 680, 680, 680, 400, 680, 680, 680, 680, 440, 680, 680, 680, 680];
var _M0FP48bobzhang17codemirror_2dlang6syntax4yaml7keyword = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3new(0);
var _M0FP48bobzhang17codemirror_2dlang6syntax4yaml6number = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3new(6);
var _M0FP48bobzhang17codemirror_2dlang6syntax4yaml6string = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3new(5);
var _M0FP48bobzhang17codemirror_2dlang6syntax4yaml6escape = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3new(13);
var _M0FP48bobzhang17codemirror_2dlang6syntax4yaml8property = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3new(4);
var _M0FP48bobzhang17codemirror_2dlang6syntax4yaml11punctuation = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3new(9);
var _M0FP48bobzhang17codemirror_2dlang6syntax4yaml6type__ = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3new(3);
var _M0FP48bobzhang17codemirror_2dlang6syntax4yaml7comment = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3new(7);
var _M0FP48bobzhang17codemirror_2dlang6syntax4yaml6anchor = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3add(_M0MP38bobzhang17codemirror_2dlang6syntax3Tag3new(1), 0);
var _M0FP48bobzhang17codemirror_2dlang6syntax4yaml10alias__tag = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3new(1);
var _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line11flow__itemsN6constrS4052 = 58;
var _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line4nodeN6constrS4075 = 58;
var _M0FP48bobzhang17codemirror_2dlang6syntax4yaml4meta = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3new(14);
var _M0FP48bobzhang17codemirror_2dlang6syntax4yaml4modeN6constrS4120 = new _M0DTP38bobzhang17codemirror_2dlang6syntax8FoldRule7Regions("#", "region", "endregion");
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike6escape = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3new(13);
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike6string = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3new(5);
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike7comment = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3new(7);
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12doc__comment = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3add(_M0FP48bobzhang17codemirror_2dlang6syntax6mllike7comment, 2);
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN13readonlyarrayS2613 = ["let", "val"];
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN5tupleS2614 = { _0: _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN13readonlyarrayS2613, _1: 1 };
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN13readonlyarrayS2615 = ["type", "exception"];
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN5tupleS2616 = { _0: _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN13readonlyarrayS2615, _1: 2 };
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN13readonlyarrayS2617 = ["and"];
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN5tupleS2618 = { _0: _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN13readonlyarrayS2617, _1: 3 };
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN13readonlyarrayS2619 = ["rec"];
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN5tupleS2620 = { _0: _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN13readonlyarrayS2619, _1: 4 };
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN5tupleS2621 = { _0: _M0FP48bobzhang17codemirror_2dlang6syntax6mllike16shared__keywords, _1: 0 };
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN13readonlyarrayS2622 = ["module", "class", "method"];
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN5tupleS2623 = { _0: _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN13readonlyarrayS2622, _1: 2 };
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN13readonlyarrayS2624 = ["external"];
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN5tupleS2625 = { _0: _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN13readonlyarrayS2624, _1: 1 };
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN13readonlyarrayS2626 = ["mutable", "private", "virtual", "nonrec"];
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN5tupleS2627 = { _0: _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN13readonlyarrayS2626, _1: 4 };
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN13readonlyarrayS2628 = ["assert", "begin", "constraint", "done", "downto", "for", "function", "initializer", "inherit", "lazy", "match", "new", "object", "sig", "to", "try", "value", "when"];
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN5tupleS2629 = { _0: _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN13readonlyarrayS2628, _1: 0 };
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN13readonlyarrayS2630 = ["asr", "land", "lor", "lsl", "lsr", "lxor", "mod", "or"];
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN5tupleS2631 = { _0: _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN13readonlyarrayS2630, _1: 5 };
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN13readonlyarrayS2632 = ["int", "float", "bool", "char", "string", "unit", "bytes", "list", "array", "option", "exn", "ref"];
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN5tupleS2633 = { _0: _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN13readonlyarrayS2632, _1: 6 };
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN13readonlyarrayS2634 = ["raise", "raise_notrace", "failwith", "invalid_arg", "ignore", "fst", "snd", "not", "exit", "print_string", "print_endline", "print_int", "print_newline", "string_of_int", "int_of_string"];
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN5tupleS2635 = { _0: _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN13readonlyarrayS2634, _1: 7 };
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN13readonlyarrayS2636 = [_M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN5tupleS2614, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN5tupleS2616, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN5tupleS2618, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN5tupleS2620, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN5tupleS2621, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN5tupleS2623, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN5tupleS2625, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN5tupleS2627, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN5tupleS2629, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN5tupleS2631, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN5tupleS2633, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN5tupleS2635];
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__words = _M0MP38bobzhang17codemirror_2dlang6syntax7WordMap3newGRP48bobzhang17codemirror_2dlang6syntax6mllike4WordE(_M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__wordsN13readonlyarrayS2636);
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike10sml__wordsN13readonlyarrayS2637 = ["let", "val", "fun"];
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike10sml__wordsN5tupleS2638 = { _0: _M0FP48bobzhang17codemirror_2dlang6syntax6mllike10sml__wordsN13readonlyarrayS2637, _1: 1 };
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike10sml__wordsN13readonlyarrayS2639 = ["type", "exception"];
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike10sml__wordsN5tupleS2640 = { _0: _M0FP48bobzhang17codemirror_2dlang6syntax6mllike10sml__wordsN13readonlyarrayS2639, _1: 2 };
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike10sml__wordsN13readonlyarrayS2641 = ["and"];
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike10sml__wordsN5tupleS2642 = { _0: _M0FP48bobzhang17codemirror_2dlang6syntax6mllike10sml__wordsN13readonlyarrayS2641, _1: 3 };
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike10sml__wordsN13readonlyarrayS2643 = ["rec"];
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike10sml__wordsN5tupleS2644 = { _0: _M0FP48bobzhang17codemirror_2dlang6syntax6mllike10sml__wordsN13readonlyarrayS2643, _1: 4 };
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike10sml__wordsN5tupleS2645 = { _0: _M0FP48bobzhang17codemirror_2dlang6syntax6mllike16shared__keywords, _1: 0 };
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike10sml__wordsN13readonlyarrayS2646 = ["fn"];
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike10sml__wordsN5tupleS2647 = { _0: _M0FP48bobzhang17codemirror_2dlang6syntax6mllike10sml__wordsN13readonlyarrayS2646, _1: 0 };
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike10sml__wordsN13readonlyarrayS2648 = ["datatype", "abstype", "eqtype", "structure", "signature", "functor"];
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike10sml__wordsN5tupleS2649 = { _0: _M0FP48bobzhang17codemirror_2dlang6syntax6mllike10sml__wordsN13readonlyarrayS2648, _1: 2 };
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike10sml__wordsN13readonlyarrayS2650 = ["andalso", "case", "handle", "infix", "infixr", "local", "nonfix", "op", "orelse", "raise", "withtype", "sharing", "sig", "where"];
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike10sml__wordsN5tupleS2651 = { _0: _M0FP48bobzhang17codemirror_2dlang6syntax6mllike10sml__wordsN13readonlyarrayS2650, _1: 0 };
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike10sml__wordsN13readonlyarrayS2652 = ["int", "real", "string", "char", "bool", "unit", "list", "option", "exn"];
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike10sml__wordsN5tupleS2653 = { _0: _M0FP48bobzhang17codemirror_2dlang6syntax6mllike10sml__wordsN13readonlyarrayS2652, _1: 6 };
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike10sml__wordsN13readonlyarrayS2654 = ["div", "mod", "o", "before"];
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike10sml__wordsN5tupleS2655 = { _0: _M0FP48bobzhang17codemirror_2dlang6syntax6mllike10sml__wordsN13readonlyarrayS2654, _1: 5 };
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike10sml__wordsN13readonlyarrayS2656 = [_M0FP48bobzhang17codemirror_2dlang6syntax6mllike10sml__wordsN5tupleS2638, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike10sml__wordsN5tupleS2640, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike10sml__wordsN5tupleS2642, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike10sml__wordsN5tupleS2644, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike10sml__wordsN5tupleS2645, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike10sml__wordsN5tupleS2647, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike10sml__wordsN5tupleS2649, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike10sml__wordsN5tupleS2651, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike10sml__wordsN5tupleS2653, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike10sml__wordsN5tupleS2655];
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike10sml__words = _M0MP38bobzhang17codemirror_2dlang6syntax7WordMap3newGRP48bobzhang17codemirror_2dlang6syntax6mllike4WordE(_M0FP48bobzhang17codemirror_2dlang6syntax6mllike10sml__wordsN13readonlyarrayS2656);
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN13readonlyarrayS2589 = ["let", "val"];
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN5tupleS2590 = { _0: _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN13readonlyarrayS2589, _1: 1 };
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN13readonlyarrayS2591 = ["type", "exception"];
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN5tupleS2592 = { _0: _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN13readonlyarrayS2591, _1: 2 };
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN13readonlyarrayS2593 = ["and"];
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN5tupleS2594 = { _0: _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN13readonlyarrayS2593, _1: 3 };
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN13readonlyarrayS2595 = ["rec"];
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN5tupleS2596 = { _0: _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN13readonlyarrayS2595, _1: 4 };
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN5tupleS2597 = { _0: _M0FP48bobzhang17codemirror_2dlang6syntax6mllike16shared__keywords, _1: 0 };
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN13readonlyarrayS2598 = ["member", "override", "abstract", "default", "use", "let!", "use!"];
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN5tupleS2599 = { _0: _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN13readonlyarrayS2598, _1: 1 };
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN13readonlyarrayS2600 = ["module", "namespace", "interface", "class", "inherit", "new"];
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN5tupleS2601 = { _0: _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN13readonlyarrayS2600, _1: 2 };
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN13readonlyarrayS2602 = ["mutable", "inline", "private", "internal", "public", "static"];
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN5tupleS2603 = { _0: _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN13readonlyarrayS2602, _1: 4 };
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN13readonlyarrayS2604 = ["and"];
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN5tupleS2605 = { _0: _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN13readonlyarrayS2604, _1: 3 };
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN13readonlyarrayS2606 = ["assert", "base", "begin", "delegate", "do!", "done", "downcast", "downto", "elif", "extern", "finally", "for", "function", "global", "lazy", "match", "match!", "null", "return", "return!", "select", "to", "try", "upcast", "void", "when", "yield", "yield!", "const", "fixed", "sig"];
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN5tupleS2607 = { _0: _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN13readonlyarrayS2606, _1: 0 };
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN13readonlyarrayS2608 = ["not", "raise", "failwith", "printfn", "printf", "sprintf", "ignore"];
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN5tupleS2609 = { _0: _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN13readonlyarrayS2608, _1: 7 };
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN13readonlyarrayS2610 = ["int", "string", "float", "bool", "char", "unit", "obj", "byte", "decimal", "list", "seq", "option", "List", "Seq", "Map", "Set", "Option", "Array", "Async"];
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN5tupleS2611 = { _0: _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN13readonlyarrayS2610, _1: 6 };
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN13readonlyarrayS2612 = [_M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN5tupleS2590, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN5tupleS2592, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN5tupleS2594, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN5tupleS2596, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN5tupleS2597, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN5tupleS2599, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN5tupleS2601, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN5tupleS2603, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN5tupleS2605, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN5tupleS2607, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN5tupleS2609, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN5tupleS2611];
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__words = _M0MP38bobzhang17codemirror_2dlang6syntax7WordMap3newGRP48bobzhang17codemirror_2dlang6syntax6mllike4WordE(_M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__wordsN13readonlyarrayS2612);
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike8operator = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3new(8);
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike6quotedN6recordS2764 = new _M0TPC16string10StringView("\"\"", 0, 2);
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12resume__lineN6recordS2794 = new _M0TPC16string10StringView("\"", 0, 1);
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12resume__lineN6recordS2795 = new _M0TPC16string10StringView("\"\"\"", 0, 3);
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12resume__lineN6recordS2796 = new _M0TPC16string10StringView("\"", 0, 1);
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike8variable = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3new(1);
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike7keyword = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3new(0);
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike9attribute = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3new(11);
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike6type__ = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3new(3);
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike4meta = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3new(14);
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike7specialN6recordS2807 = new _M0TPC16string10StringView("//", 0, 2);
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike7specialN6recordS2808 = new _M0TPC16string10StringView("///", 0, 3);
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike7specialN6recordS2809 = new _M0TPC16string10StringView("\"\"\"", 0, 3);
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike7specialN6recordS2810 = new _M0TPC16string10StringView("\"\"\"", 0, 3);
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike7specialN6recordS2811 = new _M0TPC16string10StringView("@\"", 0, 2);
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike7specialN6recordS2812 = new _M0TPC16string10StringView("\"", 0, 1);
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike7specialN6recordS2813 = new _M0TPC16string10StringView("#\"", 0, 2);
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike7specialN6recordS2814 = new _M0TPC16string10StringView("\"", 0, 1);
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike6number = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3new(6);
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike11punctuation = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3new(9);
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike8function = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3new(2);
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike14tokenize__lineN24_2atransition__table__41S2877 = [1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 74, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 111, 1924, 111, 1924, 1924, 1924, 111, 111, 1924, 111, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1332, 1332, 1332, 1332, 1332, 1369, 1332, 1332, 1332, 1332, 1332, 1332, 1332, 1332, 1332, 1332, 851, 851, 851, 851, 851, 851, 851, 851, 1332, 1406, 851, 851, 851, 851, 851, 1332, 1332, 1443, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 777, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 296, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 111, 1924, 111, 1924, 1924, 1924, 111, 111, 1924, 740, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 518, 407, 407, 407, 407, 1924, 1221, 1147, 555, 1924, 555, 1258, 1295, 1924, 1924, 407, 1221, 1258, 555, 1295, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 518, 407, 407, 407, 407, 1924, 1924, 1147, 555, 1924, 555, 1924, 1924, 1924, 1924, 407, 1924, 1924, 555, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 481, 1924, 1924, 444, 1924, 1924, 1924, 1924, 1924, 1924, 444, 444, 444, 444, 444, 444, 444, 444, 444, 444, 444, 444, 1924, 1924, 444, 444, 444, 444, 444, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 518, 518, 518, 518, 1924, 1924, 1147, 555, 1924, 555, 1924, 1924, 1924, 1924, 518, 1924, 1924, 555, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 555, 1924, 555, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 555, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 592, 592, 592, 592, 1924, 1924, 1924, 555, 1924, 555, 1924, 1924, 1924, 1924, 592, 1924, 1924, 555, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 629, 629, 629, 629, 629, 629, 629, 629, 1924, 555, 1924, 1924, 1924, 1924, 629, 629, 1924, 555, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 666, 666, 666, 1924, 1924, 1924, 1924, 555, 1924, 555, 1924, 1924, 1924, 1924, 666, 1924, 1924, 555, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 703, 703, 1924, 1924, 1924, 1924, 1924, 555, 1924, 555, 1924, 1924, 1924, 1924, 703, 1924, 1924, 555, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 111, 1924, 111, 1924, 1924, 1924, 111, 111, 1924, 111, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 814, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 962, 1924, 1924, 1924, 1924, 1924, 1924, 999, 999, 999, 999, 999, 999, 999, 999, 999, 999, 999, 999, 1924, 1924, 999, 999, 999, 999, 999, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 925, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 999, 1924, 1924, 1924, 1924, 1924, 1924, 999, 999, 999, 999, 999, 1036, 999, 999, 999, 999, 999, 999, 1924, 1924, 999, 999, 999, 999, 999, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 999, 1924, 1924, 1924, 1924, 1924, 1924, 999, 999, 999, 999, 999, 999, 999, 999, 999, 999, 999, 999, 1924, 1924, 999, 999, 999, 999, 999, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 999, 1924, 1924, 1924, 1924, 1924, 1924, 999, 999, 999, 999, 999, 999, 999, 999, 999, 999, 999, 999, 1924, 1924, 999, 999, 999, 999, 999, 1924, 1924, 1924, 1924, 1924, 0, 37, 74, 111, 148, 111, 185, 222, 259, 111, 111, 296, 333, 370, 407, 407, 407, 444, 444, 444, 444, 444, 444, 444, 444, 259, 37, 444, 444, 444, 444, 444, 259, 259, 1110, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 37, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1184, 1924, 1924, 592, 592, 592, 592, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 592, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 592, 592, 592, 592, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 592, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 703, 703, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 703, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 666, 666, 666, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 666, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 629, 629, 629, 629, 629, 629, 629, 629, 1924, 1924, 1924, 1924, 1924, 1924, 629, 629, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 888, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 999, 999, 999, 999, 999, 999, 999, 999, 1924, 1924, 999, 999, 999, 999, 999, 1924, 1924, 1924, 1924, 1924, 1924, 1332, 1332, 1332, 1332, 1332, 1332, 1332, 1332, 1332, 1332, 1332, 1332, 1480, 1480, 1480, 1480, 1332, 1332, 1332, 1332, 1332, 1332, 1332, 1332, 1332, 1332, 1332, 1332, 1517, 1554, 1591, 1332, 1332, 1443, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1332, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 888, 1924, 1924, 1924, 1924, 1924, 1924, 1887, 1887, 1887, 1887, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 888, 1924, 1924, 1924, 1924, 1924, 1924, 1813, 1813, 1813, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 888, 1924, 1924, 1924, 1924, 1924, 1924, 1665, 1665, 1665, 1665, 1665, 1665, 1665, 1665, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1665, 1924, 1924, 1924, 1702, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 888, 1924, 1924, 1924, 1924, 1924, 1924, 1628, 1628, 1628, 1628, 1628, 1628, 1628, 1628, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1628, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1332, 1332, 1332, 1332, 1332, 1332, 1332, 1332, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1332, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1776, 1776, 1776, 1776, 1776, 1776, 1776, 1776, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1776, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1739, 1739, 1739, 1739, 1739, 1739, 1739, 1739, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1739, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1739, 1739, 1739, 1739, 1739, 1739, 1739, 1739, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1739, 1924, 1924, 1924, 1924, 1332, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1628, 1628, 1628, 1628, 1628, 1628, 1628, 1628, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1628, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1850, 1850, 1850, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1332, 1332, 1332, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1332, 1332, 1332, 1332, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924, 1924];
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike14tokenize__lineN6recordS2878 = new _M0TPC16string10StringView(".", 0, 1);
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike14tokenize__lineN6recordS2879 = new _M0TPC16string10StringView("!", 0, 1);
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike14tokenize__lineN6recordS2880 = new _M0TPC16string10StringView("..", 0, 2);
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike14tokenize__lineN6recordS2881 = new _M0TPC16string10StringView(".", 0, 1);
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike14tokenize__lineN6recordS2882 = new _M0TPC16string10StringView(":", 0, 1);
var _M0FP48bobzhang17codemirror_2dlang6syntax6mllike14tokenize__lineN6recordS2883 = new _M0TPC16string10StringView("\"", 0, 1);
const _bind = [{ _0: "moonbit", _1: _M0MP38bobzhang17codemirror_2dlang6syntax4Mode9tokenizerGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateE(_M0FP48bobzhang17codemirror_2dlang6syntax7moonbit4mode(undefined)) }, { _0: "ocaml", _1: _M0MP38bobzhang17codemirror_2dlang6syntax4Mode9tokenizerGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateE(_M0FP48bobzhang17codemirror_2dlang6syntax6mllike4mode(undefined)) }, { _0: "yaml", _1: _M0MP38bobzhang17codemirror_2dlang6syntax4Mode9tokenizerGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateE(_M0FP48bobzhang17codemirror_2dlang6syntax4yaml4mode()) }];
var _M0FP219moonbit_2dcommunity29treesitter_2dlint_2dhighlight10tokenizers = _M0MPB3Map3MapGsRP38bobzhang17codemirror_2dlang6syntax9TokenizerE(new _M0TPB9ArrayViewGUsRP38bobzhang17codemirror_2dlang6syntax9TokenizerEE(_bind, 0, 3), undefined);
function _M0MPC16string10StringView12unsafe__view(self, start, end) {
  return new _M0TPC16string10StringView(self.str, self.start + start | 0, self.start + end | 0);
}
function _M0FPB13consume4__acc(acc, input) {
  const _p = (acc >>> 0) + ((Math.imul(input, -1028477379) | 0) >>> 0) | 0;
  return Math.imul(_p << 17 | (_p >>> 15 | 0), 668265263) | 0;
}
function _M0MPB6Hasher8consume4(self, input) {
  self.acc = _M0FPB13consume4__acc(self.acc, input);
}
function _M0MPB6Hasher13combine__uint(self, value) {
  self.acc = (self.acc >>> 0) + (4 >>> 0) | 0;
  _M0MPB6Hasher8consume4(self, value);
}
function _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGkEE(dst, dst_offset, src, src_offset, len) {
  if (dst === src && dst_offset < src_offset) {
    let _tmp = 0;
    while (true) {
      const i = _tmp;
      if (i < len) {
        const _tmp$2 = dst_offset + i | 0;
        const _tmp$3 = src_offset + i | 0;
        if (_tmp$2 >>> 0 < dst.length) {
          dst[_tmp$2] = _tmp$3 >>> 0 < src.length ? src[_tmp$3] : $oob();
        } else {
          $oob();
        }
        _tmp = i + 1 | 0;
        continue;
      } else {
        return;
      }
    }
  } else {
    let _tmp = len - 1 | 0;
    let _tmp$2 = len > 0;
    while (true) {
      const i = _tmp;
      const _more = _tmp$2;
      if (_more) {
        const _tmp$3 = dst_offset + i | 0;
        const _tmp$4 = src_offset + i | 0;
        if (_tmp$3 >>> 0 < dst.length) {
          dst[_tmp$3] = _tmp$4 >>> 0 < src.length ? src[_tmp$4] : $oob();
        } else {
          $oob();
        }
        _tmp = i - 1 | 0;
        _tmp$2 = i > 0;
        continue;
      } else {
        return;
      }
    }
  }
}
function _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGRPC16string10StringViewEE(dst, dst_offset, src, src_offset, len) {
  if (dst === src && dst_offset < src_offset) {
    let _tmp = 0;
    while (true) {
      const i = _tmp;
      if (i < len) {
        const _tmp$2 = dst_offset + i | 0;
        const _tmp$3 = src_offset + i | 0;
        if (_tmp$2 >>> 0 < dst.length) {
          dst[_tmp$2] = _tmp$3 >>> 0 < src.length ? src[_tmp$3] : $oob();
        } else {
          $oob();
        }
        _tmp = i + 1 | 0;
        continue;
      } else {
        return;
      }
    }
  } else {
    let _tmp = len - 1 | 0;
    let _tmp$2 = len > 0;
    while (true) {
      const i = _tmp;
      const _more = _tmp$2;
      if (_more) {
        const _tmp$3 = dst_offset + i | 0;
        const _tmp$4 = src_offset + i | 0;
        if (_tmp$3 >>> 0 < dst.length) {
          dst[_tmp$3] = _tmp$4 >>> 0 < src.length ? src[_tmp$4] : $oob();
        } else {
          $oob();
        }
        _tmp = i - 1 | 0;
        _tmp$2 = i > 0;
        continue;
      } else {
        return;
      }
    }
  }
}
function _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGRP38bobzhang17codemirror_2dlang6syntax3TagEE(dst, dst_offset, src, src_offset, len) {
  if (dst === src && dst_offset < src_offset) {
    let _tmp = 0;
    while (true) {
      const i = _tmp;
      if (i < len) {
        const _tmp$2 = dst_offset + i | 0;
        const _tmp$3 = src_offset + i | 0;
        if (_tmp$2 >>> 0 < dst.length) {
          dst[_tmp$2] = _tmp$3 >>> 0 < src.length ? src[_tmp$3] : $oob();
        } else {
          $oob();
        }
        _tmp = i + 1 | 0;
        continue;
      } else {
        return;
      }
    }
  } else {
    let _tmp = len - 1 | 0;
    let _tmp$2 = len > 0;
    while (true) {
      const i = _tmp;
      const _more = _tmp$2;
      if (_more) {
        const _tmp$3 = dst_offset + i | 0;
        const _tmp$4 = src_offset + i | 0;
        if (_tmp$3 >>> 0 < dst.length) {
          dst[_tmp$3] = _tmp$4 >>> 0 < src.length ? src[_tmp$4] : $oob();
        } else {
          $oob();
        }
        _tmp = i - 1 | 0;
        _tmp$2 = i > 0;
        continue;
      } else {
        return;
      }
    }
  }
}
function _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateEE(dst, dst_offset, src, src_offset, len) {
  if (dst === src && dst_offset < src_offset) {
    let _tmp = 0;
    while (true) {
      const i = _tmp;
      if (i < len) {
        const _tmp$2 = dst_offset + i | 0;
        const _tmp$3 = src_offset + i | 0;
        if (_tmp$2 >>> 0 < dst.length) {
          dst[_tmp$2] = _tmp$3 >>> 0 < src.length ? src[_tmp$3] : $oob();
        } else {
          $oob();
        }
        _tmp = i + 1 | 0;
        continue;
      } else {
        return;
      }
    }
  } else {
    let _tmp = len - 1 | 0;
    let _tmp$2 = len > 0;
    while (true) {
      const i = _tmp;
      const _more = _tmp$2;
      if (_more) {
        const _tmp$3 = dst_offset + i | 0;
        const _tmp$4 = src_offset + i | 0;
        if (_tmp$3 >>> 0 < dst.length) {
          dst[_tmp$3] = _tmp$4 >>> 0 < src.length ? src[_tmp$4] : $oob();
        } else {
          $oob();
        }
        _tmp = i - 1 | 0;
        _tmp$2 = i > 0;
        continue;
      } else {
        return;
      }
    }
  }
}
function _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGRP48bobzhang17codemirror_2dlang6syntax6mllike4WordEE(dst, dst_offset, src, src_offset, len) {
  if (dst === src && dst_offset < src_offset) {
    let _tmp = 0;
    while (true) {
      const i = _tmp;
      if (i < len) {
        const _tmp$2 = dst_offset + i | 0;
        const _tmp$3 = src_offset + i | 0;
        if (_tmp$2 >>> 0 < dst.length) {
          dst[_tmp$2] = _tmp$3 >>> 0 < src.length ? src[_tmp$3] : $oob();
        } else {
          $oob();
        }
        _tmp = i + 1 | 0;
        continue;
      } else {
        return;
      }
    }
  } else {
    let _tmp = len - 1 | 0;
    let _tmp$2 = len > 0;
    while (true) {
      const i = _tmp;
      const _more = _tmp$2;
      if (_more) {
        const _tmp$3 = dst_offset + i | 0;
        const _tmp$4 = src_offset + i | 0;
        if (_tmp$3 >>> 0 < dst.length) {
          dst[_tmp$3] = _tmp$4 >>> 0 < src.length ? src[_tmp$4] : $oob();
        } else {
          $oob();
        }
        _tmp = i - 1 | 0;
        _tmp$2 = i > 0;
        continue;
      } else {
        return;
      }
    }
  }
}
function _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGiEE(dst, dst_offset, src, src_offset, len) {
  if (dst === src && dst_offset < src_offset) {
    let _tmp = 0;
    while (true) {
      const i = _tmp;
      if (i < len) {
        const _tmp$2 = dst_offset + i | 0;
        const _tmp$3 = src_offset + i | 0;
        if (_tmp$2 >>> 0 < dst.length) {
          dst[_tmp$2] = _tmp$3 >>> 0 < src.length ? src[_tmp$3] : $oob();
        } else {
          $oob();
        }
        _tmp = i + 1 | 0;
        continue;
      } else {
        return;
      }
    }
  } else {
    let _tmp = len - 1 | 0;
    let _tmp$2 = len > 0;
    while (true) {
      const i = _tmp;
      const _more = _tmp$2;
      if (_more) {
        const _tmp$3 = dst_offset + i | 0;
        const _tmp$4 = src_offset + i | 0;
        if (_tmp$3 >>> 0 < dst.length) {
          dst[_tmp$3] = _tmp$4 >>> 0 < src.length ? src[_tmp$4] : $oob();
        } else {
          $oob();
        }
        _tmp = i - 1 | 0;
        _tmp$2 = i > 0;
        continue;
      } else {
        return;
      }
    }
  }
}
function _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGuEE(dst, dst_offset, src, src_offset, len) {
  if (dst === src && dst_offset < src_offset) {
    let _tmp = 0;
    while (true) {
      const i = _tmp;
      if (i < len) {
        const _tmp$2 = dst_offset + i | 0;
        const _tmp$3 = src_offset + i | 0;
        if (_tmp$2 >>> 0 < dst.length) {
          dst[_tmp$2] = _tmp$3 >>> 0 < src.length ? src[_tmp$3] : $oob();
        } else {
          $oob();
        }
        _tmp = i + 1 | 0;
        continue;
      } else {
        return;
      }
    }
  } else {
    let _tmp = len - 1 | 0;
    let _tmp$2 = len > 0;
    while (true) {
      const i = _tmp;
      const _more = _tmp$2;
      if (_more) {
        const _tmp$3 = dst_offset + i | 0;
        const _tmp$4 = src_offset + i | 0;
        if (_tmp$3 >>> 0 < dst.length) {
          dst[_tmp$3] = _tmp$4 >>> 0 < src.length ? src[_tmp$4] : $oob();
        } else {
          $oob();
        }
        _tmp = i - 1 | 0;
        _tmp$2 = i > 0;
        continue;
      } else {
        return;
      }
    }
  }
}
function _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGRP38bobzhang17codemirror_2dlang6syntax9TokenTypeEE(dst, dst_offset, src, src_offset, len) {
  if (dst === src && dst_offset < src_offset) {
    let _tmp = 0;
    while (true) {
      const i = _tmp;
      if (i < len) {
        const _tmp$2 = dst_offset + i | 0;
        const _tmp$3 = src_offset + i | 0;
        if (_tmp$2 >>> 0 < dst.length) {
          dst[_tmp$2] = _tmp$3 >>> 0 < src.length ? src[_tmp$3] : $oob();
        } else {
          $oob();
        }
        _tmp = i + 1 | 0;
        continue;
      } else {
        return;
      }
    }
  } else {
    let _tmp = len - 1 | 0;
    let _tmp$2 = len > 0;
    while (true) {
      const i = _tmp;
      const _more = _tmp$2;
      if (_more) {
        const _tmp$3 = dst_offset + i | 0;
        const _tmp$4 = src_offset + i | 0;
        if (_tmp$3 >>> 0 < dst.length) {
          dst[_tmp$3] = _tmp$4 >>> 0 < src.length ? src[_tmp$4] : $oob();
        } else {
          $oob();
        }
        _tmp = i - 1 | 0;
        _tmp$2 = i > 0;
        continue;
      } else {
        return;
      }
    }
  }
}
function _M0MPB18UninitializedArray12unsafe__blitGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(dst, dst_offset, src, src_offset, len) {
  _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGRPC16string10StringViewEE(dst, dst_offset, src, src_offset, len);
}
function _M0MPB18UninitializedArray12unsafe__blitGkE(dst, dst_offset, src, src_offset, len) {
  _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGkEE(dst, dst_offset, src, src_offset, len);
}
function _M0MPB18UninitializedArray12unsafe__blitGRP38bobzhang17codemirror_2dlang6syntax3TagE(dst, dst_offset, src, src_offset, len) {
  _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGRP38bobzhang17codemirror_2dlang6syntax3TagEE(dst, dst_offset, src, src_offset, len);
}
function _M0MPB18UninitializedArray12unsafe__blitGRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateE(dst, dst_offset, src, src_offset, len) {
  _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateEE(dst, dst_offset, src, src_offset, len);
}
function _M0MPB18UninitializedArray12unsafe__blitGRP48bobzhang17codemirror_2dlang6syntax6mllike4WordE(dst, dst_offset, src, src_offset, len) {
  _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGRP48bobzhang17codemirror_2dlang6syntax6mllike4WordEE(dst, dst_offset, src, src_offset, len);
}
function _M0MPB18UninitializedArray12unsafe__blitGiE(dst, dst_offset, src, src_offset, len) {
  _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGiEE(dst, dst_offset, src, src_offset, len);
}
function _M0MPB18UninitializedArray12unsafe__blitGuE(dst, dst_offset, src, src_offset, len) {
  _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGuEE(dst, dst_offset, src, src_offset, len);
}
function _M0MPB18UninitializedArray23unsafe__make__and__blitGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(src, allocate_len, src_offset, dst_offset, blit_len) {
  const dst = new Array(allocate_len);
  _M0MPB18UninitializedArray12unsafe__blitGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(dst, dst_offset, src, src_offset, blit_len);
  return dst;
}
function _M0MPB18UninitializedArray23unsafe__make__and__blitGkE(src, allocate_len, src_offset, dst_offset, blit_len) {
  const dst = new Array(allocate_len);
  _M0MPB18UninitializedArray12unsafe__blitGkE(dst, dst_offset, src, src_offset, blit_len);
  return dst;
}
function _M0MPB18UninitializedArray23unsafe__make__and__blitGRP38bobzhang17codemirror_2dlang6syntax3TagE(src, allocate_len, src_offset, dst_offset, blit_len) {
  const dst = new Array(allocate_len);
  _M0MPB18UninitializedArray12unsafe__blitGRP38bobzhang17codemirror_2dlang6syntax3TagE(dst, dst_offset, src, src_offset, blit_len);
  return dst;
}
function _M0MPB18UninitializedArray23unsafe__make__and__blitGRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateE(src, allocate_len, src_offset, dst_offset, blit_len) {
  const dst = new Array(allocate_len);
  _M0MPB18UninitializedArray12unsafe__blitGRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateE(dst, dst_offset, src, src_offset, blit_len);
  return dst;
}
function _M0MPB18UninitializedArray23unsafe__make__and__blitGRP48bobzhang17codemirror_2dlang6syntax6mllike4WordE(src, allocate_len, src_offset, dst_offset, blit_len) {
  const dst = new Array(allocate_len);
  _M0MPB18UninitializedArray12unsafe__blitGRP48bobzhang17codemirror_2dlang6syntax6mllike4WordE(dst, dst_offset, src, src_offset, blit_len);
  return dst;
}
function _M0MPB18UninitializedArray23unsafe__make__and__blitGiE(src, allocate_len, src_offset, dst_offset, blit_len) {
  const dst = new Array(allocate_len);
  _M0MPB18UninitializedArray12unsafe__blitGiE(dst, dst_offset, src, src_offset, blit_len);
  return dst;
}
function _M0MPB18UninitializedArray23unsafe__make__and__blitGuE(src, allocate_len, src_offset, dst_offset, blit_len) {
  const dst = new Array(allocate_len);
  _M0MPB18UninitializedArray12unsafe__blitGuE(dst, dst_offset, src, src_offset, blit_len);
  return dst;
}
function _M0MPB13StringBuilder13write__objectGiE(self, obj) {
  _M0IP016_24default__implPB4Show6outputGiE(obj, { self: self, method_table: _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger });
}
function _M0MPB13StringBuilder13write__objectGsE(self, obj) {
  _M0IP016_24default__implPB4Show6outputGsE(obj, { self: self, method_table: _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger });
}
function _M0MPB13StringBuilder13write__objectGdE(self, obj) {
  _M0IP016_24default__implPB4Show6outputGdE(obj, { self: self, method_table: _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger });
}
function _M0MPB18UninitializedArray23make__and__blit_2einnerGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(src, allocate_len, len, src_offset, dst_offset) {
  let _tmp;
  if (allocate_len >= 0) {
    let _tmp$2;
    if (len >= 0) {
      let _tmp$3;
      const _p = src.length;
      if (src_offset >= 0 && src_offset <= (_p - len | 0)) {
        _tmp$3 = dst_offset >= 0 && dst_offset <= (allocate_len - len | 0);
      } else {
        _tmp$3 = false;
      }
      _tmp$2 = _tmp$3;
    } else {
      _tmp$2 = false;
    }
    _tmp = _tmp$2;
  } else {
    _tmp = false;
  }
  if (_tmp) {
    return _M0MPB18UninitializedArray23unsafe__make__and__blitGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(src, allocate_len, src_offset, dst_offset, len);
  } else {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p = "bounds check failed: allocate_len = ";
    _string_builder.val = `${_string_builder.val}${_p}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, allocate_len);
    const _p$2 = ", src_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src_offset);
    const _p$3 = ", dst_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$3}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, dst_offset);
    const _p$4 = ", len = ";
    _string_builder.val = `${_string_builder.val}${_p$4}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, len);
    const _p$5 = ", src.length = ";
    _string_builder.val = `${_string_builder.val}${_p$5}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src.length);
    return $panic(_string_builder.val);
  }
}
function _M0MPB18UninitializedArray23make__and__blit_2einnerGkE(src, allocate_len, len, src_offset, dst_offset) {
  let _tmp;
  if (allocate_len >= 0) {
    let _tmp$2;
    if (len >= 0) {
      let _tmp$3;
      const _p = src.length;
      if (src_offset >= 0 && src_offset <= (_p - len | 0)) {
        _tmp$3 = dst_offset >= 0 && dst_offset <= (allocate_len - len | 0);
      } else {
        _tmp$3 = false;
      }
      _tmp$2 = _tmp$3;
    } else {
      _tmp$2 = false;
    }
    _tmp = _tmp$2;
  } else {
    _tmp = false;
  }
  if (_tmp) {
    return _M0MPB18UninitializedArray23unsafe__make__and__blitGkE(src, allocate_len, src_offset, dst_offset, len);
  } else {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p = "bounds check failed: allocate_len = ";
    _string_builder.val = `${_string_builder.val}${_p}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, allocate_len);
    const _p$2 = ", src_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src_offset);
    const _p$3 = ", dst_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$3}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, dst_offset);
    const _p$4 = ", len = ";
    _string_builder.val = `${_string_builder.val}${_p$4}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, len);
    const _p$5 = ", src.length = ";
    _string_builder.val = `${_string_builder.val}${_p$5}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src.length);
    return $panic(_string_builder.val);
  }
}
function _M0MPB18UninitializedArray23make__and__blit_2einnerGRP38bobzhang17codemirror_2dlang6syntax3TagE(src, allocate_len, len, src_offset, dst_offset) {
  let _tmp;
  if (allocate_len >= 0) {
    let _tmp$2;
    if (len >= 0) {
      let _tmp$3;
      const _p = src.length;
      if (src_offset >= 0 && src_offset <= (_p - len | 0)) {
        _tmp$3 = dst_offset >= 0 && dst_offset <= (allocate_len - len | 0);
      } else {
        _tmp$3 = false;
      }
      _tmp$2 = _tmp$3;
    } else {
      _tmp$2 = false;
    }
    _tmp = _tmp$2;
  } else {
    _tmp = false;
  }
  if (_tmp) {
    return _M0MPB18UninitializedArray23unsafe__make__and__blitGRP38bobzhang17codemirror_2dlang6syntax3TagE(src, allocate_len, src_offset, dst_offset, len);
  } else {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p = "bounds check failed: allocate_len = ";
    _string_builder.val = `${_string_builder.val}${_p}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, allocate_len);
    const _p$2 = ", src_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src_offset);
    const _p$3 = ", dst_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$3}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, dst_offset);
    const _p$4 = ", len = ";
    _string_builder.val = `${_string_builder.val}${_p$4}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, len);
    const _p$5 = ", src.length = ";
    _string_builder.val = `${_string_builder.val}${_p$5}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src.length);
    return $panic(_string_builder.val);
  }
}
function _M0MPB18UninitializedArray23make__and__blit_2einnerGRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateE(src, allocate_len, len, src_offset, dst_offset) {
  let _tmp;
  if (allocate_len >= 0) {
    let _tmp$2;
    if (len >= 0) {
      let _tmp$3;
      const _p = src.length;
      if (src_offset >= 0 && src_offset <= (_p - len | 0)) {
        _tmp$3 = dst_offset >= 0 && dst_offset <= (allocate_len - len | 0);
      } else {
        _tmp$3 = false;
      }
      _tmp$2 = _tmp$3;
    } else {
      _tmp$2 = false;
    }
    _tmp = _tmp$2;
  } else {
    _tmp = false;
  }
  if (_tmp) {
    return _M0MPB18UninitializedArray23unsafe__make__and__blitGRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateE(src, allocate_len, src_offset, dst_offset, len);
  } else {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p = "bounds check failed: allocate_len = ";
    _string_builder.val = `${_string_builder.val}${_p}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, allocate_len);
    const _p$2 = ", src_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src_offset);
    const _p$3 = ", dst_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$3}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, dst_offset);
    const _p$4 = ", len = ";
    _string_builder.val = `${_string_builder.val}${_p$4}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, len);
    const _p$5 = ", src.length = ";
    _string_builder.val = `${_string_builder.val}${_p$5}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src.length);
    return $panic(_string_builder.val);
  }
}
function _M0MPB18UninitializedArray23make__and__blit_2einnerGRP48bobzhang17codemirror_2dlang6syntax6mllike4WordE(src, allocate_len, len, src_offset, dst_offset) {
  let _tmp;
  if (allocate_len >= 0) {
    let _tmp$2;
    if (len >= 0) {
      let _tmp$3;
      const _p = src.length;
      if (src_offset >= 0 && src_offset <= (_p - len | 0)) {
        _tmp$3 = dst_offset >= 0 && dst_offset <= (allocate_len - len | 0);
      } else {
        _tmp$3 = false;
      }
      _tmp$2 = _tmp$3;
    } else {
      _tmp$2 = false;
    }
    _tmp = _tmp$2;
  } else {
    _tmp = false;
  }
  if (_tmp) {
    return _M0MPB18UninitializedArray23unsafe__make__and__blitGRP48bobzhang17codemirror_2dlang6syntax6mllike4WordE(src, allocate_len, src_offset, dst_offset, len);
  } else {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p = "bounds check failed: allocate_len = ";
    _string_builder.val = `${_string_builder.val}${_p}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, allocate_len);
    const _p$2 = ", src_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src_offset);
    const _p$3 = ", dst_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$3}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, dst_offset);
    const _p$4 = ", len = ";
    _string_builder.val = `${_string_builder.val}${_p$4}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, len);
    const _p$5 = ", src.length = ";
    _string_builder.val = `${_string_builder.val}${_p$5}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src.length);
    return $panic(_string_builder.val);
  }
}
function _M0MPB18UninitializedArray23make__and__blit_2einnerGiE(src, allocate_len, len, src_offset, dst_offset) {
  let _tmp;
  if (allocate_len >= 0) {
    let _tmp$2;
    if (len >= 0) {
      let _tmp$3;
      const _p = src.length;
      if (src_offset >= 0 && src_offset <= (_p - len | 0)) {
        _tmp$3 = dst_offset >= 0 && dst_offset <= (allocate_len - len | 0);
      } else {
        _tmp$3 = false;
      }
      _tmp$2 = _tmp$3;
    } else {
      _tmp$2 = false;
    }
    _tmp = _tmp$2;
  } else {
    _tmp = false;
  }
  if (_tmp) {
    return _M0MPB18UninitializedArray23unsafe__make__and__blitGiE(src, allocate_len, src_offset, dst_offset, len);
  } else {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p = "bounds check failed: allocate_len = ";
    _string_builder.val = `${_string_builder.val}${_p}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, allocate_len);
    const _p$2 = ", src_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src_offset);
    const _p$3 = ", dst_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$3}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, dst_offset);
    const _p$4 = ", len = ";
    _string_builder.val = `${_string_builder.val}${_p$4}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, len);
    const _p$5 = ", src.length = ";
    _string_builder.val = `${_string_builder.val}${_p$5}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src.length);
    return $panic(_string_builder.val);
  }
}
function _M0MPB18UninitializedArray23make__and__blit_2einnerGuE(src, allocate_len, len, src_offset, dst_offset) {
  let _tmp;
  if (allocate_len >= 0) {
    let _tmp$2;
    if (len >= 0) {
      let _tmp$3;
      const _p = src.length;
      if (src_offset >= 0 && src_offset <= (_p - len | 0)) {
        _tmp$3 = dst_offset >= 0 && dst_offset <= (allocate_len - len | 0);
      } else {
        _tmp$3 = false;
      }
      _tmp$2 = _tmp$3;
    } else {
      _tmp$2 = false;
    }
    _tmp = _tmp$2;
  } else {
    _tmp = false;
  }
  if (_tmp) {
    return _M0MPB18UninitializedArray23unsafe__make__and__blitGuE(src, allocate_len, src_offset, dst_offset, len);
  } else {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p = "bounds check failed: allocate_len = ";
    _string_builder.val = `${_string_builder.val}${_p}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, allocate_len);
    const _p$2 = ", src_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src_offset);
    const _p$3 = ", dst_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$3}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, dst_offset);
    const _p$4 = ", len = ";
    _string_builder.val = `${_string_builder.val}${_p$4}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, len);
    const _p$5 = ", src.length = ";
    _string_builder.val = `${_string_builder.val}${_p$5}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src.length);
    return $panic(_string_builder.val);
  }
}
function _M0MPB13StringBuilder21StringBuilder_2einner(capacity) {
  return capacity >= 0 ? new _M0TPB13StringBuilder("") : $panic("capacity must be non-negative");
}
function _M0IPB13StringBuilderPB6Logger11write__char(self, ch) {
  self.val = `${self.val}${String.fromCodePoint(ch)}`;
}
function _M0IPB13StringBuilderPB6Logger13write__string(self, str) {
  self.val = `${self.val}${str}`;
}
function _M0FPB32code__point__of__surrogate__pair(leading, trailing) {
  return (((Math.imul(leading - 55296 | 0, 1024) | 0) + trailing | 0) - 56320 | 0) + 65536 | 0;
}
function _M0MPC16string6String16unsafe__char__at(self, index) {
  const c1 = self.charCodeAt(index);
  if (c1 >= 55296 && c1 <= 56319) {
    const c2 = self.charCodeAt(index + 1 | 0);
    return _M0FPB32code__point__of__surrogate__pair(c1, c2);
  } else {
    return c1;
  }
}
function _M0MPC14byte4Byte7to__hexN14to__hex__digitS679(i) {
  if (i < 10) {
    const _p = (i + 48 | 0) & 255;
    return _p;
  } else {
    const _p = (i + 97 | 0) & 255;
    const _p$2 = (_p - 10 | 0) & 255;
    return _p$2;
  }
}
function _M0MPC14byte4Byte7to__hex(b) {
  const _self = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0IPB13StringBuilderPB6Logger11write__char(_self, _M0MPC14byte4Byte7to__hexN14to__hex__digitS679((b / 16 | 0) & 255));
  _M0IPB13StringBuilderPB6Logger11write__char(_self, _M0MPC14byte4Byte7to__hexN14to__hex__digitS679((b % 16 | 0) & 255));
  const _p = _self;
  return _p.val;
}
function _M0MPC16string6String26unsafe__clamp__end__offset(self, base, lo, end_bound, end) {
  const rel_lo = lo - base | 0;
  const len = end_bound - base | 0;
  if (end <= rel_lo) {
    return lo;
  } else {
    if (end >= len) {
      return end_bound;
    } else {
      const pos = base + end | 0;
      let _tmp;
      const _p = self.charCodeAt(pos);
      if (_p >= 56320 && _p <= 57343) {
        const _p$2 = self.charCodeAt(pos - 1 | 0);
        _tmp = _p$2 >= 55296 && _p$2 <= 56319;
      } else {
        _tmp = false;
      }
      if (_tmp) {
        return pos - 1 | 0;
      } else {
        return pos;
      }
    }
  }
}
function _M0MPC16string6String28unsafe__clamp__start__offset(self, base, end_bound, start) {
  const len = end_bound - base | 0;
  if (start <= 0) {
    return base;
  } else {
    if (start >= len) {
      return end_bound;
    } else {
      const pos = base + start | 0;
      let _tmp;
      const _p = self.charCodeAt(pos);
      if (_p >= 56320 && _p <= 57343) {
        const _p$2 = self.charCodeAt(pos - 1 | 0);
        _tmp = _p$2 >= 55296 && _p$2 <= 56319;
      } else {
        _tmp = false;
      }
      if (_tmp) {
        return pos + 1 | 0;
      } else {
        return pos;
      }
    }
  }
}
function _M0MPB6Hasher12combine__int(self, value) {
  _M0MPB6Hasher13combine__uint(self, value);
}
function _M0IPC16uint166UInt16PB4Hash13hash__combine(self, hasher) {
  _M0MPB6Hasher12combine__int(hasher, self);
}
function _M0MPB6Hasher7combineGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateE(self, value) {
  _M0IP48bobzhang17codemirror_2dlang6syntax4yaml5StatePB4Hash13hash__combine(value, self);
}
function _M0MPB6Hasher7combineGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateE(self, value) {
  _M0IP48bobzhang17codemirror_2dlang6syntax6mllike5StatePB4Hash13hash__combine(value, self);
}
function _M0MPB6Hasher7combineGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateE(self, value) {
  _M0IP48bobzhang17codemirror_2dlang6syntax7moonbit5StatePB4Hash13hash__combine(value, self);
}
function _M0IP016_24default__implPB2Eq10not__equalGRPC16string10StringViewE(x, y) {
  return !_M0IPC16string10StringViewPB2Eq5equal(x, y);
}
function _M0IP016_24default__implPB2Eq10not__equalGRP48bobzhang17codemirror_2dlang6syntax7moonbit6ExpectE(x, y) {
  return !_M0IP48bobzhang17codemirror_2dlang6syntax7moonbit6ExpectPB2Eq5equal(x, y);
}
function _M0IP016_24default__implPB2Eq10not__equalGRP48bobzhang17codemirror_2dlang6syntax6mllike7DialectE(x, y) {
  return !_M0IP48bobzhang17codemirror_2dlang6syntax6mllike7DialectPB2Eq5equal(x, y);
}
function _M0MPB6Hasher14Hasher_2einner(seed) {
  return new _M0TPB6Hasher((seed >>> 0) + (374761393 >>> 0) | 0);
}
function _M0MPB6Hasher6Hasher(seed$46$opt) {
  let seed;
  if (seed$46$opt === undefined) {
    seed = _M0FPB4seed;
  } else {
    const _Some = seed$46$opt;
    seed = _Some;
  }
  return _M0MPB6Hasher14Hasher_2einner(seed);
}
function _M0FPB14avalanche__acc(acc) {
  let acc$2 = acc;
  acc$2 = acc$2 ^ (acc$2 >>> 15 | 0);
  acc$2 = Math.imul(acc$2, -2048144777) | 0;
  acc$2 = acc$2 ^ (acc$2 >>> 13 | 0);
  acc$2 = Math.imul(acc$2, -1028477379) | 0;
  acc$2 = acc$2 ^ (acc$2 >>> 16 | 0);
  return acc$2;
}
function _M0FPB13finalize__acc(acc) {
  return _M0FPB14avalanche__acc(acc);
}
function _M0MPB6Hasher8finalize(self) {
  return _M0FPB13finalize__acc(self.acc);
}
function _M0IP016_24default__implPB4Hash4hashGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateE(self) {
  const h = _M0MPB6Hasher6Hasher(undefined);
  _M0MPB6Hasher7combineGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateE(h, self);
  return _M0MPB6Hasher8finalize(h);
}
function _M0IP016_24default__implPB4Hash4hashGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateE(self) {
  const h = _M0MPB6Hasher6Hasher(undefined);
  _M0MPB6Hasher7combineGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateE(h, self);
  return _M0MPB6Hasher8finalize(h);
}
function _M0IP016_24default__implPB4Hash4hashGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateE(self) {
  const h = _M0MPB6Hasher6Hasher(undefined);
  _M0MPB6Hasher7combineGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateE(h, self);
  return _M0MPB6Hasher8finalize(h);
}
function _M0IP016_24default__implPB6Logger28write__string__interpolationGRPB13StringBuilderE(self, show) {
  show.method_table.method_0(show.self, { self: self, method_table: _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger });
}
function _M0IP016_24default__implPB6Logger5writeGRPB13StringBuilderE(self, show) {
  show.method_table.method_0(show.self, { self: self, method_table: _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger });
}
function _M0IP016_24default__implPB6Logger16write__substringGRPB13StringBuilderE(self, value, start, len) {
  const _bind$2 = start + len | 0;
  const _bind$3 = value.length;
  const _bind$4 = _M0MPC16string6String28unsafe__clamp__start__offset(value, 0, _bind$3, start);
  const _bind$5 = _M0MPC16string6String26unsafe__clamp__end__offset(value, 0, _bind$4, _bind$3, _bind$2);
  _M0IPB13StringBuilderPB6Logger11write__view(self, new _M0TPC16string10StringView(value, _bind$4, _bind$5));
}
function _M0IP016_24default__implPB4Show6outputGiE(self, logger) {
  logger.method_table.method_0(logger.self, _M0IPC13int3IntPB4Show10to__string(self));
}
function _M0IP016_24default__implPB4Show6outputGsE(self, logger) {
  logger.method_table.method_0(logger.self, self);
}
function _M0IP016_24default__implPB4Show6outputGdE(self, logger) {
  logger.method_table.method_0(logger.self, _M0IPC16double6DoublePB4Show10to__string(self));
}
function _M0MPB4Iter4nextGUsRPC14json4JsonEE(self) {
  const _func = self.f;
  const result = _func();
  const _bind$2 = self.size_hint;
  if (result === undefined) {
    self.size_hint = _M0MPB4Iter4nextN6constrS753GUsRPC14json4JsonEE;
  } else {
    if (_bind$2 === undefined) {
    } else {
      const _Some = _bind$2;
      const _n = _Some;
      self.size_hint = _n > 0 ? _n - 1 | 0 : _M0MPB4Iter4nextN6constrS752GUsRPC14json4JsonEE;
    }
  }
  return result;
}
function _M0MPC13int3Int18to__string_2einner(self, radix) {
  return _M0FPB19int__to__string__js(self, radix);
}
function _M0MPB4Iter4IterGUsRPC14json4JsonEE(f, size_hint) {
  let size_hint$2;
  if (size_hint === undefined) {
    size_hint$2 = undefined;
  } else {
    const _Some = size_hint;
    const _n = _Some;
    size_hint$2 = _n > 0 ? _n : _M0MPB4Iter4IterN6constrS762GUsRPC14json4JsonEE;
  }
  return new _M0TPB4IterGUsRPC14json4JsonEE(f, size_hint$2);
}
function _M0MPC16string10StringView9to__owned(self) {
  return self.str.substring(self.start, self.end);
}
function _M0MPC16string6String20unsafe__range__equal(self, start, other, other_start, len) {
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < len) {
      if (self.charCodeAt(start + i | 0) === other.charCodeAt(other_start + i | 0)) {
      } else {
        return false;
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return true;
}
function _M0IPC16string10StringViewPB2Eq5equal(self, other) {
  const len = self.end - self.start | 0;
  if (len === (other.end - other.start | 0)) {
    if (self.str === other.str && self.start === other.start) {
      return true;
    }
    return _M0MPC16string6String20unsafe__range__equal(self.str, self.start, other.str, other.start, len);
  } else {
    return false;
  }
}
function _M0MPC16string10StringView17equal__to__string(self, other) {
  const len = self.end - self.start | 0;
  if (len === other.length) {
    if (self.str === other && self.start === 0) {
      return true;
    }
    return _M0MPC16string6String20unsafe__range__equal(self.str, self.start, other, 0, len);
  } else {
    return false;
  }
}
function _M0MPC16string6String28unsafe__exact__start__offset(self, base, end_bound, start) {
  const len = end_bound - base | 0;
  if (start >= 0 && start <= len) {
    const pos = base + start | 0;
    if (start > 0 && start < len) {
      const _p = self.charCodeAt(pos);
      if (!(_p >= 56320 && _p <= 57343)) {
      } else {
        $panic();
      }
    }
    return pos;
  } else {
    return $panic();
  }
}
function _M0MPC16string6String26unsafe__exact__end__offset(self, base, lo, end_bound, end) {
  const rel_lo = lo - base | 0;
  const len = end_bound - base | 0;
  if (end >= rel_lo && end <= len) {
    const pos = base + end | 0;
    if (end > rel_lo && end < len) {
      const _p = self.charCodeAt(pos);
      if (!(_p >= 56320 && _p <= 57343)) {
      } else {
        $panic();
      }
    }
    return pos;
  } else {
    return $panic();
  }
}
function _M0MPC16string6String24char__length__ge_2einner(self, len, start, end) {
  let end$2;
  if (end === undefined) {
    end$2 = self.length;
  } else {
    const _Some = end;
    end$2 = _Some;
  }
  let _tmp = start;
  let _tmp$2 = 0;
  while (true) {
    const index = _tmp;
    const count = _tmp$2;
    if (index < end$2 && count < len) {
      const c1 = self.charCodeAt(index);
      if (c1 >= 55296 && c1 <= 56319 && (index + 1 | 0) < end$2) {
        const c2 = self.charCodeAt(index + 1 | 0);
        if (c2 >= 56320 && c2 <= 57343) {
          _tmp = index + 2 | 0;
          _tmp$2 = count + 1 | 0;
          continue;
        } else {
          $panic("invalid surrogate pair");
        }
      }
      _tmp = index + 1 | 0;
      _tmp$2 = count + 1 | 0;
      continue;
    } else {
      return count >= len;
    }
  }
}
function _M0MPC16string6String31offset__of__nth__char__backward(self, n, start_offset, end_offset) {
  let _tmp = end_offset;
  let _tmp$2 = 0;
  while (true) {
    const utf16_offset = _tmp;
    const char_count = _tmp$2;
    if ((utf16_offset - 1 | 0) >= start_offset && char_count < n) {
      const c = self.charCodeAt(utf16_offset - 1 | 0);
      if (c >= 56320 && c <= 57343) {
        _tmp = utf16_offset - 2 | 0;
        _tmp$2 = char_count + 1 | 0;
        continue;
      } else {
        _tmp = utf16_offset - 1 | 0;
        _tmp$2 = char_count + 1 | 0;
        continue;
      }
    } else {
      return char_count < n || utf16_offset < start_offset ? undefined : utf16_offset;
    }
  }
}
function _M0MPC16string6String30offset__of__nth__char__forward(self, n, start_offset, end_offset) {
  if (start_offset >= 0 && start_offset <= end_offset) {
    let _tmp = start_offset;
    let _tmp$2 = 0;
    while (true) {
      const utf16_offset = _tmp;
      const char_count = _tmp$2;
      if (utf16_offset < end_offset && char_count < n) {
        const c = self.charCodeAt(utf16_offset);
        if (c >= 55296 && c <= 56319) {
          _tmp = utf16_offset + 2 | 0;
          _tmp$2 = char_count + 1 | 0;
          continue;
        } else {
          _tmp = utf16_offset + 1 | 0;
          _tmp$2 = char_count + 1 | 0;
          continue;
        }
      } else {
        return char_count < n || utf16_offset >= end_offset ? undefined : utf16_offset;
      }
    }
  } else {
    return $panic("Invalid start index");
  }
}
function _M0MPC16string6String29offset__of__nth__char_2einner(self, i, start, end) {
  let end$2;
  if (end === undefined) {
    end$2 = self.length;
  } else {
    const _Some = end;
    end$2 = _Some;
  }
  return i >= 0 ? _M0MPC16string6String30offset__of__nth__char__forward(self, i, start, end$2) : i < (start - end$2 | 0) ? undefined : _M0MPC16string6String31offset__of__nth__char__backward(self, -i | 0, start, end$2);
}
function _M0IPB13StringBuilderPB6Logger11write__view(self, str) {
  self.val = `${self.val}${_M0MPC16string10StringView9to__owned(str)}`;
}
function _M0MPC16string6String6repeat(self, n) {
  if (n < 0) {
    return $panic("negative repeat count");
  } else {
    if (n === 0) {
      return "";
    } else {
      if (n === 1) {
        return self;
      } else {
        const len = self.length;
        const total = Math.imul(len, n) | 0;
        if (len === 0 || (total / n | 0) === len) {
          const buf = _M0MPB13StringBuilder21StringBuilder_2einner(total);
          const str = self;
          let _tmp = 0;
          while (true) {
            const _ = _tmp;
            if (_ < n) {
              buf.val = `${buf.val}${str}`;
              _tmp = _ + 1 | 0;
              continue;
            } else {
              break;
            }
          }
          return buf.val;
        } else {
          return $panic("repeat result too large");
        }
      }
    }
  }
}
function _M0MPC16string10StringView11has__suffix(self, str) {
  const self_len = self.end - self.start | 0;
  const str_len = str.end - str.start | 0;
  if (str_len <= self_len) {
    const start = self_len - str_len | 0;
    return str_len === 0 || self.str.charCodeAt(self.start + start | 0) === str.str.charCodeAt(str.start) ? _M0MPC16string6String20unsafe__range__equal(self.str, self.start + start | 0, str.str, str.start, str_len) : false;
  } else {
    return false;
  }
}
function _M0MPC16string10StringView11has__prefix(self, str) {
  const str_len = str.end - str.start | 0;
  return str_len <= (self.end - self.start | 0) ? (str_len === 0 || self.str.charCodeAt(self.start) === str.str.charCodeAt(str.start) ? _M0MPC16string6String20unsafe__range__equal(self.str, self.start, str.str, str.start, str_len) : false) : false;
}
function _M0MPC15array5Array13Array_2einnerGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(capacity) {
  return capacity >= 0 ? (capacity === 0 ? new _M0TPB5ArrayGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE([], 0) : new _M0TPB5ArrayGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(new Array(capacity), 0)) : $panic("capacity must be non-negative");
}
function _M0MPC15array5Array13Array_2einnerGRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateE(capacity) {
  return capacity >= 0 ? (capacity === 0 ? new _M0TPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateE([], 0) : new _M0TPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateE(new Array(capacity), 0)) : $panic("capacity must be non-negative");
}
function _M0FPB23array__growth__capacity(current, len, required) {
  if (required < len) {
    $panic("Array capacity overflow");
  }
  const start = current === 0 ? 8 : current;
  let _tmp = start;
  while (true) {
    const space = _tmp;
    if (space < required) {
      const next = Math.imul(space, 2) | 0;
      if (next <= space) {
        return required;
      }
      _tmp = next;
      continue;
    } else {
      return space;
    }
  }
}
function _M0MPC15array5Array8capacityGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(self) {
  return self.buf.length;
}
function _M0MPC15array5Array8capacityGkE(self) {
  return self.buf.length;
}
function _M0MPC15array5Array8capacityGRP38bobzhang17codemirror_2dlang6syntax3TagE(self) {
  return self.buf.length;
}
function _M0MPC15array5Array8capacityGRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateE(self) {
  return self.buf.length;
}
function _M0MPC15array5Array8capacityGRP48bobzhang17codemirror_2dlang6syntax6mllike4WordE(self) {
  return self.buf.length;
}
function _M0MPC15array5Array8capacityGiE(self) {
  return self.buf.length;
}
function _M0MPC15array5Array8capacityGuE(self) {
  return self.buf.length;
}
function _M0MPC15array5Array14resize__bufferGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(self, new_capacity) {
  const old_buf = self.buf;
  self.buf = [];
  const len = self.len;
  const copy_len = len < new_capacity ? len : new_capacity;
  const new_buf = _M0MPB18UninitializedArray23make__and__blit_2einnerGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(old_buf, new_capacity, copy_len, 0, 0);
  self.buf = new_buf;
}
function _M0MPC15array5Array14resize__bufferGkE(self, new_capacity) {
  const old_buf = self.buf;
  self.buf = [];
  const len = self.len;
  const copy_len = len < new_capacity ? len : new_capacity;
  const new_buf = _M0MPB18UninitializedArray23make__and__blit_2einnerGkE(old_buf, new_capacity, copy_len, 0, 0);
  self.buf = new_buf;
}
function _M0MPC15array5Array14resize__bufferGRP38bobzhang17codemirror_2dlang6syntax3TagE(self, new_capacity) {
  const old_buf = self.buf;
  self.buf = [];
  const len = self.len;
  const copy_len = len < new_capacity ? len : new_capacity;
  const new_buf = _M0MPB18UninitializedArray23make__and__blit_2einnerGRP38bobzhang17codemirror_2dlang6syntax3TagE(old_buf, new_capacity, copy_len, 0, 0);
  self.buf = new_buf;
}
function _M0MPC15array5Array14resize__bufferGRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateE(self, new_capacity) {
  const old_buf = self.buf;
  self.buf = [];
  const len = self.len;
  const copy_len = len < new_capacity ? len : new_capacity;
  const new_buf = _M0MPB18UninitializedArray23make__and__blit_2einnerGRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateE(old_buf, new_capacity, copy_len, 0, 0);
  self.buf = new_buf;
}
function _M0MPC15array5Array14resize__bufferGRP48bobzhang17codemirror_2dlang6syntax6mllike4WordE(self, new_capacity) {
  const old_buf = self.buf;
  self.buf = [];
  const len = self.len;
  const copy_len = len < new_capacity ? len : new_capacity;
  const new_buf = _M0MPB18UninitializedArray23make__and__blit_2einnerGRP48bobzhang17codemirror_2dlang6syntax6mllike4WordE(old_buf, new_capacity, copy_len, 0, 0);
  self.buf = new_buf;
}
function _M0MPC15array5Array14resize__bufferGiE(self, new_capacity) {
  const old_buf = self.buf;
  self.buf = [];
  const len = self.len;
  const copy_len = len < new_capacity ? len : new_capacity;
  const new_buf = _M0MPB18UninitializedArray23make__and__blit_2einnerGiE(old_buf, new_capacity, copy_len, 0, 0);
  self.buf = new_buf;
}
function _M0MPC15array5Array14resize__bufferGuE(self, new_capacity) {
  const old_buf = self.buf;
  self.buf = [];
  const len = self.len;
  const copy_len = len < new_capacity ? len : new_capacity;
  const new_buf = _M0MPB18UninitializedArray23make__and__blit_2einnerGuE(old_buf, new_capacity, copy_len, 0, 0);
  self.buf = new_buf;
}
function _M0MPC15array5Array7reallocGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(self, required) {
  const old_cap = _M0MPC15array5Array8capacityGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(self);
  const new_cap = _M0FPB23array__growth__capacity(old_cap, self.len, required);
  _M0MPC15array5Array14resize__bufferGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(self, new_cap);
}
function _M0MPC15array5Array7reallocGkE(self, required) {
  const old_cap = _M0MPC15array5Array8capacityGkE(self);
  const new_cap = _M0FPB23array__growth__capacity(old_cap, self.len, required);
  _M0MPC15array5Array14resize__bufferGkE(self, new_cap);
}
function _M0MPC15array5Array7reallocGRP38bobzhang17codemirror_2dlang6syntax3TagE(self, required) {
  const old_cap = _M0MPC15array5Array8capacityGRP38bobzhang17codemirror_2dlang6syntax3TagE(self);
  const new_cap = _M0FPB23array__growth__capacity(old_cap, self.len, required);
  _M0MPC15array5Array14resize__bufferGRP38bobzhang17codemirror_2dlang6syntax3TagE(self, new_cap);
}
function _M0MPC15array5Array7reallocGRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateE(self, required) {
  const old_cap = _M0MPC15array5Array8capacityGRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateE(self);
  const new_cap = _M0FPB23array__growth__capacity(old_cap, self.len, required);
  _M0MPC15array5Array14resize__bufferGRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateE(self, new_cap);
}
function _M0MPC15array5Array7reallocGRP48bobzhang17codemirror_2dlang6syntax6mllike4WordE(self, required) {
  const old_cap = _M0MPC15array5Array8capacityGRP48bobzhang17codemirror_2dlang6syntax6mllike4WordE(self);
  const new_cap = _M0FPB23array__growth__capacity(old_cap, self.len, required);
  _M0MPC15array5Array14resize__bufferGRP48bobzhang17codemirror_2dlang6syntax6mllike4WordE(self, new_cap);
}
function _M0MPC15array5Array7reallocGiE(self, required) {
  const old_cap = _M0MPC15array5Array8capacityGiE(self);
  const new_cap = _M0FPB23array__growth__capacity(old_cap, self.len, required);
  _M0MPC15array5Array14resize__bufferGiE(self, new_cap);
}
function _M0MPC15array5Array7reallocGuE(self, required) {
  const old_cap = _M0MPC15array5Array8capacityGuE(self);
  const new_cap = _M0FPB23array__growth__capacity(old_cap, self.len, required);
  _M0MPC15array5Array14resize__bufferGuE(self, new_cap);
}
function _M0MPC15array5Array4pushGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(self, value) {
  if (self.len === self.buf.length) {
    _M0MPC15array5Array7reallocGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(self, self.len + 1 | 0);
  }
  const length = self.len;
  self.buf[length] = value;
  self.len = length + 1 | 0;
}
function _M0MPC15array5Array4pushGkE(self, value) {
  if (self.len === self.buf.length) {
    _M0MPC15array5Array7reallocGkE(self, self.len + 1 | 0);
  }
  const length = self.len;
  self.buf[length] = value;
  self.len = length + 1 | 0;
}
function _M0MPC15array5Array4pushGRP38bobzhang17codemirror_2dlang6syntax3TagE(self, value) {
  if (self.len === self.buf.length) {
    _M0MPC15array5Array7reallocGRP38bobzhang17codemirror_2dlang6syntax3TagE(self, self.len + 1 | 0);
  }
  const length = self.len;
  self.buf[length] = value;
  self.len = length + 1 | 0;
}
function _M0MPC15array5Array4pushGRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateE(self, value) {
  if (self.len === self.buf.length) {
    _M0MPC15array5Array7reallocGRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateE(self, self.len + 1 | 0);
  }
  const length = self.len;
  self.buf[length] = value;
  self.len = length + 1 | 0;
}
function _M0MPC15array5Array4pushGRP48bobzhang17codemirror_2dlang6syntax6mllike4WordE(self, value) {
  if (self.len === self.buf.length) {
    _M0MPC15array5Array7reallocGRP48bobzhang17codemirror_2dlang6syntax6mllike4WordE(self, self.len + 1 | 0);
  }
  const length = self.len;
  self.buf[length] = value;
  self.len = length + 1 | 0;
}
function _M0MPC15array5Array4pushGiE(self, value) {
  if (self.len === self.buf.length) {
    _M0MPC15array5Array7reallocGiE(self, self.len + 1 | 0);
  }
  const length = self.len;
  self.buf[length] = value;
  self.len = length + 1 | 0;
}
function _M0MPC15array5Array4pushGuE(self, value) {
  if (self.len === self.buf.length) {
    _M0MPC15array5Array7reallocGuE(self, self.len + 1 | 0);
  }
  const length = self.len;
  self.buf[length] = value;
  self.len = length + 1 | 0;
}
function _M0FPB36string__contains__code__unit__scalar(str, start, end, code) {
  let _tmp = start;
  while (true) {
    const i = _tmp;
    if (i < end) {
      if (str.charCodeAt(i) === code) {
        return true;
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return false;
}
function _M0FPB28string__contains__code__unit(str, start, end, code) {
  return _M0FPB36string__contains__code__unit__scalar(str, start, end, code);
}
function _M0MPC16string10StringView20contains__code__unit(self, code) {
  return _M0FPB28string__contains__code__unit(self.str, self.start, self.end, code);
}
function _M0FPB23build__ascii__char__set(chars) {
  let bits0 = 0;
  let bits1 = 0;
  let bits2 = 0;
  let bits3 = 0;
  const _bind$2 = chars.str;
  const _bind$3 = chars.start;
  const _bind$4 = chars.end;
  let _tmp = _bind$3;
  while (true) {
    const _string_index = _tmp;
    if (_string_index < _bind$4) {
      let _decoded_next_string_index;
      let _decoded_char;
      _L: {
        const _bind$5 = _bind$2.charCodeAt(_string_index);
        if (_bind$5 >= 55296 && _bind$5 <= 56319 && (_string_index + 1 | 0) < _bind$4) {
          const _bind$6 = _bind$2.charCodeAt(_string_index + 1 | 0);
          if (_bind$6 >= 56320 && _bind$6 <= 57343) {
            const _tmp$2 = _string_index + 2 | 0;
            const _p = (((Math.imul(_bind$5 - 55296 | 0, 1024) | 0) + _bind$6 | 0) - 56320 | 0) + 65536 | 0;
            _decoded_next_string_index = _tmp$2;
            _decoded_char = _p;
            break _L;
          } else {
            const _tmp$2 = _string_index + 1 | 0;
            const _p = _bind$5;
            _decoded_next_string_index = _tmp$2;
            _decoded_char = _p;
            break _L;
          }
        } else {
          const _tmp$2 = _string_index + 1 | 0;
          const _p = _bind$5;
          _decoded_next_string_index = _tmp$2;
          _decoded_char = _p;
          break _L;
        }
      }
      const code = _decoded_char;
      if (code >>> 0 < 128 >>> 0) {
        const bit = 1 << (code & 31);
        const _bind$5 = code >>> 5 | 0;
        switch (_bind$5) {
          case 0: {
            bits0 = bits0 | bit;
            break;
          }
          case 1: {
            bits1 = bits1 | bit;
            break;
          }
          case 2: {
            bits2 = bits2 | bit;
            break;
          }
          default: {
            bits3 = bits3 | bit;
          }
        }
      } else {
        return undefined;
      }
      _tmp = _decoded_next_string_index;
      continue;
    } else {
      break;
    }
  }
  return { _0: bits0, _1: bits1, _2: bits2, _3: bits3 };
}
function _M0FPB26ascii__char__set__contains(bits0, bits1, bits2, bits3, code) {
  if (code >>> 0 < 128 >>> 0) {
    const bit = 1 << (code & 31);
    const _bind$2 = code >>> 5 | 0;
    switch (_bind$2) {
      case 0: {
        return (bits0 & bit) !== 0;
      }
      case 1: {
        return (bits1 & bit) !== 0;
      }
      case 2: {
        return (bits2 & bit) !== 0;
      }
      default: {
        return (bits3 & bit) !== 0;
      }
    }
  } else {
    return false;
  }
}
function _M0FPB34string__trim__start__ascii__scalar(str, start, end, bits0, bits1, bits2, bits3) {
  let _tmp = start;
  while (true) {
    const pos = _tmp;
    let _tmp$2;
    if (pos < end) {
      const _p = str.charCodeAt(pos);
      _tmp$2 = _M0FPB26ascii__char__set__contains(bits0, bits1, bits2, bits3, _p);
    } else {
      _tmp$2 = false;
    }
    if (_tmp$2) {
      _tmp = pos + 1 | 0;
      continue;
    } else {
      return pos;
    }
  }
}
function _M0FPB32string__trim__end__ascii__scalar(str, start, end, bits0, bits1, bits2, bits3) {
  let _tmp = end;
  while (true) {
    const pos = _tmp;
    let _tmp$2;
    if (pos > start) {
      const _p = str.charCodeAt(pos - 1 | 0);
      _tmp$2 = _M0FPB26ascii__char__set__contains(bits0, bits1, bits2, bits3, _p);
    } else {
      _tmp$2 = false;
    }
    if (_tmp$2) {
      _tmp = pos - 1 | 0;
      continue;
    } else {
      return pos;
    }
  }
}
function _M0FPB26string__trim__start__ascii(str, start, end, _chars, bits0, bits1, bits2, bits3) {
  return _M0FPB34string__trim__start__ascii__scalar(str, start, end, bits0, bits1, bits2, bits3);
}
function _M0FPB24string__trim__end__ascii(str, start, end, _chars, bits0, bits1, bits2, bits3) {
  return _M0FPB32string__trim__end__ascii__scalar(str, start, end, bits0, bits1, bits2, bits3);
}
function _M0MPC16string10StringView14contains__char(self, c) {
  const len = self.end - self.start | 0;
  if (len > 0) {
    const c$2 = c;
    if (c$2 >= 0 && c$2 <= 65535) {
      return _M0MPC16string10StringView20contains__code__unit(self, c$2 & 65535);
    } else {
      if (c$2 < 0) {
        return false;
      } else {
        if (len >= 2) {
          const adj = c$2 - 65536 | 0;
          const high = 55296 + (adj >> 10) | 0;
          if (high <= 65535) {
            const high$2 = high & 65535;
            const low = (56320 + (adj & 1023) | 0) & 65535;
            let _tmp = 0;
            while (true) {
              const i = _tmp;
              if (i < (len - 1 | 0)) {
                if (self.str.charCodeAt(self.start + i | 0) === high$2) {
                  if (self.str.charCodeAt(self.start + (i + 1 | 0) | 0) === low) {
                    return true;
                  }
                  _tmp = i + 2 | 0;
                  continue;
                }
                _tmp = i + 1 | 0;
                continue;
              } else {
                break;
              }
            }
          } else {
            return false;
          }
        } else {
          return false;
        }
      }
    }
    return false;
  } else {
    return false;
  }
}
function _M0MPC16string10StringView24trim__start__with__chars(self, chars) {
  let _tmp = self;
  while (true) {
    const x = _tmp;
    if ((x.end - x.start | 0) === 0) {
      return x;
    } else {
      const _c = _M0MPC16string6String16unsafe__char__at(x.str, _M0MPC16string6String29offset__of__nth__char_2einner(x.str, 0, x.start, x.end));
      const _tmp$2 = x.str;
      const _bind$2 = _M0MPC16string6String29offset__of__nth__char_2einner(x.str, 1, x.start, x.end);
      let _tmp$3;
      if (_bind$2 === undefined) {
        _tmp$3 = x.end;
      } else {
        const _Some = _bind$2;
        _tmp$3 = _Some;
      }
      const _x = new _M0TPC16string10StringView(_tmp$2, _tmp$3, x.end);
      if (_M0MPC16string10StringView14contains__char(chars, _c)) {
        _tmp = _x;
        continue;
      } else {
        return x;
      }
    }
  }
}
function _M0MPC16string10StringView22trim__end__with__chars(self, chars) {
  let _tmp = self;
  while (true) {
    const x = _tmp;
    if ((x.end - x.start | 0) === 0) {
      return x;
    } else {
      const _c = _M0MPC16string6String16unsafe__char__at(x.str, _M0MPC16string6String29offset__of__nth__char_2einner(x.str, -1, x.start, x.end));
      const _x = new _M0TPC16string10StringView(x.str, x.start, _M0MPC16string6String29offset__of__nth__char_2einner(x.str, -1, x.start, x.end));
      if (_M0MPC16string10StringView14contains__char(chars, _c)) {
        _tmp = _x;
        continue;
      } else {
        return x;
      }
    }
  }
}
function _M0MPC16string10StringView12trim_2einner(self, chars) {
  const _bind$2 = _M0FPB23build__ascii__char__set(chars);
  if (_bind$2 === undefined) {
    return _M0MPC16string10StringView22trim__end__with__chars(_M0MPC16string10StringView24trim__start__with__chars(self, chars), chars);
  } else {
    const _Some = _bind$2;
    const _x = _Some;
    const _bits0 = _x._0;
    const _bits1 = _x._1;
    const _bits2 = _x._2;
    const _bits3 = _x._3;
    const start = _M0FPB26string__trim__start__ascii(self.str, self.start, self.end, chars, _bits0, _bits1, _bits2, _bits3);
    const end = _M0FPB24string__trim__end__ascii(self.str, start, self.end, chars, _bits0, _bits1, _bits2, _bits3);
    return new _M0TPC16string10StringView(self.str, start, end);
  }
}
function _M0MPC16string10StringView4trim(self, chars$46$opt) {
  let chars;
  if (chars$46$opt === undefined) {
    chars = _M0MPC16string10StringView4trimN6recordS1321;
  } else {
    const _Some = chars$46$opt;
    chars = _Some;
  }
  return _M0MPC16string10StringView12trim_2einner(self, chars);
}
function _M0MPC16string10StringView19trim__start_2einner(self, chars) {
  const _bind$2 = _M0FPB23build__ascii__char__set(chars);
  if (_bind$2 === undefined) {
    return _M0MPC16string10StringView24trim__start__with__chars(self, chars);
  } else {
    const _Some = _bind$2;
    const _x = _Some;
    const _bits0 = _x._0;
    const _bits1 = _x._1;
    const _bits2 = _x._2;
    const _bits3 = _x._3;
    const start = _M0FPB26string__trim__start__ascii(self.str, self.start, self.end, chars, _bits0, _bits1, _bits2, _bits3);
    return new _M0TPC16string10StringView(self.str, start, self.end);
  }
}
function _M0MPC16string10StringView11trim__start(self, chars$46$opt) {
  let chars;
  if (chars$46$opt === undefined) {
    chars = _M0MPC16string10StringView11trim__startN6recordS1336;
  } else {
    const _Some = chars$46$opt;
    chars = _Some;
  }
  return _M0MPC16string10StringView19trim__start_2einner(self, chars);
}
function _M0MPC14char4Char20is__ascii__uppercase(self) {
  return self >= 65 && self <= 90;
}
function _M0MPC16string10StringView9to__lower(self) {
  const _p = self.str;
  const _p$2 = self.start;
  const _p$3 = self.end;
  let _bind$2;
  let _tmp = _p$2;
  let _tmp$2 = 0;
  while (true) {
    const _p$4 = _tmp;
    const _p$5 = _tmp$2;
    if (_p$4 < _p$3) {
      let _p$6;
      let _p$7;
      _L: {
        const _p$8 = _p.charCodeAt(_p$4);
        if (_p$8 >= 55296 && _p$8 <= 56319 && (_p$4 + 1 | 0) < _p$3) {
          const _p$9 = _p.charCodeAt(_p$4 + 1 | 0);
          if (_p$9 >= 56320 && _p$9 <= 57343) {
            const _tmp$3 = _p$4 + 2 | 0;
            const _p$10 = (((Math.imul(_p$8 - 55296 | 0, 1024) | 0) + _p$9 | 0) - 56320 | 0) + 65536 | 0;
            _p$6 = _tmp$3;
            _p$7 = _p$10;
            break _L;
          } else {
            const _tmp$3 = _p$4 + 1 | 0;
            const _p$10 = _p$8;
            _p$6 = _tmp$3;
            _p$7 = _p$10;
            break _L;
          }
        } else {
          const _tmp$3 = _p$4 + 1 | 0;
          const _p$9 = _p$8;
          _p$6 = _tmp$3;
          _p$7 = _p$9;
          break _L;
        }
      }
      if (_M0MPC14char4Char20is__ascii__uppercase(_p$7)) {
        _bind$2 = _p$5;
        break;
      }
      _tmp = _p$6;
      const _p$8 = _p$7;
      _tmp$2 = _p$5 + (_p$8 <= 65535 ? 1 : 2) | 0;
      continue;
    } else {
      _bind$2 = undefined;
      break;
    }
  }
  if (_bind$2 === undefined) {
    return self;
  } else {
    const _Some = _bind$2;
    const _idx = _Some;
    const buf = _M0MPB13StringBuilder21StringBuilder_2einner(self.end - self.start | 0);
    const head = _M0MPC16string10StringView12unsafe__view(self, 0, _idx);
    _M0IP016_24default__implPB6Logger16write__substringGRPB13StringBuilderE(buf, head.str, head.start, head.end - head.start | 0);
    const _bind$3 = _M0MPC16string10StringView12unsafe__view(self, _idx, self.end - self.start | 0);
    const _bind$4 = _bind$3.str;
    const _bind$5 = _bind$3.start;
    const _bind$6 = _bind$3.end;
    let _tmp$3 = _bind$5;
    while (true) {
      const _string_index = _tmp$3;
      if (_string_index < _bind$6) {
        let _decoded_next_string_index;
        let _decoded_char;
        _L: {
          const _bind$7 = _bind$4.charCodeAt(_string_index);
          if (_bind$7 >= 55296 && _bind$7 <= 56319 && (_string_index + 1 | 0) < _bind$6) {
            const _bind$8 = _bind$4.charCodeAt(_string_index + 1 | 0);
            if (_bind$8 >= 56320 && _bind$8 <= 57343) {
              const _tmp$4 = _string_index + 2 | 0;
              const _p$4 = (((Math.imul(_bind$7 - 55296 | 0, 1024) | 0) + _bind$8 | 0) - 56320 | 0) + 65536 | 0;
              _decoded_next_string_index = _tmp$4;
              _decoded_char = _p$4;
              break _L;
            } else {
              const _tmp$4 = _string_index + 1 | 0;
              const _p$4 = _bind$7;
              _decoded_next_string_index = _tmp$4;
              _decoded_char = _p$4;
              break _L;
            }
          } else {
            const _tmp$4 = _string_index + 1 | 0;
            const _p$4 = _bind$7;
            _decoded_next_string_index = _tmp$4;
            _decoded_char = _p$4;
            break _L;
          }
        }
        if (_M0MPC14char4Char20is__ascii__uppercase(_decoded_char)) {
          _M0IPB13StringBuilderPB6Logger11write__char(buf, _decoded_char + 32 | 0);
        } else {
          _M0IPB13StringBuilderPB6Logger11write__char(buf, _decoded_char);
        }
        _tmp$3 = _decoded_next_string_index;
        continue;
      } else {
        break;
      }
    }
    const _bind$7 = buf.val;
    return new _M0TPC16string10StringView(_bind$7, 0, _bind$7.length);
  }
}
function _M0MPC16string6String3get(self, idx) {
  return idx >= 0 && idx < self.length ? self.charCodeAt(idx) : -1;
}
function _M0IPC13int3IntPB4Show10to__string(self) {
  return _M0MPC13int3Int18to__string_2einner(self, 10);
}
function _M0MPC15array10FixedArray11from__arrayGRP38bobzhang17codemirror_2dlang6syntax3TagE(array) {
  const _p = array.end - array.start | 0;
  if (_p <= 0) {
    return [];
  } else {
    const _p$2 = $make_array_len_and_init(_p, array.buf[array.start + 0 | 0]);
    let _tmp = 1;
    while (true) {
      const _p$3 = _tmp;
      if (_p$3 < _p) {
        if (_p$3 >>> 0 < _p$2.length) {
          _p$2[_p$3] = array.buf[array.start + _p$3 | 0];
        } else {
          $oob();
        }
        _tmp = _p$3 + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return _p$2;
  }
}
function _M0MPC15array10FixedArray11from__arrayGRP48bobzhang17codemirror_2dlang6syntax6mllike4WordE(array) {
  const _p = array.end - array.start | 0;
  if (_p <= 0) {
    return [];
  } else {
    const _p$2 = $make_array_len_and_init(_p, array.buf[array.start + 0 | 0]);
    let _tmp = 1;
    while (true) {
      const _p$3 = _tmp;
      if (_p$3 < _p) {
        if (_p$3 >>> 0 < _p$2.length) {
          _p$2[_p$3] = array.buf[array.start + _p$3 | 0];
        } else {
          $oob();
        }
        _tmp = _p$3 + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return _p$2;
  }
}
function _M0MPC15array10FixedArray11from__arrayGsE(array) {
  const _p = array.end - array.start | 0;
  if (_p <= 0) {
    return [];
  } else {
    const _p$2 = $make_array_len_and_init(_p, array.buf[array.start + 0 | 0]);
    let _tmp = 1;
    while (true) {
      const _p$3 = _tmp;
      if (_p$3 < _p) {
        if (_p$3 >>> 0 < _p$2.length) {
          _p$2[_p$3] = array.buf[array.start + _p$3 | 0];
        } else {
          $oob();
        }
        _tmp = _p$3 + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return _p$2;
  }
}
function _M0MPC15array10FixedArray11from__arrayGuE(array) {
  const _p = array.end - array.start | 0;
  if (_p <= 0) {
    return [];
  } else {
    const _p$2 = $make_array_len_and_init(_p, array.buf[array.start + 0 | 0]);
    let _tmp = 1;
    while (true) {
      const _p$3 = _tmp;
      if (_p$3 < _p) {
        if (_p$3 >>> 0 < _p$2.length) {
          _p$2[_p$3] = array.buf[array.start + _p$3 | 0];
        } else {
          $oob();
        }
        _tmp = _p$3 + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return _p$2;
  }
}
function _M0MPC15array5Array20unsafe__make__uninitGUsWRPC16string10StringViewEbEE(len) {
  return new _M0TPB5ArrayGUsWRPC16string10StringViewEbEE(new Array(len), len);
}
function _M0MPC15array5Array20unsafe__make__uninitGRP38bobzhang17codemirror_2dlang6syntax9TokenTypeE(len) {
  return new _M0TPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax9TokenTypeE(new Array(len), len);
}
function _M0IPC16option6OptionPB2Eq5equalGkE(self, other) {
  if (self === -1) {
    return other === -1;
  } else {
    const _Some = self;
    const _x = _Some;
    if (other === -1) {
      return false;
    } else {
      const _Some$2 = other;
      const _y = _Some$2;
      return _x === _y;
    }
  }
}
function _M0MPC16option6Option10unwrap__orGWiEORPC16string10StringViewE(self, default$$) {
  if (self === undefined) {
    return default$$;
  } else {
    const _Some = self;
    const _t = _Some;
    return _t;
  }
}
function _M0MPC16option6Option10unwrap__orGRP38bobzhang17codemirror_2dlang6syntax3TagE(self, default$$) {
  if (self === undefined) {
    return default$$;
  } else {
    const _Some = self;
    const _t = _Some;
    return _t;
  }
}
function _M0MPC16option6Option10unwrap__orGRP48bobzhang17codemirror_2dlang6syntax6mllike4WordE(self, default$$) {
  if (self === undefined) {
    return default$$;
  } else {
    const _Some = self;
    const _t = _Some;
    return _t;
  }
}
function _M0MPC16option6Option3mapGWWRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateERP48bobzhang17codemirror_2dlang6syntax4yaml5StateERP38bobzhang17codemirror_2dlang6syntax11IndentRulesGRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateERP38bobzhang17codemirror_2dlang6syntax11IndentRulesGRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateEE(self, f) {
  if (self === undefined) {
    return undefined;
  } else {
    const _Some = self;
    const _t = _Some;
    return f(_t);
  }
}
function _M0MPC16option6Option3mapGWWRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateERP48bobzhang17codemirror_2dlang6syntax6mllike5StateERP38bobzhang17codemirror_2dlang6syntax11IndentRulesGRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateERP38bobzhang17codemirror_2dlang6syntax11IndentRulesGRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateEE(self, f) {
  if (self === undefined) {
    return undefined;
  } else {
    const _Some = self;
    const _t = _Some;
    return f(_t);
  }
}
function _M0MPC16option6Option3mapGWWRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateERP48bobzhang17codemirror_2dlang6syntax7moonbit5StateERP38bobzhang17codemirror_2dlang6syntax11IndentRulesGRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateERP38bobzhang17codemirror_2dlang6syntax11IndentRulesGRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateEE(self, f) {
  if (self === undefined) {
    return undefined;
  } else {
    const _Some = self;
    const _t = _Some;
    return f(_t);
  }
}
function _M0MPC16option6Option3mapGiRPC16string10StringViewE(self, f) {
  if (self === undefined) {
    return undefined;
  } else {
    const _Some = self;
    const _t = _Some;
    return f(_t);
  }
}
function _M0MPC16option6Option4bindGRPC16string10StringViewRPC16string10StringViewE(self, f) {
  if (self === undefined) {
    return undefined;
  } else {
    const _Some = self;
    const _t = _Some;
    return f(_t);
  }
}
function _M0FPB21calc__grow__threshold(capacity) {
  return (Math.imul(capacity / 16 | 0, 13) | 0) + ((Math.imul(capacity % 16 | 0, 13) | 0) / 16 | 0) | 0;
}
function _M0MPC13int3Int20next__power__of__two(self) {
  if (self >= 0) {
    if (self <= 1) {
      return 1;
    }
    if (self > 1073741824) {
      return 1073741824;
    }
    return (2147483647 >> (Math.clz32(self - 1 | 0) - 1 | 0)) + 1 | 0;
  } else {
    return $panic();
  }
}
function _M0FPB8new__mapGsiE(capacity) {
  const capacity$2 = _M0MPC13int3Int20next__power__of__two(capacity);
  const _bind$2 = capacity$2 - 1 | 0;
  const _bind$3 = _M0FPB21calc__grow__threshold(capacity$2);
  const _bind$4 = $make_array_len_and_init(capacity$2, undefined);
  const _bind$5 = undefined;
  return new _M0TPB3MapGsiE(_bind$4, 0, capacity$2, _bind$2, _bind$3, _bind$5, -1);
}
function _M0FPB8new__mapGsRP38bobzhang17codemirror_2dlang6syntax9TokenizerE(capacity) {
  const capacity$2 = _M0MPC13int3Int20next__power__of__two(capacity);
  const _bind$2 = capacity$2 - 1 | 0;
  const _bind$3 = _M0FPB21calc__grow__threshold(capacity$2);
  const _bind$4 = $make_array_len_and_init(capacity$2, undefined);
  const _bind$5 = undefined;
  return new _M0TPB3MapGsRP38bobzhang17codemirror_2dlang6syntax9TokenizerE(_bind$4, 0, capacity$2, _bind$2, _bind$3, _bind$5, -1);
}
function _M0FPB8new__mapGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateiE(capacity) {
  const capacity$2 = _M0MPC13int3Int20next__power__of__two(capacity);
  const _bind$2 = capacity$2 - 1 | 0;
  const _bind$3 = _M0FPB21calc__grow__threshold(capacity$2);
  const _bind$4 = $make_array_len_and_init(capacity$2, undefined);
  const _bind$5 = undefined;
  return new _M0TPB3MapGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateiE(_bind$4, 0, capacity$2, _bind$2, _bind$3, _bind$5, -1);
}
function _M0FPB8new__mapGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateiE(capacity) {
  const capacity$2 = _M0MPC13int3Int20next__power__of__two(capacity);
  const _bind$2 = capacity$2 - 1 | 0;
  const _bind$3 = _M0FPB21calc__grow__threshold(capacity$2);
  const _bind$4 = $make_array_len_and_init(capacity$2, undefined);
  const _bind$5 = undefined;
  return new _M0TPB3MapGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateiE(_bind$4, 0, capacity$2, _bind$2, _bind$3, _bind$5, -1);
}
function _M0FPB8new__mapGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateiE(capacity) {
  const capacity$2 = _M0MPC13int3Int20next__power__of__two(capacity);
  const _bind$2 = capacity$2 - 1 | 0;
  const _bind$3 = _M0FPB21calc__grow__threshold(capacity$2);
  const _bind$4 = $make_array_len_and_init(capacity$2, undefined);
  const _bind$5 = undefined;
  return new _M0TPB3MapGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateiE(_bind$4, 0, capacity$2, _bind$2, _bind$3, _bind$5, -1);
}
function _M0FPB21capacity__for__length(length) {
  if (length <= _M0FPB21calc__grow__threshold(1073741824)) {
    let capacity = _M0MPC13int3Int20next__power__of__two(length);
    if (length > _M0FPB21calc__grow__threshold(capacity)) {
      capacity = Math.imul(capacity, 2) | 0;
    }
    return capacity;
  } else {
    return $panic("Map capacity overflow");
  }
}
function _M0MPB3Map20add__entry__to__tailGsiE(self, idx, entry) {
  const _bind$2 = self.tail;
  if (_bind$2 === -1) {
    self.head = entry;
  } else {
    const _tmp = self.entries;
    const _p = _bind$2 >>> 0 < _tmp.length ? _tmp[_bind$2] : $oob();
    let _tmp$2;
    if (_p === undefined) {
      _tmp$2 = $panic();
    } else {
      const _p$2 = _p;
      _tmp$2 = _p$2;
    }
    _tmp$2.next = entry;
  }
  self.tail = idx;
  self.entries[idx] = entry;
  self.size = self.size + 1 | 0;
}
function _M0MPB3Map20add__entry__to__tailGsRP38bobzhang17codemirror_2dlang6syntax9TokenizerE(self, idx, entry) {
  const _bind$2 = self.tail;
  if (_bind$2 === -1) {
    self.head = entry;
  } else {
    const _tmp = self.entries;
    const _p = _bind$2 >>> 0 < _tmp.length ? _tmp[_bind$2] : $oob();
    let _tmp$2;
    if (_p === undefined) {
      _tmp$2 = $panic();
    } else {
      const _p$2 = _p;
      _tmp$2 = _p$2;
    }
    _tmp$2.next = entry;
  }
  self.tail = idx;
  self.entries[idx] = entry;
  self.size = self.size + 1 | 0;
}
function _M0MPB3Map20add__entry__to__tailGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateiE(self, idx, entry) {
  const _bind$2 = self.tail;
  if (_bind$2 === -1) {
    self.head = entry;
  } else {
    const _tmp = self.entries;
    const _p = _bind$2 >>> 0 < _tmp.length ? _tmp[_bind$2] : $oob();
    let _tmp$2;
    if (_p === undefined) {
      _tmp$2 = $panic();
    } else {
      const _p$2 = _p;
      _tmp$2 = _p$2;
    }
    _tmp$2.next = entry;
  }
  self.tail = idx;
  self.entries[idx] = entry;
  self.size = self.size + 1 | 0;
}
function _M0MPB3Map20add__entry__to__tailGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateiE(self, idx, entry) {
  const _bind$2 = self.tail;
  if (_bind$2 === -1) {
    self.head = entry;
  } else {
    const _tmp = self.entries;
    const _p = _bind$2 >>> 0 < _tmp.length ? _tmp[_bind$2] : $oob();
    let _tmp$2;
    if (_p === undefined) {
      _tmp$2 = $panic();
    } else {
      const _p$2 = _p;
      _tmp$2 = _p$2;
    }
    _tmp$2.next = entry;
  }
  self.tail = idx;
  self.entries[idx] = entry;
  self.size = self.size + 1 | 0;
}
function _M0MPB3Map20add__entry__to__tailGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateiE(self, idx, entry) {
  const _bind$2 = self.tail;
  if (_bind$2 === -1) {
    self.head = entry;
  } else {
    const _tmp = self.entries;
    const _p = _bind$2 >>> 0 < _tmp.length ? _tmp[_bind$2] : $oob();
    let _tmp$2;
    if (_p === undefined) {
      _tmp$2 = $panic();
    } else {
      const _p$2 = _p;
      _tmp$2 = _p$2;
    }
    _tmp$2.next = entry;
  }
  self.tail = idx;
  self.entries[idx] = entry;
  self.size = self.size + 1 | 0;
}
function _M0MPB3Map10set__entryGsiE(self, entry, new_idx) {
  const _bind$2 = entry.next;
  if (_bind$2 === undefined) {
    self.tail = new_idx;
  } else {
    const _Some = _bind$2;
    const _next = _Some;
    _next.prev = new_idx;
  }
  self.entries[new_idx] = entry;
}
function _M0MPB3Map10set__entryGsRP38bobzhang17codemirror_2dlang6syntax9TokenizerE(self, entry, new_idx) {
  const _bind$2 = entry.next;
  if (_bind$2 === undefined) {
    self.tail = new_idx;
  } else {
    const _Some = _bind$2;
    const _next = _Some;
    _next.prev = new_idx;
  }
  self.entries[new_idx] = entry;
}
function _M0MPB3Map10set__entryGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateiE(self, entry, new_idx) {
  const _bind$2 = entry.next;
  if (_bind$2 === undefined) {
    self.tail = new_idx;
  } else {
    const _Some = _bind$2;
    const _next = _Some;
    _next.prev = new_idx;
  }
  self.entries[new_idx] = entry;
}
function _M0MPB3Map10set__entryGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateiE(self, entry, new_idx) {
  const _bind$2 = entry.next;
  if (_bind$2 === undefined) {
    self.tail = new_idx;
  } else {
    const _Some = _bind$2;
    const _next = _Some;
    _next.prev = new_idx;
  }
  self.entries[new_idx] = entry;
}
function _M0MPB3Map10set__entryGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateiE(self, entry, new_idx) {
  const _bind$2 = entry.next;
  if (_bind$2 === undefined) {
    self.tail = new_idx;
  } else {
    const _Some = _bind$2;
    const _next = _Some;
    _next.prev = new_idx;
  }
  self.entries[new_idx] = entry;
}
function _M0MPB3Map10push__awayGsiE(self, idx, entry) {
  let _tmp = entry.psl + 1 | 0;
  let _tmp$2 = idx + 1 & self.capacity_mask;
  let _tmp$3 = entry;
  while (true) {
    const psl = _tmp;
    const idx$2 = _tmp$2;
    const entry$2 = _tmp$3;
    const _bind$2 = self.entries[idx$2];
    if (_bind$2 === undefined) {
      entry$2.psl = psl;
      _M0MPB3Map10set__entryGsiE(self, entry$2, idx$2);
      return;
    } else {
      const _Some = _bind$2;
      const _curr_entry = _Some;
      if (psl > _curr_entry.psl) {
        entry$2.psl = psl;
        _M0MPB3Map10set__entryGsiE(self, entry$2, idx$2);
        _tmp = _curr_entry.psl + 1 | 0;
        _tmp$2 = idx$2 + 1 & self.capacity_mask;
        _tmp$3 = _curr_entry;
        continue;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = idx$2 + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map10push__awayGsRP38bobzhang17codemirror_2dlang6syntax9TokenizerE(self, idx, entry) {
  let _tmp = entry.psl + 1 | 0;
  let _tmp$2 = idx + 1 & self.capacity_mask;
  let _tmp$3 = entry;
  while (true) {
    const psl = _tmp;
    const idx$2 = _tmp$2;
    const entry$2 = _tmp$3;
    const _bind$2 = self.entries[idx$2];
    if (_bind$2 === undefined) {
      entry$2.psl = psl;
      _M0MPB3Map10set__entryGsRP38bobzhang17codemirror_2dlang6syntax9TokenizerE(self, entry$2, idx$2);
      return;
    } else {
      const _Some = _bind$2;
      const _curr_entry = _Some;
      if (psl > _curr_entry.psl) {
        entry$2.psl = psl;
        _M0MPB3Map10set__entryGsRP38bobzhang17codemirror_2dlang6syntax9TokenizerE(self, entry$2, idx$2);
        _tmp = _curr_entry.psl + 1 | 0;
        _tmp$2 = idx$2 + 1 & self.capacity_mask;
        _tmp$3 = _curr_entry;
        continue;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = idx$2 + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map10push__awayGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateiE(self, idx, entry) {
  let _tmp = entry.psl + 1 | 0;
  let _tmp$2 = idx + 1 & self.capacity_mask;
  let _tmp$3 = entry;
  while (true) {
    const psl = _tmp;
    const idx$2 = _tmp$2;
    const entry$2 = _tmp$3;
    const _bind$2 = self.entries[idx$2];
    if (_bind$2 === undefined) {
      entry$2.psl = psl;
      _M0MPB3Map10set__entryGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateiE(self, entry$2, idx$2);
      return;
    } else {
      const _Some = _bind$2;
      const _curr_entry = _Some;
      if (psl > _curr_entry.psl) {
        entry$2.psl = psl;
        _M0MPB3Map10set__entryGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateiE(self, entry$2, idx$2);
        _tmp = _curr_entry.psl + 1 | 0;
        _tmp$2 = idx$2 + 1 & self.capacity_mask;
        _tmp$3 = _curr_entry;
        continue;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = idx$2 + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map10push__awayGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateiE(self, idx, entry) {
  let _tmp = entry.psl + 1 | 0;
  let _tmp$2 = idx + 1 & self.capacity_mask;
  let _tmp$3 = entry;
  while (true) {
    const psl = _tmp;
    const idx$2 = _tmp$2;
    const entry$2 = _tmp$3;
    const _bind$2 = self.entries[idx$2];
    if (_bind$2 === undefined) {
      entry$2.psl = psl;
      _M0MPB3Map10set__entryGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateiE(self, entry$2, idx$2);
      return;
    } else {
      const _Some = _bind$2;
      const _curr_entry = _Some;
      if (psl > _curr_entry.psl) {
        entry$2.psl = psl;
        _M0MPB3Map10set__entryGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateiE(self, entry$2, idx$2);
        _tmp = _curr_entry.psl + 1 | 0;
        _tmp$2 = idx$2 + 1 & self.capacity_mask;
        _tmp$3 = _curr_entry;
        continue;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = idx$2 + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map10push__awayGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateiE(self, idx, entry) {
  let _tmp = entry.psl + 1 | 0;
  let _tmp$2 = idx + 1 & self.capacity_mask;
  let _tmp$3 = entry;
  while (true) {
    const psl = _tmp;
    const idx$2 = _tmp$2;
    const entry$2 = _tmp$3;
    const _bind$2 = self.entries[idx$2];
    if (_bind$2 === undefined) {
      entry$2.psl = psl;
      _M0MPB3Map10set__entryGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateiE(self, entry$2, idx$2);
      return;
    } else {
      const _Some = _bind$2;
      const _curr_entry = _Some;
      if (psl > _curr_entry.psl) {
        entry$2.psl = psl;
        _M0MPB3Map10set__entryGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateiE(self, entry$2, idx$2);
        _tmp = _curr_entry.psl + 1 | 0;
        _tmp$2 = idx$2 + 1 & self.capacity_mask;
        _tmp$3 = _curr_entry;
        continue;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = idx$2 + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map20rehash__place__entryGsiE(self, outer) {
  const hash = outer.hash;
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind$2 = self.entries[idx];
    if (_bind$2 === undefined) {
      outer.psl = psl;
      outer.prev = self.tail;
      _M0MPB3Map20add__entry__to__tailGsiE(self, idx, outer);
      return undefined;
    } else {
      const _Some = _bind$2;
      const _curr = _Some;
      if (psl > _curr.psl) {
        _M0MPB3Map10push__awayGsiE(self, idx, _curr);
        outer.psl = psl;
        outer.prev = self.tail;
        _M0MPB3Map20add__entry__to__tailGsiE(self, idx, outer);
        return undefined;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = idx + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map20rehash__place__entryGsRP38bobzhang17codemirror_2dlang6syntax9TokenizerE(self, outer) {
  const hash = outer.hash;
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind$2 = self.entries[idx];
    if (_bind$2 === undefined) {
      outer.psl = psl;
      outer.prev = self.tail;
      _M0MPB3Map20add__entry__to__tailGsRP38bobzhang17codemirror_2dlang6syntax9TokenizerE(self, idx, outer);
      return undefined;
    } else {
      const _Some = _bind$2;
      const _curr = _Some;
      if (psl > _curr.psl) {
        _M0MPB3Map10push__awayGsRP38bobzhang17codemirror_2dlang6syntax9TokenizerE(self, idx, _curr);
        outer.psl = psl;
        outer.prev = self.tail;
        _M0MPB3Map20add__entry__to__tailGsRP38bobzhang17codemirror_2dlang6syntax9TokenizerE(self, idx, outer);
        return undefined;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = idx + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map20rehash__place__entryGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateiE(self, outer) {
  const hash = outer.hash;
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind$2 = self.entries[idx];
    if (_bind$2 === undefined) {
      outer.psl = psl;
      outer.prev = self.tail;
      _M0MPB3Map20add__entry__to__tailGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateiE(self, idx, outer);
      return undefined;
    } else {
      const _Some = _bind$2;
      const _curr = _Some;
      if (psl > _curr.psl) {
        _M0MPB3Map10push__awayGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateiE(self, idx, _curr);
        outer.psl = psl;
        outer.prev = self.tail;
        _M0MPB3Map20add__entry__to__tailGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateiE(self, idx, outer);
        return undefined;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = idx + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map20rehash__place__entryGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateiE(self, outer) {
  const hash = outer.hash;
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind$2 = self.entries[idx];
    if (_bind$2 === undefined) {
      outer.psl = psl;
      outer.prev = self.tail;
      _M0MPB3Map20add__entry__to__tailGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateiE(self, idx, outer);
      return undefined;
    } else {
      const _Some = _bind$2;
      const _curr = _Some;
      if (psl > _curr.psl) {
        _M0MPB3Map10push__awayGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateiE(self, idx, _curr);
        outer.psl = psl;
        outer.prev = self.tail;
        _M0MPB3Map20add__entry__to__tailGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateiE(self, idx, outer);
        return undefined;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = idx + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map20rehash__place__entryGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateiE(self, outer) {
  const hash = outer.hash;
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind$2 = self.entries[idx];
    if (_bind$2 === undefined) {
      outer.psl = psl;
      outer.prev = self.tail;
      _M0MPB3Map20add__entry__to__tailGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateiE(self, idx, outer);
      return undefined;
    } else {
      const _Some = _bind$2;
      const _curr = _Some;
      if (psl > _curr.psl) {
        _M0MPB3Map10push__awayGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateiE(self, idx, _curr);
        outer.psl = psl;
        outer.prev = self.tail;
        _M0MPB3Map20add__entry__to__tailGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateiE(self, idx, outer);
        return undefined;
      } else {
        _tmp = psl + 1 | 0;
        _tmp$2 = idx + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map4growGsiE(self) {
  const old_head = self.head;
  const new_capacity = self.capacity << 1;
  self.entries = $make_array_len_and_init(new_capacity, undefined);
  self.capacity = new_capacity;
  self.capacity_mask = new_capacity - 1 | 0;
  self.grow_at = _M0FPB21calc__grow__threshold(self.capacity);
  self.size = 0;
  self.head = undefined;
  self.tail = -1;
  let _tmp = old_head;
  while (true) {
    const x = _tmp;
    if (x === undefined) {
      return;
    } else {
      const _Some = x;
      const _e = _Some;
      const next_in_chain = _e.next;
      _e.next = undefined;
      _M0MPB3Map20rehash__place__entryGsiE(self, _e);
      _tmp = next_in_chain;
      continue;
    }
  }
}
function _M0MPB3Map4growGsRP38bobzhang17codemirror_2dlang6syntax9TokenizerE(self) {
  const old_head = self.head;
  const new_capacity = self.capacity << 1;
  self.entries = $make_array_len_and_init(new_capacity, undefined);
  self.capacity = new_capacity;
  self.capacity_mask = new_capacity - 1 | 0;
  self.grow_at = _M0FPB21calc__grow__threshold(self.capacity);
  self.size = 0;
  self.head = undefined;
  self.tail = -1;
  let _tmp = old_head;
  while (true) {
    const x = _tmp;
    if (x === undefined) {
      return;
    } else {
      const _Some = x;
      const _e = _Some;
      const next_in_chain = _e.next;
      _e.next = undefined;
      _M0MPB3Map20rehash__place__entryGsRP38bobzhang17codemirror_2dlang6syntax9TokenizerE(self, _e);
      _tmp = next_in_chain;
      continue;
    }
  }
}
function _M0MPB3Map4growGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateiE(self) {
  const old_head = self.head;
  const new_capacity = self.capacity << 1;
  self.entries = $make_array_len_and_init(new_capacity, undefined);
  self.capacity = new_capacity;
  self.capacity_mask = new_capacity - 1 | 0;
  self.grow_at = _M0FPB21calc__grow__threshold(self.capacity);
  self.size = 0;
  self.head = undefined;
  self.tail = -1;
  let _tmp = old_head;
  while (true) {
    const x = _tmp;
    if (x === undefined) {
      return;
    } else {
      const _Some = x;
      const _e = _Some;
      const next_in_chain = _e.next;
      _e.next = undefined;
      _M0MPB3Map20rehash__place__entryGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateiE(self, _e);
      _tmp = next_in_chain;
      continue;
    }
  }
}
function _M0MPB3Map4growGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateiE(self) {
  const old_head = self.head;
  const new_capacity = self.capacity << 1;
  self.entries = $make_array_len_and_init(new_capacity, undefined);
  self.capacity = new_capacity;
  self.capacity_mask = new_capacity - 1 | 0;
  self.grow_at = _M0FPB21calc__grow__threshold(self.capacity);
  self.size = 0;
  self.head = undefined;
  self.tail = -1;
  let _tmp = old_head;
  while (true) {
    const x = _tmp;
    if (x === undefined) {
      return;
    } else {
      const _Some = x;
      const _e = _Some;
      const next_in_chain = _e.next;
      _e.next = undefined;
      _M0MPB3Map20rehash__place__entryGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateiE(self, _e);
      _tmp = next_in_chain;
      continue;
    }
  }
}
function _M0MPB3Map4growGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateiE(self) {
  const old_head = self.head;
  const new_capacity = self.capacity << 1;
  self.entries = $make_array_len_and_init(new_capacity, undefined);
  self.capacity = new_capacity;
  self.capacity_mask = new_capacity - 1 | 0;
  self.grow_at = _M0FPB21calc__grow__threshold(self.capacity);
  self.size = 0;
  self.head = undefined;
  self.tail = -1;
  let _tmp = old_head;
  while (true) {
    const x = _tmp;
    if (x === undefined) {
      return;
    } else {
      const _Some = x;
      const _e = _Some;
      const next_in_chain = _e.next;
      _e.next = undefined;
      _M0MPB3Map20rehash__place__entryGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateiE(self, _e);
      _tmp = next_in_chain;
      continue;
    }
  }
}
function _M0MPB3Map15set__with__hashGsiE(self, key, value, hash) {
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind$2 = self.entries[idx];
    if (_bind$2 === undefined) {
      if (self.size >= self.grow_at) {
        _M0MPB3Map4growGsiE(self);
        _tmp = 0;
        _tmp$2 = hash & self.capacity_mask;
        continue;
      }
      const _bind$3 = self.tail;
      const _bind$4 = undefined;
      const entry = new _M0TPB5EntryGsiE(_bind$3, _bind$4, psl, hash, key, value);
      _M0MPB3Map20add__entry__to__tailGsiE(self, idx, entry);
      return undefined;
    } else {
      const _Some = _bind$2;
      const _curr_entry = _Some;
      if (_curr_entry.hash === hash && _curr_entry.key === key) {
        _curr_entry.value = value;
        return undefined;
      }
      if (psl > _curr_entry.psl) {
        if (self.size >= self.grow_at) {
          _M0MPB3Map4growGsiE(self);
          _tmp = 0;
          _tmp$2 = hash & self.capacity_mask;
          continue;
        }
        _M0MPB3Map10push__awayGsiE(self, idx, _curr_entry);
        const _bind$3 = self.tail;
        const _bind$4 = undefined;
        const entry = new _M0TPB5EntryGsiE(_bind$3, _bind$4, psl, hash, key, value);
        _M0MPB3Map20add__entry__to__tailGsiE(self, idx, entry);
        return undefined;
      }
      _tmp = psl + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map15set__with__hashGsRP38bobzhang17codemirror_2dlang6syntax9TokenizerE(self, key, value, hash) {
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind$2 = self.entries[idx];
    if (_bind$2 === undefined) {
      if (self.size >= self.grow_at) {
        _M0MPB3Map4growGsRP38bobzhang17codemirror_2dlang6syntax9TokenizerE(self);
        _tmp = 0;
        _tmp$2 = hash & self.capacity_mask;
        continue;
      }
      const _bind$3 = self.tail;
      const _bind$4 = undefined;
      const entry = new _M0TPB5EntryGsRP38bobzhang17codemirror_2dlang6syntax9TokenizerE(_bind$3, _bind$4, psl, hash, key, value);
      _M0MPB3Map20add__entry__to__tailGsRP38bobzhang17codemirror_2dlang6syntax9TokenizerE(self, idx, entry);
      return undefined;
    } else {
      const _Some = _bind$2;
      const _curr_entry = _Some;
      if (_curr_entry.hash === hash && _curr_entry.key === key) {
        _curr_entry.value = value;
        return undefined;
      }
      if (psl > _curr_entry.psl) {
        if (self.size >= self.grow_at) {
          _M0MPB3Map4growGsRP38bobzhang17codemirror_2dlang6syntax9TokenizerE(self);
          _tmp = 0;
          _tmp$2 = hash & self.capacity_mask;
          continue;
        }
        _M0MPB3Map10push__awayGsRP38bobzhang17codemirror_2dlang6syntax9TokenizerE(self, idx, _curr_entry);
        const _bind$3 = self.tail;
        const _bind$4 = undefined;
        const entry = new _M0TPB5EntryGsRP38bobzhang17codemirror_2dlang6syntax9TokenizerE(_bind$3, _bind$4, psl, hash, key, value);
        _M0MPB3Map20add__entry__to__tailGsRP38bobzhang17codemirror_2dlang6syntax9TokenizerE(self, idx, entry);
        return undefined;
      }
      _tmp = psl + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map15set__with__hashGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateiE(self, key, value, hash) {
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind$2 = self.entries[idx];
    if (_bind$2 === undefined) {
      if (self.size >= self.grow_at) {
        _M0MPB3Map4growGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateiE(self);
        _tmp = 0;
        _tmp$2 = hash & self.capacity_mask;
        continue;
      }
      const _bind$3 = self.tail;
      const _bind$4 = undefined;
      const entry = new _M0TPB5EntryGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateiE(_bind$3, _bind$4, psl, hash, key, value);
      _M0MPB3Map20add__entry__to__tailGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateiE(self, idx, entry);
      return undefined;
    } else {
      const _Some = _bind$2;
      const _curr_entry = _Some;
      if (_curr_entry.hash === hash && _M0IP48bobzhang17codemirror_2dlang6syntax4yaml5StatePB2Eq5equal(_curr_entry.key, key)) {
        _curr_entry.value = value;
        return undefined;
      }
      if (psl > _curr_entry.psl) {
        if (self.size >= self.grow_at) {
          _M0MPB3Map4growGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateiE(self);
          _tmp = 0;
          _tmp$2 = hash & self.capacity_mask;
          continue;
        }
        _M0MPB3Map10push__awayGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateiE(self, idx, _curr_entry);
        const _bind$3 = self.tail;
        const _bind$4 = undefined;
        const entry = new _M0TPB5EntryGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateiE(_bind$3, _bind$4, psl, hash, key, value);
        _M0MPB3Map20add__entry__to__tailGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateiE(self, idx, entry);
        return undefined;
      }
      _tmp = psl + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map15set__with__hashGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateiE(self, key, value, hash) {
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind$2 = self.entries[idx];
    if (_bind$2 === undefined) {
      if (self.size >= self.grow_at) {
        _M0MPB3Map4growGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateiE(self);
        _tmp = 0;
        _tmp$2 = hash & self.capacity_mask;
        continue;
      }
      const _bind$3 = self.tail;
      const _bind$4 = undefined;
      const entry = new _M0TPB5EntryGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateiE(_bind$3, _bind$4, psl, hash, key, value);
      _M0MPB3Map20add__entry__to__tailGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateiE(self, idx, entry);
      return undefined;
    } else {
      const _Some = _bind$2;
      const _curr_entry = _Some;
      if (_curr_entry.hash === hash && _M0IP48bobzhang17codemirror_2dlang6syntax6mllike5StatePB2Eq5equal(_curr_entry.key, key)) {
        _curr_entry.value = value;
        return undefined;
      }
      if (psl > _curr_entry.psl) {
        if (self.size >= self.grow_at) {
          _M0MPB3Map4growGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateiE(self);
          _tmp = 0;
          _tmp$2 = hash & self.capacity_mask;
          continue;
        }
        _M0MPB3Map10push__awayGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateiE(self, idx, _curr_entry);
        const _bind$3 = self.tail;
        const _bind$4 = undefined;
        const entry = new _M0TPB5EntryGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateiE(_bind$3, _bind$4, psl, hash, key, value);
        _M0MPB3Map20add__entry__to__tailGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateiE(self, idx, entry);
        return undefined;
      }
      _tmp = psl + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map15set__with__hashGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateiE(self, key, value, hash) {
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp;
    const idx = _tmp$2;
    const _bind$2 = self.entries[idx];
    if (_bind$2 === undefined) {
      if (self.size >= self.grow_at) {
        _M0MPB3Map4growGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateiE(self);
        _tmp = 0;
        _tmp$2 = hash & self.capacity_mask;
        continue;
      }
      const _bind$3 = self.tail;
      const _bind$4 = undefined;
      const entry = new _M0TPB5EntryGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateiE(_bind$3, _bind$4, psl, hash, key, value);
      _M0MPB3Map20add__entry__to__tailGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateiE(self, idx, entry);
      return undefined;
    } else {
      const _Some = _bind$2;
      const _curr_entry = _Some;
      if (_curr_entry.hash === hash && _M0IP48bobzhang17codemirror_2dlang6syntax7moonbit5StatePB2Eq5equal(_curr_entry.key, key)) {
        _curr_entry.value = value;
        return undefined;
      }
      if (psl > _curr_entry.psl) {
        if (self.size >= self.grow_at) {
          _M0MPB3Map4growGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateiE(self);
          _tmp = 0;
          _tmp$2 = hash & self.capacity_mask;
          continue;
        }
        _M0MPB3Map10push__awayGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateiE(self, idx, _curr_entry);
        const _bind$3 = self.tail;
        const _bind$4 = undefined;
        const entry = new _M0TPB5EntryGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateiE(_bind$3, _bind$4, psl, hash, key, value);
        _M0MPB3Map20add__entry__to__tailGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateiE(self, idx, entry);
        return undefined;
      }
      _tmp = psl + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map3setGsiE(self, key, value) {
  _M0MPB3Map15set__with__hashGsiE(self, key, value, _M0IPC16string6StringPB4Hash4hash(key));
}
function _M0MPB3Map3setGsRP38bobzhang17codemirror_2dlang6syntax9TokenizerE(self, key, value) {
  _M0MPB3Map15set__with__hashGsRP38bobzhang17codemirror_2dlang6syntax9TokenizerE(self, key, value, _M0IPC16string6StringPB4Hash4hash(key));
}
function _M0MPB3Map3setGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateiE(self, key, value) {
  _M0MPB3Map15set__with__hashGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateiE(self, key, value, _M0IP016_24default__implPB4Hash4hashGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateE(key));
}
function _M0MPB3Map3setGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateiE(self, key, value) {
  _M0MPB3Map15set__with__hashGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateiE(self, key, value, _M0IP016_24default__implPB4Hash4hashGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateE(key));
}
function _M0MPB3Map3setGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateiE(self, key, value) {
  _M0MPB3Map15set__with__hashGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateiE(self, key, value, _M0IP016_24default__implPB4Hash4hashGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateE(key));
}
function _M0MPB3Map3MapGsiE(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : _M0FPB21capacity__for__length(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? _M0FPB21capacity__for__length(_capacity > length ? _capacity : length) : $panic("capacity must be non-negative");
  }
  const m = _M0FPB8new__mapGsiE(capacity$2);
  const _bind$2 = arr.end - arr.start | 0;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const e = arr.buf[arr.start + _ | 0];
      _M0MPB3Map3setGsiE(m, e._0, e._1);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function _M0MPB3Map3MapGsRP38bobzhang17codemirror_2dlang6syntax9TokenizerE(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : _M0FPB21capacity__for__length(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? _M0FPB21capacity__for__length(_capacity > length ? _capacity : length) : $panic("capacity must be non-negative");
  }
  const m = _M0FPB8new__mapGsRP38bobzhang17codemirror_2dlang6syntax9TokenizerE(capacity$2);
  const _bind$2 = arr.end - arr.start | 0;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const e = arr.buf[arr.start + _ | 0];
      _M0MPB3Map3setGsRP38bobzhang17codemirror_2dlang6syntax9TokenizerE(m, e._0, e._1);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function _M0MPB3Map3MapGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateiE(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : _M0FPB21capacity__for__length(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? _M0FPB21capacity__for__length(_capacity > length ? _capacity : length) : $panic("capacity must be non-negative");
  }
  const m = _M0FPB8new__mapGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateiE(capacity$2);
  const _bind$2 = arr.end - arr.start | 0;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const e = arr.buf[arr.start + _ | 0];
      _M0MPB3Map3setGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateiE(m, e._0, e._1);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function _M0MPB3Map3MapGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateiE(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : _M0FPB21capacity__for__length(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? _M0FPB21capacity__for__length(_capacity > length ? _capacity : length) : $panic("capacity must be non-negative");
  }
  const m = _M0FPB8new__mapGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateiE(capacity$2);
  const _bind$2 = arr.end - arr.start | 0;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const e = arr.buf[arr.start + _ | 0];
      _M0MPB3Map3setGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateiE(m, e._0, e._1);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function _M0MPB3Map3MapGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateiE(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : _M0FPB21capacity__for__length(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? _M0FPB21capacity__for__length(_capacity > length ? _capacity : length) : $panic("capacity must be non-negative");
  }
  const m = _M0FPB8new__mapGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateiE(capacity$2);
  const _bind$2 = arr.end - arr.start | 0;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const e = arr.buf[arr.start + _ | 0];
      _M0MPB3Map3setGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateiE(m, e._0, e._1);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function _M0MPB3Map3getGsiE(self, key) {
  const hash = _M0IPC16string6StringPB4Hash4hash(key);
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp;
    const idx = _tmp$2;
    const _bind$2 = self.entries[idx];
    if (_bind$2 === undefined) {
      return undefined;
    } else {
      const _Some = _bind$2;
      const _entry = _Some;
      if (_entry.hash === hash && _entry.key === key) {
        return _entry.value;
      }
      if (i > _entry.psl) {
        return undefined;
      }
      _tmp = i + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map3getGsRP38bobzhang17codemirror_2dlang6syntax9TokenizerE(self, key) {
  const hash = _M0IPC16string6StringPB4Hash4hash(key);
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp;
    const idx = _tmp$2;
    const _bind$2 = self.entries[idx];
    if (_bind$2 === undefined) {
      return undefined;
    } else {
      const _Some = _bind$2;
      const _entry = _Some;
      if (_entry.hash === hash && _entry.key === key) {
        return _entry.value;
      }
      if (i > _entry.psl) {
        return undefined;
      }
      _tmp = i + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map3getGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateiE(self, key) {
  const hash = _M0IP016_24default__implPB4Hash4hashGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateE(key);
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp;
    const idx = _tmp$2;
    const _bind$2 = self.entries[idx];
    if (_bind$2 === undefined) {
      return undefined;
    } else {
      const _Some = _bind$2;
      const _entry = _Some;
      if (_entry.hash === hash && _M0IP48bobzhang17codemirror_2dlang6syntax4yaml5StatePB2Eq5equal(_entry.key, key)) {
        return _entry.value;
      }
      if (i > _entry.psl) {
        return undefined;
      }
      _tmp = i + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map3getGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateiE(self, key) {
  const hash = _M0IP016_24default__implPB4Hash4hashGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateE(key);
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp;
    const idx = _tmp$2;
    const _bind$2 = self.entries[idx];
    if (_bind$2 === undefined) {
      return undefined;
    } else {
      const _Some = _bind$2;
      const _entry = _Some;
      if (_entry.hash === hash && _M0IP48bobzhang17codemirror_2dlang6syntax6mllike5StatePB2Eq5equal(_entry.key, key)) {
        return _entry.value;
      }
      if (i > _entry.psl) {
        return undefined;
      }
      _tmp = i + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map3getGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateiE(self, key) {
  const hash = _M0IP016_24default__implPB4Hash4hashGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateE(key);
  let _tmp = 0;
  let _tmp$2 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp;
    const idx = _tmp$2;
    const _bind$2 = self.entries[idx];
    if (_bind$2 === undefined) {
      return undefined;
    } else {
      const _Some = _bind$2;
      const _entry = _Some;
      if (_entry.hash === hash && _M0IP48bobzhang17codemirror_2dlang6syntax7moonbit5StatePB2Eq5equal(_entry.key, key)) {
        return _entry.value;
      }
      if (i > _entry.psl) {
        return undefined;
      }
      _tmp = i + 1 | 0;
      _tmp$2 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map4iterGsRPC14json4JsonE(self) {
  const curr_entry = new _M0TPB8MutLocalGORPB5EntryGsRPC14json4JsonEE(self.head);
  const len = self.size;
  const remaining = new _M0TPB8MutLocalGiE(len);
  return _M0MPB4Iter4IterGUsRPC14json4JsonEE(() => {
    _L: {
      if (remaining.val > 0) {
        const _bind$2 = curr_entry.val;
        if (_bind$2 === undefined) {
          break _L;
        } else {
          const _Some = _bind$2;
          const _x = _Some;
          const _key = _x.key;
          const _value = _x.value;
          const _next = _x.next;
          curr_entry.val = _next;
          remaining.val = remaining.val - 1 | 0;
          return { _0: _key, _1: _value };
        }
      } else {
        break _L;
      }
    }
    return undefined;
  }, len);
}
function _M0MPB6Hasher13combine__bool(self, value) {
  _M0MPB6Hasher13combine__uint(self, value ? 1 : 0);
}
function _M0MPB6Hasher15combine__string(self, value) {
  const _bind$2 = value.length;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const cu = value.charCodeAt(_);
      _M0MPB6Hasher13combine__uint(self, cu);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      return;
    }
  }
}
function _M0IPC16string6StringPB4Hash13hash__combine(self, hasher) {
  _M0MPB6Hasher15combine__string(hasher, self);
}
function _M0IPC16string6StringPB4Hash4hash(self) {
  let acc = (_M0FPB4seed >>> 0) + (374761393 >>> 0) | 0;
  const _bind$2 = self.length;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const cu = self.charCodeAt(_);
      acc = (acc >>> 0) + (4 >>> 0) | 0;
      acc = _M0FPB13consume4__acc(acc, cu);
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0FPB13finalize__acc(acc);
}
function _M0IPC13int3IntPB4Hash13hash__combine(self, hasher) {
  _M0MPB6Hasher12combine__int(hasher, self);
}
function _M0IPC16double6DoublePB4Show10to__string(self) {
  return String(self);
}
function _M0IPC14bool4BoolPB4Hash13hash__combine(self, hasher) {
  _M0MPB6Hasher13combine__bool(hasher, self);
}
function _M0MPC15array9ArrayView3getGRPC16string10StringViewE(self, index) {
  const len = self.end - self.start | 0;
  return index >= 0 && index < len ? self.buf[self.start + index | 0] : undefined;
}
function _M0MPC15array5Array12unsafe__blitGUsWRPC16string10StringViewEbEE(dst, dst_offset, src, src_offset, len) {
  _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGRPC16string10StringViewEE(dst.buf, dst_offset, src.buf, src_offset, len);
}
function _M0MPC15array5Array12unsafe__blitGRP38bobzhang17codemirror_2dlang6syntax9TokenTypeE(dst, dst_offset, src, src_offset, len) {
  _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGRP38bobzhang17codemirror_2dlang6syntax9TokenTypeEE(dst.buf, dst_offset, src.buf, src_offset, len);
}
function _M0MPC15array5Array3popGiE(self) {
  const len = self.len;
  if (len === 0) {
    return undefined;
  } else {
    const index = len - 1 | 0;
    const v = self.buf[index];
    self.len = index;
    return v;
  }
}
function _M0MPC15array5Array3popGRPC14json10WriteFrameE(self) {
  const len = self.len;
  if (len === 0) {
    return undefined;
  } else {
    const index = len - 1 | 0;
    const v = self.buf[index];
    self.len = index;
    return v;
  }
}
function _M0MPC15array5Array4copyGUsWRPC16string10StringViewEbEE(self) {
  const len = self.len;
  if (len === 0) {
    return new _M0TPB5ArrayGUsWRPC16string10StringViewEbEE([], 0);
  }
  const arr = _M0MPC15array5Array20unsafe__make__uninitGUsWRPC16string10StringViewEbEE(len);
  _M0MPC15array5Array12unsafe__blitGUsWRPC16string10StringViewEbEE(arr, 0, self, 0, len);
  return arr;
}
function _M0MPC15array5Array4copyGRP38bobzhang17codemirror_2dlang6syntax9TokenTypeE(self) {
  const len = self.len;
  if (len === 0) {
    return new _M0TPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax9TokenTypeE([], 0);
  }
  const arr = _M0MPC15array5Array20unsafe__make__uninitGRP38bobzhang17codemirror_2dlang6syntax9TokenTypeE(len);
  _M0MPC15array5Array12unsafe__blitGRP38bobzhang17codemirror_2dlang6syntax9TokenTypeE(arr, 0, self, 0, len);
  return arr;
}
function _M0MPC15array5Array5clearGUiiEE(self) {
  if (0 <= self.len) {
    self.len = 0;
    return;
  } else {
    $panic();
    return;
  }
}
function _M0MPC15array5Array18binary__search__byGUiiEE(self, cmp) {
  const _p = new _M0TPB9ArrayViewGUiiEE(self.buf, 0, self.len);
  const _p$2 = _p.end - _p.start | 0;
  let _tmp = 0;
  let _tmp$2 = _p$2;
  while (true) {
    const _p$3 = _tmp;
    const _p$4 = _tmp$2;
    if (_p$3 < _p$4) {
      const _p$5 = _p$3 + ((_p$4 - _p$3 | 0) / 2 | 0) | 0;
      if (cmp(_p.buf[_p.start + _p$5 | 0]) < 0) {
        _tmp = _p$5 + 1 | 0;
        continue;
      } else {
        _tmp$2 = _p$5;
        continue;
      }
    } else {
      return _p$3 < _p$2 && cmp(_p.buf[_p.start + _p$3 | 0]) === 0 ? new _M0DTPB6ResultGiiE2Ok(_p$3) : new _M0DTPB6ResultGiiE3Err(_p$3);
    }
  }
}
function _M0MPC15array5Array4lastGRP38bobzhang17codemirror_2dlang6syntax5PieceE(self) {
  if (self.len === 0) {
    return undefined;
  } else {
    const _bind$2 = self.len - 1 | 0;
    const _last = self.buf[_bind$2];
    return _last;
  }
}
function _M0MPC14json4Json4JsonGdE(value) {
  return _M0IPC16double6DoublePC14json6ToJson8to__json(value);
}
function _M0IPC13int3IntPC14json6ToJson8to__json(self) {
  const _p = self + 0;
  const _p$2 = undefined;
  return new _M0DTPC14json4Json6Number(_p, _p$2);
}
function _M0IPC16double6DoublePC14json6ToJson8to__json(self) {
  if (self !== self) {
    const _p = "NaN";
    return new _M0DTPC14json4Json6String(_p);
  } else {
    if (self > $i64_reinterpret_f64(9218868437227405311n)) {
      const _p = "Infinity";
      return new _M0DTPC14json4Json6String(_p);
    } else {
      if (self < $i64_reinterpret_f64(18442240474082181119n)) {
        const _p = "-Infinity";
        return new _M0DTPC14json4Json6String(_p);
      } else {
        const _p = undefined;
        return new _M0DTPC14json4Json6Number(self, _p);
      }
    }
  }
}
function _M0FPC14json21first__escape__scalar(str, escape_slash, start, end) {
  let _tmp = start;
  while (true) {
    const i = _tmp;
    if (i < end) {
      const _p = str.charCodeAt(i);
      if (_p === 34 || (_p === 92 || (_p < 32 || escape_slash && _p === 47))) {
        return i;
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return end;
}
function _M0FPC14json13first__escape(str, escape_slash) {
  return _M0FPC14json21first__escape__scalar(str, escape_slash, 0, str.length);
}
function _M0FPC14json13write__escape(buf, code) {
  switch (code) {
    case 34: {
      const _p = "\\\"";
      buf.val = `${buf.val}${_p}`;
      return;
    }
    case 92: {
      const _p$2 = "\\\\";
      buf.val = `${buf.val}${_p$2}`;
      return;
    }
    case 47: {
      const _p$3 = "\\/";
      buf.val = `${buf.val}${_p$3}`;
      return;
    }
    case 10: {
      const _p$4 = "\\n";
      buf.val = `${buf.val}${_p$4}`;
      return;
    }
    case 13: {
      const _p$5 = "\\r";
      buf.val = `${buf.val}${_p$5}`;
      return;
    }
    case 8: {
      const _p$6 = "\\b";
      buf.val = `${buf.val}${_p$6}`;
      return;
    }
    case 9: {
      const _p$7 = "\\t";
      buf.val = `${buf.val}${_p$7}`;
      return;
    }
    case 12: {
      const _p$8 = "\\f";
      buf.val = `${buf.val}${_p$8}`;
      return;
    }
    default: {
      const _p$9 = "\\u00";
      buf.val = `${buf.val}${_p$9}`;
      _M0MPB13StringBuilder13write__objectGsE(buf, _M0MPC14byte4Byte7to__hex(code & 255));
      return;
    }
  }
}
function _M0FPC14json14write__escaped(buf, str, escape_slash) {
  const first = _M0FPC14json13first__escape(str, escape_slash);
  if (first === str.length) {
    buf.val = `${buf.val}${str}`;
    return undefined;
  }
  let run_start = 0;
  const _bind$2 = str.length;
  let _tmp = first;
  while (true) {
    const i = _tmp;
    if (i < _bind$2) {
      const code = str.charCodeAt(i);
      if (code === 34 || (code === 92 || (code < 32 || escape_slash && code === 47))) {
        const _bind$3 = run_start;
        const _bind$4 = str.length;
        const _bind$5 = _M0MPC16string6String28unsafe__exact__start__offset(str, 0, _bind$4, _bind$3);
        const _bind$6 = _M0MPC16string6String26unsafe__exact__end__offset(str, 0, _bind$5, _bind$4, i);
        _M0IPB13StringBuilderPB6Logger11write__view(buf, new _M0TPC16string10StringView(str, _bind$5, _bind$6));
        _M0FPC14json13write__escape(buf, code);
        run_start = i + 1 | 0;
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const _bind$3 = run_start;
  const _bind$4 = str.length;
  const _bind$5 = _M0MPC16string6String28unsafe__exact__start__offset(str, 0, _bind$4, _bind$3);
  _M0IPB13StringBuilderPB6Logger11write__view(buf, new _M0TPC16string10StringView(str, _bind$5, _bind$4));
}
function _M0FPC14json13write__indent(buf, cache, level, indent) {
  while (true) {
    if (cache.len <= level) {
      if (cache.len >= 1) {
        const _bind$2 = cache.len - 1 | 0;
        const _last = cache.buf[_bind$2];
        _M0MPC15array5Array4pushGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(cache, `${_last}${_M0MPC16string6String6repeat(" ", indent)}`);
      } else {
        _M0MPC15array5Array4pushGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(cache, "\n");
      }
      continue;
    } else {
      break;
    }
  }
  if (level < 0 || level >= cache.len) {
    $panic();
  }
  const _p = cache.buf[level];
  buf.val = `${buf.val}${_p}`;
}
function _M0MPC14json4Json17stringify_2einner(self, escape_slash, indent, replacer) {
  const buf = _M0MPB13StringBuilder21StringBuilder_2einner(0);
  const indent_cache = new _M0TPB5ArrayGsE([], 0);
  const stack = new _M0TPB5ArrayGRPC14json10WriteFrameE([], 0);
  let depth = 0;
  let _tmp = self;
  _L: while (true) {
    const x = _tmp;
    if (x === undefined) {
      if (stack.len === 0) {
        break;
      } else {
        const _bind$2 = stack.len - 1 | 0;
        const _x = stack.buf[_bind$2];
        if (_x.$tag === 0) {
          const _Array = _x;
          const _arr = _Array._0;
          const _i = _Array._1;
          if (_i < _arr.len) {
            if (_i < 0 || _i >= _arr.len) {
              $panic();
            }
            const element = _arr.buf[_i];
            _Array._1 = _i + 1 | 0;
            if (_i > 0) {
              _M0IPB13StringBuilderPB6Logger11write__char(buf, 44);
              if (indent > 0) {
                _M0FPC14json13write__indent(buf, indent_cache, depth, indent);
              }
            }
            _tmp = element;
            continue;
          } else {
            depth = depth - 1 | 0;
            _M0MPC15array5Array3popGRPC14json10WriteFrameE(stack);
            if (indent > 0) {
              _M0FPC14json13write__indent(buf, indent_cache, depth, indent);
            }
            _M0IPB13StringBuilderPB6Logger11write__char(buf, 93);
            _tmp = undefined;
            continue;
          }
        } else {
          const _Object = _x;
          const _iterator = _Object._0;
          const _first = _Object._1;
          const _bind$3 = _M0MPB4Iter4nextGUsRPC14json4JsonEE(_iterator);
          if (_bind$3 === undefined) {
            depth = depth - 1 | 0;
            _M0MPC15array5Array3popGRPC14json10WriteFrameE(stack);
            if (indent > 0 && !_first) {
              _M0FPC14json13write__indent(buf, indent_cache, depth, indent);
            }
            _M0IPB13StringBuilderPB6Logger11write__char(buf, 125);
            _tmp = undefined;
            continue;
          } else {
            const _Some = _bind$3;
            const _x$2 = _Some;
            const _k = _x$2._0;
            const _v = _x$2._1;
            let v2 = _v;
            if (replacer === undefined) {
            } else {
              const _Some$2 = replacer;
              const _replacer = _Some$2;
              const _func = _replacer.f;
              const _bind$4 = _func(_k, _v);
              if (_bind$4 === undefined) {
                _tmp = undefined;
                continue;
              } else {
                const _Some$3 = _bind$4;
                const _v$2 = _Some$3;
                v2 = _v$2;
              }
            }
            if (!_first) {
              _M0IPB13StringBuilderPB6Logger11write__char(buf, 44);
            }
            if (indent > 0) {
              _M0FPC14json13write__indent(buf, indent_cache, depth, indent);
            }
            _M0IPB13StringBuilderPB6Logger11write__char(buf, 34);
            _M0FPC14json14write__escaped(buf, _k, escape_slash);
            const _p = "\":";
            buf.val = `${buf.val}${_p}`;
            if (indent > 0) {
              _M0IPB13StringBuilderPB6Logger11write__char(buf, 32);
            }
            _Object._1 = false;
            _tmp = v2;
            continue;
          }
        }
      }
    } else {
      const _Some = x;
      const _value = _Some;
      switch (_value.$tag) {
        case 6: {
          const _Object = _value;
          const _members = _Object._0;
          if (_members.size === 0) {
            const _p = "{}";
            buf.val = `${buf.val}${_p}`;
          } else {
            depth = depth + 1 | 0;
            _M0IPB13StringBuilderPB6Logger11write__char(buf, 123);
            _M0MPC15array5Array4pushGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(stack, new _M0DTPC14json10WriteFrame6Object(_M0MPB3Map4iterGsRPC14json4JsonE(_members), true));
          }
          break;
        }
        case 5: {
          const _Array = _value;
          const _arr = _Array._0;
          if (_arr.len === 0) {
            const _p = "[]";
            buf.val = `${buf.val}${_p}`;
          } else {
            depth = depth + 1 | 0;
            _M0IPB13StringBuilderPB6Logger11write__char(buf, 91);
            if (indent > 0) {
              _M0FPC14json13write__indent(buf, indent_cache, depth, indent);
            }
            _M0MPC15array5Array4pushGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(stack, new _M0DTPC14json10WriteFrame5Array(_arr, 0));
          }
          break;
        }
        case 4: {
          const _String = _value;
          const _s = _String._0;
          _M0IPB13StringBuilderPB6Logger11write__char(buf, 34);
          _M0FPC14json14write__escaped(buf, _s, escape_slash);
          _M0IPB13StringBuilderPB6Logger11write__char(buf, 34);
          break;
        }
        case 3: {
          const _Number = _value;
          const _n = _Number._0;
          const _repr = _Number._1;
          if (_repr === undefined) {
            if (!(_n >= _M0FPB18double__min__value && _n <= _M0FPB18double__max__value)) {
              _tmp = _M0MPC14json4Json4JsonGdE(_n);
              continue _L;
            } else {
              _M0MPB13StringBuilder13write__objectGdE(buf, _n);
            }
          } else {
            const _Some$2 = _repr;
            const _r = _Some$2;
            buf.val = `${buf.val}${_r}`;
          }
          break;
        }
        case 1: {
          const _p = "true";
          buf.val = `${buf.val}${_p}`;
          break;
        }
        case 2: {
          const _p$2 = "false";
          buf.val = `${buf.val}${_p$2}`;
          break;
        }
        default: {
          const _p$3 = "null";
          buf.val = `${buf.val}${_p$3}`;
        }
      }
      _tmp = undefined;
      continue;
    }
  }
  return buf.val;
}
function _M0IP38bobzhang17codemirror_2dlang6syntax14TokenizerStatePB4Hash13hash__combine(_x_588, _x_589) {
  _M0IPC13int3IntPB4Hash13hash__combine(_x_588, _x_589);
}
function _M0FP38bobzhang17codemirror_2dlang6syntax5first(word) {
  return (word.end - word.start | 0) === 0 ? 0 : word.str.charCodeAt(word.start) & 127;
}
function _M0FP38bobzhang17codemirror_2dlang6syntax4hash(word) {
  const n = word.end - word.start | 0;
  if (n > 0) {
    const h = Math.imul(n, -1640531535) ^ (Math.imul(word.str.charCodeAt(word.start), -2048144789) | 0) ^ (Math.imul(word.str.charCodeAt(word.start + (n / 2 | 0) | 0), 668265263) | 0) ^ (Math.imul(word.str.charCodeAt(word.start + (n - 1 | 0) | 0), -1028477387) | 0);
    return h ^ h >> 15;
  } else {
    return 0;
  }
}
function _M0FP38bobzhang17codemirror_2dlang6syntax11length__bit(word) {
  const _p = word.end - word.start | 0;
  return 1 << (_p < 31 ? _p : 31);
}
function _M0MP38bobzhang17codemirror_2dlang6syntax7WordMap3newGRP38bobzhang17codemirror_2dlang6syntax3TagE(groups) {
  let count = 0;
  const _bind$2 = groups.length;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const group = groups[_];
      const _tmp$2 = count;
      const _p = group._0;
      count = _tmp$2 + _p.length | 0;
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  let size = 1;
  while (true) {
    if (size < (Math.imul(count, 2) | 0)) {
      size = Math.imul(size, 2) | 0;
      continue;
    } else {
      break;
    }
  }
  const filter = $make_array_len_and_init(128, 0);
  const slots = $make_array_len_and_init(size, 0);
  const hashes = $make_array_len_and_init(size, 0);
  const words = new _M0TPB5ArrayGsE([], 0);
  const values = new _M0TPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax3TagE([], 0);
  const _bind$3 = groups.length;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$3) {
      const group = groups[_];
      const _group_words = group._0;
      const _value = group._1;
      const _bind$4 = _group_words.length;
      let _tmp$3 = 0;
      while (true) {
        const _$2 = _tmp$3;
        if (_$2 < _bind$4) {
          const word = _group_words[_$2];
          const h = _M0FP38bobzhang17codemirror_2dlang6syntax4hash(new _M0TPC16string10StringView(word, 0, word.length));
          let i = h & (size - 1 | 0);
          while (true) {
            let _tmp$4;
            const _tmp$5 = i;
            if ((_tmp$5 >>> 0 < slots.length ? slots[_tmp$5] : $oob()) !== 0) {
              const _tmp$6 = i;
              const _bind$5 = (_tmp$6 >>> 0 < slots.length ? slots[_tmp$6] : $oob()) - 1 | 0;
              if (_bind$5 < 0 || _bind$5 >= words.len) {
                $panic();
              }
              const _p = words.buf[_bind$5];
              _tmp$4 = !(_p === word);
            } else {
              _tmp$4 = false;
            }
            if (_tmp$4) {
              i = i + 1 & (size - 1 | 0);
              continue;
            } else {
              break;
            }
          }
          const _tmp$4 = i;
          if ((_tmp$4 >>> 0 < slots.length ? slots[_tmp$4] : $oob()) === 0) {
            const _tmp$5 = _M0FP38bobzhang17codemirror_2dlang6syntax5first(new _M0TPC16string10StringView(word, 0, word.length));
            const _tmp$6 = _M0FP38bobzhang17codemirror_2dlang6syntax5first(new _M0TPC16string10StringView(word, 0, word.length));
            if (_tmp$5 >>> 0 < filter.length) {
              filter[_tmp$5] = (_tmp$6 >>> 0 < filter.length ? filter[_tmp$6] : $oob()) | _M0FP38bobzhang17codemirror_2dlang6syntax11length__bit(new _M0TPC16string10StringView(word, 0, word.length));
            } else {
              $oob();
            }
            _M0MPC15array5Array4pushGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(words, word);
            _M0MPC15array5Array4pushGRP38bobzhang17codemirror_2dlang6syntax3TagE(values, _value);
            const _tmp$7 = i;
            if (_tmp$7 >>> 0 < slots.length) {
              slots[_tmp$7] = words.len;
            } else {
              $oob();
            }
            const _tmp$8 = i;
            if (_tmp$8 >>> 0 < hashes.length) {
              hashes[_tmp$8] = h;
            } else {
              $oob();
            }
          }
          _tmp$3 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return new _M0TP38bobzhang17codemirror_2dlang6syntax7WordMapGRP38bobzhang17codemirror_2dlang6syntax3TagE(filter, slots, hashes, _M0MPC15array10FixedArray11from__arrayGsE(new _M0TPB9ArrayViewGsE(words.buf, 0, words.len)), _M0MPC15array10FixedArray11from__arrayGRP38bobzhang17codemirror_2dlang6syntax3TagE(new _M0TPB9ArrayViewGRP38bobzhang17codemirror_2dlang6syntax3TagE(values.buf, 0, values.len)));
}
function _M0MP38bobzhang17codemirror_2dlang6syntax7WordMap3newGRP48bobzhang17codemirror_2dlang6syntax6mllike4WordE(groups) {
  let count = 0;
  const _bind$2 = groups.length;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const group = groups[_];
      const _tmp$2 = count;
      const _p = group._0;
      count = _tmp$2 + _p.length | 0;
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  let size = 1;
  while (true) {
    if (size < (Math.imul(count, 2) | 0)) {
      size = Math.imul(size, 2) | 0;
      continue;
    } else {
      break;
    }
  }
  const filter = $make_array_len_and_init(128, 0);
  const slots = $make_array_len_and_init(size, 0);
  const hashes = $make_array_len_and_init(size, 0);
  const words = new _M0TPB5ArrayGsE([], 0);
  const values = new _M0TPB5ArrayGRP48bobzhang17codemirror_2dlang6syntax6mllike4WordE([], 0);
  const _bind$3 = groups.length;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$3) {
      const group = groups[_];
      const _group_words = group._0;
      const _value = group._1;
      const _bind$4 = _group_words.length;
      let _tmp$3 = 0;
      while (true) {
        const _$2 = _tmp$3;
        if (_$2 < _bind$4) {
          const word = _group_words[_$2];
          const h = _M0FP38bobzhang17codemirror_2dlang6syntax4hash(new _M0TPC16string10StringView(word, 0, word.length));
          let i = h & (size - 1 | 0);
          while (true) {
            let _tmp$4;
            const _tmp$5 = i;
            if ((_tmp$5 >>> 0 < slots.length ? slots[_tmp$5] : $oob()) !== 0) {
              const _tmp$6 = i;
              const _bind$5 = (_tmp$6 >>> 0 < slots.length ? slots[_tmp$6] : $oob()) - 1 | 0;
              if (_bind$5 < 0 || _bind$5 >= words.len) {
                $panic();
              }
              const _p = words.buf[_bind$5];
              _tmp$4 = !(_p === word);
            } else {
              _tmp$4 = false;
            }
            if (_tmp$4) {
              i = i + 1 & (size - 1 | 0);
              continue;
            } else {
              break;
            }
          }
          const _tmp$4 = i;
          if ((_tmp$4 >>> 0 < slots.length ? slots[_tmp$4] : $oob()) === 0) {
            const _tmp$5 = _M0FP38bobzhang17codemirror_2dlang6syntax5first(new _M0TPC16string10StringView(word, 0, word.length));
            const _tmp$6 = _M0FP38bobzhang17codemirror_2dlang6syntax5first(new _M0TPC16string10StringView(word, 0, word.length));
            if (_tmp$5 >>> 0 < filter.length) {
              filter[_tmp$5] = (_tmp$6 >>> 0 < filter.length ? filter[_tmp$6] : $oob()) | _M0FP38bobzhang17codemirror_2dlang6syntax11length__bit(new _M0TPC16string10StringView(word, 0, word.length));
            } else {
              $oob();
            }
            _M0MPC15array5Array4pushGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(words, word);
            _M0MPC15array5Array4pushGRP48bobzhang17codemirror_2dlang6syntax6mllike4WordE(values, _value);
            const _tmp$7 = i;
            if (_tmp$7 >>> 0 < slots.length) {
              slots[_tmp$7] = words.len;
            } else {
              $oob();
            }
            const _tmp$8 = i;
            if (_tmp$8 >>> 0 < hashes.length) {
              hashes[_tmp$8] = h;
            } else {
              $oob();
            }
          }
          _tmp$3 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return new _M0TP38bobzhang17codemirror_2dlang6syntax7WordMapGRP48bobzhang17codemirror_2dlang6syntax6mllike4WordE(filter, slots, hashes, _M0MPC15array10FixedArray11from__arrayGsE(new _M0TPB9ArrayViewGsE(words.buf, 0, words.len)), _M0MPC15array10FixedArray11from__arrayGRP48bobzhang17codemirror_2dlang6syntax6mllike4WordE(new _M0TPB9ArrayViewGRP48bobzhang17codemirror_2dlang6syntax6mllike4WordE(values.buf, 0, values.len)));
}
function _M0MP38bobzhang17codemirror_2dlang6syntax7WordMap3newGuE(groups) {
  let count = 0;
  const _bind$2 = groups.length;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const group = groups[_];
      const _tmp$2 = count;
      const _p = group._0;
      count = _tmp$2 + _p.length | 0;
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  let size = 1;
  while (true) {
    if (size < (Math.imul(count, 2) | 0)) {
      size = Math.imul(size, 2) | 0;
      continue;
    } else {
      break;
    }
  }
  const filter = $make_array_len_and_init(128, 0);
  const slots = $make_array_len_and_init(size, 0);
  const hashes = $make_array_len_and_init(size, 0);
  const words = new _M0TPB5ArrayGsE([], 0);
  const values = new _M0TPB5ArrayGuE([], 0);
  const _bind$3 = groups.length;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$3) {
      const group = groups[_];
      const _group_words = group._0;
      const _value = group._1;
      const _bind$4 = _group_words.length;
      let _tmp$3 = 0;
      while (true) {
        const _$2 = _tmp$3;
        if (_$2 < _bind$4) {
          const word = _group_words[_$2];
          const h = _M0FP38bobzhang17codemirror_2dlang6syntax4hash(new _M0TPC16string10StringView(word, 0, word.length));
          let i = h & (size - 1 | 0);
          while (true) {
            let _tmp$4;
            const _tmp$5 = i;
            if ((_tmp$5 >>> 0 < slots.length ? slots[_tmp$5] : $oob()) !== 0) {
              const _tmp$6 = i;
              const _bind$5 = (_tmp$6 >>> 0 < slots.length ? slots[_tmp$6] : $oob()) - 1 | 0;
              if (_bind$5 < 0 || _bind$5 >= words.len) {
                $panic();
              }
              const _p = words.buf[_bind$5];
              _tmp$4 = !(_p === word);
            } else {
              _tmp$4 = false;
            }
            if (_tmp$4) {
              i = i + 1 & (size - 1 | 0);
              continue;
            } else {
              break;
            }
          }
          const _tmp$4 = i;
          if ((_tmp$4 >>> 0 < slots.length ? slots[_tmp$4] : $oob()) === 0) {
            const _tmp$5 = _M0FP38bobzhang17codemirror_2dlang6syntax5first(new _M0TPC16string10StringView(word, 0, word.length));
            const _tmp$6 = _M0FP38bobzhang17codemirror_2dlang6syntax5first(new _M0TPC16string10StringView(word, 0, word.length));
            if (_tmp$5 >>> 0 < filter.length) {
              filter[_tmp$5] = (_tmp$6 >>> 0 < filter.length ? filter[_tmp$6] : $oob()) | _M0FP38bobzhang17codemirror_2dlang6syntax11length__bit(new _M0TPC16string10StringView(word, 0, word.length));
            } else {
              $oob();
            }
            _M0MPC15array5Array4pushGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(words, word);
            _M0MPC15array5Array4pushGuE(values, _value);
            const _tmp$7 = i;
            if (_tmp$7 >>> 0 < slots.length) {
              slots[_tmp$7] = words.len;
            } else {
              $oob();
            }
            const _tmp$8 = i;
            if (_tmp$8 >>> 0 < hashes.length) {
              hashes[_tmp$8] = h;
            } else {
              $oob();
            }
          }
          _tmp$3 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return new _M0TP38bobzhang17codemirror_2dlang6syntax7WordMapGuE(filter, slots, hashes, _M0MPC15array10FixedArray11from__arrayGsE(new _M0TPB9ArrayViewGsE(words.buf, 0, words.len)), _M0MPC15array10FixedArray11from__arrayGuE(new _M0TPB9ArrayViewGuE(values.buf, 0, values.len)));
}
function _M0MP38bobzhang17codemirror_2dlang6syntax7WordMap3newGRP48bobzhang17codemirror_2dlang6syntax7moonbit6ExpectE(groups) {
  let count = 0;
  const _bind$2 = groups.length;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const group = groups[_];
      const _tmp$2 = count;
      const _p = group._0;
      count = _tmp$2 + _p.length | 0;
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  let size = 1;
  while (true) {
    if (size < (Math.imul(count, 2) | 0)) {
      size = Math.imul(size, 2) | 0;
      continue;
    } else {
      break;
    }
  }
  const filter = $make_array_len_and_init(128, 0);
  const slots = $make_array_len_and_init(size, 0);
  const hashes = $make_array_len_and_init(size, 0);
  const words = new _M0TPB5ArrayGsE([], 0);
  const values = new _M0TPB5ArrayGRP48bobzhang17codemirror_2dlang6syntax7moonbit6ExpectE([], 0);
  const _bind$3 = groups.length;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$3) {
      const group = groups[_];
      const _group_words = group._0;
      const _value = group._1;
      const _bind$4 = _group_words.length;
      let _tmp$3 = 0;
      while (true) {
        const _$2 = _tmp$3;
        if (_$2 < _bind$4) {
          const word = _group_words[_$2];
          const h = _M0FP38bobzhang17codemirror_2dlang6syntax4hash(new _M0TPC16string10StringView(word, 0, word.length));
          let i = h & (size - 1 | 0);
          while (true) {
            let _tmp$4;
            const _tmp$5 = i;
            if ((_tmp$5 >>> 0 < slots.length ? slots[_tmp$5] : $oob()) !== 0) {
              const _tmp$6 = i;
              const _bind$5 = (_tmp$6 >>> 0 < slots.length ? slots[_tmp$6] : $oob()) - 1 | 0;
              if (_bind$5 < 0 || _bind$5 >= words.len) {
                $panic();
              }
              const _p = words.buf[_bind$5];
              _tmp$4 = !(_p === word);
            } else {
              _tmp$4 = false;
            }
            if (_tmp$4) {
              i = i + 1 & (size - 1 | 0);
              continue;
            } else {
              break;
            }
          }
          const _tmp$4 = i;
          if ((_tmp$4 >>> 0 < slots.length ? slots[_tmp$4] : $oob()) === 0) {
            const _tmp$5 = _M0FP38bobzhang17codemirror_2dlang6syntax5first(new _M0TPC16string10StringView(word, 0, word.length));
            const _tmp$6 = _M0FP38bobzhang17codemirror_2dlang6syntax5first(new _M0TPC16string10StringView(word, 0, word.length));
            if (_tmp$5 >>> 0 < filter.length) {
              filter[_tmp$5] = (_tmp$6 >>> 0 < filter.length ? filter[_tmp$6] : $oob()) | _M0FP38bobzhang17codemirror_2dlang6syntax11length__bit(new _M0TPC16string10StringView(word, 0, word.length));
            } else {
              $oob();
            }
            _M0MPC15array5Array4pushGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(words, word);
            _M0MPC15array5Array4pushGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(values, _value);
            const _tmp$7 = i;
            if (_tmp$7 >>> 0 < slots.length) {
              slots[_tmp$7] = words.len;
            } else {
              $oob();
            }
            const _tmp$8 = i;
            if (_tmp$8 >>> 0 < hashes.length) {
              hashes[_tmp$8] = h;
            } else {
              $oob();
            }
          }
          _tmp$3 = _$2 + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return new _M0TP38bobzhang17codemirror_2dlang6syntax7WordMapGRP48bobzhang17codemirror_2dlang6syntax7moonbit6ExpectE(filter, slots, hashes, _M0MPC15array10FixedArray11from__arrayGsE(new _M0TPB9ArrayViewGsE(words.buf, 0, words.len)), _M0MPC15array10FixedArray11from__arrayGsE(new _M0TPB9ArrayViewGRP48bobzhang17codemirror_2dlang6syntax7moonbit6ExpectE(values.buf, 0, values.len)));
}
function _M0MP38bobzhang17codemirror_2dlang6syntax7WordSet3new(words) {
  return new _M0TP38bobzhang17codemirror_2dlang6syntax7WordSet(_M0MP38bobzhang17codemirror_2dlang6syntax7WordMap3newGuE([{ _0: words, _1: undefined }]));
}
function _M0MP38bobzhang17codemirror_2dlang6syntax7WordMap3getGRP38bobzhang17codemirror_2dlang6syntax3TagE(self, word) {
  if ((self.filter[_M0FP38bobzhang17codemirror_2dlang6syntax5first(word)] & _M0FP38bobzhang17codemirror_2dlang6syntax11length__bit(word)) === 0) {
    return undefined;
  }
  const h = _M0FP38bobzhang17codemirror_2dlang6syntax4hash(word);
  const mask = self.slots.length - 1 | 0;
  let _tmp = h & mask;
  while (true) {
    const i = _tmp;
    const slot = self.slots[i];
    if (slot === 0) {
      return undefined;
    }
    if (self.hashes[i] === h && _M0MPC16string10StringView17equal__to__string(word, self.words[slot - 1 | 0])) {
      return self.values[slot - 1 | 0];
    }
    _tmp = i + 1 & mask;
    continue;
  }
}
function _M0MP38bobzhang17codemirror_2dlang6syntax7WordMap3getGRP48bobzhang17codemirror_2dlang6syntax6mllike4WordE(self, word) {
  if ((self.filter[_M0FP38bobzhang17codemirror_2dlang6syntax5first(word)] & _M0FP38bobzhang17codemirror_2dlang6syntax11length__bit(word)) === 0) {
    return undefined;
  }
  const h = _M0FP38bobzhang17codemirror_2dlang6syntax4hash(word);
  const mask = self.slots.length - 1 | 0;
  let _tmp = h & mask;
  while (true) {
    const i = _tmp;
    const slot = self.slots[i];
    if (slot === 0) {
      return undefined;
    }
    if (self.hashes[i] === h && _M0MPC16string10StringView17equal__to__string(word, self.words[slot - 1 | 0])) {
      return self.values[slot - 1 | 0];
    }
    _tmp = i + 1 & mask;
    continue;
  }
}
function _M0MP38bobzhang17codemirror_2dlang6syntax7WordMap3getGuE(self, word) {
  if ((self.filter[_M0FP38bobzhang17codemirror_2dlang6syntax5first(word)] & _M0FP38bobzhang17codemirror_2dlang6syntax11length__bit(word)) === 0) {
    return -1;
  }
  const h = _M0FP38bobzhang17codemirror_2dlang6syntax4hash(word);
  const mask = self.slots.length - 1 | 0;
  let _tmp = h & mask;
  while (true) {
    const i = _tmp;
    const slot = self.slots[i];
    if (slot === 0) {
      return -1;
    }
    if (self.hashes[i] === h && _M0MPC16string10StringView17equal__to__string(word, self.words[slot - 1 | 0])) {
      return self.values[slot - 1 | 0];
    }
    _tmp = i + 1 & mask;
    continue;
  }
}
function _M0MP38bobzhang17codemirror_2dlang6syntax7WordMap3getGRP48bobzhang17codemirror_2dlang6syntax7moonbit6ExpectE(self, word) {
  if ((self.filter[_M0FP38bobzhang17codemirror_2dlang6syntax5first(word)] & _M0FP38bobzhang17codemirror_2dlang6syntax11length__bit(word)) === 0) {
    return undefined;
  }
  const h = _M0FP38bobzhang17codemirror_2dlang6syntax4hash(word);
  const mask = self.slots.length - 1 | 0;
  let _tmp = h & mask;
  while (true) {
    const i = _tmp;
    const slot = self.slots[i];
    if (slot === 0) {
      return undefined;
    }
    if (self.hashes[i] === h && _M0MPC16string10StringView17equal__to__string(word, self.words[slot - 1 | 0])) {
      return self.values[slot - 1 | 0];
    }
    _tmp = i + 1 & mask;
    continue;
  }
}
function _M0MP38bobzhang17codemirror_2dlang6syntax7WordSet8contains(self, word) {
  const _bind$2 = _M0MP38bobzhang17codemirror_2dlang6syntax7WordMap3getGuE(self.words, word);
  return !(_bind$2 === -1);
}
function _M0MP38bobzhang17codemirror_2dlang6syntax9TokenType7ordinal(self) {
  switch (self) {
    case 0: {
      return 0;
    }
    case 1: {
      return 1;
    }
    case 2: {
      return 2;
    }
    case 3: {
      return 3;
    }
    case 4: {
      return 4;
    }
    case 5: {
      return 5;
    }
    case 6: {
      return 6;
    }
    case 7: {
      return 7;
    }
    case 8: {
      return 8;
    }
    case 9: {
      return 9;
    }
    case 10: {
      return 10;
    }
    case 11: {
      return 11;
    }
    case 12: {
      return 12;
    }
    case 13: {
      return 13;
    }
    case 14: {
      return 14;
    }
    case 15: {
      return 15;
    }
    case 16: {
      return 16;
    }
    case 17: {
      return 17;
    }
    case 18: {
      return 18;
    }
    case 19: {
      return 19;
    }
    case 20: {
      return 20;
    }
    case 21: {
      return 21;
    }
    default: {
      return 22;
    }
  }
}
function _M0MP38bobzhang17codemirror_2dlang6syntax9TokenType4name(self) {
  switch (self) {
    case 0: {
      return "keyword";
    }
    case 1: {
      return "variable";
    }
    case 2: {
      return "function";
    }
    case 3: {
      return "type";
    }
    case 4: {
      return "property";
    }
    case 5: {
      return "string";
    }
    case 6: {
      return "number";
    }
    case 7: {
      return "comment";
    }
    case 8: {
      return "operator";
    }
    case 9: {
      return "punctuation";
    }
    case 10: {
      return "tag";
    }
    case 11: {
      return "attribute";
    }
    case 12: {
      return "regexp";
    }
    case 13: {
      return "escape";
    }
    case 14: {
      return "meta";
    }
    case 15: {
      return "heading";
    }
    case 16: {
      return "link";
    }
    case 17: {
      return "emphasis";
    }
    case 18: {
      return "strong";
    }
    case 19: {
      return "quote";
    }
    case 20: {
      return "inserted";
    }
    case 21: {
      return "deleted";
    }
    default: {
      return "invalid";
    }
  }
}
function _M0MP38bobzhang17codemirror_2dlang6syntax8Modifier3bit(self) {
  switch (self) {
    case 0: {
      return 32;
    }
    case 1: {
      return 64;
    }
    case 2: {
      return 128;
    }
    default: {
      return 256;
    }
  }
}
function _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3new(token_type) {
  return _M0MP38bobzhang17codemirror_2dlang6syntax9TokenType7ordinal(token_type);
}
function _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3add(self, modifier) {
  return self | _M0MP38bobzhang17codemirror_2dlang6syntax8Modifier3bit(modifier);
}
function _M0MP38bobzhang17codemirror_2dlang6syntax3Tag11token__type(self) {
  const _p = self & 31;
  return _p >>> 0 < _M0FP38bobzhang17codemirror_2dlang6syntax12token__types.length ? _M0FP38bobzhang17codemirror_2dlang6syntax12token__types[_p] : $oob();
}
function _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink11new_2einner(on_mistake, next_line, embeddings) {
  return new _M0TP38bobzhang17codemirror_2dlang6syntax9TokenSink(new _M0TPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenE([], 0), 0, 2147483647, 2147483647, 2147483647, _M0MPC16option6Option10unwrap__orGWiEORPC16string10StringViewE(next_line, (_discard_) => undefined), on_mistake, 0, undefined, undefined, embeddings, 0);
}
function _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink7mistake(self, message) {
  const _bind$2 = self.on_mistake;
  if (_bind$2 === 0) {
    $panic(message);
    return;
  } else {
    self.mistakes = self.mistakes + 1 | 0;
    return;
  }
}
function _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(self, start, end, tag) {
  if (start < end) {
    const n = self.tokens.len;
    let floor;
    if (n > 0) {
      const _bind$2 = self.tokens;
      const _bind$3 = n - 1 | 0;
      floor = _bind$2.buf[_bind$3].end;
    } else {
      floor = 0;
    }
    const low = floor > self.base ? floor - self.base | 0 : 0;
    const high = self.line_end - self.base | 0;
    let start$2 = start;
    let end$2 = end;
    if (start$2 < low || end$2 > high) {
      _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink7mistake(self, "token out of order, overlapping or outside the line");
      start$2 = start$2 < low ? low : start$2;
      end$2 = end$2 > high ? high : end$2;
      if (start$2 < end$2) {
      } else {
        return undefined;
      }
    }
    const start$3 = start$2 + self.base | 0;
    const end$3 = end$2 + self.base | 0;
    if (n > 0) {
      const _bind$2 = self.tokens;
      const _bind$3 = n - 1 | 0;
      const last = _bind$2.buf[_bind$3];
      let _tmp;
      if (last.end === start$3) {
        const _p = last.tag;
        _tmp = _p === tag;
      } else {
        _tmp = false;
      }
      if (_tmp) {
        const _bind$4 = self.tokens;
        const _bind$5 = n - 1 | 0;
        const _bind$6 = new _M0TP38bobzhang17codemirror_2dlang6syntax5Token(last.start, end$3, tag);
        _bind$4.buf[_bind$5] = _bind$6;
        return undefined;
      }
    }
    _M0MPC15array5Array4pushGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(self.tokens, new _M0TP38bobzhang17codemirror_2dlang6syntax5Token(start$3, end$3, tag));
    return;
  } else {
    return;
  }
}
function _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4take(self) {
  const out = self.tokens;
  self.tokens = new _M0TPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenE([], 0);
  self.embedded = undefined;
  self.embeddings = undefined;
  return out;
}
function _M0MP38bobzhang17codemirror_2dlang6syntax9Tokenizer14tokenize__line(self, line, state, sink) {
  const limit = sink.limit;
  const own = sink.own;
  const line_end = sink.line_end;
  sink.limit = self.lookahead < limit ? self.lookahead : limit;
  sink.own = self.lookahead;
  const end = sink.base + (line.end - line.start | 0) | 0;
  sink.line_end = end < line_end ? end : line_end;
  const _func = self.run;
  const next = _func(line, state, sink);
  sink.limit = limit;
  sink.own = own;
  sink.line_end = line_end;
  return next;
}
function _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink5embed(self, at, tokenizer, line, state, following) {
  if (self.embedding >= 16) {
    return state;
  }
  const base = self.base;
  const outer = self.next_line;
  const room = self.line_end - base | 0;
  let at$2;
  if (at < 0 || at > room) {
    _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink7mistake(self, "embedded slice outside the line");
    at$2 = at < 0 ? 0 : room;
  } else {
    at$2 = at;
  }
  self.base = base + at$2 | 0;
  const start = base + at$2 | 0;
  const _p = start + (line.end - line.start | 0) | 0;
  const _p$2 = self.line_end;
  const _p$3 = _p < _p$2 ? _p : _p$2;
  const end = _p$3 > start ? _p$3 : start;
  if (self.record) {
    const call = new _M0TP38bobzhang17codemirror_2dlang6syntax9Embedding(start, end, self.embedding, tokenizer);
    const _bind$2 = self.embeddings;
    if (_bind$2 === undefined) {
      self.embeddings = new _M0TPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax9EmbeddingE([call], 1);
    } else {
      const _Some = _bind$2;
      const _calls = _Some;
      _M0MPC15array5Array4pushGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(_calls, call);
    }
  }
  if (following === undefined) {
  } else {
    const _Some = following;
    const _map = _Some;
    self.next_line = (n) => {
      let seen = undefined;
      let _tmp = 1;
      let _tmp$2 = 1 <= n;
      while (true) {
        const k = _tmp;
        const _more = _tmp$2;
        if (_more) {
          const _bind$2 = _M0MPC16option6Option4bindGRPC16string10StringViewRPC16string10StringViewE(outer(k), _map);
          if (_bind$2 === undefined) {
            return undefined;
          } else {
            const _Some$2 = _bind$2;
            const _view = _Some$2;
            seen = _view;
          }
          _tmp = k + 1 | 0;
          _tmp$2 = k < n;
          continue;
        } else {
          break;
        }
      }
      return seen;
    };
  }
  if (self.embedding === 0) {
    if (end > start) {
      const _bind$2 = self.embedded;
      if (_bind$2 === undefined) {
        self.embedded = new _M0TPB5ArrayGUiiEE([{ _0: start, _1: end }], 1);
      } else {
        const _Some = _bind$2;
        const _ranges = _Some;
        _M0MPC15array5Array4pushGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(_ranges, { _0: start, _1: end });
      }
    }
  }
  self.embedding = self.embedding + 1 | 0;
  const next = _M0MP38bobzhang17codemirror_2dlang6syntax9Tokenizer14tokenize__line(tokenizer, line, state, self);
  self.embedding = self.embedding - 1 | 0;
  self.base = base;
  self.next_line = outer;
  return next;
}
function _M0FP38bobzhang17codemirror_2dlang6syntax5lines(text) {
  const out = new _M0TPB5ArrayGRPC16string10StringViewE([], 0);
  let start = 0;
  const n = text.length;
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < n) {
      const c = text.charCodeAt(i);
      if (c === 10 || c === 13) {
        _M0MPC15array5Array4pushGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(out, new _M0TPC16string10StringView(text, start, i));
        const next = c === 13 && ((i + 1 | 0) < n && text.charCodeAt(i + 1 | 0) === 10) ? i + 2 | 0 : i + 1 | 0;
        start = next;
        _tmp = next;
        continue;
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  _M0MPC15array5Array4pushGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(out, new _M0TPC16string10StringView(text, start, n));
  return out;
}
function _M0FP38bobzhang17codemirror_2dlang6syntax27leading__whitespace_2einner(line, tab_size) {
  let column = 0;
  const _bind$2 = line.end - line.start | 0;
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < _bind$2) {
      if (i < 0 || i >= (line.end - line.start | 0)) {
        $panic();
      }
      const _bind$3 = line.str.charCodeAt(line.start + i | 0);
      switch (_bind$3) {
        case 32: {
          column = column + 1 | 0;
          break;
        }
        case 9: {
          column = column + (tab_size - (column % tab_size | 0) | 0) | 0;
          break;
        }
        default: {
          return { _0: column, _1: i };
        }
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return { _0: column, _1: line.end - line.start | 0 };
}
function _M0FP38bobzhang17codemirror_2dlang6syntax10bmp__units(text) {
  const units = new _M0TPB5ArrayGkE([], 0);
  const _bind$2 = text.length;
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < _bind$2) {
      const unit = i >>> 0 < text.length ? text.charCodeAt(i) : $oob();
      if (!(unit >= 55296 && unit <= 56319 || unit >= 56320 && unit <= 57343)) {
        _M0MPC15array5Array4pushGkE(units, unit);
      } else {
        $panic("brackets must be characters of the Basic Multilingual Plane");
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return units;
}
function _M0FP38bobzhang17codemirror_2dlang6syntax18has__backreference(source) {
  let i = 0;
  let class$$ = false;
  while (true) {
    if (i < source.length) {
      const _tmp = i;
      const _bind$2 = _tmp >>> 0 < source.length ? source.charCodeAt(_tmp) : $oob();
      switch (_bind$2) {
        case 92: {
          if (!class$$) {
            _L: {
              _L$2: {
                const _bind$3 = _M0MPC16string6String3get(source, i + 1 | 0);
                if (_bind$3 === -1) {
                  break _L;
                } else {
                  const _Some = _bind$3;
                  const _x = _Some;
                  if (_x >= 49 && _x <= 57) {
                    break _L$2;
                  } else {
                    if (_x === 107) {
                      break _L$2;
                    } else {
                      break _L;
                    }
                  }
                }
              }
              return true;
            }
          }
          i = i + 2 | 0;
          break;
        }
        case 91: {
          class$$ = true;
          i = i + 1 | 0;
          break;
        }
        case 93: {
          class$$ = false;
          i = i + 1 | 0;
          break;
        }
        default: {
          i = i + 1 | 0;
        }
      }
      continue;
    } else {
      break;
    }
  }
  return false;
}
function _M0FP38bobzhang17codemirror_2dlang6syntax13is__js__space(c) {
  switch (c) {
    case 9: {
      return true;
    }
    case 10: {
      return true;
    }
    case 11: {
      return true;
    }
    case 12: {
      return true;
    }
    case 13: {
      return true;
    }
    case 32: {
      return true;
    }
    case 160: {
      return true;
    }
    case 5760: {
      return true;
    }
    default: {
      if (c >= 8192 && c <= 8202) {
        return true;
      } else {
        switch (c) {
          case 8232: {
            return true;
          }
          case 8233: {
            return true;
          }
          case 8239: {
            return true;
          }
          case 8287: {
            return true;
          }
          case 12288: {
            return true;
          }
          case 65279: {
            return true;
          }
          default: {
            return false;
          }
        }
      }
    }
  }
}
function _M0MP38bobzhang17codemirror_2dlang6syntax8Electric11new_2einner(chars, words, patterns) {
  if (chars === "" || words.len === 0 && patterns.len === 0) {
    const _bind$2 = words.len;
    const _bind$3 = words.buf;
    let _tmp = 0;
    while (true) {
      const _ = _tmp;
      if (_ < _bind$2) {
        const word = _bind$3[_];
        let _tmp$2;
        const _p = "";
        if (!(word === _p)) {
          _tmp$2 = !_M0FP38bobzhang17codemirror_2dlang6syntax13is__js__space(0 >>> 0 < word.length ? word.charCodeAt(0) : $oob());
        } else {
          _tmp$2 = false;
        }
        if (_tmp$2) {
        } else {
          $panic("an electric word is empty or starts with whitespace");
        }
        _tmp = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    const _bind$4 = patterns.len;
    const _bind$5 = patterns.buf;
    let _tmp$2 = 0;
    while (true) {
      const _ = _tmp$2;
      if (_ < _bind$4) {
        const pattern = _bind$5[_];
        if (!_M0FP38bobzhang17codemirror_2dlang6syntax18has__backreference(pattern._0)) {
        } else {
          $panic("an electric pattern must not use backreferences");
        }
        _tmp$2 = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return new _M0TP38bobzhang17codemirror_2dlang6syntax8Electric(chars, _M0MPC15array5Array4copyGUsWRPC16string10StringViewEbEE(words), _M0MPC15array5Array4copyGUsWRPC16string10StringViewEbEE(patterns));
  } else {
    return $panic("electric characters exclude electric words and patterns");
  }
}
function _M0MP38bobzhang17codemirror_2dlang6syntax8Electric3new(chars$46$opt, words$46$opt, patterns$46$opt) {
  let chars;
  if (chars$46$opt === undefined) {
    chars = "";
  } else {
    const _Some = chars$46$opt;
    chars = _Some;
  }
  let words;
  if (words$46$opt === undefined) {
    words = new _M0TPB5ArrayGsE([], 0);
  } else {
    const _Some = words$46$opt;
    words = _Some;
  }
  let patterns;
  if (patterns$46$opt === undefined) {
    patterns = new _M0TPB5ArrayGUsWRPC16string10StringViewEbEE([], 0);
  } else {
    const _Some = patterns$46$opt;
    patterns = _Some;
  }
  return _M0MP38bobzhang17codemirror_2dlang6syntax8Electric11new_2einner(chars, words, patterns);
}
function _M0MP38bobzhang17codemirror_2dlang6syntax11IndentRules11new_2einnerGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateE(brackets, structural, indent_after, indent_next, continues, continued, inside, statement_blocks, continuing, literal, stars, joins, lines_up, hang, assigns, aside, header, flat, electric) {
  const units = _M0FP38bobzhang17codemirror_2dlang6syntax10bmp__units(brackets);
  if ((units.len % 2 | 0) === 0) {
    const openers = new _M0TPB5ArrayGkE([], 0);
    const closers = new _M0TPB5ArrayGkE([], 0);
    let _tmp = 0;
    while (true) {
      const i = _tmp;
      if (i < units.len) {
        if (i < 0 || i >= units.len) {
          $panic();
        }
        const _tmp$2 = units.buf[i];
        const _bind$2 = i + 1 | 0;
        if (_bind$2 < 0 || _bind$2 >= units.len) {
          $panic();
        }
        if (_tmp$2 !== units.buf[_bind$2]) {
          if (i < 0 || i >= units.len) {
            $panic();
          }
          _M0MPC15array5Array4pushGkE(openers, units.buf[i]);
          const _bind$3 = i + 1 | 0;
          if (_bind$3 < 0 || _bind$3 >= units.len) {
            $panic();
          }
          _M0MPC15array5Array4pushGkE(closers, units.buf[_bind$3]);
        } else {
          $panic("a bracket's opener and closer must differ");
        }
        _tmp = i + 2 | 0;
        continue;
      } else {
        break;
      }
    }
    let electric$2;
    if (electric === undefined) {
      const chars = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      const _bind$2 = closers.len;
      const _bind$3 = closers.buf;
      let _tmp$2 = 0;
      while (true) {
        const _ = _tmp$2;
        if (_ < _bind$2) {
          const unit = _bind$3[_];
          _M0IPB13StringBuilderPB6Logger11write__char(chars, unit);
          _tmp$2 = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      electric$2 = _M0MP38bobzhang17codemirror_2dlang6syntax8Electric3new(chars.val, undefined, undefined);
    } else {
      const _Some = electric;
      electric$2 = _Some;
    }
    return new _M0TP38bobzhang17codemirror_2dlang6syntax11IndentRulesGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateE(openers, closers, _M0MPC15array5Array4copyGRP38bobzhang17codemirror_2dlang6syntax9TokenTypeE(structural), indent_after, indent_next, continues, continued, inside, statement_blocks, continuing, literal, stars, joins, lines_up, hang, assigns, aside, header, flat, electric$2);
  } else {
    return $panic("bracket pairs must alternate opener and closer");
  }
}
function _M0MP38bobzhang17codemirror_2dlang6syntax11IndentRules3newGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateE(brackets$46$opt, structural$46$opt, indent_after$46$opt, indent_next$46$opt, continues$46$opt, continued$46$opt, inside$46$opt, statement_blocks$46$opt, continuing$46$opt, literal$46$opt, stars$46$opt, joins, lines_up$46$opt, hang$46$opt, assigns$46$opt, aside, header$46$opt, flat$46$opt, electric) {
  let brackets;
  if (brackets$46$opt === undefined) {
    brackets = "()[]{}";
  } else {
    const _Some = brackets$46$opt;
    brackets = _Some;
  }
  let structural;
  if (structural$46$opt === undefined) {
    structural = new _M0TPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax9TokenTypeE([9], 1);
  } else {
    const _Some = structural$46$opt;
    structural = _Some;
  }
  let indent_after;
  if (indent_after$46$opt === undefined) {
    indent_after = (_discard_) => false;
  } else {
    const _Some = indent_after$46$opt;
    indent_after = _Some;
  }
  let indent_next;
  if (indent_next$46$opt === undefined) {
    indent_next = (_discard_) => false;
  } else {
    const _Some = indent_next$46$opt;
    indent_next = _Some;
  }
  let continues;
  if (continues$46$opt === undefined) {
    continues = (_discard_) => false;
  } else {
    const _Some = continues$46$opt;
    continues = _Some;
  }
  let continued;
  if (continued$46$opt === undefined) {
    continued = (_discard_) => false;
  } else {
    const _Some = continued$46$opt;
    continued = _Some;
  }
  let inside;
  if (inside$46$opt === undefined) {
    inside = (_discard_) => undefined;
  } else {
    const _Some = inside$46$opt;
    inside = _Some;
  }
  const statement_blocks = statement_blocks$46$opt === -1 ? false : statement_blocks$46$opt;
  let continuing;
  if (continuing$46$opt === undefined) {
    continuing = (_discard_) => false;
  } else {
    const _Some = continuing$46$opt;
    continuing = _Some;
  }
  let literal;
  if (literal$46$opt === undefined) {
    literal = (_discard_) => undefined;
  } else {
    const _Some = literal$46$opt;
    literal = _Some;
  }
  let stars;
  if (stars$46$opt === undefined) {
    stars = (_discard_) => false;
  } else {
    const _Some = stars$46$opt;
    stars = _Some;
  }
  let lines_up;
  if (lines_up$46$opt === undefined) {
    lines_up = (_discard_) => false;
  } else {
    const _Some = lines_up$46$opt;
    lines_up = _Some;
  }
  let hang;
  if (hang$46$opt === undefined) {
    hang = (_discard_, unit) => unit;
  } else {
    const _Some = hang$46$opt;
    hang = _Some;
  }
  let assigns;
  if (assigns$46$opt === undefined) {
    assigns = (_discard_) => false;
  } else {
    const _Some = assigns$46$opt;
    assigns = _Some;
  }
  let header;
  if (header$46$opt === undefined) {
    header = (_discard_) => false;
  } else {
    const _Some = header$46$opt;
    header = _Some;
  }
  let flat;
  if (flat$46$opt === undefined) {
    flat = (_discard_) => false;
  } else {
    const _Some = flat$46$opt;
    flat = _Some;
  }
  return _M0MP38bobzhang17codemirror_2dlang6syntax11IndentRules11new_2einnerGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateE(brackets, structural, indent_after, indent_next, continues, continued, inside, statement_blocks, continuing, literal, stars, joins, lines_up, hang, assigns, aside, header, flat, electric);
}
function _M0MP38bobzhang17codemirror_2dlang6syntax11IndentRules10map__stateGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateE(self, lookup) {
  const continuing = self.continuing;
  const literal = self.literal;
  const stars = self.stars;
  return new _M0TP38bobzhang17codemirror_2dlang6syntax11IndentRulesGRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateE(self.openers, self.closers, self.structural, self.indent_after, self.indent_next, self.continues, self.continued, self.inside, self.statement_blocks, (state) => continuing(lookup(state)), (state) => literal(lookup(state)), (state) => stars(lookup(state)), self.joins, self.lines_up, self.hang, self.assigns, self.aside, self.header, self.flat, self.electric);
}
function _M0FP38bobzhang17codemirror_2dlang6syntax12column__from(text, from, column, offset, tab_size) {
  let column$2 = column;
  const end = offset < (text.end - text.start | 0) ? offset : text.end - text.start | 0;
  let _tmp = from;
  while (true) {
    const i = _tmp;
    if (i < end) {
      if (i < 0 || i >= (text.end - text.start | 0)) {
        $panic();
      }
      if (text.str.charCodeAt(text.start + i | 0) === 9) {
        column$2 = column$2 + (tab_size - (column$2 % tab_size | 0) | 0) | 0;
      } else {
        column$2 = column$2 + 1 | 0;
      }
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return column$2;
}
function _M0FP38bobzhang17codemirror_2dlang6syntax10column__of(text, offset, tab_size) {
  return _M0FP38bobzhang17codemirror_2dlang6syntax12column__from(text, 0, 0, offset, tab_size);
}
function _M0MP38bobzhang17codemirror_2dlang6syntax9LineFacts15embedded__range(self, at) {
  const found = _M0MPC15array5Array18binary__search__byGUiiEE(self.embedded, (range) => range._1 <= at ? -1 : range._0 > at ? 1 : 0);
  if (found.$tag === 1) {
    const _Ok = found;
    const _k = _Ok._0;
    const _bind$2 = self.embedded;
    if (_k < 0 || _k >= _bind$2.len) {
      $panic();
    }
    return _bind$2.buf[_k];
  } else {
    return undefined;
  }
}
function _M0MP38bobzhang17codemirror_2dlang6syntax9LineFacts6piecesN8untaggedS2436(self, text, pieces, from, to) {
  let i = from;
  while (true) {
    if (i < to) {
      const _bind$2 = i;
      if (_bind$2 < 0 || _bind$2 >= (text.end - text.start | 0)) {
        $panic();
      }
      if (_M0FP38bobzhang17codemirror_2dlang6syntax13is__js__space(text.str.charCodeAt(text.start + _bind$2 | 0))) {
        i = i + 1 | 0;
        continue;
      }
      const _bind$3 = _M0MP38bobzhang17codemirror_2dlang6syntax9LineFacts15embedded__range(self, i);
      if (_bind$3 === undefined) {
      } else {
        const _Some = _bind$3;
        const _x = _Some;
        const _end = _x._1;
        i = _end;
        continue;
      }
      const start = i;
      while (true) {
        if (i < to) {
          const _bind$4 = i;
          if (_bind$4 < 0 || _bind$4 >= (text.end - text.start | 0)) {
            $panic();
          }
          if (!_M0FP38bobzhang17codemirror_2dlang6syntax13is__js__space(text.str.charCodeAt(text.start + _bind$4 | 0))) {
            const _bind$5 = _M0MP38bobzhang17codemirror_2dlang6syntax9LineFacts15embedded__range(self, i);
            if (_bind$5 === undefined) {
              i = i + 1 | 0;
              continue;
            } else {
              break;
            }
          } else {
            break;
          }
        } else {
          break;
        }
      }
      _M0MPC15array5Array4pushGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(pieces, new _M0TP38bobzhang17codemirror_2dlang6syntax5Piece(start, i, undefined));
      continue;
    } else {
      return;
    }
  }
}
function _M0MP38bobzhang17codemirror_2dlang6syntax9LineFacts6pieces(self) {
  const text = self.text;
  const pieces = new _M0TPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5PieceE([], 0);
  let pos = 0;
  const _bind$2 = self.tokens;
  const _bind$3 = _bind$2.end - _bind$2.start | 0;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$3) {
      const token = _bind$2.buf[_bind$2.start + _ | 0];
      if (token.start > pos) {
        _M0MP38bobzhang17codemirror_2dlang6syntax9LineFacts6piecesN8untaggedS2436(self, text, pieces, pos, token.start);
      }
      if (token.end > pos) {
        pos = token.end;
      }
      const kind = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag11token__type(token.tag);
      switch (kind) {
        case 7: {
          break;
        }
        case 9: {
          const _bind$4 = token.start;
          const _bind$5 = token.end;
          let _tmp$2 = _bind$4;
          while (true) {
            const k = _tmp$2;
            if (k < _bind$5) {
              if (k < 0 || k >= (text.end - text.start | 0)) {
                $panic();
              }
              if (!_M0FP38bobzhang17codemirror_2dlang6syntax13is__js__space(text.str.charCodeAt(text.start + k | 0))) {
                _M0MPC15array5Array4pushGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(pieces, new _M0TP38bobzhang17codemirror_2dlang6syntax5Piece(k, k + 1 | 0, kind));
              }
              _tmp$2 = k + 1 | 0;
              continue;
            } else {
              break;
            }
          }
          break;
        }
        default: {
          _M0MPC15array5Array4pushGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(pieces, new _M0TP38bobzhang17codemirror_2dlang6syntax5Piece(token.start, token.end, kind));
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  _M0MP38bobzhang17codemirror_2dlang6syntax9LineFacts6piecesN8untaggedS2436(self, text, pieces, pos, text.end - text.start | 0);
  return pieces;
}
function _M0MP38bobzhang17codemirror_2dlang6syntax9LineFacts11piece__text(self, piece) {
  const _bind$2 = self.text;
  const _bind$3 = piece.start;
  const _bind$4 = piece.end;
  const _bind$5 = _bind$2.str;
  const _bind$6 = _bind$2.start;
  const _bind$7 = _bind$2.end;
  const _bind$8 = _M0MPC16string6String28unsafe__clamp__start__offset(_bind$5, _bind$6, _bind$7, _bind$3);
  const _bind$9 = _M0MPC16string6String26unsafe__clamp__end__offset(_bind$5, _bind$6, _bind$8, _bind$7, _bind$4);
  return new _M0TPC16string10StringView(_bind$5, _bind$8, _bind$9);
}
function _M0MP38bobzhang17codemirror_2dlang6syntax4Mode11new_2einnerGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateE(name, initial, lookahead, tokenize_line) {
  return lookahead >= 0 ? new _M0TP38bobzhang17codemirror_2dlang6syntax4ModeGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateE(name, initial, lookahead, tokenize_line, undefined, []) : $panic("negative lookahead");
}
function _M0MP38bobzhang17codemirror_2dlang6syntax4Mode19with__indent__rulesGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateE(self, rules) {
  return new _M0TP38bobzhang17codemirror_2dlang6syntax4ModeGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateE(self.name, self.initial, self.lookahead, self.tokenize_line, (lookup) => _M0MP38bobzhang17codemirror_2dlang6syntax11IndentRules10map__stateGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateE(rules, lookup), self.folding);
}
function _M0MP38bobzhang17codemirror_2dlang6syntax4Mode9tokenizerN6internS2492GRP48bobzhang17codemirror_2dlang6syntax4yaml5StateE(ids, states, state) {
  const _bind$2 = _M0MPB3Map3getGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateiE(ids, state);
  if (_bind$2 === undefined) {
    const id = states.len;
    _M0MPC15array5Array4pushGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(states, state);
    _M0MPB3Map3setGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateiE(ids, state, id);
    return id;
  } else {
    const _Some = _bind$2;
    const _id = _Some;
    return _id;
  }
}
function _M0MP38bobzhang17codemirror_2dlang6syntax4Mode9tokenizerN6internS2515GRP48bobzhang17codemirror_2dlang6syntax6mllike5StateE(ids, states, state) {
  const _bind$2 = _M0MPB3Map3getGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateiE(ids, state);
  if (_bind$2 === undefined) {
    const id = states.len;
    _M0MPC15array5Array4pushGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(states, state);
    _M0MPB3Map3setGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateiE(ids, state, id);
    return id;
  } else {
    const _Some = _bind$2;
    const _id = _Some;
    return _id;
  }
}
function _M0MP38bobzhang17codemirror_2dlang6syntax4Mode9tokenizerN6internS2538GRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateE(ids, states, state) {
  const _bind$2 = _M0MPB3Map3getGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateiE(ids, state);
  if (_bind$2 === undefined) {
    const id = states.len;
    _M0MPC15array5Array4pushGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(states, state);
    _M0MPB3Map3setGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateiE(ids, state, id);
    return id;
  } else {
    const _Some = _bind$2;
    const _id = _Some;
    return _id;
  }
}
function _M0MP38bobzhang17codemirror_2dlang6syntax4Mode9tokenizerGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateE(self) {
  const _bind$2 = [];
  const ids = _M0MPB3Map3MapGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateiE(new _M0TPB9ArrayViewGURP48bobzhang17codemirror_2dlang6syntax4yaml5StateiEE(_bind$2, 0, 0), undefined);
  const states = new _M0TPB5ArrayGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateE([], 0);
  const tokenize_line = self.tokenize_line;
  const rules = _M0MPC16option6Option3mapGWWRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateERP48bobzhang17codemirror_2dlang6syntax4yaml5StateERP38bobzhang17codemirror_2dlang6syntax11IndentRulesGRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateERP38bobzhang17codemirror_2dlang6syntax11IndentRulesGRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateEE(self.rules, (erase) => erase((id) => {
    const _bind$3 = id;
    if (_bind$3 < 0 || _bind$3 >= states.len) {
      $panic();
    }
    return states.buf[_bind$3];
  }));
  return new _M0TP38bobzhang17codemirror_2dlang6syntax9Tokenizer(self.name, self.lookahead, _M0MP38bobzhang17codemirror_2dlang6syntax4Mode9tokenizerN6internS2492GRP48bobzhang17codemirror_2dlang6syntax4yaml5StateE(ids, states, self.initial), (line, state, sink) => {
    const _bind$3 = state;
    if (_bind$3 < 0 || _bind$3 >= states.len) {
      $panic();
    }
    const before = states.buf[_bind$3];
    const after = tokenize_line(line, before, sink);
    return after === before || _M0IP48bobzhang17codemirror_2dlang6syntax4yaml5StatePB2Eq5equal(after, before) ? state : _M0MP38bobzhang17codemirror_2dlang6syntax4Mode9tokenizerN6internS2492GRP48bobzhang17codemirror_2dlang6syntax4yaml5StateE(ids, states, after);
  }, () => states.len, rules, self.folding);
}
function _M0MP38bobzhang17codemirror_2dlang6syntax4Mode9tokenizerGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateE(self) {
  const _bind$2 = [];
  const ids = _M0MPB3Map3MapGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateiE(new _M0TPB9ArrayViewGURP48bobzhang17codemirror_2dlang6syntax6mllike5StateiEE(_bind$2, 0, 0), undefined);
  const states = new _M0TPB5ArrayGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateE([], 0);
  const tokenize_line = self.tokenize_line;
  const rules = _M0MPC16option6Option3mapGWWRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateERP48bobzhang17codemirror_2dlang6syntax6mllike5StateERP38bobzhang17codemirror_2dlang6syntax11IndentRulesGRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateERP38bobzhang17codemirror_2dlang6syntax11IndentRulesGRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateEE(self.rules, (erase) => erase((id) => {
    const _bind$3 = id;
    if (_bind$3 < 0 || _bind$3 >= states.len) {
      $panic();
    }
    return states.buf[_bind$3];
  }));
  return new _M0TP38bobzhang17codemirror_2dlang6syntax9Tokenizer(self.name, self.lookahead, _M0MP38bobzhang17codemirror_2dlang6syntax4Mode9tokenizerN6internS2515GRP48bobzhang17codemirror_2dlang6syntax6mllike5StateE(ids, states, self.initial), (line, state, sink) => {
    const _bind$3 = state;
    if (_bind$3 < 0 || _bind$3 >= states.len) {
      $panic();
    }
    const before = states.buf[_bind$3];
    const after = tokenize_line(line, before, sink);
    return after === before || _M0IP48bobzhang17codemirror_2dlang6syntax6mllike5StatePB2Eq5equal(after, before) ? state : _M0MP38bobzhang17codemirror_2dlang6syntax4Mode9tokenizerN6internS2515GRP48bobzhang17codemirror_2dlang6syntax6mllike5StateE(ids, states, after);
  }, () => states.len, rules, self.folding);
}
function _M0MP38bobzhang17codemirror_2dlang6syntax4Mode9tokenizerGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateE(self) {
  const _bind$2 = [];
  const ids = _M0MPB3Map3MapGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateiE(new _M0TPB9ArrayViewGURP48bobzhang17codemirror_2dlang6syntax7moonbit5StateiEE(_bind$2, 0, 0), undefined);
  const states = new _M0TPB5ArrayGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateE([], 0);
  const tokenize_line = self.tokenize_line;
  const rules = _M0MPC16option6Option3mapGWWRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateERP48bobzhang17codemirror_2dlang6syntax7moonbit5StateERP38bobzhang17codemirror_2dlang6syntax11IndentRulesGRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateERP38bobzhang17codemirror_2dlang6syntax11IndentRulesGRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateEE(self.rules, (erase) => erase((id) => {
    const _bind$3 = id;
    if (_bind$3 < 0 || _bind$3 >= states.len) {
      $panic();
    }
    return states.buf[_bind$3];
  }));
  return new _M0TP38bobzhang17codemirror_2dlang6syntax9Tokenizer(self.name, self.lookahead, _M0MP38bobzhang17codemirror_2dlang6syntax4Mode9tokenizerN6internS2538GRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateE(ids, states, self.initial), (line, state, sink) => {
    const _bind$3 = state;
    if (_bind$3 < 0 || _bind$3 >= states.len) {
      $panic();
    }
    const before = states.buf[_bind$3];
    const after = tokenize_line(line, before, sink);
    return after === before || _M0IP48bobzhang17codemirror_2dlang6syntax7moonbit5StatePB2Eq5equal(after, before) ? state : _M0MP38bobzhang17codemirror_2dlang6syntax4Mode9tokenizerN6internS2538GRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateE(ids, states, after);
  }, () => states.len, rules, self.folding);
}
function _M0MP38bobzhang17codemirror_2dlang6syntax9Tokenizer23tokenize__lines_2einner(self, lines, on_mistake, state) {
  const current = new _M0TPB8MutLocalGiE(0);
  const sink = _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink11new_2einner(on_mistake, (n) => _M0MPC15array9ArrayView3getGRPC16string10StringViewE(lines, current.val + n | 0), false);
  const tokens = _M0MPC15array5Array13Array_2einnerGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(lines.end - lines.start | 0);
  const states = _M0MPC15array5Array13Array_2einnerGRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateE((lines.end - lines.start | 0) + 1 | 0);
  let state$2 = state;
  _M0MPC15array5Array4pushGRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateE(states, state$2);
  const _bind$2 = lines.end - lines.start | 0;
  let _tmp = 0;
  while (true) {
    const i = _tmp;
    if (i < _bind$2) {
      const line = lines.buf[lines.start + i | 0];
      current.val = i;
      state$2 = _M0MP38bobzhang17codemirror_2dlang6syntax9Tokenizer14tokenize__line(self, line, state$2, sink);
      _M0MPC15array5Array4pushGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(tokens, _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4take(sink));
      _M0MPC15array5Array4pushGRP38bobzhang17codemirror_2dlang6syntax14TokenizerStateE(states, state$2);
      _tmp = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return { _0: tokens, _1: states };
}
function _M0MP38bobzhang17codemirror_2dlang6syntax9Tokenizer15tokenize__lines(self, lines, on_mistake, state$46$opt) {
  let state;
  if (state$46$opt === undefined) {
    state = self.initial;
  } else {
    const _Some = state$46$opt;
    state = _Some;
  }
  return _M0MP38bobzhang17codemirror_2dlang6syntax9Tokenizer23tokenize__lines_2einner(self, lines, on_mistake, state);
}
function _M0MP38bobzhang17codemirror_2dlang6syntax9LineFacts6column(self, offset) {
  return _M0FP38bobzhang17codemirror_2dlang6syntax10column__of(self.text, offset, self.tab_size);
}
function _M0MP38bobzhang17codemirror_2dlang6syntax7Outline3new(name, find) {
  return new _M0TP38bobzhang17codemirror_2dlang6syntax7Outline(name, find);
}
function _M0MP38bobzhang17codemirror_2dlang6syntax4Mode13with__foldingGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateE(self, rules) {
  return new _M0TP38bobzhang17codemirror_2dlang6syntax4ModeGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateE(self.name, self.initial, self.lookahead, self.tokenize_line, self.rules, rules);
}
function _M0IP48bobzhang17codemirror_2dlang6syntax6mllike6ExpectPB2Eq5equal(_x_355, _x_356) {
  switch (_x_355) {
    case 0: {
      if (_x_356 === 0) {
        return true;
      } else {
        return false;
      }
    }
    case 1: {
      if (_x_356 === 1) {
        return true;
      } else {
        return false;
      }
    }
    default: {
      if (_x_356 === 2) {
        return true;
      } else {
        return false;
      }
    }
  }
}
function _M0IP48bobzhang17codemirror_2dlang6syntax6mllike7DialectPB2Eq5equal(_x_351, _x_352) {
  switch (_x_351) {
    case 0: {
      if (_x_352 === 0) {
        return true;
      } else {
        return false;
      }
    }
    case 1: {
      if (_x_352 === 1) {
        return true;
      } else {
        return false;
      }
    }
    default: {
      if (_x_352 === 2) {
        return true;
      } else {
        return false;
      }
    }
  }
}
function _M0IP48bobzhang17codemirror_2dlang6syntax6mllike5StatePB2Eq5equal(_x_329, _x_330) {
  switch (_x_329.$tag) {
    case 0: {
      if (_x_330.$tag === 0) {
        return true;
      } else {
        return false;
      }
    }
    case 1: {
      const _Comment = _x_329;
      const _$42$x0_331 = _Comment._0;
      const _$42$x1_332 = _Comment._1;
      if (_x_330.$tag === 1) {
        const _Comment$2 = _x_330;
        const _$42$y0_333 = _Comment$2._0;
        const _$42$y1_334 = _Comment$2._1;
        return _$42$x0_331 === _$42$y0_333 && _$42$x1_332 === _$42$y1_334;
      } else {
        return false;
      }
    }
    case 2: {
      if (_x_330.$tag === 2) {
        return true;
      } else {
        return false;
      }
    }
    case 3: {
      const _Quoted = _x_329;
      const _$42$x0_335 = _Quoted._0;
      if (_x_330.$tag === 3) {
        const _Quoted$2 = _x_330;
        const _$42$y0_336 = _Quoted$2._0;
        return _$42$x0_335 === _$42$y0_336;
      } else {
        return false;
      }
    }
    case 4: {
      if (_x_330.$tag === 4) {
        return true;
      } else {
        return false;
      }
    }
    default: {
      if (_x_330.$tag === 5) {
        return true;
      } else {
        return false;
      }
    }
  }
}
function _M0IP48bobzhang17codemirror_2dlang6syntax6mllike5StatePB4Hash13hash__combine(_x_319, _x_320) {
  switch (_x_319.$tag) {
    case 0: {
      _M0MPB6Hasher12combine__int(_x_320, 0);
      return;
    }
    case 1: {
      const _Comment = _x_319;
      const _$42$arg_321 = _Comment._0;
      const _$42$arg_322 = _Comment._1;
      _M0MPB6Hasher12combine__int(_x_320, 1);
      _M0IPC14bool4BoolPB4Hash13hash__combine(_$42$arg_321, _x_320);
      _M0IPC13int3IntPB4Hash13hash__combine(_$42$arg_322, _x_320);
      return;
    }
    case 2: {
      _M0MPB6Hasher12combine__int(_x_320, 2);
      return;
    }
    case 3: {
      const _Quoted = _x_319;
      const _$42$arg_323 = _Quoted._0;
      _M0MPB6Hasher12combine__int(_x_320, 3);
      _M0IPC16string6StringPB4Hash13hash__combine(_$42$arg_323, _x_320);
      return;
    }
    case 4: {
      _M0MPB6Hasher12combine__int(_x_320, 4);
      return;
    }
    default: {
      _M0MPB6Hasher12combine__int(_x_320, 5);
      return;
    }
  }
}
function _M0FP48bobzhang17codemirror_2dlang6syntax6mllike5block(line, at, doc, depth, sink) {
  const tag = doc ? _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12doc__comment : _M0FP48bobzhang17codemirror_2dlang6syntax6mllike7comment;
  const n = line.end - line.start | 0;
  let depth$2 = depth;
  let i = at;
  while (true) {
    if (i < n) {
      let _tmp;
      const _bind$2 = i;
      if (_bind$2 < 0 || _bind$2 >= (line.end - line.start | 0)) {
        $panic();
      }
      if (line.str.charCodeAt(line.start + _bind$2 | 0) === 40) {
        let _tmp$2;
        if ((i + 1 | 0) < n) {
          const _bind$3 = i + 1 | 0;
          if (_bind$3 < 0 || _bind$3 >= (line.end - line.start | 0)) {
            $panic();
          }
          _tmp$2 = line.str.charCodeAt(line.start + _bind$3 | 0) === 42;
        } else {
          _tmp$2 = false;
        }
        _tmp = _tmp$2;
      } else {
        _tmp = false;
      }
      if (_tmp) {
        depth$2 = depth$2 + 1 | 0;
        i = i + 2 | 0;
      } else {
        let _tmp$2;
        const _bind$3 = i;
        if (_bind$3 < 0 || _bind$3 >= (line.end - line.start | 0)) {
          $panic();
        }
        if (line.str.charCodeAt(line.start + _bind$3 | 0) === 42) {
          let _tmp$3;
          if ((i + 1 | 0) < n) {
            const _bind$4 = i + 1 | 0;
            if (_bind$4 < 0 || _bind$4 >= (line.end - line.start | 0)) {
              $panic();
            }
            _tmp$3 = line.str.charCodeAt(line.start + _bind$4 | 0) === 41;
          } else {
            _tmp$3 = false;
          }
          _tmp$2 = _tmp$3;
        } else {
          _tmp$2 = false;
        }
        if (_tmp$2) {
          depth$2 = depth$2 - 1 | 0;
          i = i + 2 | 0;
          if (depth$2 === 0) {
            _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, i, tag);
            return { _0: i, _1: _M0DTP48bobzhang17codemirror_2dlang6syntax6mllike5State4Code__ };
          }
        } else {
          i = i + 1 | 0;
        }
      }
      continue;
    } else {
      break;
    }
  }
  _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, n, tag);
  return { _0: n, _1: new _M0DTP48bobzhang17codemirror_2dlang6syntax6mllike5State7Comment(doc, depth$2) };
}
function _M0FP48bobzhang17codemirror_2dlang6syntax6mllike8classify(dialect, word) {
  let words;
  switch (dialect) {
    case 0: {
      words = _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12ocaml__words;
      break;
    }
    case 1: {
      words = _M0FP48bobzhang17codemirror_2dlang6syntax6mllike13fsharp__words;
      break;
    }
    default: {
      words = _M0FP48bobzhang17codemirror_2dlang6syntax6mllike10sml__words;
    }
  }
  return _M0MPC16option6Option10unwrap__orGRP48bobzhang17codemirror_2dlang6syntax6mllike4WordE(_M0MP38bobzhang17codemirror_2dlang6syntax7WordMap3getGRP48bobzhang17codemirror_2dlang6syntax6mllike4WordE(words, word), 8);
}
function _M0FP48bobzhang17codemirror_2dlang6syntax6mllike15has__parameters(rest) {
  let _cursor_174 = 0;
  const _input_end_176 = rest.end - rest.start | 0;
  let _accept_state_177 = -1;
  let _match_end_178 = -1;
  let _labelled_block_result;
  _L: {
    let _labelled_block_result$2;
    _L$2: {
      while (true) {
        if (_cursor_174 < _input_end_176) {
          let _labelled_block_result$3;
          _L$3: {
            const _next_char_182 = rest.str.charCodeAt(rest.start + _cursor_174 | 0);
            _cursor_174 = _cursor_174 + 1 | 0;
            if (_next_char_182 < 44) {
              if (_next_char_182 < 32) {
                if (_next_char_182 === 9) {
                  _labelled_block_result$3 = undefined;
                  break _L$3;
                } else {
                  _labelled_block_result = undefined;
                  break _L;
                }
              } else {
                if (_next_char_182 > 32) {
                  if (_next_char_182 === 41) {
                    _labelled_block_result$2 = undefined;
                    break _L$2;
                  } else {
                    _labelled_block_result = undefined;
                    break _L;
                  }
                } else {
                  _labelled_block_result$3 = undefined;
                  break _L$3;
                }
              }
            } else {
              if (_next_char_182 > 44) {
                if (_next_char_182 < 59) {
                  if (_next_char_182 < 46) {
                    if (_cursor_174 < _input_end_176) {
                      if (rest.str.charCodeAt(rest.start + _cursor_174 | 0) === 62) {
                        _cursor_174 = _cursor_174 + 1 | 0;
                        _labelled_block_result$2 = undefined;
                        break _L$2;
                      } else {
                        _labelled_block_result = undefined;
                        break _L;
                      }
                    } else {
                      _labelled_block_result = undefined;
                      break _L;
                    }
                  } else {
                    if (_next_char_182 > 57) {
                      _labelled_block_result$2 = undefined;
                      break _L$2;
                    } else {
                      _labelled_block_result = undefined;
                      break _L;
                    }
                  }
                } else {
                  if (_next_char_182 > 60) {
                    if (_next_char_182 < 62) {
                      _labelled_block_result$2 = undefined;
                      break _L$2;
                    } else {
                      _labelled_block_result = undefined;
                      break _L;
                    }
                  } else {
                    _labelled_block_result = undefined;
                    break _L;
                  }
                }
              } else {
                _labelled_block_result$2 = undefined;
                break _L$2;
              }
            }
          }
          continue;
        } else {
          _accept_state_177 = 0;
          _match_end_178 = _cursor_174;
          _labelled_block_result = undefined;
          break _L;
        }
      }
    }
    _accept_state_177 = 1;
    _match_end_178 = _cursor_174;
    _labelled_block_result = undefined;
    break _L;
  }
  const _bind$2 = _accept_state_177;
  switch (_bind$2) {
    case 1: {
      return false;
    }
    case 0: {
      return false;
    }
    default: {
      return true;
    }
  }
}
function _M0FP48bobzhang17codemirror_2dlang6syntax6mllike14escape__length(view) {
  let _cursor_217 = 0;
  const _input_end_219 = view.end - view.start | 0;
  const _start_218 = _cursor_217;
  let _accept_state_220 = -1;
  let _match_end_221 = -1;
  let _labelled_block_result;
  _L: {
    let _labelled_block_result$2;
    _L$2: {
      let _labelled_block_result$3;
      _L$3: {
        let _labelled_block_result$4;
        _L$4: {
          let _labelled_block_result$5;
          _L$5: {
            if ((_cursor_217 + 1 | 0) < _input_end_219) {
              if (view.str.charCodeAt(view.start + _cursor_217 | 0) === 92) {
                _cursor_217 = _cursor_217 + 1 | 0;
                const _next_char_249 = view.str.charCodeAt(view.start + _cursor_217 | 0);
                _cursor_217 = _cursor_217 + 1 | 0;
                if (_next_char_249 < 117) {
                  if (_next_char_249 < 85) {
                    if (_next_char_249 >= 48 && _next_char_249 <= 57) {
                      _accept_state_220 = 0;
                      _match_end_221 = _cursor_217;
                      if ((_cursor_217 + 1 | 0) < _input_end_219) {
                        const _next_char_228 = view.str.charCodeAt(view.start + _cursor_217 | 0);
                        _cursor_217 = _cursor_217 + 1 | 0;
                        if (_next_char_228 >= 48 && _next_char_228 <= 57) {
                          const _next_char_227 = view.str.charCodeAt(view.start + _cursor_217 | 0);
                          _cursor_217 = _cursor_217 + 1 | 0;
                          if (_next_char_227 >= 48 && _next_char_227 <= 57) {
                            _labelled_block_result$2 = undefined;
                            break _L$2;
                          } else {
                            _labelled_block_result = undefined;
                            break _L;
                          }
                        } else {
                          _labelled_block_result = undefined;
                          break _L;
                        }
                      } else {
                        _labelled_block_result = undefined;
                        break _L;
                      }
                    } else {
                      _labelled_block_result$5 = undefined;
                      break _L$5;
                    }
                  } else {
                    if (_next_char_249 > 85) {
                      if (_next_char_249 === 111) {
                        _accept_state_220 = 0;
                        _match_end_221 = _cursor_217;
                        if ((_cursor_217 + 2 | 0) < _input_end_219) {
                          const _next_char_240 = view.str.charCodeAt(view.start + _cursor_217 | 0);
                          _cursor_217 = _cursor_217 + 1 | 0;
                          if (_next_char_240 >= 48 && _next_char_240 <= 55) {
                            const _next_char_239 = view.str.charCodeAt(view.start + _cursor_217 | 0);
                            _cursor_217 = _cursor_217 + 1 | 0;
                            if (_next_char_239 >= 48 && _next_char_239 <= 55) {
                              const _next_char_238 = view.str.charCodeAt(view.start + _cursor_217 | 0);
                              _cursor_217 = _cursor_217 + 1 | 0;
                              if (_next_char_238 >= 48 && _next_char_238 <= 55) {
                                _labelled_block_result$2 = undefined;
                                break _L$2;
                              } else {
                                _labelled_block_result = undefined;
                                break _L;
                              }
                            } else {
                              _labelled_block_result = undefined;
                              break _L;
                            }
                          } else {
                            _labelled_block_result = undefined;
                            break _L;
                          }
                        } else {
                          _labelled_block_result = undefined;
                          break _L;
                        }
                      } else {
                        _labelled_block_result$5 = undefined;
                        break _L$5;
                      }
                    } else {
                      _accept_state_220 = 0;
                      _match_end_221 = _cursor_217;
                      if ((_cursor_217 + 4 | 0) < _input_end_219) {
                        let _labelled_block_result$6;
                        _L$6: {
                          const _next_char_236 = view.str.charCodeAt(view.start + _cursor_217 | 0);
                          _cursor_217 = _cursor_217 + 1 | 0;
                          if (_next_char_236 < 65) {
                            if (_next_char_236 >= 48 && _next_char_236 <= 57) {
                              _labelled_block_result$6 = undefined;
                              break _L$6;
                            } else {
                              _labelled_block_result = undefined;
                              break _L;
                            }
                          } else {
                            if (_next_char_236 > 70) {
                              if (_next_char_236 >= 97 && _next_char_236 <= 102) {
                                _labelled_block_result$6 = undefined;
                                break _L$6;
                              } else {
                                _labelled_block_result = undefined;
                                break _L;
                              }
                            } else {
                              _labelled_block_result$6 = undefined;
                              break _L$6;
                            }
                          }
                        }
                        let _labelled_block_result$7;
                        _L$7: {
                          const _next_char_234 = view.str.charCodeAt(view.start + _cursor_217 | 0);
                          _cursor_217 = _cursor_217 + 1 | 0;
                          if (_next_char_234 < 65) {
                            if (_next_char_234 >= 48 && _next_char_234 <= 57) {
                              _labelled_block_result$7 = undefined;
                              break _L$7;
                            } else {
                              _labelled_block_result = undefined;
                              break _L;
                            }
                          } else {
                            if (_next_char_234 > 70) {
                              if (_next_char_234 >= 97 && _next_char_234 <= 102) {
                                _labelled_block_result$7 = undefined;
                                break _L$7;
                              } else {
                                _labelled_block_result = undefined;
                                break _L;
                              }
                            } else {
                              _labelled_block_result$7 = undefined;
                              break _L$7;
                            }
                          }
                        }
                        let _labelled_block_result$8;
                        _L$8: {
                          const _next_char_232 = view.str.charCodeAt(view.start + _cursor_217 | 0);
                          _cursor_217 = _cursor_217 + 1 | 0;
                          if (_next_char_232 < 65) {
                            if (_next_char_232 >= 48 && _next_char_232 <= 57) {
                              _labelled_block_result$8 = undefined;
                              break _L$8;
                            } else {
                              _labelled_block_result = undefined;
                              break _L;
                            }
                          } else {
                            if (_next_char_232 > 70) {
                              if (_next_char_232 >= 97 && _next_char_232 <= 102) {
                                _labelled_block_result$8 = undefined;
                                break _L$8;
                              } else {
                                _labelled_block_result = undefined;
                                break _L;
                              }
                            } else {
                              _labelled_block_result$8 = undefined;
                              break _L$8;
                            }
                          }
                        }
                        let _labelled_block_result$9;
                        _L$9: {
                          const _next_char_230 = view.str.charCodeAt(view.start + _cursor_217 | 0);
                          _cursor_217 = _cursor_217 + 1 | 0;
                          if (_next_char_230 < 65) {
                            if (_next_char_230 >= 48 && _next_char_230 <= 57) {
                              _labelled_block_result$9 = undefined;
                              break _L$9;
                            } else {
                              _labelled_block_result = undefined;
                              break _L;
                            }
                          } else {
                            if (_next_char_230 > 70) {
                              if (_next_char_230 >= 97 && _next_char_230 <= 102) {
                                _labelled_block_result$9 = undefined;
                                break _L$9;
                              } else {
                                _labelled_block_result = undefined;
                                break _L;
                              }
                            } else {
                              _labelled_block_result$9 = undefined;
                              break _L$9;
                            }
                          }
                        }
                        const _next_char_229 = view.str.charCodeAt(view.start + _cursor_217 | 0);
                        _cursor_217 = _cursor_217 + 1 | 0;
                        if (_next_char_229 < 65) {
                          if (_next_char_229 >= 48 && _next_char_229 <= 57) {
                            _labelled_block_result$4 = undefined;
                            break _L$4;
                          } else {
                            _labelled_block_result = undefined;
                            break _L;
                          }
                        } else {
                          if (_next_char_229 > 70) {
                            if (_next_char_229 >= 97 && _next_char_229 <= 102) {
                              _labelled_block_result$4 = undefined;
                              break _L$4;
                            } else {
                              _labelled_block_result = undefined;
                              break _L;
                            }
                          } else {
                            _labelled_block_result$4 = undefined;
                            break _L$4;
                          }
                        }
                      } else {
                        _labelled_block_result = undefined;
                        break _L;
                      }
                    }
                  }
                } else {
                  if (_next_char_249 > 117) {
                    if (_next_char_249 < 55296) {
                      if (_next_char_249 === 120) {
                        _accept_state_220 = 0;
                        _match_end_221 = _cursor_217;
                        if (_cursor_217 < _input_end_219) {
                          const _next_char_247 = view.str.charCodeAt(view.start + _cursor_217 | 0);
                          _cursor_217 = _cursor_217 + 1 | 0;
                          if (_next_char_247 < 65) {
                            if (_next_char_247 >= 48 && _next_char_247 <= 57) {
                              _labelled_block_result$3 = undefined;
                              break _L$3;
                            } else {
                              _labelled_block_result = undefined;
                              break _L;
                            }
                          } else {
                            if (_next_char_247 > 70) {
                              if (_next_char_247 >= 97 && _next_char_247 <= 102) {
                                _labelled_block_result$3 = undefined;
                                break _L$3;
                              } else {
                                _labelled_block_result = undefined;
                                break _L;
                              }
                            } else {
                              _labelled_block_result$3 = undefined;
                              break _L$3;
                            }
                          }
                        } else {
                          _labelled_block_result = undefined;
                          break _L;
                        }
                      } else {
                        _labelled_block_result$5 = undefined;
                        break _L$5;
                      }
                    } else {
                      if (_next_char_249 > 56319) {
                        if (_next_char_249 < 57344) {
                          _labelled_block_result = undefined;
                          break _L;
                        } else {
                          _labelled_block_result$5 = undefined;
                          break _L$5;
                        }
                      } else {
                        if (_cursor_217 < _input_end_219) {
                          const _next_char_248 = view.str.charCodeAt(view.start + _cursor_217 | 0);
                          _cursor_217 = _cursor_217 + 1 | 0;
                          if (_next_char_248 >= 56320 && _next_char_248 <= 57343) {
                            _labelled_block_result$5 = undefined;
                            break _L$5;
                          } else {
                            _labelled_block_result = undefined;
                            break _L;
                          }
                        } else {
                          _labelled_block_result = undefined;
                          break _L;
                        }
                      }
                    }
                  } else {
                    _accept_state_220 = 0;
                    _match_end_221 = _cursor_217;
                    if (_cursor_217 < _input_end_219) {
                      const _next_char_246 = view.str.charCodeAt(view.start + _cursor_217 | 0);
                      _cursor_217 = _cursor_217 + 1 | 0;
                      if (_next_char_246 < 71) {
                        if (_next_char_246 < 58) {
                          if (_next_char_246 < 48) {
                            _labelled_block_result = undefined;
                            break _L;
                          } else {
                            _labelled_block_result$4 = undefined;
                            break _L$4;
                          }
                        } else {
                          if (_next_char_246 > 64) {
                            _labelled_block_result$4 = undefined;
                            break _L$4;
                          } else {
                            _labelled_block_result = undefined;
                            break _L;
                          }
                        }
                      } else {
                        if (_next_char_246 > 96) {
                          if (_next_char_246 < 123) {
                            if (_next_char_246 < 103) {
                              _labelled_block_result$4 = undefined;
                              break _L$4;
                            } else {
                              _labelled_block_result = undefined;
                              break _L;
                            }
                          } else {
                            if (_next_char_246 > 123) {
                              _labelled_block_result = undefined;
                              break _L;
                            } else {
                              if (_cursor_217 < _input_end_219) {
                                let _labelled_block_result$6;
                                _L$6: {
                                  const _next_char_244 = view.str.charCodeAt(view.start + _cursor_217 | 0);
                                  _cursor_217 = _cursor_217 + 1 | 0;
                                  if (_next_char_244 < 65) {
                                    if (_next_char_244 >= 48 && _next_char_244 <= 57) {
                                      _labelled_block_result$6 = undefined;
                                      break _L$6;
                                    } else {
                                      _labelled_block_result = undefined;
                                      break _L;
                                    }
                                  } else {
                                    if (_next_char_244 > 70) {
                                      if (_next_char_244 >= 97 && _next_char_244 <= 102) {
                                        _labelled_block_result$6 = undefined;
                                        break _L$6;
                                      } else {
                                        _labelled_block_result = undefined;
                                        break _L;
                                      }
                                    } else {
                                      _labelled_block_result$6 = undefined;
                                      break _L$6;
                                    }
                                  }
                                }
                                while (true) {
                                  if (_cursor_217 < _input_end_219) {
                                    let _labelled_block_result$7;
                                    _L$7: {
                                      const _next_char_242 = view.str.charCodeAt(view.start + _cursor_217 | 0);
                                      _cursor_217 = _cursor_217 + 1 | 0;
                                      if (_next_char_242 < 71) {
                                        if (_next_char_242 < 58) {
                                          if (_next_char_242 < 48) {
                                            _labelled_block_result = undefined;
                                            break _L;
                                          } else {
                                            _labelled_block_result$7 = undefined;
                                            break _L$7;
                                          }
                                        } else {
                                          if (_next_char_242 > 64) {
                                            _labelled_block_result$7 = undefined;
                                            break _L$7;
                                          } else {
                                            _labelled_block_result = undefined;
                                            break _L;
                                          }
                                        }
                                      } else {
                                        if (_next_char_242 > 96) {
                                          if (_next_char_242 < 125) {
                                            if (_next_char_242 < 103) {
                                              _labelled_block_result$7 = undefined;
                                              break _L$7;
                                            } else {
                                              _labelled_block_result = undefined;
                                              break _L;
                                            }
                                          } else {
                                            if (_next_char_242 > 125) {
                                              _labelled_block_result = undefined;
                                              break _L;
                                            } else {
                                              _labelled_block_result$2 = undefined;
                                              break _L$2;
                                            }
                                          }
                                        } else {
                                          _labelled_block_result = undefined;
                                          break _L;
                                        }
                                      }
                                    }
                                    continue;
                                  } else {
                                    _labelled_block_result = undefined;
                                    break _L;
                                  }
                                }
                              } else {
                                _labelled_block_result = undefined;
                                break _L;
                              }
                            }
                          }
                        } else {
                          _labelled_block_result = undefined;
                          break _L;
                        }
                      }
                    } else {
                      _labelled_block_result = undefined;
                      break _L;
                    }
                  }
                }
              } else {
                _labelled_block_result = undefined;
                break _L;
              }
            } else {
              _labelled_block_result = undefined;
              break _L;
            }
          }
          _accept_state_220 = 0;
          _match_end_221 = _cursor_217;
          _labelled_block_result = undefined;
          break _L;
        }
        if ((_cursor_217 + 1 | 0) < _input_end_219) {
          let _labelled_block_result$5;
          _L$5: {
            const _next_char_251 = view.str.charCodeAt(view.start + _cursor_217 | 0);
            _cursor_217 = _cursor_217 + 1 | 0;
            if (_next_char_251 < 65) {
              if (_next_char_251 >= 48 && _next_char_251 <= 57) {
                _labelled_block_result$5 = undefined;
                break _L$5;
              } else {
                _labelled_block_result = undefined;
                break _L;
              }
            } else {
              if (_next_char_251 > 70) {
                if (_next_char_251 >= 97 && _next_char_251 <= 102) {
                  _labelled_block_result$5 = undefined;
                  break _L$5;
                } else {
                  _labelled_block_result = undefined;
                  break _L;
                }
              } else {
                _labelled_block_result$5 = undefined;
                break _L$5;
              }
            }
          }
          const _next_char_250 = view.str.charCodeAt(view.start + _cursor_217 | 0);
          _cursor_217 = _cursor_217 + 1 | 0;
          if (_next_char_250 < 65) {
            if (_next_char_250 >= 48 && _next_char_250 <= 57) {
              _labelled_block_result$3 = undefined;
              break _L$3;
            } else {
              _labelled_block_result = undefined;
              break _L;
            }
          } else {
            if (_next_char_250 > 70) {
              if (_next_char_250 >= 97 && _next_char_250 <= 102) {
                _labelled_block_result$3 = undefined;
                break _L$3;
              } else {
                _labelled_block_result = undefined;
                break _L;
              }
            } else {
              _labelled_block_result$3 = undefined;
              break _L$3;
            }
          }
        } else {
          _labelled_block_result = undefined;
          break _L;
        }
      }
      if (_cursor_217 < _input_end_219) {
        const _next_char_253 = view.str.charCodeAt(view.start + _cursor_217 | 0);
        _cursor_217 = _cursor_217 + 1 | 0;
        if (_next_char_253 < 65) {
          if (_next_char_253 >= 48 && _next_char_253 <= 57) {
            _labelled_block_result$2 = undefined;
            break _L$2;
          } else {
            _labelled_block_result = undefined;
            break _L;
          }
        } else {
          if (_next_char_253 > 70) {
            if (_next_char_253 >= 97 && _next_char_253 <= 102) {
              _labelled_block_result$2 = undefined;
              break _L$2;
            } else {
              _labelled_block_result = undefined;
              break _L;
            }
          } else {
            _labelled_block_result$2 = undefined;
            break _L$2;
          }
        }
      } else {
        _labelled_block_result = undefined;
        break _L;
      }
    }
    _accept_state_220 = 1;
    _match_end_221 = _cursor_217;
    _labelled_block_result = undefined;
    break _L;
  }
  const _bind$2 = _accept_state_220;
  switch (_bind$2) {
    case 1: {
      const s = _M0MPC16string10StringView12unsafe__view(view, _start_218, _match_end_221);
      return s.end - s.start | 0;
    }
    case 0: {
      const s$2 = _M0MPC16string10StringView12unsafe__view(view, _start_218, _match_end_221);
      return s$2.end - s$2.start | 0;
    }
    default: {
      return 1;
    }
  }
}
function _M0FP48bobzhang17codemirror_2dlang6syntax6mllike6quoted(line, at, close, escapes, sink) {
  const n = line.end - line.start | 0;
  let i = at;
  while (true) {
    if (i < n) {
      if (escapes === 1) {
        const _bind$2 = i;
        const _bind$3 = line.str;
        const _bind$4 = line.start;
        const _bind$5 = line.end;
        const _bind$6 = _M0MPC16string6String28unsafe__clamp__start__offset(_bind$3, _bind$4, _bind$5, _bind$2);
        if (_M0MPC16string10StringView11has__prefix(new _M0TPC16string10StringView(_bind$3, _bind$6, _bind$5), _M0FP48bobzhang17codemirror_2dlang6syntax6mllike6quotedN6recordS2764)) {
          _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, i, i + 2 | 0, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike6escape);
          i = i + 2 | 0;
          continue;
        }
      }
      if (escapes === 0) {
        const _bind$2 = i;
        if (_bind$2 < 0 || _bind$2 >= (line.end - line.start | 0)) {
          $panic();
        }
        if (line.str.charCodeAt(line.start + _bind$2 | 0) === 92) {
          const _bind$3 = i;
          const _bind$4 = line.str;
          const _bind$5 = line.start;
          const _bind$6 = line.end;
          const _bind$7 = _M0MPC16string6String28unsafe__clamp__start__offset(_bind$4, _bind$5, _bind$6, _bind$3);
          const size = _M0FP48bobzhang17codemirror_2dlang6syntax6mllike14escape__length(new _M0TPC16string10StringView(_bind$4, _bind$7, _bind$6));
          _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, i, i + size | 0, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike6escape);
          i = i + size | 0;
          continue;
        }
      }
      const _bind$2 = i;
      const _bind$3 = line.str;
      const _bind$4 = line.start;
      const _bind$5 = line.end;
      const _bind$6 = _M0MPC16string6String28unsafe__clamp__start__offset(_bind$3, _bind$4, _bind$5, _bind$2);
      if (_M0MPC16string10StringView11has__prefix(new _M0TPC16string10StringView(_bind$3, _bind$6, _bind$5), close)) {
        _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, i, i + (close.end - close.start | 0) | 0, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike6string);
        return { _0: i + (close.end - close.start | 0) | 0, _1: true };
      }
      _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, i, i + 1 | 0, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike6string);
      i = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return { _0: n, _1: false };
}
function _M0FP48bobzhang17codemirror_2dlang6syntax6mllike5close(result, open) {
  const _end = result._0;
  const _closed = result._1;
  return { _0: _end, _1: _closed ? _M0DTP48bobzhang17codemirror_2dlang6syntax6mllike5State4Code__ : open };
}
function _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12resume__line(line, state, sink) {
  switch (state.$tag) {
    case 0: {
      return { _0: 0, _1: _M0DTP48bobzhang17codemirror_2dlang6syntax6mllike5State4Code__ };
    }
    case 1: {
      const _Comment = state;
      const _doc = _Comment._0;
      const _depth = _Comment._1;
      return _M0FP48bobzhang17codemirror_2dlang6syntax6mllike5block(line, 0, _doc, _depth, sink);
    }
    case 2: {
      return _M0FP48bobzhang17codemirror_2dlang6syntax6mllike5close(_M0FP48bobzhang17codemirror_2dlang6syntax6mllike6quoted(line, 0, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12resume__lineN6recordS2794, 0, sink), state);
    }
    case 4: {
      return _M0FP48bobzhang17codemirror_2dlang6syntax6mllike5close(_M0FP48bobzhang17codemirror_2dlang6syntax6mllike6quoted(line, 0, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12resume__lineN6recordS2795, 2, sink), state);
    }
    case 5: {
      return _M0FP48bobzhang17codemirror_2dlang6syntax6mllike5close(_M0FP48bobzhang17codemirror_2dlang6syntax6mllike6quoted(line, 0, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12resume__lineN6recordS2796, 1, sink), state);
    }
    default: {
      const _Quoted = state;
      const _id = _Quoted._0;
      const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      const _p = "|";
      _string_builder.val = `${_string_builder.val}${_p}`;
      _M0MPB13StringBuilder13write__objectGsE(_string_builder, _id);
      const _p$2 = "}";
      _string_builder.val = `${_string_builder.val}${_p$2}`;
      const _bind$2 = _string_builder.val;
      return _M0FP48bobzhang17codemirror_2dlang6syntax6mllike5close(_M0FP48bobzhang17codemirror_2dlang6syntax6mllike6quoted(line, 0, new _M0TPC16string10StringView(_bind$2, 0, _bind$2.length), 2, sink), state);
    }
  }
}
function _M0FP48bobzhang17codemirror_2dlang6syntax6mllike7special(dialect, line, at, view, sink) {
  switch (dialect) {
    case 1: {
      if (_M0MPC16string10StringView11has__prefix(view, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike7specialN6recordS2807)) {
        const tag = _M0MPC16string10StringView11has__prefix(view, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike7specialN6recordS2808) ? _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12doc__comment : _M0FP48bobzhang17codemirror_2dlang6syntax6mllike7comment;
        _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, line.end - line.start | 0, tag);
        return _M0DTP48bobzhang17codemirror_2dlang6syntax6mllike4Step7EndLine__;
      }
      if (at === 0) {
        _L: {
          if ((view.end - view.start | 0) >= 2) {
            const _x = view.str.charCodeAt(view.start);
            if (_x === 35) {
              const _x$2 = view.str.charCodeAt(view.start + 1 | 0);
              if (_x$2 >= 97 && _x$2 <= 122) {
                _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, line.end - line.start | 0, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike4meta);
                return _M0DTP48bobzhang17codemirror_2dlang6syntax6mllike4Step7EndLine__;
              } else {
                break _L;
              }
            } else {
              break _L;
            }
          } else {
            break _L;
          }
        }
      }
      if (_M0MPC16string10StringView11has__prefix(view, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike7specialN6recordS2809)) {
        _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, at + 3 | 0, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike6string);
        const _bind$2 = _M0FP48bobzhang17codemirror_2dlang6syntax6mllike6quoted(line, at + 3 | 0, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike7specialN6recordS2810, 2, sink);
        const _end = _bind$2._0;
        const _closed = _bind$2._1;
        return _closed ? new _M0DTP48bobzhang17codemirror_2dlang6syntax6mllike4Step4Next(_end) : new _M0DTP48bobzhang17codemirror_2dlang6syntax6mllike4Step4Stop(_M0DTP48bobzhang17codemirror_2dlang6syntax6mllike5State6Triple__);
      }
      if (_M0MPC16string10StringView11has__prefix(view, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike7specialN6recordS2811)) {
        _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, at + 2 | 0, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike6string);
        const _bind$2 = _M0FP48bobzhang17codemirror_2dlang6syntax6mllike6quoted(line, at + 2 | 0, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike7specialN6recordS2812, 1, sink);
        const _end = _bind$2._0;
        const _closed = _bind$2._1;
        return _closed ? new _M0DTP48bobzhang17codemirror_2dlang6syntax6mllike4Step4Next(_end) : new _M0DTP48bobzhang17codemirror_2dlang6syntax6mllike4Step4Stop(_M0DTP48bobzhang17codemirror_2dlang6syntax6mllike5State8Verbatim__);
      }
      break;
    }
    case 2: {
      if (_M0MPC16string10StringView11has__prefix(view, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike7specialN6recordS2813)) {
        _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, at + 2 | 0, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike6string);
        const _bind$2 = _M0FP48bobzhang17codemirror_2dlang6syntax6mllike6quoted(line, at + 2 | 0, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike7specialN6recordS2814, 0, sink);
        const _end = _bind$2._0;
        return new _M0DTP48bobzhang17codemirror_2dlang6syntax6mllike4Step4Next(_end);
      }
      break;
    }
    default: {
      let _cursor_122 = 0;
      const _input_end_124 = view.end - view.start | 0;
      const _start_123 = _cursor_122;
      let _accept_state_125 = -1;
      let _match_end_126 = -1;
      let _labelled_block_result;
      _L: {
        if (_cursor_122 < _input_end_124) {
          let _labelled_block_result$2;
          _L$2: {
            const _next_char_141 = view.str.charCodeAt(view.start + _cursor_122 | 0);
            _cursor_122 = _cursor_122 + 1 | 0;
            if (_next_char_141 < 97) {
              if (_next_char_141 < 64) {
                if (_next_char_141 < 63) {
                  _labelled_block_result = undefined;
                  break _L;
                } else {
                  _labelled_block_result$2 = undefined;
                  break _L$2;
                }
              } else {
                if (_next_char_141 > 95) {
                  if (_cursor_122 < _input_end_124) {
                    let _labelled_block_result$3;
                    _L$3: {
                      const _next_char_136 = view.str.charCodeAt(view.start + _cursor_122 | 0);
                      _cursor_122 = _cursor_122 + 1 | 0;
                      if (_next_char_136 < 95) {
                        if (_next_char_136 >= 65 && _next_char_136 <= 90) {
                          _labelled_block_result$3 = undefined;
                          break _L$3;
                        } else {
                          _labelled_block_result = undefined;
                          break _L;
                        }
                      } else {
                        if (_next_char_136 > 95) {
                          if (_next_char_136 >= 97 && _next_char_136 <= 122) {
                            _labelled_block_result$3 = undefined;
                            break _L$3;
                          } else {
                            _labelled_block_result = undefined;
                            break _L;
                          }
                        } else {
                          _labelled_block_result$3 = undefined;
                          break _L$3;
                        }
                      }
                    }
                    while (true) {
                      _accept_state_125 = 1;
                      _match_end_126 = _cursor_122;
                      if (_cursor_122 < _input_end_124) {
                        let _labelled_block_result$4;
                        _L$4: {
                          const _next_char_134 = view.str.charCodeAt(view.start + _cursor_122 | 0);
                          _cursor_122 = _cursor_122 + 1 | 0;
                          if (_next_char_134 < 65) {
                            if (_next_char_134 < 40) {
                              if (_next_char_134 < 39) {
                                _labelled_block_result = undefined;
                                break _L;
                              } else {
                                _labelled_block_result$4 = undefined;
                                break _L$4;
                              }
                            } else {
                              if (_next_char_134 > 47) {
                                if (_next_char_134 < 58) {
                                  _labelled_block_result$4 = undefined;
                                  break _L$4;
                                } else {
                                  _labelled_block_result = undefined;
                                  break _L;
                                }
                              } else {
                                _labelled_block_result = undefined;
                                break _L;
                              }
                            }
                          } else {
                            if (_next_char_134 > 90) {
                              if (_next_char_134 < 96) {
                                if (_next_char_134 < 95) {
                                  _labelled_block_result = undefined;
                                  break _L;
                                } else {
                                  _labelled_block_result$4 = undefined;
                                  break _L$4;
                                }
                              } else {
                                if (_next_char_134 > 96) {
                                  if (_next_char_134 < 123) {
                                    _labelled_block_result$4 = undefined;
                                    break _L$4;
                                  } else {
                                    _labelled_block_result = undefined;
                                    break _L;
                                  }
                                } else {
                                  _labelled_block_result = undefined;
                                  break _L;
                                }
                              }
                            } else {
                              _labelled_block_result$4 = undefined;
                              break _L$4;
                            }
                          }
                        }
                        continue;
                      } else {
                        _labelled_block_result = undefined;
                        break _L;
                      }
                    }
                  } else {
                    _labelled_block_result = undefined;
                    break _L;
                  }
                } else {
                  _labelled_block_result = undefined;
                  break _L;
                }
              }
            } else {
              if (_next_char_141 > 122) {
                if (_next_char_141 < 126) {
                  if (_next_char_141 < 124) {
                    while (true) {
                      if (_cursor_122 < _input_end_124) {
                        let _labelled_block_result$3;
                        _L$3: {
                          const _next_char_139 = view.str.charCodeAt(view.start + _cursor_122 | 0);
                          _cursor_122 = _cursor_122 + 1 | 0;
                          if (_next_char_139 < 97) {
                            if (_next_char_139 === 95) {
                              _labelled_block_result$3 = undefined;
                              break _L$3;
                            } else {
                              _labelled_block_result = undefined;
                              break _L;
                            }
                          } else {
                            if (_next_char_139 > 122) {
                              if (_next_char_139 === 124) {
                                _accept_state_125 = 2;
                                _match_end_126 = _cursor_122;
                                _labelled_block_result = undefined;
                                break _L;
                              } else {
                                _labelled_block_result = undefined;
                                break _L;
                              }
                            } else {
                              _labelled_block_result$3 = undefined;
                              break _L$3;
                            }
                          }
                        }
                        continue;
                      } else {
                        _labelled_block_result = undefined;
                        break _L;
                      }
                    }
                  } else {
                    _labelled_block_result = undefined;
                    break _L;
                  }
                } else {
                  if (_next_char_141 > 126) {
                    _labelled_block_result = undefined;
                    break _L;
                  } else {
                    _labelled_block_result$2 = undefined;
                    break _L$2;
                  }
                }
              } else {
                _labelled_block_result = undefined;
                break _L;
              }
            }
          }
          if (_cursor_122 < _input_end_124) {
            let _labelled_block_result$3;
            _L$3: {
              const _next_char_131 = view.str.charCodeAt(view.start + _cursor_122 | 0);
              _cursor_122 = _cursor_122 + 1 | 0;
              if (_next_char_131 < 96) {
                if (_next_char_131 < 95) {
                  _labelled_block_result = undefined;
                  break _L;
                } else {
                  _labelled_block_result$3 = undefined;
                  break _L$3;
                }
              } else {
                if (_next_char_131 > 96) {
                  if (_next_char_131 < 123) {
                    _labelled_block_result$3 = undefined;
                    break _L$3;
                  } else {
                    _labelled_block_result = undefined;
                    break _L;
                  }
                } else {
                  _labelled_block_result = undefined;
                  break _L;
                }
              }
            }
            while (true) {
              _accept_state_125 = 0;
              _match_end_126 = _cursor_122;
              if (_cursor_122 < _input_end_124) {
                let _labelled_block_result$4;
                _L$4: {
                  const _next_char_129 = view.str.charCodeAt(view.start + _cursor_122 | 0);
                  _cursor_122 = _cursor_122 + 1 | 0;
                  if (_next_char_129 < 65) {
                    if (_next_char_129 < 40) {
                      if (_next_char_129 < 39) {
                        _labelled_block_result = undefined;
                        break _L;
                      } else {
                        _labelled_block_result$4 = undefined;
                        break _L$4;
                      }
                    } else {
                      if (_next_char_129 > 47) {
                        if (_next_char_129 < 58) {
                          _labelled_block_result$4 = undefined;
                          break _L$4;
                        } else {
                          _labelled_block_result = undefined;
                          break _L;
                        }
                      } else {
                        _labelled_block_result = undefined;
                        break _L;
                      }
                    }
                  } else {
                    if (_next_char_129 > 90) {
                      if (_next_char_129 < 96) {
                        if (_next_char_129 < 95) {
                          _labelled_block_result = undefined;
                          break _L;
                        } else {
                          _labelled_block_result$4 = undefined;
                          break _L$4;
                        }
                      } else {
                        if (_next_char_129 > 96) {
                          if (_next_char_129 < 123) {
                            _labelled_block_result$4 = undefined;
                            break _L$4;
                          } else {
                            _labelled_block_result = undefined;
                            break _L;
                          }
                        } else {
                          _labelled_block_result = undefined;
                          break _L;
                        }
                      }
                    } else {
                      _labelled_block_result$4 = undefined;
                      break _L$4;
                    }
                  }
                }
                continue;
              } else {
                _labelled_block_result = undefined;
                break _L;
              }
            }
          } else {
            _labelled_block_result = undefined;
            break _L;
          }
        } else {
          _labelled_block_result = undefined;
          break _L;
        }
      }
      const _bind$2 = _accept_state_125;
      switch (_bind$2) {
        case 2: {
          const s = _M0MPC16string10StringView12unsafe__view(view, _start_123, _match_end_126);
          const _bind$3 = (s.end - s.start | 0) - 1 | 0;
          const _bind$4 = s.str;
          const _bind$5 = s.start;
          const _bind$6 = s.end;
          const _bind$7 = _M0MPC16string6String28unsafe__clamp__start__offset(_bind$4, _bind$5, _bind$6, 1);
          const _bind$8 = _M0MPC16string6String26unsafe__clamp__end__offset(_bind$4, _bind$5, _bind$7, _bind$6, _bind$3);
          const id = _M0MPC16string10StringView9to__owned(new _M0TPC16string10StringView(_bind$4, _bind$7, _bind$8));
          const end = at + (s.end - s.start | 0) | 0;
          _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike6string);
          const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
          const _p = "|";
          _string_builder.val = `${_string_builder.val}${_p}`;
          _M0MPB13StringBuilder13write__objectGsE(_string_builder, id);
          const _p$2 = "}";
          _string_builder.val = `${_string_builder.val}${_p$2}`;
          const _bind$9 = _string_builder.val;
          const _bind$10 = _M0FP48bobzhang17codemirror_2dlang6syntax6mllike6quoted(line, end, new _M0TPC16string10StringView(_bind$9, 0, _bind$9.length), 2, sink);
          const _end = _bind$10._0;
          const _closed = _bind$10._1;
          return _closed ? new _M0DTP48bobzhang17codemirror_2dlang6syntax6mllike4Step4Next(_end) : new _M0DTP48bobzhang17codemirror_2dlang6syntax6mllike4Step4Stop(new _M0DTP48bobzhang17codemirror_2dlang6syntax6mllike5State6Quoted(id));
        }
        case 0: {
          const s$2 = _M0MPC16string10StringView12unsafe__view(view, _start_123, _match_end_126);
          _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, at + (s$2.end - s$2.start | 0) | 0, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike9attribute);
          return new _M0DTP48bobzhang17codemirror_2dlang6syntax6mllike4Step4Next(at + (s$2.end - s$2.start | 0) | 0);
        }
        case 1: {
          const s$3 = _M0MPC16string10StringView12unsafe__view(view, _start_123, _match_end_126);
          _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, at + (s$3.end - s$3.start | 0) | 0, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike6type__);
          return new _M0DTP48bobzhang17codemirror_2dlang6syntax6mllike4Step4Next(at + (s$3.end - s$3.start | 0) | 0);
        }
      }
    }
  }
  return _M0DTP48bobzhang17codemirror_2dlang6syntax6mllike4Step4Skip__;
}
function _M0FP48bobzhang17codemirror_2dlang6syntax6mllike14tokenize__line(dialect, line, state, sink) {
  const _bind$2 = _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12resume__line(line, state, sink);
  const _start = _bind$2._0;
  const _state = _bind$2._1;
  if (_state.$tag === 0) {
    let expect = 0;
    let last = 0;
    let _tmp = _start;
    const _bind$3 = line.str;
    const _bind$4 = line.start;
    const _bind$5 = line.end;
    const _bind$6 = _M0MPC16string6String28unsafe__clamp__start__offset(_bind$3, _bind$4, _bind$5, _start);
    let _tmp$2 = new _M0TPC16string10StringView(_bind$3, _bind$6, _bind$5);
    _L: while (true) {
      const at = _tmp;
      const view = _tmp$2;
      const _bind$7 = _M0FP48bobzhang17codemirror_2dlang6syntax6mllike7special(dialect, line, at, view, sink);
      switch (_bind$7.$tag) {
        case 0: {
          break;
        }
        case 1: {
          const _Next = _bind$7;
          const _end = _Next._0;
          expect = 0;
          _tmp = _end;
          const _bind$8 = line.str;
          const _bind$9 = line.start;
          const _bind$10 = line.end;
          const _bind$11 = _M0MPC16string6String28unsafe__clamp__start__offset(_bind$8, _bind$9, _bind$10, _end);
          _tmp$2 = new _M0TPC16string10StringView(_bind$8, _bind$11, _bind$10);
          continue _L;
        }
        case 2: {
          const _Stop = _bind$7;
          const _state$2 = _Stop._0;
          return _state$2;
        }
        default: {
          break _L;
        }
      }
      let _cursor_32 = 0;
      const _input_end_34 = view.end - view.start | 0;
      const _start_33 = _cursor_32;
      let _accept_state_35 = -1;
      let _match_end_36 = -1;
      let _state_37 = 1073;
      let _labelled_block_result;
      _L$2: {
        let _start_33_match_end5;
        let s;
        _L$3: {
          let _start_33_match_end6;
          let s$2;
          _L$4: {
            let _start_33_match_end7;
            let s$3;
            _L$5: {
              let _start_33_match_end8;
              let s$4;
              _L$6: {
                let _start_33_match_end9;
                let s$5;
                _L$7: {
                  let _start_33_match_end11;
                  let c;
                  _L$8: {
                    while (true) {
                      if (_state_37 !== 1924) {
                        if (_state_37 < 1073) {
                          _accept_state_35 = _state_37;
                          _match_end_36 = _cursor_32;
                        }
                        const _tmp$3 = _state_37;
                        let _next_char_40;
                        if (_cursor_32 < _input_end_34) {
                          const _char_39 = view.str.charCodeAt(view.start + _cursor_32 | 0);
                          _cursor_32 = _cursor_32 + 1 | 0;
                          _next_char_40 = _char_39;
                        } else {
                          _next_char_40 = -1;
                        }
                        const _p = _tmp$3 + (_next_char_40 < 80 ? (_next_char_40 < 46 ? (_next_char_40 < 34 ? (_next_char_40 < 11 ? (_next_char_40 < 9 ? (_next_char_40 < 0 ? 0 : 1) : _next_char_40 > 9 ? 1 : 2) : _next_char_40 > 12 ? (_next_char_40 < 32 ? 1 : _next_char_40 > 32 ? 3 : 2) : 2) : _next_char_40 > 34 ? (_next_char_40 < 42 ? (_next_char_40 < 40 ? (_next_char_40 < 39 ? 5 : 6) : _next_char_40 > 40 ? 8 : 7) : _next_char_40 > 42 ? (_next_char_40 < 44 ? 10 : _next_char_40 > 44 ? 10 : 11) : 9) : 4) : _next_char_40 > 46 ? (_next_char_40 < 65 ? (_next_char_40 < 56 ? (_next_char_40 < 49 ? (_next_char_40 < 48 ? 5 : 13) : _next_char_40 > 49 ? 15 : 14) : _next_char_40 > 57 ? (_next_char_40 < 59 ? 5 : _next_char_40 > 59 ? 5 : 11) : 16) : _next_char_40 > 65 ? (_next_char_40 < 71 ? (_next_char_40 < 69 ? (_next_char_40 < 67 ? 18 : 17) : _next_char_40 > 69 ? 20 : 19) : _next_char_40 > 75 ? (_next_char_40 < 78 ? 22 : _next_char_40 > 78 ? 23 : 21) : 21) : 17) : 12) : _next_char_40 > 84 ? (_next_char_40 < 108 ? (_next_char_40 < 94 ? (_next_char_40 < 90 ? (_next_char_40 < 88 ? (_next_char_40 < 86 ? 22 : 21) : _next_char_40 > 88 ? 22 : 24) : _next_char_40 > 90 ? (_next_char_40 < 92 ? 25 : _next_char_40 > 92 ? 25 : 26) : 21) : _next_char_40 > 94 ? (_next_char_40 < 99 ? (_next_char_40 < 97 ? (_next_char_40 < 96 ? 27 : 1) : _next_char_40 > 97 ? 28 : 17) : _next_char_40 > 100 ? (_next_char_40 < 102 ? 19 : _next_char_40 > 102 ? 21 : 20) : 17) : 5) : _next_char_40 > 110 ? (_next_char_40 < 122 ? (_next_char_40 < 117 ? (_next_char_40 < 115 ? (_next_char_40 < 112 ? 29 : 21) : _next_char_40 > 115 ? 21 : 22) : _next_char_40 > 117 ? (_next_char_40 < 120 ? 21 : _next_char_40 > 120 ? 22 : 31) : 30) : _next_char_40 > 122 ? (_next_char_40 < 127 ? (_next_char_40 < 125 ? (_next_char_40 < 124 ? 32 : 5) : _next_char_40 > 125 ? 5 : 33) : _next_char_40 > 55295 ? (_next_char_40 < 56320 ? 34 : _next_char_40 > 57343 ? 1 : 35) : 1) : 21) : 22) : 21) | 0;
                        _state_37 = _M0FP48bobzhang17codemirror_2dlang6syntax6mllike14tokenize__lineN24_2atransition__table__41S2877[_p];
                        continue;
                      } else {
                        break;
                      }
                    }
                    const _bind$12 = _accept_state_35;
                    switch (_bind$12) {
                      case 0: {
                        break _L;
                      }
                      case 37: {
                        const _tmp$3 = _match_end_36;
                        const _bind$13 = _match_end_36 - _start_33 | 0;
                        let _tmp$4;
                        switch (_bind$13) {
                          case 1: {
                            _tmp$4 = view.str.charCodeAt(view.start + _start_33 | 0);
                            break;
                          }
                          case 2: {
                            _tmp$4 = (view.str.charCodeAt(view.start + _start_33 | 0) - 55296 << 10 | (view.str.charCodeAt(view.start + (_start_33 + 1 | 0) | 0) - 56320 | 0)) + 65536 | 0;
                            break;
                          }
                          default: {
                            _tmp$4 = $panic();
                          }
                        }
                        _start_33_match_end11 = _tmp$3;
                        c = _tmp$4;
                        break _L$8;
                      }
                      case 74: {
                        const s$6 = _M0MPC16string10StringView12unsafe__view(view, _start_33, _match_end_36);
                        const rest = _M0MPC16string10StringView12unsafe__view(view, _match_end_36, _input_end_34);
                        _tmp = at + (s$6.end - s$6.start | 0) | 0;
                        _tmp$2 = rest;
                        continue _L;
                      }
                      case 111: {
                        const s$7 = _M0MPC16string10StringView12unsafe__view(view, _start_33, _match_end_36);
                        const rest$2 = _M0MPC16string10StringView12unsafe__view(view, _match_end_36, _input_end_34);
                        const end = at + (s$7.end - s$7.start | 0) | 0;
                        const tag = _M0IPC16string10StringViewPB2Eq5equal(s$7, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike14tokenize__lineN6recordS2882) ? _M0FP48bobzhang17codemirror_2dlang6syntax6mllike11punctuation : _M0FP48bobzhang17codemirror_2dlang6syntax6mllike8operator;
                        _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end, tag);
                        expect = 0;
                        _tmp = end;
                        _tmp$2 = rest$2;
                        continue _L;
                      }
                      case 148: {
                        _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, at + 1 | 0, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike6string);
                        const _bind$14 = _M0FP48bobzhang17codemirror_2dlang6syntax6mllike6quoted(line, at + 1 | 0, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike14tokenize__lineN6recordS2883, 0, sink);
                        const _end$2 = _bind$14._0;
                        const _closed = _bind$14._1;
                        if (_closed) {
                          _tmp = _end$2;
                          const _bind$15 = line.str;
                          const _bind$16 = line.start;
                          const _bind$17 = line.end;
                          const _bind$18 = _M0MPC16string6String28unsafe__clamp__start__offset(_bind$15, _bind$16, _bind$17, _end$2);
                          _tmp$2 = new _M0TPC16string10StringView(_bind$15, _bind$18, _bind$17);
                          continue _L;
                        } else {
                          return _M0DTP48bobzhang17codemirror_2dlang6syntax6mllike5State4Text__;
                        }
                      }
                      case 185: {
                        const _tmp$5 = _match_end_36;
                        const _bind$15 = _match_end_36 - _start_33 | 0;
                        let _tmp$6;
                        switch (_bind$15) {
                          case 1: {
                            _tmp$6 = view.str.charCodeAt(view.start + _start_33 | 0);
                            break;
                          }
                          case 2: {
                            _tmp$6 = (view.str.charCodeAt(view.start + _start_33 | 0) - 55296 << 10 | (view.str.charCodeAt(view.start + (_start_33 + 1 | 0) | 0) - 56320 | 0)) + 65536 | 0;
                            break;
                          }
                          default: {
                            _tmp$6 = $panic();
                          }
                        }
                        _start_33_match_end11 = _tmp$5;
                        c = _tmp$6;
                        break _L$8;
                      }
                      case 222: {
                        _start_33_match_end9 = _match_end_36;
                        s$5 = _M0MPC16string10StringView12unsafe__view(view, _start_33, _match_end_36);
                        break _L$7;
                      }
                      case 259: {
                        _start_33_match_end9 = _match_end_36;
                        s$5 = _M0MPC16string10StringView12unsafe__view(view, _start_33, _match_end_36);
                        break _L$7;
                      }
                      case 296: {
                        _start_33_match_end9 = _match_end_36;
                        s$5 = _M0MPC16string10StringView12unsafe__view(view, _start_33, _match_end_36);
                        break _L$7;
                      }
                      case 333: {
                        _start_33_match_end9 = _match_end_36;
                        s$5 = _M0MPC16string10StringView12unsafe__view(view, _start_33, _match_end_36);
                        break _L$7;
                      }
                      case 370: {
                        _start_33_match_end7 = _match_end_36;
                        s$3 = _M0MPC16string10StringView12unsafe__view(view, _start_33, _match_end_36);
                        break _L$5;
                      }
                      case 407: {
                        _start_33_match_end7 = _match_end_36;
                        s$3 = _M0MPC16string10StringView12unsafe__view(view, _start_33, _match_end_36);
                        break _L$5;
                      }
                      case 444: {
                        _start_33_match_end8 = _match_end_36;
                        s$4 = _M0MPC16string10StringView12unsafe__view(view, _start_33, _match_end_36);
                        break _L$6;
                      }
                      case 481: {
                        _start_33_match_end8 = _match_end_36;
                        s$4 = _M0MPC16string10StringView12unsafe__view(view, _start_33, _match_end_36);
                        break _L$6;
                      }
                      case 518: {
                        _start_33_match_end7 = _match_end_36;
                        s$3 = _M0MPC16string10StringView12unsafe__view(view, _start_33, _match_end_36);
                        break _L$5;
                      }
                      case 555: {
                        _start_33_match_end7 = _match_end_36;
                        s$3 = _M0MPC16string10StringView12unsafe__view(view, _start_33, _match_end_36);
                        break _L$5;
                      }
                      case 592: {
                        _start_33_match_end7 = _match_end_36;
                        s$3 = _M0MPC16string10StringView12unsafe__view(view, _start_33, _match_end_36);
                        break _L$5;
                      }
                      case 629: {
                        _start_33_match_end7 = _match_end_36;
                        s$3 = _M0MPC16string10StringView12unsafe__view(view, _start_33, _match_end_36);
                        break _L$5;
                      }
                      case 666: {
                        _start_33_match_end7 = _match_end_36;
                        s$3 = _M0MPC16string10StringView12unsafe__view(view, _start_33, _match_end_36);
                        break _L$5;
                      }
                      case 703: {
                        _start_33_match_end7 = _match_end_36;
                        s$3 = _M0MPC16string10StringView12unsafe__view(view, _start_33, _match_end_36);
                        break _L$5;
                      }
                      case 740: {
                        _start_33_match_end9 = _match_end_36;
                        s$5 = _M0MPC16string10StringView12unsafe__view(view, _start_33, _match_end_36);
                        break _L$7;
                      }
                      case 777: {
                        _M0MPC16string10StringView12unsafe__view(view, _start_33, _start_33 + 2 | 0);
                        const _bind$16 = line.str;
                        const _bind$17 = line.start;
                        const _bind$18 = line.end;
                        const _bind$19 = _M0MPC16string6String28unsafe__clamp__start__offset(_bind$16, _bind$17, _bind$18, at);
                        let doc;
                        if ((_bind$18 - _bind$19 | 0) >= 3) {
                          const _x = _bind$16.charCodeAt(_bind$19);
                          if (_x === 40) {
                            const _x$2 = _bind$16.charCodeAt(_bind$19 + 1 | 0);
                            if (_x$2 === 42) {
                              const _x$3 = _bind$16.charCodeAt(_bind$19 + 2 | 0);
                              if (_x$3 === 42) {
                                const _x_start = _bind$19 + 3 | 0;
                                let _tmp$7;
                                if ((_bind$18 - _x_start | 0) >= 1) {
                                  const _x$4 = _bind$16.charCodeAt(_x_start);
                                  switch (_x$4) {
                                    case 41: {
                                      _tmp$7 = true;
                                      break;
                                    }
                                    case 42: {
                                      _tmp$7 = true;
                                      break;
                                    }
                                    default: {
                                      _tmp$7 = false;
                                    }
                                  }
                                } else {
                                  _tmp$7 = false;
                                }
                                doc = !_tmp$7;
                              } else {
                                doc = false;
                              }
                            } else {
                              doc = false;
                            }
                          } else {
                            doc = false;
                          }
                        } else {
                          doc = false;
                        }
                        const _bind$20 = _M0FP48bobzhang17codemirror_2dlang6syntax6mllike5block(line, at, doc, 0, sink);
                        const _end$3 = _bind$20._0;
                        const _next = _bind$20._1;
                        if (_next.$tag === 0) {
                          _tmp = _end$3;
                          const _bind$21 = line.str;
                          const _bind$22 = line.start;
                          const _bind$23 = line.end;
                          const _bind$24 = _M0MPC16string6String28unsafe__clamp__start__offset(_bind$21, _bind$22, _bind$23, _end$3);
                          _tmp$2 = new _M0TPC16string10StringView(_bind$21, _bind$24, _bind$23);
                          continue _L;
                        } else {
                          return _next;
                        }
                      }
                      case 814: {
                        const rest$3 = _M0MPC16string10StringView12unsafe__view(view, _match_end_36, _input_end_34);
                        _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, at + 1 | 0, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike11punctuation);
                        _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at + 1 | 0, at + 2 | 0, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike8operator);
                        _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at + 2 | 0, at + 3 | 0, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike11punctuation);
                        _tmp = at + 3 | 0;
                        _tmp$2 = rest$3;
                        continue _L;
                      }
                      case 851: {
                        _start_33_match_end6 = _match_end_36;
                        s$2 = _M0MPC16string10StringView12unsafe__view(view, _start_33, _match_end_36);
                        break _L$4;
                      }
                      case 888: {
                        _start_33_match_end5 = _match_end_36;
                        s = _M0MPC16string10StringView12unsafe__view(view, _start_33, _match_end_36);
                        break _L$3;
                      }
                      case 925: {
                        _start_33_match_end5 = _match_end_36;
                        s = _M0MPC16string10StringView12unsafe__view(view, _start_33, _match_end_36);
                        break _L$3;
                      }
                      case 962: {
                        _start_33_match_end5 = _match_end_36;
                        s = _M0MPC16string10StringView12unsafe__view(view, _start_33, _match_end_36);
                        break _L$3;
                      }
                      case 999: {
                        _start_33_match_end6 = _match_end_36;
                        s$2 = _M0MPC16string10StringView12unsafe__view(view, _start_33, _match_end_36);
                        break _L$4;
                      }
                      case 1036: {
                        _start_33_match_end5 = _match_end_36;
                        s = _M0MPC16string10StringView12unsafe__view(view, _start_33, _match_end_36);
                        break _L$3;
                      }
                      default: {
                        _labelled_block_result = $panic();
                        break _L$2;
                      }
                    }
                  }
                  const rest = _M0MPC16string10StringView12unsafe__view(view, _start_33_match_end11, _input_end_34);
                  const _p = c;
                  const end = at + (_p <= 65535 ? 1 : 2) | 0;
                  _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike11punctuation);
                  expect = 0;
                  _tmp = end;
                  _tmp$2 = rest;
                  continue;
                }
                const rest = _M0MPC16string10StringView12unsafe__view(view, _start_33_match_end9, _input_end_34);
                const end = at + (s$5.end - s$5.start | 0) | 0;
                const tag = _M0IPC16string10StringViewPB2Eq5equal(s$5, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike14tokenize__lineN6recordS2880) ? _M0FP48bobzhang17codemirror_2dlang6syntax6mllike8operator : _M0FP48bobzhang17codemirror_2dlang6syntax6mllike11punctuation;
                _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end, tag);
                if (_M0IP016_24default__implPB2Eq10not__equalGRPC16string10StringViewE(s$5, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike14tokenize__lineN6recordS2881)) {
                  expect = 0;
                }
                _tmp = end;
                _tmp$2 = rest;
                continue;
              }
              const rest = _M0MPC16string10StringView12unsafe__view(view, _start_33_match_end8, _input_end_34);
              let s$5;
              let rest$2;
              _L$7: {
                _L$8: {
                  if (_M0MPC16string10StringView11has__suffix(s$4, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike14tokenize__lineN6recordS2879)) {
                    _L$9: {
                      if (_M0IP016_24default__implPB2Eq10not__equalGRP48bobzhang17codemirror_2dlang6syntax6mllike7DialectE(dialect, 1)) {
                        break _L$9;
                      } else {
                        const _bind$12 = _M0FP48bobzhang17codemirror_2dlang6syntax6mllike8classify(dialect, s$4);
                        if (_bind$12 === 8) {
                          break _L$9;
                        } else {
                          break _L$8;
                        }
                      }
                    }
                    const _bind$12 = (s$4.end - s$4.start | 0) - 1 | 0;
                    const _bind$13 = s$4.str;
                    const _bind$14 = s$4.start;
                    const _bind$15 = s$4.end;
                    const _bind$16 = _M0MPC16string6String26unsafe__clamp__end__offset(_bind$13, _bind$14, _bind$14, _bind$15, _bind$12);
                    const _tmp$3 = new _M0TPC16string10StringView(_bind$13, _bind$14, _bind$16);
                    const _bind$17 = (s$4.end - s$4.start | 0) - 1 | 0;
                    const _bind$18 = view.str;
                    const _bind$19 = view.start;
                    const _bind$20 = view.end;
                    const _bind$21 = _M0MPC16string6String28unsafe__clamp__start__offset(_bind$18, _bind$19, _bind$20, _bind$17);
                    s$5 = _tmp$3;
                    rest$2 = new _M0TPC16string10StringView(_bind$18, _bind$21, _bind$20);
                    break _L$7;
                  } else {
                    break _L$8;
                  }
                }
                s$5 = s$4;
                rest$2 = rest;
                break _L$7;
              }
              const end = at + (s$5.end - s$5.start | 0) | 0;
              let after_dot;
              if (at > 0) {
                const _bind$12 = at - 1 | 0;
                if (_bind$12 < 0 || _bind$12 >= (line.end - line.start | 0)) {
                  $panic();
                }
                after_dot = line.str.charCodeAt(line.start + _bind$12 | 0) === 46;
              } else {
                after_dot = false;
              }
              const word = after_dot ? 8 : _M0FP48bobzhang17codemirror_2dlang6syntax6mllike8classify(dialect, s$5);
              switch (word) {
                case 1: {
                  _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike7keyword);
                  expect = 1;
                  last = 1;
                  _tmp = end;
                  _tmp$2 = rest$2;
                  continue _L;
                }
                case 2: {
                  _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike7keyword);
                  expect = 2;
                  last = 2;
                  _tmp = end;
                  _tmp$2 = rest$2;
                  continue _L;
                }
                case 3: {
                  _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike7keyword);
                  expect = last;
                  _tmp = end;
                  _tmp$2 = rest$2;
                  continue _L;
                }
                case 4: {
                  _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike7keyword);
                  _tmp = end;
                  _tmp$2 = rest$2;
                  continue _L;
                }
                case 0: {
                  _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike7keyword);
                  expect = 0;
                  _tmp = end;
                  _tmp$2 = rest$2;
                  continue _L;
                }
                case 5: {
                  _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike8operator);
                  expect = 0;
                  _tmp = end;
                  _tmp$2 = rest$2;
                  continue _L;
                }
              }
              if (0 >= (s$5.end - s$5.start | 0)) {
                $panic();
              }
              const _bind$12 = s$5.str.charCodeAt(s$5.start);
              const capital = _bind$12 >= 65 && _bind$12 <= 90;
              if (capital) {
                _L$8: {
                  _L$9: {
                    if (_M0MPC16string6String24char__length__ge_2einner(rest$2.str, 2, rest$2.start, rest$2.end)) {
                      const _x = rest$2.str.charCodeAt(rest$2.start);
                      if (_x === 46) {
                        const _c = _M0MPC16string6String16unsafe__char__at(rest$2.str, _M0MPC16string6String29offset__of__nth__char_2einner(rest$2.str, 1, rest$2.start, rest$2.end));
                        _L$10: {
                          _L$11: {
                            if (_c >= 97 && _c <= 122) {
                              break _L$11;
                            } else {
                              if (_c >= 65 && _c <= 90) {
                                break _L$11;
                              } else {
                                if (_c === 95) {
                                  break _L$11;
                                }
                              }
                            }
                            break _L$10;
                          }
                          _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end + 1 | 0, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike4meta);
                          _tmp = end + 1 | 0;
                          const _bind$13 = rest$2.str;
                          const _bind$14 = rest$2.start;
                          const _bind$15 = rest$2.end;
                          const _bind$16 = _M0MPC16string6String28unsafe__clamp__start__offset(_bind$13, _bind$14, _bind$15, 1);
                          _tmp$2 = new _M0TPC16string10StringView(_bind$13, _bind$16, _bind$15);
                          continue;
                        }
                      } else {
                        break _L$9;
                      }
                    } else {
                      break _L$9;
                    }
                    break _L$8;
                  }
                }
              }
              if (_M0IP48bobzhang17codemirror_2dlang6syntax6mllike6ExpectPB2Eq5equal(expect, 1)) {
                _L$8: {
                  if ((rest$2.end - rest$2.start | 0) >= 1) {
                    const _x = rest$2.str.charCodeAt(rest$2.start);
                    if (_x === 46) {
                      _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike8variable);
                      _tmp = end;
                      _tmp$2 = rest$2;
                      continue;
                    } else {
                      break _L$8;
                    }
                  } else {
                    break _L$8;
                  }
                }
              }
              const _bind$13 = expect;
              let tag;
              switch (_bind$13) {
                case 1: {
                  tag = _M0FP48bobzhang17codemirror_2dlang6syntax6mllike15has__parameters(rest$2) ? _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3add(_M0FP48bobzhang17codemirror_2dlang6syntax6mllike8function, 0) : _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3add(_M0FP48bobzhang17codemirror_2dlang6syntax6mllike8variable, 0);
                  break;
                }
                case 2: {
                  tag = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3add(_M0FP48bobzhang17codemirror_2dlang6syntax6mllike6type__, 0);
                  break;
                }
                default: {
                  switch (word) {
                    case 6: {
                      tag = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3add(_M0FP48bobzhang17codemirror_2dlang6syntax6mllike6type__, 1);
                      break;
                    }
                    case 7: {
                      tag = _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3add(_M0FP48bobzhang17codemirror_2dlang6syntax6mllike8function, 1);
                      break;
                    }
                    default: {
                      tag = capital ? _M0FP48bobzhang17codemirror_2dlang6syntax6mllike6type__ : _M0FP48bobzhang17codemirror_2dlang6syntax6mllike8variable;
                    }
                  }
                }
              }
              expect = 0;
              _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end, tag);
              _tmp = end;
              _tmp$2 = rest$2;
              continue;
            }
            const rest = _M0MPC16string10StringView12unsafe__view(view, _start_33_match_end7, _input_end_34);
            if (_M0MPC16string10StringView11has__suffix(s$3, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike14tokenize__lineN6recordS2878)) {
              _L$6: {
                if ((rest.end - rest.start | 0) >= 1) {
                  const _x = rest.str.charCodeAt(rest.start);
                  if (_x === 46) {
                    const size = (s$3.end - s$3.start | 0) - 1 | 0;
                    _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, at + size | 0, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike6number);
                    _tmp = at + size | 0;
                    const _bind$12 = view.str;
                    const _bind$13 = view.start;
                    const _bind$14 = view.end;
                    const _bind$15 = _M0MPC16string6String28unsafe__clamp__start__offset(_bind$12, _bind$13, _bind$14, size);
                    _tmp$2 = new _M0TPC16string10StringView(_bind$12, _bind$15, _bind$14);
                    continue;
                  } else {
                    break _L$6;
                  }
                } else {
                  break _L$6;
                }
              }
            }
            const end = at + (s$3.end - s$3.start | 0) | 0;
            _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike6number);
            _tmp = end;
            _tmp$2 = rest;
            continue;
          }
          const rest = _M0MPC16string10StringView12unsafe__view(view, _start_33_match_end6, _input_end_34);
          const end = at + (s$2.end - s$2.start | 0) | 0;
          _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike6type__);
          _tmp = end;
          _tmp$2 = rest;
          continue;
        }
        const rest = _M0MPC16string10StringView12unsafe__view(view, _start_33_match_end5, _input_end_34);
        const end = at + (s.end - s.start | 0) | 0;
        _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, at + 1 | 0, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike6string);
        if (1 >= (s.end - s.start | 0)) {
          $panic();
        }
        if (s.str.charCodeAt(s.start + 1 | 0) === 92) {
          _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at + 1 | 0, (at + (s.end - s.start | 0) | 0) - 1 | 0, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike6escape);
        } else {
          _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at + 1 | 0, (at + (s.end - s.start | 0) | 0) - 1 | 0, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike6string);
        }
        _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, (at + (s.end - s.start | 0) | 0) - 1 | 0, end, _M0FP48bobzhang17codemirror_2dlang6syntax6mllike6string);
        _tmp = end;
        _tmp$2 = rest;
        continue;
      }
      continue;
    }
    return _M0DTP48bobzhang17codemirror_2dlang6syntax6mllike5State4Code__;
  } else {
    return _state;
  }
}
function _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12mode_2einner(dialect) {
  let name;
  switch (dialect) {
    case 0: {
      name = "ocaml";
      break;
    }
    case 1: {
      name = "fsharp";
      break;
    }
    default: {
      name = "sml";
    }
  }
  return _M0MP38bobzhang17codemirror_2dlang6syntax4Mode11new_2einnerGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateE(name, _M0DTP48bobzhang17codemirror_2dlang6syntax6mllike5State4Code__, 0, (line, state, sink) => _M0FP48bobzhang17codemirror_2dlang6syntax6mllike14tokenize__line(dialect, line, state, sink));
}
function _M0FP48bobzhang17codemirror_2dlang6syntax6mllike4mode(dialect$46$opt) {
  let dialect;
  if (dialect$46$opt === undefined) {
    dialect = 0;
  } else {
    const _Some = dialect$46$opt;
    dialect = _Some;
  }
  return _M0FP48bobzhang17codemirror_2dlang6syntax6mllike12mode_2einner(dialect);
}
function _M0IP48bobzhang17codemirror_2dlang6syntax7moonbit6ExpectPB2Eq5equal(_x_564, _x_565) {
  switch (_x_564.$tag) {
    case 0: {
      if (_x_565.$tag === 0) {
        return true;
      } else {
        return false;
      }
    }
    case 1: {
      if (_x_565.$tag === 1) {
        return true;
      } else {
        return false;
      }
    }
    case 2: {
      const _Generics = _x_564;
      const _$42$x0_566 = _Generics._0;
      if (_x_565.$tag === 2) {
        const _Generics$2 = _x_565;
        const _$42$y0_567 = _Generics$2._0;
        return _$42$x0_566 === _$42$y0_567;
      } else {
        return false;
      }
    }
    case 3: {
      if (_x_565.$tag === 3) {
        return true;
      } else {
        return false;
      }
    }
    case 4: {
      if (_x_565.$tag === 4) {
        return true;
      } else {
        return false;
      }
    }
    default: {
      if (_x_565.$tag === 5) {
        return true;
      } else {
        return false;
      }
    }
  }
}
function _M0IP48bobzhang17codemirror_2dlang6syntax7moonbit6InjectPB2Eq5equal(_x_548, _x_549) {
  switch (_x_548.$tag) {
    case 0: {
      if (_x_549.$tag === 0) {
        return true;
      } else {
        return false;
      }
    }
    case 1: {
      const _Pending = _x_548;
      const _$42$x0_550 = _Pending._0;
      if (_x_549.$tag === 1) {
        const _Pending$2 = _x_549;
        const _$42$y0_551 = _Pending$2._0;
        return _$42$x0_550 === _$42$y0_551;
      } else {
        return false;
      }
    }
    default: {
      const _Active = _x_548;
      const _$42$x0_552 = _Active._0;
      const _$42$x1_553 = _Active._1;
      if (_x_549.$tag === 2) {
        const _Active$2 = _x_549;
        const _$42$y0_554 = _Active$2._0;
        const _$42$y1_555 = _Active$2._1;
        return _$42$x0_552 === _$42$y0_554 && _$42$x1_553 === _$42$y1_555;
      } else {
        return false;
      }
    }
  }
}
function _M0IP48bobzhang17codemirror_2dlang6syntax7moonbit6InjectPB4Hash13hash__combine(_x_538, _x_539) {
  switch (_x_538.$tag) {
    case 0: {
      _M0MPB6Hasher12combine__int(_x_539, 0);
      return;
    }
    case 1: {
      const _Pending = _x_538;
      const _$42$arg_540 = _Pending._0;
      _M0MPB6Hasher12combine__int(_x_539, 1);
      _M0IPC13int3IntPB4Hash13hash__combine(_$42$arg_540, _x_539);
      return;
    }
    default: {
      const _Active = _x_538;
      const _$42$arg_541 = _Active._0;
      const _$42$arg_542 = _Active._1;
      _M0MPB6Hasher12combine__int(_x_539, 2);
      _M0IPC13int3IntPB4Hash13hash__combine(_$42$arg_541, _x_539);
      _M0IP38bobzhang17codemirror_2dlang6syntax14TokenizerStatePB4Hash13hash__combine(_$42$arg_542, _x_539);
      return;
    }
  }
}
function _M0IP48bobzhang17codemirror_2dlang6syntax7moonbit5StatePB2Eq5equal(_x_526, _x_527) {
  return _M0IP48bobzhang17codemirror_2dlang6syntax7moonbit6InjectPB2Eq5equal(_x_526.inject, _x_527.inject);
}
function _M0IP48bobzhang17codemirror_2dlang6syntax7moonbit5StatePB4Hash13hash__combine(_x_522, _x_523) {
  _M0IP48bobzhang17codemirror_2dlang6syntax7moonbit6InjectPB4Hash13hash__combine(_x_522.inject, _x_523);
}
function _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17ends__with__match(facts) {
  const _bind$2 = _M0MP38bobzhang17codemirror_2dlang6syntax9LineFacts6pieces(facts);
  if (_bind$2.len >= 1) {
    const _bind$3 = _bind$2.len - 1 | 0;
    const _last = _bind$2.buf[_bind$3];
    const _bind$4 = _last.kind;
    if (_bind$4 === undefined) {
      return false;
    } else {
      const _Some = _bind$4;
      const _x = _Some;
      if (_x === 0) {
        return _M0IPC16string10StringViewPB2Eq5equal(_M0MP38bobzhang17codemirror_2dlang6syntax9LineFacts11piece__text(facts, _last), _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17ends__with__matchN6recordS3076);
      } else {
        return false;
      }
    }
  } else {
    return false;
  }
}
function _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit16ends__unfinished(facts) {
  const pieces = _M0MP38bobzhang17codemirror_2dlang6syntax9LineFacts6pieces(facts);
  const _bind$2 = _M0MPC15array5Array4lastGRP38bobzhang17codemirror_2dlang6syntax5PieceE(pieces);
  if (_bind$2 === undefined) {
    return false;
  } else {
    const _Some = _bind$2;
    const _last = _Some;
    const _bind$3 = _last.kind;
    if (_bind$3 === undefined) {
    } else {
      const _Some$2 = _bind$3;
      const _x = _Some$2;
      if (_x === 8) {
        const _bind$4 = _M0MP38bobzhang17codemirror_2dlang6syntax9LineFacts11piece__text(facts, _last);
        let _tmp;
        if ((_bind$4.end - _bind$4.start | 0) === 1) {
          const _x$2 = _bind$4.str.charCodeAt(_bind$4.start);
          switch (_x$2) {
            case 63: {
              _tmp = true;
              break;
            }
            case 33: {
              _tmp = true;
              break;
            }
            case 126: {
              _tmp = true;
              break;
            }
            default: {
              _tmp = false;
            }
          }
        } else {
          _tmp = false;
        }
        return !_tmp;
      }
    }
    return _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17ends__with__match(facts);
  }
}
function _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit14is__assignment(op) {
  if ((op.end - op.start | 0) === 1) {
    const _x = op.str.charCodeAt(op.start);
    if (_x === 61) {
      return true;
    } else {
      if (_M0MPC16string6String24char__length__ge_2einner(op.str, 2, op.start, op.end)) {
        const _x$2 = op.str.charCodeAt(op.end - 1 | 0);
        if (_x$2 === 61) {
          return true;
        } else {
          return false;
        }
      } else {
        return false;
      }
    }
  } else {
    if ((op.end - op.start | 0) === 2) {
      const _x = op.str.charCodeAt(op.start);
      switch (_x) {
        case 61: {
          const _x$2 = op.str.charCodeAt(op.start + 1 | 0);
          switch (_x$2) {
            case 62: {
              return true;
            }
            case 61: {
              return false;
            }
            default: {
              if (_M0MPC16string6String24char__length__ge_2einner(op.str, 2, op.start, op.end)) {
                const _x$3 = op.str.charCodeAt(op.end - 1 | 0);
                if (_x$3 === 61) {
                  return true;
                } else {
                  return false;
                }
              } else {
                return false;
              }
            }
          }
        }
        case 33: {
          const _x$3 = op.str.charCodeAt(op.start + 1 | 0);
          if (_x$3 === 61) {
            return false;
          } else {
            if (_M0MPC16string6String24char__length__ge_2einner(op.str, 2, op.start, op.end)) {
              const _x$4 = op.str.charCodeAt(op.end - 1 | 0);
              if (_x$4 === 61) {
                return true;
              } else {
                return false;
              }
            } else {
              return false;
            }
          }
        }
        case 60: {
          const _x$4 = op.str.charCodeAt(op.start + 1 | 0);
          if (_x$4 === 61) {
            return false;
          } else {
            if (_M0MPC16string6String24char__length__ge_2einner(op.str, 2, op.start, op.end)) {
              const _x$5 = op.str.charCodeAt(op.end - 1 | 0);
              if (_x$5 === 61) {
                return true;
              } else {
                return false;
              }
            } else {
              return false;
            }
          }
        }
        case 62: {
          const _x$5 = op.str.charCodeAt(op.start + 1 | 0);
          if (_x$5 === 61) {
            return false;
          } else {
            if (_M0MPC16string6String24char__length__ge_2einner(op.str, 2, op.start, op.end)) {
              const _x$6 = op.str.charCodeAt(op.end - 1 | 0);
              if (_x$6 === 61) {
                return true;
              } else {
                return false;
              }
            } else {
              return false;
            }
          }
        }
        default: {
          if (_M0MPC16string6String24char__length__ge_2einner(op.str, 2, op.start, op.end)) {
            const _x$6 = op.str.charCodeAt(op.end - 1 | 0);
            if (_x$6 === 61) {
              return true;
            } else {
              return false;
            }
          } else {
            return false;
          }
        }
      }
    } else {
      if ((op.end - op.start | 0) === 3) {
        const _x = op.str.charCodeAt(op.start);
        if (_x === 46) {
          const _x$2 = op.str.charCodeAt(op.start + 1 | 0);
          if (_x$2 === 46) {
            const _x$3 = op.str.charCodeAt(op.start + 2 | 0);
            if (_x$3 === 61) {
              return false;
            } else {
              if (_M0MPC16string6String24char__length__ge_2einner(op.str, 2, op.start, op.end)) {
                const _x$4 = op.str.charCodeAt(op.end - 1 | 0);
                if (_x$4 === 61) {
                  return true;
                } else {
                  return false;
                }
              } else {
                return false;
              }
            }
          } else {
            if (_M0MPC16string6String24char__length__ge_2einner(op.str, 2, op.start, op.end)) {
              const _x$3 = op.str.charCodeAt(op.end - 1 | 0);
              if (_x$3 === 61) {
                return true;
              } else {
                return false;
              }
            } else {
              return false;
            }
          }
        } else {
          if (_M0MPC16string6String24char__length__ge_2einner(op.str, 2, op.start, op.end)) {
            const _x$2 = op.str.charCodeAt(op.end - 1 | 0);
            if (_x$2 === 61) {
              return true;
            } else {
              return false;
            }
          } else {
            return false;
          }
        }
      } else {
        if (_M0MPC16string6String24char__length__ge_2einner(op.str, 2, op.start, op.end)) {
          const _x = op.str.charCodeAt(op.end - 1 | 0);
          if (_x === 61) {
            return true;
          } else {
            return false;
          }
        } else {
          return false;
        }
      }
    }
  }
}
function _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22ends__with__assignment(facts) {
  const _bind$2 = _M0MP38bobzhang17codemirror_2dlang6syntax9LineFacts6pieces(facts);
  if (_bind$2.len >= 1) {
    const _bind$3 = _bind$2.len - 1 | 0;
    const _last = _bind$2.buf[_bind$3];
    const _bind$4 = _last.kind;
    if (_bind$4 === undefined) {
      return false;
    } else {
      const _Some = _bind$4;
      const _x = _Some;
      if (_x === 8) {
        return _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit14is__assignment(_M0MP38bobzhang17codemirror_2dlang6syntax9LineFacts11piece__text(facts, _last));
      } else {
        return false;
      }
    }
  } else {
    return false;
  }
}
function _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit21ends__with__condition(facts) {
  if (_M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17ends__with__match(facts)) {
    return true;
  } else {
    const _bind$2 = _M0MP38bobzhang17codemirror_2dlang6syntax9LineFacts6pieces(facts);
    let _tmp;
    if (_bind$2.len >= 1) {
      const _bind$3 = _bind$2.len - 1 | 0;
      const _last = _bind$2.buf[_bind$3];
      const _bind$4 = _last.kind;
      if (_bind$4 === undefined) {
        _tmp = false;
      } else {
        const _Some = _bind$4;
        const _x = _Some;
        if (_x === 8) {
          const _bind$5 = _M0MP38bobzhang17codemirror_2dlang6syntax9LineFacts11piece__text(facts, _last);
          if ((_bind$5.end - _bind$5.start | 0) === 2) {
            const _x$2 = _bind$5.str.charCodeAt(_bind$5.start);
            switch (_x$2) {
              case 38: {
                const _x$3 = _bind$5.str.charCodeAt(_bind$5.start + 1 | 0);
                if (_x$3 === 38) {
                  _tmp = true;
                } else {
                  _tmp = false;
                }
                break;
              }
              case 124: {
                const _x$4 = _bind$5.str.charCodeAt(_bind$5.start + 1 | 0);
                if (_x$4 === 124) {
                  _tmp = true;
                } else {
                  _tmp = false;
                }
                break;
              }
              case 61: {
                const _x$5 = _bind$5.str.charCodeAt(_bind$5.start + 1 | 0);
                if (_x$5 === 61) {
                  _tmp = true;
                } else {
                  _tmp = false;
                }
                break;
              }
              case 33: {
                const _x$6 = _bind$5.str.charCodeAt(_bind$5.start + 1 | 0);
                if (_x$6 === 61) {
                  _tmp = true;
                } else {
                  _tmp = false;
                }
                break;
              }
              case 60: {
                const _x$7 = _bind$5.str.charCodeAt(_bind$5.start + 1 | 0);
                if (_x$7 === 61) {
                  _tmp = true;
                } else {
                  _tmp = false;
                }
                break;
              }
              case 62: {
                const _x$8 = _bind$5.str.charCodeAt(_bind$5.start + 1 | 0);
                if (_x$8 === 61) {
                  _tmp = true;
                } else {
                  _tmp = false;
                }
                break;
              }
              default: {
                _tmp = false;
              }
            }
          } else {
            if ((_bind$5.end - _bind$5.start | 0) === 1) {
              const _x$2 = _bind$5.str.charCodeAt(_bind$5.start);
              switch (_x$2) {
                case 60: {
                  _tmp = true;
                  break;
                }
                case 62: {
                  _tmp = true;
                  break;
                }
                default: {
                  _tmp = false;
                }
              }
            } else {
              _tmp = false;
            }
          }
        } else {
          _tmp = false;
        }
      }
    } else {
      _tmp = false;
    }
    return _tmp;
  }
}
function _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit4hang(facts, unit) {
  const pieces = _M0MP38bobzhang17codemirror_2dlang6syntax9LineFacts6pieces(facts);
  if (pieces.len >= 2) {
    const _first = pieces.buf[0];
    const _second = pieces.buf[1];
    _L: {
      _L$2: {
        const _bind$2 = _first.kind;
        if (_bind$2 === undefined) {
          break _L$2;
        } else {
          const _Some = _bind$2;
          const _x = _Some;
          if (_x === 0) {
            if (_M0IPC16string10StringViewPB2Eq5equal(_M0MP38bobzhang17codemirror_2dlang6syntax9LineFacts11piece__text(facts, _first), _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit4hangN6recordS3137)) {
              return _M0MP38bobzhang17codemirror_2dlang6syntax9LineFacts6column(facts, _second.start) - facts.indent | 0;
            }
          } else {
            break _L$2;
          }
        }
        break _L;
      }
    }
  }
  let depth = 0;
  const _bind$2 = pieces.len;
  const _bind$3 = pieces.buf;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const piece = _bind$3[_];
      const text = _M0MP38bobzhang17codemirror_2dlang6syntax9LineFacts11piece__text(facts, piece);
      const _bind$4 = piece.kind;
      if (_bind$4 === undefined) {
      } else {
        const _Some = _bind$4;
        const _x = _Some;
        switch (_x) {
          case 9: {
            _L: {
              _L$2: {
                _L$3: {
                  _L$4: {
                    if ((text.end - text.start | 0) === 1) {
                      const _x$2 = text.str.charCodeAt(text.start);
                      switch (_x$2) {
                        case 40: {
                          break _L$4;
                        }
                        case 91: {
                          break _L$4;
                        }
                        case 123: {
                          break _L$4;
                        }
                        case 41: {
                          break _L$2;
                        }
                        case 93: {
                          break _L$2;
                        }
                        case 125: {
                          break _L$2;
                        }
                      }
                    }
                    break _L$3;
                  }
                  depth = depth + 1 | 0;
                }
                break _L;
              }
              depth = depth - 1 | 0;
            }
            break;
          }
          case 0: {
            if (depth <= 0 && _M0MP38bobzhang17codemirror_2dlang6syntax7WordSet8contains(_M0FP48bobzhang17codemirror_2dlang6syntax7moonbit10constructs, text)) {
              return unit;
            }
            break;
          }
          case 8: {
            if (depth <= 0 && _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit14is__assignment(text)) {
              return unit;
            }
            break;
          }
        }
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return 0;
}
function _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17is__block__string(facts, piece) {
  const _bind$2 = piece.kind;
  if (_bind$2 === undefined) {
    return false;
  } else {
    const _Some = _bind$2;
    const _x = _Some;
    if (_x === 5) {
      const _bind$3 = _M0MP38bobzhang17codemirror_2dlang6syntax9LineFacts11piece__text(facts, piece);
      if ((_bind$3.end - _bind$3.start | 0) >= 2) {
        const _x$2 = _bind$3.str.charCodeAt(_bind$3.start);
        switch (_x$2) {
          case 35: {
            const _x$3 = _bind$3.str.charCodeAt(_bind$3.start + 1 | 0);
            if (_x$3 === 124) {
              return true;
            } else {
              return false;
            }
          }
          case 36: {
            const _x$4 = _bind$3.str.charCodeAt(_bind$3.start + 1 | 0);
            if (_x$4 === 124) {
              return true;
            } else {
              return false;
            }
          }
          default: {
            return false;
          }
        }
      } else {
        return false;
      }
    } else {
      return false;
    }
  }
}
function _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit21starts__block__string(facts) {
  const _bind$2 = _M0MP38bobzhang17codemirror_2dlang6syntax9LineFacts6pieces(facts);
  if (_bind$2.len >= 1) {
    const _first = _bind$2.buf[0];
    return _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17is__block__string(facts, _first);
  } else {
    return false;
  }
}
function _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit20starts__continuation(facts) {
  const pieces = _M0MP38bobzhang17codemirror_2dlang6syntax9LineFacts6pieces(facts);
  if (pieces.len >= 1) {
    const _first = pieces.buf[0];
    const _x_buf = pieces.buf;
    const _x_end = pieces.len;
    const _bind$2 = _M0MP38bobzhang17codemirror_2dlang6syntax9LineFacts11piece__text(facts, _first);
    if ((_bind$2.end - _bind$2.start | 0) === 2) {
      const _x = _bind$2.str.charCodeAt(_bind$2.start);
      switch (_x) {
        case 124: {
          const _x$2 = _bind$2.str.charCodeAt(_bind$2.start + 1 | 0);
          if (_x$2 === 62) {
            return true;
          } else {
            return false;
          }
        }
        case 46: {
          const _x$3 = _bind$2.str.charCodeAt(_bind$2.start + 1 | 0);
          if (_x$3 === 46) {
            if ((_x_end - 1 | 0) >= 2) {
              const _name = _x_buf[1];
              const _paren = _x_buf[2];
              return _name.start === _first.end && (_paren.start === _name.end && _M0IPC16string10StringViewPB2Eq5equal(_M0MP38bobzhang17codemirror_2dlang6syntax9LineFacts11piece__text(facts, _paren), _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit20starts__continuationN6recordS3172));
            } else {
              return false;
            }
          } else {
            return false;
          }
        }
        case 105: {
          const _x$4 = _bind$2.str.charCodeAt(_bind$2.start + 1 | 0);
          if (_x$4 === 115) {
            const _bind$3 = _first.kind;
            if (_bind$3 === undefined) {
              return false;
            } else {
              const _Some = _bind$3;
              const _x$5 = _Some;
              if (_x$5 === 0) {
                return true;
              } else {
                return false;
              }
            }
          } else {
            return false;
          }
        }
        default: {
          return false;
        }
      }
    } else {
      if ((_bind$2.end - _bind$2.start | 0) === 1) {
        const _x = _bind$2.str.charCodeAt(_bind$2.start);
        if (_x === 46) {
          return true;
        } else {
          return false;
        }
      } else {
        return false;
      }
    }
  } else {
    return false;
  }
}
function _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit5rules() {
  return _M0MP38bobzhang17codemirror_2dlang6syntax11IndentRules3newGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateE(undefined, undefined, undefined, undefined, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit5rulesN6constrS3189, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit5rulesN6constrS3190, undefined, -1, undefined, undefined, undefined, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit5rulesN6constrS3191, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit5rulesN6constrS3192, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit5rulesN6constrS3193, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit5rulesN6constrS3194, undefined, undefined, undefined, _M0MP38bobzhang17codemirror_2dlang6syntax8Electric3new(undefined, new _M0TPB5ArrayGsE(["}", "]", ")", "|>", ".", "#|", "$|"], 7), undefined));
}
function _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit43is__moonbit__expression__continuation__code(code) {
  switch (code) {
    case 61: {
      return true;
    }
    case 43: {
      return true;
    }
    case 45: {
      return true;
    }
    case 42: {
      return true;
    }
    case 47: {
      return true;
    }
    case 37: {
      return true;
    }
    case 60: {
      return true;
    }
    case 62: {
      return true;
    }
    case 38: {
      return true;
    }
    case 124: {
      return true;
    }
    case 94: {
      return true;
    }
    case 58: {
      return true;
    }
    case 44: {
      return true;
    }
    case 46: {
      return true;
    }
    case 33: {
      return true;
    }
    default: {
      return false;
    }
  }
}
function _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit27is__moonbit__outline__space(code) {
  return code === 32 ? true : code === 9 ? true : code === 11 ? true : code === 12 ? true : code === 13 ? true : code === 160 ? true : code === 5760 ? true : code >= 8192 && code <= 8202 ? true : code === 8239 ? true : code === 8287 ? true : code === 12288 ? true : code === 65279;
}
function _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit39is__moonbit__outline__identifier__start(code) {
  return code >= 97 && code <= 122 || (code >= 65 && code <= 90 || (code === 95 || code >= 128 && !_M0FP48bobzhang17codemirror_2dlang6syntax7moonbit27is__moonbit__outline__space(code)));
}
function _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit42is__moonbit__outline__identifier__continue(code) {
  return _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit39is__moonbit__outline__identifier__start(code) || code >= 48 && code <= 57;
}
function _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit40is__moonbit__leading__continuation__line(line) {
  let index = 0;
  while (true) {
    if (index < (line.end - line.start | 0)) {
      const _bind$2 = index;
      if (_bind$2 < 0 || _bind$2 >= (line.end - line.start | 0)) {
        $panic();
      }
      const code = line.str.charCodeAt(line.start + _bind$2 | 0);
      if (_M0FP48bobzhang17codemirror_2dlang6syntax7moonbit27is__moonbit__outline__space(code)) {
        index = index + 1 | 0;
        continue;
      }
      let next;
      if ((index + 1 | 0) < (line.end - line.start | 0)) {
        const _bind$3 = index + 1 | 0;
        if (_bind$3 < 0 || _bind$3 >= (line.end - line.start | 0)) {
          $panic();
        }
        next = line.str.charCodeAt(line.start + _bind$3 | 0);
      } else {
        next = 0;
      }
      if (_M0FP48bobzhang17codemirror_2dlang6syntax7moonbit39is__moonbit__outline__identifier__start(code)) {
        let end = index + 1 | 0;
        while (true) {
          let _tmp;
          if (end < (line.end - line.start | 0)) {
            const _bind$3 = end;
            if (_bind$3 < 0 || _bind$3 >= (line.end - line.start | 0)) {
              $panic();
            }
            _tmp = _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit42is__moonbit__outline__identifier__continue(line.str.charCodeAt(line.start + _bind$3 | 0));
          } else {
            _tmp = false;
          }
          if (_tmp) {
            end = end + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        const _bind$3 = index;
        const _bind$4 = end;
        const _bind$5 = line.str;
        const _bind$6 = line.start;
        const _bind$7 = line.end;
        const _bind$8 = _M0MPC16string6String28unsafe__clamp__start__offset(_bind$5, _bind$6, _bind$7, _bind$3);
        const _bind$9 = _M0MPC16string6String26unsafe__clamp__end__offset(_bind$5, _bind$6, _bind$8, _bind$7, _bind$4);
        const word = new _M0TPC16string10StringView(_bind$5, _bind$8, _bind$9);
        return _M0IPC16string10StringViewPB2Eq5equal(word, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit40is__moonbit__leading__continuation__lineN6recordS3199) || (_M0IPC16string10StringViewPB2Eq5equal(word, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit40is__moonbit__leading__continuation__lineN6recordS3200) || (_M0IPC16string10StringViewPB2Eq5equal(word, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit40is__moonbit__leading__continuation__lineN6recordS3201) || (_M0IPC16string10StringViewPB2Eq5equal(word, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit40is__moonbit__leading__continuation__lineN6recordS3202) || (_M0IPC16string10StringViewPB2Eq5equal(word, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit40is__moonbit__leading__continuation__lineN6recordS3203) || (_M0IPC16string10StringViewPB2Eq5equal(word, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit40is__moonbit__leading__continuation__lineN6recordS3204) || (_M0IPC16string10StringViewPB2Eq5equal(word, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit40is__moonbit__leading__continuation__lineN6recordS3205) || _M0IPC16string10StringViewPB2Eq5equal(word, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit40is__moonbit__leading__continuation__lineN6recordS3206)))))));
      }
      let _tmp;
      switch (code) {
        case 47: {
          _tmp = next !== 47;
          break;
        }
        case 42: {
          _tmp = true;
          break;
        }
        case 40: {
          _tmp = true;
          break;
        }
        case 91: {
          _tmp = true;
          break;
        }
        case 123: {
          _tmp = true;
          break;
        }
        case 61: {
          _tmp = true;
          break;
        }
        case 43: {
          _tmp = true;
          break;
        }
        case 45: {
          _tmp = true;
          break;
        }
        case 37: {
          _tmp = true;
          break;
        }
        case 60: {
          _tmp = true;
          break;
        }
        case 62: {
          _tmp = true;
          break;
        }
        case 38: {
          _tmp = true;
          break;
        }
        case 124: {
          _tmp = true;
          break;
        }
        case 94: {
          _tmp = true;
          break;
        }
        case 58: {
          _tmp = true;
          break;
        }
        case 44: {
          _tmp = true;
          break;
        }
        case 46: {
          _tmp = true;
          break;
        }
        default: {
          _tmp = false;
        }
      }
      return _tmp;
    } else {
      break;
    }
  }
  return false;
}
function _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit29moonbit__outline__trim__start(text) {
  const _bind$2 = text.str;
  const _bind$3 = text.start;
  const _bind$4 = text.end;
  let _tmp = _bind$3;
  let _tmp$2 = 0;
  while (true) {
    const _string_index = _tmp;
    const i = _tmp$2;
    if (_string_index < _bind$4) {
      let _decoded_next_string_index;
      let _decoded_char;
      _L: {
        const _bind$5 = _bind$2.charCodeAt(_string_index);
        if (_bind$5 >= 55296 && _bind$5 <= 56319 && (_string_index + 1 | 0) < _bind$4) {
          const _bind$6 = _bind$2.charCodeAt(_string_index + 1 | 0);
          if (_bind$6 >= 56320 && _bind$6 <= 57343) {
            const _tmp$3 = _string_index + 2 | 0;
            const _p = (((Math.imul(_bind$5 - 55296 | 0, 1024) | 0) + _bind$6 | 0) - 56320 | 0) + 65536 | 0;
            _decoded_next_string_index = _tmp$3;
            _decoded_char = _p;
            break _L;
          } else {
            const _tmp$3 = _string_index + 1 | 0;
            const _p = _bind$5;
            _decoded_next_string_index = _tmp$3;
            _decoded_char = _p;
            break _L;
          }
        } else {
          const _tmp$3 = _string_index + 1 | 0;
          const _p = _bind$5;
          _decoded_next_string_index = _tmp$3;
          _decoded_char = _p;
          break _L;
        }
      }
      const _next_char_index = i + 1 | 0;
      if (!_M0FP48bobzhang17codemirror_2dlang6syntax7moonbit27is__moonbit__outline__space(_decoded_char)) {
        const _bind$5 = text.str;
        const _bind$6 = text.start;
        const _bind$7 = text.end;
        const _bind$8 = _M0MPC16string6String28unsafe__clamp__start__offset(_bind$5, _bind$6, _bind$7, i);
        return new _M0TPC16string10StringView(_bind$5, _bind$8, _bind$7);
      }
      _tmp = _decoded_next_string_index;
      _tmp$2 = _next_char_index;
      continue;
    } else {
      break;
    }
  }
  const _bind$5 = text.end - text.start | 0;
  const _bind$6 = text.str;
  const _bind$7 = text.start;
  const _bind$8 = text.end;
  const _bind$9 = _M0MPC16string6String28unsafe__clamp__start__offset(_bind$6, _bind$7, _bind$8, _bind$5);
  return new _M0TPC16string10StringView(_bind$6, _bind$9, _bind$8);
}
function _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit33is__moonbit__plain__comment__line(line) {
  const text = _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit29moonbit__outline__trim__start(line);
  return _M0MPC16string10StringView11has__prefix(text, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit33is__moonbit__plain__comment__lineN6recordS3247) && !_M0MPC16string10StringView11has__prefix(text, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit33is__moonbit__plain__comment__lineN6recordS3248);
}
function _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit45moonbit__line__ends__with__continuation__word(line, last_code, last_code_index) {
  if (!_M0FP48bobzhang17codemirror_2dlang6syntax7moonbit39is__moonbit__outline__identifier__start(last_code)) {
    return false;
  }
  let end = last_code_index + 1 | 0;
  while (true) {
    let _tmp;
    if (end < (line.end - line.start | 0)) {
      const _bind$2 = end;
      if (_bind$2 < 0 || _bind$2 >= (line.end - line.start | 0)) {
        $panic();
      }
      _tmp = _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit42is__moonbit__outline__identifier__continue(line.str.charCodeAt(line.start + _bind$2 | 0));
    } else {
      _tmp = false;
    }
    if (_tmp) {
      end = end + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const _bind$2 = end;
  const _bind$3 = line.str;
  const _bind$4 = line.start;
  const _bind$5 = line.end;
  const _bind$6 = _M0MPC16string6String28unsafe__clamp__start__offset(_bind$3, _bind$4, _bind$5, last_code_index);
  const _bind$7 = _M0MPC16string6String26unsafe__clamp__end__offset(_bind$3, _bind$4, _bind$6, _bind$5, _bind$2);
  const word = new _M0TPC16string10StringView(_bind$3, _bind$6, _bind$7);
  return _M0IPC16string10StringViewPB2Eq5equal(word, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit45moonbit__line__ends__with__continuation__wordN6recordS3251) || (_M0IPC16string10StringViewPB2Eq5equal(word, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit45moonbit__line__ends__with__continuation__wordN6recordS3252) || (_M0IPC16string10StringViewPB2Eq5equal(word, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit45moonbit__line__ends__with__continuation__wordN6recordS3253) || (_M0IPC16string10StringViewPB2Eq5equal(word, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit45moonbit__line__ends__with__continuation__wordN6recordS3254) || (_M0IPC16string10StringViewPB2Eq5equal(word, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit45moonbit__line__ends__with__continuation__wordN6recordS3255) || (_M0IPC16string10StringViewPB2Eq5equal(word, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit45moonbit__line__ends__with__continuation__wordN6recordS3256) || (_M0IPC16string10StringViewPB2Eq5equal(word, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit45moonbit__line__ends__with__continuation__wordN6recordS3257) || (_M0IPC16string10StringViewPB2Eq5equal(word, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit45moonbit__line__ends__with__continuation__wordN6recordS3258) || _M0IPC16string10StringViewPB2Eq5equal(word, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit45moonbit__line__ends__with__continuation__wordN6recordS3259))))))));
}
function _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit25is__moonbit__string__line(line) {
  const _bind$2 = _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit29moonbit__outline__trim__start(line);
  if ((_bind$2.end - _bind$2.start | 0) >= 2) {
    const _x = _bind$2.str.charCodeAt(_bind$2.start);
    switch (_x) {
      case 35: {
        const _x$2 = _bind$2.str.charCodeAt(_bind$2.start + 1 | 0);
        if (_x$2 === 124) {
          return true;
        } else {
          return false;
        }
      }
      case 36: {
        const _x$3 = _bind$2.str.charCodeAt(_bind$2.start + 1 | 0);
        if (_x$3 === 124) {
          return true;
        } else {
          return false;
        }
      }
      default: {
        return false;
      }
    }
  } else {
    return false;
  }
}
function _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__string__folds(lines, last_codes, folds) {
  let n = 0;
  while (true) {
    if (n < (lines.end - lines.start | 0)) {
      const _bind$2 = n;
      if (_bind$2 < 0 || _bind$2 >= (lines.end - lines.start | 0)) {
        $panic();
      }
      if (_M0FP48bobzhang17codemirror_2dlang6syntax7moonbit25is__moonbit__string__line(lines.buf[lines.start + _bind$2 | 0])) {
        const start = n;
        while (true) {
          let _tmp;
          if (n < (lines.end - lines.start | 0)) {
            const _bind$3 = n;
            if (_bind$3 < 0 || _bind$3 >= (lines.end - lines.start | 0)) {
              $panic();
            }
            _tmp = _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit25is__moonbit__string__line(lines.buf[lines.start + _bind$3 | 0]);
          } else {
            _tmp = false;
          }
          if (_tmp) {
            n = n + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        const n$2 = start - 1 | 0;
        let first;
        let _tmp;
        let _return_value;
        _L: {
          _L$2: {
            if (n$2 < 0) {
              _return_value = false;
              break _L$2;
            }
            if (n$2 < 0 || n$2 >= (lines.end - lines.start | 0)) {
              $panic();
            }
            const line = lines.buf[lines.start + n$2 | 0];
            if (_M0FP48bobzhang17codemirror_2dlang6syntax7moonbit33is__moonbit__plain__comment__line(line)) {
              let _tmp$2;
              if (n$2 > 0) {
                const _bind$3 = n$2 - 1 | 0;
                if (_bind$3 < 0 || _bind$3 >= (lines.end - lines.start | 0)) {
                  $panic();
                }
                _tmp$2 = _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit33is__moonbit__plain__comment__line(lines.buf[lines.start + _bind$3 | 0]);
              } else {
                _tmp$2 = false;
              }
              _return_value = !_tmp$2;
              break _L$2;
            }
            if (n$2 < 0 || n$2 >= last_codes.len) {
              $panic();
            }
            const code = last_codes.buf[n$2];
            switch (code) {
              case 40: {
                _tmp = true;
                break;
              }
              case 91: {
                _tmp = true;
                break;
              }
              case 123: {
                _tmp = true;
                break;
              }
              default: {
                _tmp = _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit43is__moonbit__expression__continuation__code(code);
              }
            }
            break _L;
          }
          _tmp = _return_value;
        }
        if (_tmp) {
          first = start - 1 | 0;
        } else {
          first = start;
        }
        if ((n - 1 | 0) > first) {
          _M0MPC15array5Array4pushGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(folds, new _M0DTP38bobzhang17codemirror_2dlang6syntax11OutlineFold7Strings(first, n - 1 | 0));
        }
      } else {
        n = n + 1 | 0;
        continue;
      }
      continue;
    } else {
      return;
    }
  }
}
function _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit35next__line__continues__type__header(lines, line_number) {
  const _bind$2 = line_number + 1 | 0;
  const _bind$3 = lines.end - lines.start | 0;
  let _tmp = _bind$2;
  let _tmp$2 = _bind$2 <= _bind$3;
  _L: while (true) {
    const n = _tmp;
    const _more = _tmp$2;
    if (_more) {
      _L$2: {
        _L$3: {
          _L$4: {
            _L$5: {
              const _bind$4 = n - 1 | 0;
              if (_bind$4 < 0 || _bind$4 >= (lines.end - lines.start | 0)) {
                $panic();
              }
              const _bind$5 = _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit29moonbit__outline__trim__start(lines.buf[lines.start + _bind$4 | 0]);
              if ((_bind$5.end - _bind$5.start | 0) === 0) {
                break _L$5;
              } else {
                if ((_bind$5.end - _bind$5.start | 0) >= 2) {
                  const _x = _bind$5.str.charCodeAt(_bind$5.start);
                  switch (_x) {
                    case 47: {
                      const _x$2 = _bind$5.str.charCodeAt(_bind$5.start + 1 | 0);
                      if (_x$2 === 47) {
                        break _L$5;
                      } else {
                        break _L$3;
                      }
                    }
                    case 123: {
                      break _L$4;
                    }
                    case 58: {
                      break _L$4;
                    }
                    case 43: {
                      break _L$4;
                    }
                    case 46: {
                      break _L$4;
                    }
                    case 91: {
                      break _L$4;
                    }
                    case 40: {
                      break _L$4;
                    }
                    default: {
                      break _L$3;
                    }
                  }
                } else {
                  const _x = _bind$5.str.charCodeAt(_bind$5.start);
                  switch (_x) {
                    case 123: {
                      break _L$4;
                    }
                    case 58: {
                      break _L$4;
                    }
                    case 43: {
                      break _L$4;
                    }
                    case 46: {
                      break _L$4;
                    }
                    case 91: {
                      break _L$4;
                    }
                    case 40: {
                      break _L$4;
                    }
                    default: {
                      break _L$3;
                    }
                  }
                }
              }
            }
            break _L$2;
          }
          return true;
        }
        return false;
      }
      _tmp = n + 1 | 0;
      _tmp$2 = n < _bind$3;
      continue;
    } else {
      break;
    }
  }
  return false;
}
function _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__folds(lines) {
  const folds = new _M0TPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax11OutlineFoldE([], 0);
  const comment_runs = new _M0TPB5ArrayGUiiEE([], 0);
  let comment_run_start_line = 0;
  const deferred_comment_runs = new _M0TPB5ArrayGUiiEE([], 0);
  let brace_depth = 0;
  let function_keyword_line = 0;
  let function_keyword_bracket_depth = 0;
  let declaration_is_type = false;
  let pending_function_prefix_line = 0;
  let pending_function_prefix_paren_depth = 0;
  let pending_impl_start_line = 0;
  let pending_impl_saw_with = false;
  let pending_bodyless_declaration = false;
  let pending_bodyless_saw_fn = false;
  let pending_binding_declaration = false;
  let pending_extern_declaration = false;
  let declaration_start_line = 0;
  let body_start_line = 0;
  let body_start_ch = 0;
  let paren_depth = 0;
  let bracket_depth = 0;
  let expression_nesting_depth = 0;
  let pending_expression_continuation = false;
  const last_codes = new _M0TPB5ArrayGiE([], 0);
  const _bind$2 = lines.end - lines.start | 0;
  let _tmp = 1;
  let _tmp$2 = 1 <= _bind$2;
  while (true) {
    const line_number = _tmp;
    const _more = _tmp$2;
    if (_more) {
      const _bind$3 = line_number - 1 | 0;
      if (_bind$3 < 0 || _bind$3 >= (lines.end - lines.start | 0)) {
        $panic();
      }
      const line = lines.buf[lines.start + _bind$3 | 0];
      const joins_comment_run = brace_depth === 0 && (expression_nesting_depth === 0 && (!pending_expression_continuation && (declaration_start_line === 0 && (function_keyword_line === 0 && (pending_function_prefix_line === 0 && (pending_impl_start_line === 0 && (!pending_bodyless_declaration && (!pending_binding_declaration && (!pending_extern_declaration && _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit33is__moonbit__plain__comment__line(line))))))))));
      let index = 0;
      let quote = 0;
      let escaped = false;
      let interpolation_depth = 0;
      const interpolation_resume_depths = new _M0TPB5ArrayGiE([], 0);
      let line_saw_equals = false;
      let line_last_code = 0;
      let line_last_code_index = -1;
      while (true) {
        if (index < (line.end - line.start | 0)) {
          const _bind$4 = index;
          if (_bind$4 < 0 || _bind$4 >= (line.end - line.start | 0)) {
            $panic();
          }
          const code = line.str.charCodeAt(line.start + _bind$4 | 0);
          if (quote === 0 && _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit27is__moonbit__outline__space(code)) {
            index = index + 1 | 0;
            continue;
          }
          let next;
          if ((index + 1 | 0) < (line.end - line.start | 0)) {
            const _bind$5 = index + 1 | 0;
            if (_bind$5 < 0 || _bind$5 >= (line.end - line.start | 0)) {
              $panic();
            }
            next = line.str.charCodeAt(line.start + _bind$5 | 0);
          } else {
            next = 0;
          }
          if (!(quote === 0 && (code === 47 && next === 47)) && !(quote === 0 && ((code === 35 || code === 36) && next === 124))) {
            line_last_code = code;
            line_last_code_index = index;
          }
          if (quote !== 0) {
            if (escaped) {
              escaped = false;
            } else {
              if (quote === 34 && (code === 92 && next === 123)) {
                interpolation_depth = interpolation_depth + 1 | 0;
                _M0MPC15array5Array4pushGiE(interpolation_resume_depths, interpolation_depth);
                quote = 0;
                index = index + 2 | 0;
              } else {
                if (code === 92) {
                  escaped = true;
                } else {
                  if (code === quote) {
                    quote = 0;
                  }
                }
              }
            }
            if (!(quote === 0 && (interpolation_depth > 0 && (code === 92 && next === 123)))) {
              index = index + 1 | 0;
            }
          } else {
            if (interpolation_depth > 0) {
              if (code === 47 && next === 47) {
                break;
              } else {
                if (code === 34 || code === 39) {
                  quote = code;
                  escaped = false;
                  index = index + 1 | 0;
                } else {
                  if (code === 123) {
                    interpolation_depth = interpolation_depth + 1 | 0;
                    index = index + 1 | 0;
                  } else {
                    if (code === 125) {
                      _L: {
                        _L$2: {
                          if (interpolation_resume_depths.len >= 1) {
                            const _bind$5 = interpolation_resume_depths.len - 1 | 0;
                            const _resume_depth = interpolation_resume_depths.buf[_bind$5];
                            if (_resume_depth === interpolation_depth) {
                              _M0MPC15array5Array3popGiE(interpolation_resume_depths);
                              interpolation_depth = interpolation_depth - 1 | 0;
                              quote = 34;
                            } else {
                              break _L$2;
                            }
                          } else {
                            break _L$2;
                          }
                          break _L;
                        }
                        interpolation_depth = interpolation_depth - 1 | 0;
                      }
                      index = index + 1 | 0;
                    } else {
                      index = index + 1 | 0;
                    }
                  }
                }
              }
            } else {
              if (code === 47 && next === 47) {
                break;
              } else {
                if (code === 35 && _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit39is__moonbit__outline__identifier__start(next)) {
                  break;
                } else {
                  if ((code === 35 || code === 36) && next === 124) {
                    function_keyword_line = 0;
                    pending_function_prefix_line = 0;
                    pending_function_prefix_paren_depth = 0;
                    pending_impl_start_line = 0;
                    pending_impl_saw_with = false;
                    if (brace_depth === 0 && expression_nesting_depth === 0) {
                      pending_expression_continuation = false;
                    }
                    break;
                  } else {
                    if (code === 34 || code === 39) {
                      function_keyword_line = 0;
                      pending_function_prefix_line = 0;
                      pending_function_prefix_paren_depth = 0;
                      pending_impl_start_line = 0;
                      pending_impl_saw_with = false;
                      quote = code;
                      escaped = false;
                      index = index + 1 | 0;
                    } else {
                      if (_M0FP48bobzhang17codemirror_2dlang6syntax7moonbit39is__moonbit__outline__identifier__start(code)) {
                        const start = index;
                        index = index + 1 | 0;
                        while (true) {
                          let _tmp$3;
                          if (index < (line.end - line.start | 0)) {
                            const _bind$5 = index;
                            if (_bind$5 < 0 || _bind$5 >= (line.end - line.start | 0)) {
                              $panic();
                            }
                            _tmp$3 = _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit42is__moonbit__outline__identifier__continue(line.str.charCodeAt(line.start + _bind$5 | 0));
                          } else {
                            _tmp$3 = false;
                          }
                          if (_tmp$3) {
                            index = index + 1 | 0;
                            continue;
                          } else {
                            break;
                          }
                        }
                        const _bind$5 = index;
                        const _bind$6 = line.str;
                        const _bind$7 = line.start;
                        const _bind$8 = line.end;
                        const _bind$9 = _M0MPC16string6String28unsafe__clamp__start__offset(_bind$6, _bind$7, _bind$8, start);
                        const _bind$10 = _M0MPC16string6String26unsafe__clamp__end__offset(_bind$6, _bind$7, _bind$9, _bind$8, _bind$5);
                        const word = new _M0TPC16string10StringView(_bind$6, _bind$9, _bind$10);
                        if (brace_depth === 0 && declaration_start_line === 0) {
                          if (_M0IPC16string10StringViewPB2Eq5equal(word, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__foldsN6recordS3310)) {
                            pending_extern_declaration = true;
                            pending_function_prefix_line = 0;
                            pending_function_prefix_paren_depth = 0;
                          } else {
                            if (_M0IPC16string10StringViewPB2Eq5equal(word, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__foldsN6recordS3311)) {
                              pending_bodyless_declaration = true;
                              pending_bodyless_saw_fn = false;
                              pending_function_prefix_line = 0;
                              pending_function_prefix_paren_depth = 0;
                              pending_impl_start_line = 0;
                              pending_impl_saw_with = false;
                            } else {
                              if (pending_bodyless_declaration && (!pending_bodyless_saw_fn && _M0IPC16string10StringViewPB2Eq5equal(word, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__foldsN6recordS3312))) {
                                pending_bodyless_saw_fn = true;
                              } else {
                                if (pending_bodyless_declaration && (!pending_bodyless_saw_fn && (_M0IPC16string10StringViewPB2Eq5equal(word, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__foldsN6recordS3313) || (_M0IPC16string10StringViewPB2Eq5equal(word, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__foldsN6recordS3314) || (_M0IPC16string10StringViewPB2Eq5equal(word, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__foldsN6recordS3315) || (_M0IPC16string10StringViewPB2Eq5equal(word, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__foldsN6recordS3316) || _M0IPC16string10StringViewPB2Eq5equal(word, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__foldsN6recordS3317))))))) {
                                } else {
                                  if (pending_bodyless_declaration && expression_nesting_depth === 0) {
                                    pending_bodyless_declaration = false;
                                    pending_bodyless_saw_fn = false;
                                  } else {
                                    if (pending_bodyless_declaration) {
                                    } else {
                                      if (function_keyword_line > 0 && function_keyword_bracket_depth === 0) {
                                        declaration_start_line = function_keyword_line;
                                        function_keyword_line = 0;
                                        paren_depth = 0;
                                        bracket_depth = 0;
                                      } else {
                                        if (_M0IPC16string10StringViewPB2Eq5equal(word, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__foldsN6recordS3318) || (_M0IPC16string10StringViewPB2Eq5equal(word, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__foldsN6recordS3319) || _M0IPC16string10StringViewPB2Eq5equal(word, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__foldsN6recordS3320))) {
                                          if (pending_function_prefix_line === 0) {
                                            pending_function_prefix_line = line_number;
                                          }
                                        } else {
                                          if (pending_function_prefix_line > 0 && (pending_function_prefix_paren_depth > 0 && (_M0IPC16string10StringViewPB2Eq5equal(word, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__foldsN6recordS3321) || _M0IPC16string10StringViewPB2Eq5equal(word, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__foldsN6recordS3322)))) {
                                          } else {
                                            if (_M0IPC16string10StringViewPB2Eq5equal(word, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__foldsN6recordS3323)) {
                                              pending_impl_start_line = pending_function_prefix_line > 0 ? pending_function_prefix_line : line_number;
                                              pending_impl_saw_with = false;
                                              pending_function_prefix_line = 0;
                                              pending_function_prefix_paren_depth = 0;
                                            } else {
                                              if (pending_impl_start_line > 0 && _M0IPC16string10StringViewPB2Eq5equal(word, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__foldsN6recordS3324)) {
                                                pending_impl_saw_with = true;
                                              } else {
                                                if (pending_impl_start_line > 0 && (pending_impl_saw_with && _M0IPC16string10StringViewPB2Eq5equal(word, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__foldsN6recordS3325))) {
                                                } else {
                                                  if (pending_impl_start_line > 0 && _M0IPC16string10StringViewPB2Eq5equal(word, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__foldsN6recordS3326)) {
                                                    function_keyword_line = pending_impl_saw_with ? pending_impl_start_line : line_number;
                                                    function_keyword_bracket_depth = 0;
                                                    declaration_is_type = false;
                                                    pending_impl_start_line = 0;
                                                    pending_impl_saw_with = false;
                                                  } else {
                                                    _L: {
                                                      _L$2: {
                                                        if (!line_saw_equals) {
                                                          _L$3: {
                                                            _L$4: {
                                                              _L$5: {
                                                                if ((_bind$10 - _bind$9 | 0) === 2) {
                                                                  const _x = _bind$6.charCodeAt(_bind$9);
                                                                  if (_x === 102) {
                                                                    const _x$2 = _bind$6.charCodeAt(_bind$9 + 1 | 0);
                                                                    if (_x$2 === 110) {
                                                                      break _L$5;
                                                                    } else {
                                                                      break _L$4;
                                                                    }
                                                                  } else {
                                                                    break _L$4;
                                                                  }
                                                                } else {
                                                                  if ((_bind$10 - _bind$9 | 0) === 6) {
                                                                    const _x = _bind$6.charCodeAt(_bind$9);
                                                                    if (_x === 115) {
                                                                      const _x$2 = _bind$6.charCodeAt(_bind$9 + 1 | 0);
                                                                      if (_x$2 === 116) {
                                                                        const _x$3 = _bind$6.charCodeAt(_bind$9 + 2 | 0);
                                                                        if (_x$3 === 114) {
                                                                          const _x$4 = _bind$6.charCodeAt(_bind$9 + 3 | 0);
                                                                          if (_x$4 === 117) {
                                                                            const _x$5 = _bind$6.charCodeAt(_bind$9 + 4 | 0);
                                                                            if (_x$5 === 99) {
                                                                              const _x$6 = _bind$6.charCodeAt(_bind$9 + 5 | 0);
                                                                              if (_x$6 === 116) {
                                                                                break _L$5;
                                                                              } else {
                                                                                break _L$4;
                                                                              }
                                                                            } else {
                                                                              break _L$4;
                                                                            }
                                                                          } else {
                                                                            break _L$4;
                                                                          }
                                                                        } else {
                                                                          break _L$4;
                                                                        }
                                                                      } else {
                                                                        break _L$4;
                                                                      }
                                                                    } else {
                                                                      break _L$4;
                                                                    }
                                                                  } else {
                                                                    if ((_bind$10 - _bind$9 | 0) === 4) {
                                                                      const _x = _bind$6.charCodeAt(_bind$9);
                                                                      if (_x === 101) {
                                                                        const _x$2 = _bind$6.charCodeAt(_bind$9 + 1 | 0);
                                                                        if (_x$2 === 110) {
                                                                          const _x$3 = _bind$6.charCodeAt(_bind$9 + 2 | 0);
                                                                          if (_x$3 === 117) {
                                                                            const _x$4 = _bind$6.charCodeAt(_bind$9 + 3 | 0);
                                                                            if (_x$4 === 109) {
                                                                              break _L$5;
                                                                            } else {
                                                                              break _L$4;
                                                                            }
                                                                          } else {
                                                                            break _L$4;
                                                                          }
                                                                        } else {
                                                                          break _L$4;
                                                                        }
                                                                      } else {
                                                                        break _L$4;
                                                                      }
                                                                    } else {
                                                                      if ((_bind$10 - _bind$9 | 0) === 7) {
                                                                        const _x = _bind$6.charCodeAt(_bind$9);
                                                                        if (_x === 101) {
                                                                          const _x$2 = _bind$6.charCodeAt(_bind$9 + 1 | 0);
                                                                          if (_x$2 === 120) {
                                                                            const _x$3 = _bind$6.charCodeAt(_bind$9 + 2 | 0);
                                                                            if (_x$3 === 116) {
                                                                              const _x$4 = _bind$6.charCodeAt(_bind$9 + 3 | 0);
                                                                              if (_x$4 === 101) {
                                                                                const _x$5 = _bind$6.charCodeAt(_bind$9 + 4 | 0);
                                                                                if (_x$5 === 110) {
                                                                                  const _x$6 = _bind$6.charCodeAt(_bind$9 + 5 | 0);
                                                                                  if (_x$6 === 117) {
                                                                                    const _x$7 = _bind$6.charCodeAt(_bind$9 + 6 | 0);
                                                                                    if (_x$7 === 109) {
                                                                                      break _L$5;
                                                                                    } else {
                                                                                      break _L$4;
                                                                                    }
                                                                                  } else {
                                                                                    break _L$4;
                                                                                  }
                                                                                } else {
                                                                                  break _L$4;
                                                                                }
                                                                              } else {
                                                                                break _L$4;
                                                                              }
                                                                            } else {
                                                                              break _L$4;
                                                                            }
                                                                          } else {
                                                                            break _L$4;
                                                                          }
                                                                        } else {
                                                                          break _L$4;
                                                                        }
                                                                      } else {
                                                                        if ((_bind$10 - _bind$9 | 0) === 5) {
                                                                          const _x = _bind$6.charCodeAt(_bind$9);
                                                                          if (_x === 116) {
                                                                            const _x$2 = _bind$6.charCodeAt(_bind$9 + 1 | 0);
                                                                            if (_x$2 === 114) {
                                                                              const _x$3 = _bind$6.charCodeAt(_bind$9 + 2 | 0);
                                                                              if (_x$3 === 97) {
                                                                                const _x$4 = _bind$6.charCodeAt(_bind$9 + 3 | 0);
                                                                                if (_x$4 === 105) {
                                                                                  const _x$5 = _bind$6.charCodeAt(_bind$9 + 4 | 0);
                                                                                  if (_x$5 === 116) {
                                                                                    break _L$5;
                                                                                  } else {
                                                                                    break _L$4;
                                                                                  }
                                                                                } else {
                                                                                  break _L$4;
                                                                                }
                                                                              } else {
                                                                                break _L$4;
                                                                              }
                                                                            } else {
                                                                              break _L$4;
                                                                            }
                                                                          } else {
                                                                            break _L$4;
                                                                          }
                                                                        } else {
                                                                          if ((_bind$10 - _bind$9 | 0) === 8) {
                                                                            const _x = _bind$6.charCodeAt(_bind$9);
                                                                            if (_x === 115) {
                                                                              const _x$2 = _bind$6.charCodeAt(_bind$9 + 1 | 0);
                                                                              if (_x$2 === 117) {
                                                                                const _x$3 = _bind$6.charCodeAt(_bind$9 + 2 | 0);
                                                                                if (_x$3 === 98) {
                                                                                  const _x$4 = _bind$6.charCodeAt(_bind$9 + 3 | 0);
                                                                                  if (_x$4 === 101) {
                                                                                    const _x$5 = _bind$6.charCodeAt(_bind$9 + 4 | 0);
                                                                                    if (_x$5 === 114) {
                                                                                      const _x$6 = _bind$6.charCodeAt(_bind$9 + 5 | 0);
                                                                                      if (_x$6 === 114) {
                                                                                        const _x$7 = _bind$6.charCodeAt(_bind$9 + 6 | 0);
                                                                                        if (_x$7 === 111) {
                                                                                          const _x$8 = _bind$6.charCodeAt(_bind$9 + 7 | 0);
                                                                                          if (_x$8 === 114) {
                                                                                            break _L$5;
                                                                                          } else {
                                                                                            break _L$4;
                                                                                          }
                                                                                        } else {
                                                                                          break _L$4;
                                                                                        }
                                                                                      } else {
                                                                                        break _L$4;
                                                                                      }
                                                                                    } else {
                                                                                      break _L$4;
                                                                                    }
                                                                                  } else {
                                                                                    break _L$4;
                                                                                  }
                                                                                } else {
                                                                                  break _L$4;
                                                                                }
                                                                              } else {
                                                                                break _L$4;
                                                                              }
                                                                            } else {
                                                                              break _L$4;
                                                                            }
                                                                          } else {
                                                                            break _L$4;
                                                                          }
                                                                        }
                                                                      }
                                                                    }
                                                                  }
                                                                }
                                                              }
                                                              function_keyword_line = pending_function_prefix_line > 0 ? pending_function_prefix_line : line_number;
                                                              function_keyword_bracket_depth = 0;
                                                              declaration_is_type = _M0IP016_24default__implPB2Eq10not__equalGRPC16string10StringViewE(word, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__foldsN6recordS3329);
                                                              pending_function_prefix_line = 0;
                                                              pending_function_prefix_paren_depth = 0;
                                                              break _L$3;
                                                            }
                                                            break _L$2;
                                                          }
                                                        } else {
                                                          break _L$2;
                                                        }
                                                        break _L;
                                                      }
                                                      if (_M0IPC16string10StringViewPB2Eq5equal(word, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__foldsN6recordS3327) || _M0IPC16string10StringViewPB2Eq5equal(word, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__foldsN6recordS3328)) {
                                                        pending_binding_declaration = true;
                                                        pending_function_prefix_line = 0;
                                                        pending_function_prefix_paren_depth = 0;
                                                      } else {
                                                        pending_function_prefix_line = 0;
                                                        pending_function_prefix_paren_depth = 0;
                                                      }
                                                    }
                                                  }
                                                }
                                              }
                                            }
                                          }
                                        }
                                      }
                                    }
                                  }
                                }
                              }
                            }
                          }
                        }
                        if (_M0IP016_24default__implPB2Eq10not__equalGRPC16string10StringViewE(word, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__source__foldsN6recordS3330)) {
                          pending_extern_declaration = false;
                        }
                      } else {
                        if (code === 59 && (brace_depth === 0 && expression_nesting_depth === 0)) {
                          declaration_start_line = 0;
                          line_saw_equals = false;
                          pending_binding_declaration = false;
                          pending_bodyless_declaration = false;
                          pending_bodyless_saw_fn = false;
                          pending_extern_declaration = false;
                        }
                        if (function_keyword_line > 0) {
                          _L: {
                            _L$2: {
                              switch (code) {
                                case 91: {
                                  function_keyword_bracket_depth = function_keyword_bracket_depth + 1 | 0;
                                  break;
                                }
                                case 93: {
                                  if (function_keyword_bracket_depth > 0) {
                                    function_keyword_bracket_depth = function_keyword_bracket_depth - 1 | 0;
                                  } else {
                                    if (function_keyword_bracket_depth === 0) {
                                      break _L$2;
                                    }
                                  }
                                  break;
                                }
                                case 64: {
                                  if (function_keyword_bracket_depth === 0) {
                                  } else {
                                    if (function_keyword_bracket_depth === 0) {
                                      break _L$2;
                                    }
                                  }
                                  break;
                                }
                                case 38: {
                                  if (function_keyword_bracket_depth === 0) {
                                  } else {
                                    if (function_keyword_bracket_depth === 0) {
                                      break _L$2;
                                    }
                                  }
                                  break;
                                }
                                default: {
                                  if (function_keyword_bracket_depth === 0) {
                                    break _L$2;
                                  }
                                }
                              }
                              break _L;
                            }
                            function_keyword_line = 0;
                            function_keyword_bracket_depth = 0;
                          }
                        }
                        if (pending_function_prefix_line > 0 && function_keyword_line === 0) {
                          _L: {
                            _L$2: {
                              switch (code) {
                                case 40: {
                                  pending_function_prefix_paren_depth = pending_function_prefix_paren_depth + 1 | 0;
                                  break;
                                }
                                case 41: {
                                  if (pending_function_prefix_paren_depth > 0) {
                                    pending_function_prefix_paren_depth = pending_function_prefix_paren_depth - 1 | 0;
                                  } else {
                                    break _L$2;
                                  }
                                  break;
                                }
                                default: {
                                  break _L$2;
                                }
                              }
                              break _L;
                            }
                            pending_function_prefix_line = 0;
                            pending_function_prefix_paren_depth = 0;
                          }
                        }
                        if (pending_impl_start_line > 0 && function_keyword_line === 0) {
                          _L: {
                            _L$2: {
                              switch (code) {
                                case 61: {
                                  break _L$2;
                                }
                                case 59: {
                                  break _L$2;
                                }
                                case 123: {
                                  break _L$2;
                                }
                              }
                              break _L;
                            }
                            pending_impl_start_line = 0;
                            pending_impl_saw_with = false;
                          }
                        }
                        if (declaration_start_line > 0 && body_start_line === 0) {
                          switch (code) {
                            case 40: {
                              paren_depth = paren_depth + 1 | 0;
                              break;
                            }
                            case 41: {
                              if (paren_depth > 0) {
                                paren_depth = paren_depth - 1 | 0;
                              }
                              break;
                            }
                            case 91: {
                              bracket_depth = bracket_depth + 1 | 0;
                              break;
                            }
                            case 93: {
                              if (bracket_depth > 0) {
                                bracket_depth = bracket_depth - 1 | 0;
                              }
                              break;
                            }
                            case 61: {
                              if (!declaration_is_type && (paren_depth === 0 && bracket_depth === 0)) {
                                declaration_start_line = 0;
                                pending_function_prefix_line = 0;
                                pending_function_prefix_paren_depth = 0;
                                pending_impl_start_line = 0;
                                pending_impl_saw_with = false;
                                line_saw_equals = true;
                              }
                              break;
                            }
                          }
                        } else {
                          if (code === 61 && brace_depth === 0) {
                            line_saw_equals = true;
                            pending_binding_declaration = false;
                          }
                        }
                        _L: {
                          _L$2: {
                            _L$3: {
                              _L$4: {
                                switch (code) {
                                  case 40: {
                                    break _L$4;
                                  }
                                  case 91: {
                                    break _L$4;
                                  }
                                  case 41: {
                                    break _L$2;
                                  }
                                  case 93: {
                                    break _L$2;
                                  }
                                }
                                break _L$3;
                              }
                              expression_nesting_depth = expression_nesting_depth + 1 | 0;
                            }
                            break _L;
                          }
                          if (expression_nesting_depth > 0) {
                            expression_nesting_depth = expression_nesting_depth - 1 | 0;
                          }
                        }
                        if (code === 123) {
                          if (brace_depth === 0 && (declaration_start_line > 0 && (body_start_line === 0 && (paren_depth === 0 && bracket_depth === 0)))) {
                            body_start_line = line_number;
                            body_start_ch = index;
                          }
                          if (brace_depth === 0 && declaration_start_line === 0) {
                            pending_bodyless_declaration = false;
                            pending_bodyless_saw_fn = false;
                            pending_binding_declaration = false;
                            pending_extern_declaration = false;
                            pending_function_prefix_line = 0;
                            pending_function_prefix_paren_depth = 0;
                            pending_impl_start_line = 0;
                            pending_impl_saw_with = false;
                          }
                          brace_depth = brace_depth + 1 | 0;
                        } else {
                          if (code === 125 && brace_depth > 0) {
                            brace_depth = brace_depth - 1 | 0;
                            if (brace_depth === 0 && body_start_line > 0) {
                              const _bind$5 = index + 1 | 0;
                              const _bind$6 = line.str;
                              const _bind$7 = line.start;
                              const _bind$8 = line.end;
                              const _bind$9 = _M0MPC16string6String28unsafe__clamp__start__offset(_bind$6, _bind$7, _bind$8, _bind$5);
                              const _bind$10 = _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit29moonbit__outline__trim__start(new _M0TPC16string10StringView(_bind$6, _bind$9, _bind$8));
                              let shares_closing_line;
                              if ((_bind$10.end - _bind$10.start | 0) >= 1) {
                                const _x = _bind$10.str.charCodeAt(_bind$10.start);
                                if (_x === 59) {
                                  const _x$2 = new _M0TPC16string10StringView(_bind$10.str, _bind$10.start + 1 | 0, _bind$10.end);
                                  const _bind$11 = _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit29moonbit__outline__trim__start(_x$2);
                                  let _tmp$3;
                                  if ((_bind$11.end - _bind$11.start | 0) === 0) {
                                    _tmp$3 = true;
                                  } else {
                                    if ((_bind$11.end - _bind$11.start | 0) >= 2) {
                                      const _x$3 = _bind$11.str.charCodeAt(_bind$11.start);
                                      if (_x$3 === 47) {
                                        const _x$4 = _bind$11.str.charCodeAt(_bind$11.start + 1 | 0);
                                        if (_x$4 === 47) {
                                          _tmp$3 = true;
                                        } else {
                                          _tmp$3 = false;
                                        }
                                      } else {
                                        _tmp$3 = false;
                                      }
                                    } else {
                                      _tmp$3 = false;
                                    }
                                  }
                                  shares_closing_line = !_tmp$3;
                                } else {
                                  shares_closing_line = false;
                                }
                              } else {
                                shares_closing_line = false;
                              }
                              let to;
                              if (shares_closing_line && line_number > body_start_line) {
                                const _tmp$3 = line_number - 2 | 0;
                                const _bind$11 = line_number - 2 | 0;
                                if (_bind$11 < 0 || _bind$11 >= (lines.end - lines.start | 0)) {
                                  $panic();
                                }
                                const _bind$12 = lines.buf[lines.start + _bind$11 | 0];
                                to = { _0: _tmp$3, _1: _bind$12.end - _bind$12.start | 0 };
                              } else {
                                to = { _0: line_number - 1 | 0, _1: index };
                              }
                              _M0MPC15array5Array4pushGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(folds, new _M0DTP38bobzhang17codemirror_2dlang6syntax11OutlineFold4Body(declaration_start_line - 1 | 0, { _0: body_start_line - 1 | 0, _1: body_start_ch + 1 | 0 }, to));
                              function_keyword_line = 0;
                              function_keyword_bracket_depth = 0;
                              pending_function_prefix_line = 0;
                              pending_function_prefix_paren_depth = 0;
                              pending_impl_start_line = 0;
                              pending_impl_saw_with = false;
                              declaration_start_line = 0;
                              body_start_line = 0;
                              paren_depth = 0;
                              bracket_depth = 0;
                            }
                          }
                        }
                        index = index + 1 | 0;
                      }
                    }
                  }
                }
              }
            }
          }
          continue;
        } else {
          break;
        }
      }
      let _tmp$3;
      if (declaration_is_type) {
        let _tmp$4;
        if (declaration_start_line > 0) {
          let _tmp$5;
          if (body_start_line === 0) {
            let _tmp$6;
            if (paren_depth === 0) {
              let _tmp$7;
              if (bracket_depth === 0) {
                let _tmp$8;
                const _bind$4 = line_last_code;
                let _tmp$9;
                switch (_bind$4) {
                  case 0: {
                    _tmp$9 = true;
                    break;
                  }
                  case 58: {
                    _tmp$9 = true;
                    break;
                  }
                  case 43: {
                    _tmp$9 = true;
                    break;
                  }
                  case 46: {
                    _tmp$9 = true;
                    break;
                  }
                  case 61: {
                    _tmp$9 = true;
                    break;
                  }
                  default: {
                    _tmp$9 = false;
                  }
                }
                if (!_tmp$9) {
                  _tmp$8 = !_M0FP48bobzhang17codemirror_2dlang6syntax7moonbit35next__line__continues__type__header(lines, line_number);
                } else {
                  _tmp$8 = false;
                }
                _tmp$7 = _tmp$8;
              } else {
                _tmp$7 = false;
              }
              _tmp$6 = _tmp$7;
            } else {
              _tmp$6 = false;
            }
            _tmp$5 = _tmp$6;
          } else {
            _tmp$5 = false;
          }
          _tmp$4 = _tmp$5;
        } else {
          _tmp$4 = false;
        }
        _tmp$3 = _tmp$4;
      } else {
        _tmp$3 = false;
      }
      if (_tmp$3) {
        declaration_start_line = 0;
      }
      _M0MPC15array5Array4pushGiE(last_codes, line_last_code);
      if (joins_comment_run) {
        if (comment_run_start_line === 0) {
          comment_run_start_line = line_number;
        }
      } else {
        if (line_last_code === 0) {
          if (comment_run_start_line > 0 && (line_number - 1 | 0) > comment_run_start_line) {
            _M0MPC15array5Array4pushGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(deferred_comment_runs, { _0: comment_run_start_line, _1: line_number - 1 | 0 });
          }
          comment_run_start_line = 0;
        } else {
          const continues_construct = _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit40is__moonbit__leading__continuation__line(line);
          if (!continues_construct) {
            const _bind$4 = deferred_comment_runs.len;
            const _bind$5 = deferred_comment_runs.buf;
            let _tmp$4 = 0;
            while (true) {
              const _ = _tmp$4;
              if (_ < _bind$4) {
                const deferred_run = _bind$5[_];
                _M0MPC15array5Array4pushGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(comment_runs, deferred_run);
                _tmp$4 = _ + 1 | 0;
                continue;
              } else {
                break;
              }
            }
          }
          _M0MPC15array5Array5clearGUiiEE(deferred_comment_runs);
          if (comment_run_start_line > 0 && ((line_number - 1 | 0) > comment_run_start_line && !continues_construct)) {
            _M0MPC15array5Array4pushGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(comment_runs, { _0: comment_run_start_line, _1: line_number - 1 | 0 });
          }
          comment_run_start_line = 0;
        }
      }
      if (line_last_code !== 0 && (brace_depth === 0 && expression_nesting_depth === 0)) {
        pending_expression_continuation = _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit43is__moonbit__expression__continuation__code(line_last_code) || _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit45moonbit__line__ends__with__continuation__word(line, line_last_code, line_last_code_index);
      }
      _tmp = line_number + 1 | 0;
      _tmp$2 = line_number < _bind$2;
      continue;
    } else {
      break;
    }
  }
  const _bind$3 = deferred_comment_runs.len;
  const _bind$4 = deferred_comment_runs.buf;
  let _tmp$3 = 0;
  while (true) {
    const _ = _tmp$3;
    if (_ < _bind$3) {
      const deferred_run = _bind$4[_];
      _M0MPC15array5Array4pushGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(comment_runs, deferred_run);
      _tmp$3 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (comment_run_start_line > 0 && (lines.end - lines.start | 0) > comment_run_start_line) {
    _M0MPC15array5Array4pushGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(comment_runs, { _0: comment_run_start_line, _1: lines.end - lines.start | 0 });
  }
  const _bind$5 = comment_runs.len;
  const _bind$6 = comment_runs.buf;
  let _tmp$4 = 0;
  while (true) {
    const _ = _tmp$4;
    if (_ < _bind$5) {
      const run = _bind$6[_];
      _M0MPC15array5Array4pushGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(folds, new _M0DTP38bobzhang17codemirror_2dlang6syntax11OutlineFold8Comments(run._0 - 1 | 0, run._1 - 1 | 0));
      _tmp$4 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit22moonbit__string__folds(lines, last_codes, folds);
  return folds;
}
function _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit7builtin(word) {
  return _M0MP38bobzhang17codemirror_2dlang6syntax7WordMap3getGRP38bobzhang17codemirror_2dlang6syntax3TagE(_M0FP48bobzhang17codemirror_2dlang6syntax7moonbit8builtins, word);
}
function _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit9directive(comment) {
  _L: {
    if ((comment.end - comment.start | 0) >= 2) {
      const _x = comment.str.charCodeAt(comment.start);
      if (_x === 47) {
        const _x$2 = comment.str.charCodeAt(comment.start + 1 | 0);
        if (_x$2 === 47) {
          const _x$3 = new _M0TPC16string10StringView(comment.str, comment.start + 2 | 0, comment.end);
          const rest = _M0MPC16string10StringView11trim__start(_x$3, undefined);
          if (_M0MPC16string10StringView11has__prefix(rest, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit9directiveN6recordS3462)) {
            const _bind$2 = "language".length;
            const _bind$3 = rest.str;
            const _bind$4 = rest.start;
            const _bind$5 = rest.end;
            const _bind$6 = _M0MPC16string6String28unsafe__clamp__start__offset(_bind$3, _bind$4, _bind$5, _bind$2);
            const rest$2 = _M0MPC16string10StringView11trim__start(new _M0TPC16string10StringView(_bind$3, _bind$6, _bind$5), undefined);
            _L$2: {
              let rest$3;
              _L$3: {
                if ((rest$2.end - rest$2.start | 0) >= 1) {
                  const _x$4 = rest$2.str.charCodeAt(rest$2.start);
                  switch (_x$4) {
                    case 61: {
                      const _x$5 = new _M0TPC16string10StringView(rest$2.str, rest$2.start + 1 | 0, rest$2.end);
                      rest$3 = _x$5;
                      break _L$3;
                    }
                    case 58: {
                      const _x$6 = new _M0TPC16string10StringView(rest$2.str, rest$2.start + 1 | 0, rest$2.end);
                      rest$3 = _x$6;
                      break _L$3;
                    }
                    default: {
                      break _L$2;
                    }
                  }
                } else {
                  break _L$2;
                }
              }
              const name = _M0MPC16string10StringView4trim(rest$3, undefined);
              if ((name.end - name.start | 0) > 0) {
                const _bind$7 = name.end - name.start | 0;
                let _tmp = 0;
                while (true) {
                  const _ = _tmp;
                  if (_ < _bind$7) {
                    const c = name.str.charCodeAt(name.start + _ | 0);
                    _L$4: {
                      _L$5: {
                        switch (c) {
                          case 32: {
                            break _L$5;
                          }
                          case 9: {
                            break _L$5;
                          }
                        }
                        break _L$4;
                      }
                      return undefined;
                    }
                    _tmp = _ + 1 | 0;
                    continue;
                  } else {
                    break;
                  }
                }
                return _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView9to__lower(name));
              } else {
                return undefined;
              }
            }
            return undefined;
          } else {
            return undefined;
          }
        } else {
          break _L;
        }
      } else {
        break _L;
      }
    } else {
      break _L;
    }
  }
  return undefined;
}
function _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit8is__call(after) {
  let _cursor_329 = 0;
  const _input_end_331 = after.end - after.start | 0;
  let _accept_state_332 = -1;
  let _match_end_333 = -1;
  let _labelled_block_result;
  _L: {
    let _labelled_block_result$2;
    _L$2: {
      while (true) {
        if (_cursor_329 < _input_end_331) {
          let _labelled_block_result$3;
          _L$3: {
            let _labelled_block_result$4;
            _L$4: {
              const _next_char_340 = after.str.charCodeAt(after.start + _cursor_329 | 0);
              _cursor_329 = _cursor_329 + 1 | 0;
              if (_next_char_340 < 161) {
                if (_next_char_340 < 33) {
                  if (_next_char_340 < 11) {
                    if (_next_char_340 === 9) {
                      _labelled_block_result$3 = undefined;
                      break _L$3;
                    } else {
                      _labelled_block_result = undefined;
                      break _L;
                    }
                  } else {
                    if (_next_char_340 > 12) {
                      if (_next_char_340 < 32) {
                        _labelled_block_result = undefined;
                        break _L;
                      } else {
                        _labelled_block_result$3 = undefined;
                        break _L$3;
                      }
                    } else {
                      _labelled_block_result$3 = undefined;
                      break _L$3;
                    }
                  }
                } else {
                  if (_next_char_340 > 33) {
                    if (_next_char_340 < 63) {
                      if (_next_char_340 === 40) {
                        _labelled_block_result$2 = undefined;
                        break _L$2;
                      } else {
                        _labelled_block_result = undefined;
                        break _L;
                      }
                    } else {
                      if (_next_char_340 > 63) {
                        if (_next_char_340 < 160) {
                          _labelled_block_result = undefined;
                          break _L;
                        } else {
                          _labelled_block_result$3 = undefined;
                          break _L$3;
                        }
                      } else {
                        _labelled_block_result$4 = undefined;
                        break _L$4;
                      }
                    }
                  } else {
                    _labelled_block_result$4 = undefined;
                    break _L$4;
                  }
                }
              } else {
                if (_next_char_340 > 5759) {
                  if (_next_char_340 < 8287) {
                    if (_next_char_340 < 8203) {
                      if (_next_char_340 >= 5761 && _next_char_340 <= 8191) {
                        _labelled_block_result = undefined;
                        break _L;
                      } else {
                        _labelled_block_result$3 = undefined;
                        break _L$3;
                      }
                    } else {
                      if (_next_char_340 > 8238) {
                        if (_next_char_340 < 8240) {
                          _labelled_block_result$3 = undefined;
                          break _L$3;
                        } else {
                          _labelled_block_result = undefined;
                          break _L;
                        }
                      } else {
                        _labelled_block_result = undefined;
                        break _L;
                      }
                    }
                  } else {
                    if (_next_char_340 > 8287) {
                      if (_next_char_340 < 12289) {
                        if (_next_char_340 < 12288) {
                          _labelled_block_result = undefined;
                          break _L;
                        } else {
                          _labelled_block_result$3 = undefined;
                          break _L$3;
                        }
                      } else {
                        if (_next_char_340 > 65278) {
                          if (_next_char_340 < 65280) {
                            _labelled_block_result$3 = undefined;
                            break _L$3;
                          } else {
                            _labelled_block_result = undefined;
                            break _L;
                          }
                        } else {
                          _labelled_block_result = undefined;
                          break _L;
                        }
                      }
                    } else {
                      _labelled_block_result$3 = undefined;
                      break _L$3;
                    }
                  }
                } else {
                  _labelled_block_result = undefined;
                  break _L;
                }
              }
            }
            while (true) {
              if (_cursor_329 < _input_end_331) {
                let _labelled_block_result$5;
                _L$5: {
                  const _next_char_338 = after.str.charCodeAt(after.start + _cursor_329 | 0);
                  _cursor_329 = _cursor_329 + 1 | 0;
                  if (_next_char_338 < 5760) {
                    if (_next_char_338 < 32) {
                      if (_next_char_338 < 10) {
                        if (_next_char_338 < 9) {
                          _labelled_block_result = undefined;
                          break _L;
                        } else {
                          _labelled_block_result$5 = undefined;
                          break _L$5;
                        }
                      } else {
                        if (_next_char_338 > 10) {
                          if (_next_char_338 < 13) {
                            _labelled_block_result$5 = undefined;
                            break _L$5;
                          } else {
                            _labelled_block_result = undefined;
                            break _L;
                          }
                        } else {
                          _labelled_block_result = undefined;
                          break _L;
                        }
                      }
                    } else {
                      if (_next_char_338 > 32) {
                        if (_next_char_338 < 41) {
                          if (_next_char_338 < 40) {
                            _labelled_block_result = undefined;
                            break _L;
                          } else {
                            _labelled_block_result$2 = undefined;
                            break _L$2;
                          }
                        } else {
                          if (_next_char_338 > 159) {
                            if (_next_char_338 < 161) {
                              _labelled_block_result$5 = undefined;
                              break _L$5;
                            } else {
                              _labelled_block_result = undefined;
                              break _L;
                            }
                          } else {
                            _labelled_block_result = undefined;
                            break _L;
                          }
                        }
                      } else {
                        _labelled_block_result$5 = undefined;
                        break _L$5;
                      }
                    }
                  } else {
                    if (_next_char_338 > 5760) {
                      if (_next_char_338 < 8287) {
                        if (_next_char_338 < 8203) {
                          if (_next_char_338 < 8192) {
                            _labelled_block_result = undefined;
                            break _L;
                          } else {
                            _labelled_block_result$5 = undefined;
                            break _L$5;
                          }
                        } else {
                          if (_next_char_338 > 8238) {
                            if (_next_char_338 < 8240) {
                              _labelled_block_result$5 = undefined;
                              break _L$5;
                            } else {
                              _labelled_block_result = undefined;
                              break _L;
                            }
                          } else {
                            _labelled_block_result = undefined;
                            break _L;
                          }
                        }
                      } else {
                        if (_next_char_338 > 8287) {
                          if (_next_char_338 < 12289) {
                            if (_next_char_338 < 12288) {
                              _labelled_block_result = undefined;
                              break _L;
                            } else {
                              _labelled_block_result$5 = undefined;
                              break _L$5;
                            }
                          } else {
                            if (_next_char_338 > 65278) {
                              if (_next_char_338 < 65280) {
                                _labelled_block_result$5 = undefined;
                                break _L$5;
                              } else {
                                _labelled_block_result = undefined;
                                break _L;
                              }
                            } else {
                              _labelled_block_result = undefined;
                              break _L;
                            }
                          }
                        } else {
                          _labelled_block_result$5 = undefined;
                          break _L$5;
                        }
                      }
                    } else {
                      _labelled_block_result$5 = undefined;
                      break _L$5;
                    }
                  }
                }
                continue;
              } else {
                _labelled_block_result = undefined;
                break _L;
              }
            }
          }
          continue;
        } else {
          _labelled_block_result = undefined;
          break _L;
        }
      }
    }
    _accept_state_332 = 0;
    _match_end_333 = _cursor_329;
    _labelled_block_result = undefined;
    break _L;
  }
  const _bind$2 = _accept_state_332;
  if (_bind$2 === 0) {
    return true;
  } else {
    return false;
  }
}
function _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit15is__capitalized(word) {
  if (0 >= (word.end - word.start | 0)) {
    $panic();
  }
  const _bind$2 = word.str.charCodeAt(word.start);
  return _bind$2 >= 65 && _bind$2 <= 90;
}
function _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit15keyword__expect(word) {
  return _M0MP38bobzhang17codemirror_2dlang6syntax7WordMap3getGRP48bobzhang17codemirror_2dlang6syntax7moonbit6ExpectE(_M0FP48bobzhang17codemirror_2dlang6syntax7moonbit16keyword__expects, word);
}
function _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit12label__sigil(after) {
  if ((after.end - after.start | 0) >= 2) {
    const _x = after.str.charCodeAt(after.start);
    switch (_x) {
      case 126: {
        const _x$2 = after.str.charCodeAt(after.start + 1 | 0);
        switch (_x$2) {
          case 61: {
            return false;
          }
          case 63: {
            return false;
          }
          default: {
            return true;
          }
        }
      }
      case 63: {
        const _x$3 = after.str.charCodeAt(after.start + 1 | 0);
        switch (_x$3) {
          case 61: {
            return false;
          }
          case 63: {
            return false;
          }
          case 40: {
            return false;
          }
          default: {
            return true;
          }
        }
      }
      default: {
        return false;
      }
    }
  } else {
    if ((after.end - after.start | 0) >= 1) {
      const _x = after.str.charCodeAt(after.start);
      switch (_x) {
        case 126: {
          return true;
        }
        case 63: {
          return true;
        }
        default: {
          return false;
        }
      }
    } else {
      return false;
    }
  }
}
function _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit9reference(word, rest, after_dot) {
  if (_M0FP48bobzhang17codemirror_2dlang6syntax7moonbit15is__capitalized(word)) {
    return _M0MPC16option6Option10unwrap__orGRP38bobzhang17codemirror_2dlang6syntax3TagE(_M0FP48bobzhang17codemirror_2dlang6syntax7moonbit7builtin(word), _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit6type__);
  }
  if (_M0FP48bobzhang17codemirror_2dlang6syntax7moonbit8is__call(rest)) {
    return _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit8function;
  }
  if (after_dot) {
    return _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit8property;
  }
  return _M0MPC16option6Option10unwrap__orGRP38bobzhang17codemirror_2dlang6syntax3TagE(_M0FP48bobzhang17codemirror_2dlang6syntax7moonbit7builtin(word), _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit8variable);
}
function _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17lex__line_2einnerN6settleS3518(expect) {
  const _bind$2 = expect.val;
  let _tmp;
  if (_bind$2.$tag === 2) {
    _tmp = true;
  } else {
    _tmp = false;
  }
  if (!_tmp) {
    expect.val = _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Expect7Nothing__;
    return;
  } else {
    return;
  }
}
function _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17lex__line_2einner(line, sink, stop_at_raw) {
  let named = undefined;
  let raw = undefined;
  const expect = new _M0TPB8MutLocalGRP48bobzhang17codemirror_2dlang6syntax7moonbit6ExpectE(_M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Expect7Nothing__);
  let _tmp = 0;
  let _tmp$2 = line;
  const _p = _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit3Lex4Code__;
  let _tmp$3 = new _M0DTPC14list4ListGRP48bobzhang17codemirror_2dlang6syntax7moonbit3LexE4More(_p, _M0DTPC14list4ListGRP48bobzhang17codemirror_2dlang6syntax7moonbit3LexE5Empty__);
  _L: while (true) {
    const at = _tmp;
    const view = _tmp$2;
    const modes = _tmp$3;
    if (modes.$tag === 1) {
      const _More = modes;
      const _x = _More._0;
      switch (_x.$tag) {
        case 1: {
          const _Text = _x;
          const _tag = _Text._0;
          const _tail = _More._1;
          let _cursor_25 = 0;
          const _input_end_27 = view.end - view.start | 0;
          const _start_26 = _cursor_25;
          let _accept_state_28 = -1;
          let _match_end_29 = -1;
          let _labelled_block_result;
          _L$2: {
            let _labelled_block_result$2;
            _L$3: {
              let _labelled_block_result$3;
              _L$4: {
                let _labelled_block_result$4;
                _L$5: {
                  let _labelled_block_result$5;
                  _L$6: {
                    if (_cursor_25 < _input_end_27) {
                      const _next_char_52 = view.str.charCodeAt(view.start + _cursor_25 | 0);
                      _cursor_25 = _cursor_25 + 1 | 0;
                      if (_next_char_52 < 93) {
                        if (_next_char_52 < 35) {
                          if (_next_char_52 < 34) {
                            _labelled_block_result$5 = undefined;
                            break _L$6;
                          } else {
                            _accept_state_28 = 1;
                            _match_end_29 = _cursor_25;
                            _labelled_block_result = undefined;
                            break _L$2;
                          }
                        } else {
                          if (_next_char_52 > 91) {
                            _accept_state_28 = 2;
                            _match_end_29 = _cursor_25;
                            if (_cursor_25 < _input_end_27) {
                              const _next_char_50 = view.str.charCodeAt(view.start + _cursor_25 | 0);
                              _cursor_25 = _cursor_25 + 1 | 0;
                              if (_next_char_50 < 121) {
                                if (_next_char_50 < 117) {
                                  if (_next_char_50 === 111) {
                                    _accept_state_28 = 3;
                                    _match_end_29 = _cursor_25;
                                    if ((_cursor_25 + 2 | 0) < _input_end_27) {
                                      const _next_char_37 = view.str.charCodeAt(view.start + _cursor_25 | 0);
                                      _cursor_25 = _cursor_25 + 1 | 0;
                                      if (_next_char_37 >= 48 && _next_char_37 <= 51) {
                                        const _next_char_36 = view.str.charCodeAt(view.start + _cursor_25 | 0);
                                        _cursor_25 = _cursor_25 + 1 | 0;
                                        if (_next_char_36 >= 48 && _next_char_36 <= 55) {
                                          const _next_char_35 = view.str.charCodeAt(view.start + _cursor_25 | 0);
                                          _cursor_25 = _cursor_25 + 1 | 0;
                                          if (_next_char_35 >= 48 && _next_char_35 <= 55) {
                                            _labelled_block_result$2 = undefined;
                                            break _L$3;
                                          } else {
                                            _labelled_block_result = undefined;
                                            break _L$2;
                                          }
                                        } else {
                                          _labelled_block_result = undefined;
                                          break _L$2;
                                        }
                                      } else {
                                        _labelled_block_result = undefined;
                                        break _L$2;
                                      }
                                    } else {
                                      _labelled_block_result = undefined;
                                      break _L$2;
                                    }
                                  } else {
                                    _labelled_block_result$4 = undefined;
                                    break _L$5;
                                  }
                                } else {
                                  if (_next_char_50 > 117) {
                                    if (_next_char_50 < 120) {
                                      _labelled_block_result$4 = undefined;
                                      break _L$5;
                                    } else {
                                      _accept_state_28 = 3;
                                      _match_end_29 = _cursor_25;
                                      if (_cursor_25 < _input_end_27) {
                                        const _next_char_48 = view.str.charCodeAt(view.start + _cursor_25 | 0);
                                        _cursor_25 = _cursor_25 + 1 | 0;
                                        if (_next_char_48 < 65) {
                                          if (_next_char_48 >= 48 && _next_char_48 <= 57) {
                                            _labelled_block_result$3 = undefined;
                                            break _L$4;
                                          } else {
                                            _labelled_block_result = undefined;
                                            break _L$2;
                                          }
                                        } else {
                                          if (_next_char_48 > 70) {
                                            if (_next_char_48 >= 97 && _next_char_48 <= 102) {
                                              _labelled_block_result$3 = undefined;
                                              break _L$4;
                                            } else {
                                              _labelled_block_result = undefined;
                                              break _L$2;
                                            }
                                          } else {
                                            _labelled_block_result$3 = undefined;
                                            break _L$4;
                                          }
                                        }
                                      } else {
                                        _labelled_block_result = undefined;
                                        break _L$2;
                                      }
                                    }
                                  } else {
                                    _accept_state_28 = 3;
                                    _match_end_29 = _cursor_25;
                                    if ((_cursor_25 + 1 | 0) < _input_end_27) {
                                      let _labelled_block_result$6;
                                      _L$7: {
                                        const _next_char_46 = view.str.charCodeAt(view.start + _cursor_25 | 0);
                                        _cursor_25 = _cursor_25 + 1 | 0;
                                        if (_next_char_46 < 71) {
                                          if (_next_char_46 < 58) {
                                            if (_next_char_46 < 48) {
                                              _labelled_block_result = undefined;
                                              break _L$2;
                                            } else {
                                              _labelled_block_result$6 = undefined;
                                              break _L$7;
                                            }
                                          } else {
                                            if (_next_char_46 > 64) {
                                              _labelled_block_result$6 = undefined;
                                              break _L$7;
                                            } else {
                                              _labelled_block_result = undefined;
                                              break _L$2;
                                            }
                                          }
                                        } else {
                                          if (_next_char_46 > 96) {
                                            if (_next_char_46 < 123) {
                                              if (_next_char_46 < 103) {
                                                _labelled_block_result$6 = undefined;
                                                break _L$7;
                                              } else {
                                                _labelled_block_result = undefined;
                                                break _L$2;
                                              }
                                            } else {
                                              if (_next_char_46 > 123) {
                                                _labelled_block_result = undefined;
                                                break _L$2;
                                              } else {
                                                let _labelled_block_result$7;
                                                _L$8: {
                                                  const _next_char_44 = view.str.charCodeAt(view.start + _cursor_25 | 0);
                                                  _cursor_25 = _cursor_25 + 1 | 0;
                                                  if (_next_char_44 < 65) {
                                                    if (_next_char_44 >= 48 && _next_char_44 <= 57) {
                                                      _labelled_block_result$7 = undefined;
                                                      break _L$8;
                                                    } else {
                                                      _labelled_block_result = undefined;
                                                      break _L$2;
                                                    }
                                                  } else {
                                                    if (_next_char_44 > 70) {
                                                      if (_next_char_44 >= 97 && _next_char_44 <= 102) {
                                                        _labelled_block_result$7 = undefined;
                                                        break _L$8;
                                                      } else {
                                                        _labelled_block_result = undefined;
                                                        break _L$2;
                                                      }
                                                    } else {
                                                      _labelled_block_result$7 = undefined;
                                                      break _L$8;
                                                    }
                                                  }
                                                }
                                                while (true) {
                                                  if (_cursor_25 < _input_end_27) {
                                                    let _labelled_block_result$8;
                                                    _L$9: {
                                                      const _next_char_42 = view.str.charCodeAt(view.start + _cursor_25 | 0);
                                                      _cursor_25 = _cursor_25 + 1 | 0;
                                                      if (_next_char_42 < 71) {
                                                        if (_next_char_42 < 58) {
                                                          if (_next_char_42 < 48) {
                                                            _labelled_block_result = undefined;
                                                            break _L$2;
                                                          } else {
                                                            _labelled_block_result$8 = undefined;
                                                            break _L$9;
                                                          }
                                                        } else {
                                                          if (_next_char_42 > 64) {
                                                            _labelled_block_result$8 = undefined;
                                                            break _L$9;
                                                          } else {
                                                            _labelled_block_result = undefined;
                                                            break _L$2;
                                                          }
                                                        }
                                                      } else {
                                                        if (_next_char_42 > 96) {
                                                          if (_next_char_42 < 125) {
                                                            if (_next_char_42 < 103) {
                                                              _labelled_block_result$8 = undefined;
                                                              break _L$9;
                                                            } else {
                                                              _labelled_block_result = undefined;
                                                              break _L$2;
                                                            }
                                                          } else {
                                                            if (_next_char_42 > 125) {
                                                              _labelled_block_result = undefined;
                                                              break _L$2;
                                                            } else {
                                                              _labelled_block_result$2 = undefined;
                                                              break _L$3;
                                                            }
                                                          }
                                                        } else {
                                                          _labelled_block_result = undefined;
                                                          break _L$2;
                                                        }
                                                      }
                                                    }
                                                    continue;
                                                  } else {
                                                    _labelled_block_result = undefined;
                                                    break _L$2;
                                                  }
                                                }
                                              }
                                            }
                                          } else {
                                            _labelled_block_result = undefined;
                                            break _L$2;
                                          }
                                        }
                                      }
                                      if ((_cursor_25 + 1 | 0) < _input_end_27) {
                                        let _labelled_block_result$7;
                                        _L$8: {
                                          const _next_char_39 = view.str.charCodeAt(view.start + _cursor_25 | 0);
                                          _cursor_25 = _cursor_25 + 1 | 0;
                                          if (_next_char_39 < 65) {
                                            if (_next_char_39 >= 48 && _next_char_39 <= 57) {
                                              _labelled_block_result$7 = undefined;
                                              break _L$8;
                                            } else {
                                              _labelled_block_result = undefined;
                                              break _L$2;
                                            }
                                          } else {
                                            if (_next_char_39 > 70) {
                                              if (_next_char_39 >= 97 && _next_char_39 <= 102) {
                                                _labelled_block_result$7 = undefined;
                                                break _L$8;
                                              } else {
                                                _labelled_block_result = undefined;
                                                break _L$2;
                                              }
                                            } else {
                                              _labelled_block_result$7 = undefined;
                                              break _L$8;
                                            }
                                          }
                                        }
                                        const _next_char_38 = view.str.charCodeAt(view.start + _cursor_25 | 0);
                                        _cursor_25 = _cursor_25 + 1 | 0;
                                        if (_next_char_38 < 65) {
                                          if (_next_char_38 >= 48 && _next_char_38 <= 57) {
                                            _labelled_block_result$3 = undefined;
                                            break _L$4;
                                          } else {
                                            _labelled_block_result = undefined;
                                            break _L$2;
                                          }
                                        } else {
                                          if (_next_char_38 > 70) {
                                            if (_next_char_38 >= 97 && _next_char_38 <= 102) {
                                              _labelled_block_result$3 = undefined;
                                              break _L$4;
                                            } else {
                                              _labelled_block_result = undefined;
                                              break _L$2;
                                            }
                                          } else {
                                            _labelled_block_result$3 = undefined;
                                            break _L$4;
                                          }
                                        }
                                      } else {
                                        _labelled_block_result = undefined;
                                        break _L$2;
                                      }
                                    } else {
                                      _labelled_block_result = undefined;
                                      break _L$2;
                                    }
                                  }
                                }
                              } else {
                                if (_next_char_50 > 122) {
                                  if (_next_char_50 < 55296) {
                                    if (_next_char_50 < 124) {
                                      _accept_state_28 = 4;
                                      _match_end_29 = _cursor_25;
                                      _labelled_block_result = undefined;
                                      break _L$2;
                                    } else {
                                      _labelled_block_result$4 = undefined;
                                      break _L$5;
                                    }
                                  } else {
                                    if (_next_char_50 > 56319) {
                                      if (_next_char_50 < 57344) {
                                        _labelled_block_result = undefined;
                                        break _L$2;
                                      } else {
                                        _labelled_block_result$4 = undefined;
                                        break _L$5;
                                      }
                                    } else {
                                      if (_cursor_25 < _input_end_27) {
                                        const _next_char_49 = view.str.charCodeAt(view.start + _cursor_25 | 0);
                                        _cursor_25 = _cursor_25 + 1 | 0;
                                        if (_next_char_49 >= 56320 && _next_char_49 <= 57343) {
                                          _labelled_block_result$4 = undefined;
                                          break _L$5;
                                        } else {
                                          _labelled_block_result = undefined;
                                          break _L$2;
                                        }
                                      } else {
                                        _labelled_block_result = undefined;
                                        break _L$2;
                                      }
                                    }
                                  }
                                } else {
                                  _labelled_block_result$4 = undefined;
                                  break _L$5;
                                }
                              }
                            } else {
                              _labelled_block_result = undefined;
                              break _L$2;
                            }
                          } else {
                            _labelled_block_result$5 = undefined;
                            break _L$6;
                          }
                        }
                      } else {
                        if (_next_char_52 > 55295) {
                          if (_next_char_52 < 56320) {
                            if (_cursor_25 < _input_end_27) {
                              const _next_char_51 = view.str.charCodeAt(view.start + _cursor_25 | 0);
                              _cursor_25 = _cursor_25 + 1 | 0;
                              if (_next_char_51 >= 56320 && _next_char_51 <= 57343) {
                                _labelled_block_result$5 = undefined;
                                break _L$6;
                              } else {
                                _labelled_block_result = undefined;
                                break _L$2;
                              }
                            } else {
                              _labelled_block_result = undefined;
                              break _L$2;
                            }
                          } else {
                            if (_next_char_52 > 57343) {
                              _labelled_block_result$5 = undefined;
                              break _L$6;
                            } else {
                              _labelled_block_result = undefined;
                              break _L$2;
                            }
                          }
                        } else {
                          _labelled_block_result$5 = undefined;
                          break _L$6;
                        }
                      }
                    } else {
                      _accept_state_28 = 0;
                      _match_end_29 = _cursor_25;
                      _labelled_block_result = undefined;
                      break _L$2;
                    }
                  }
                  while (true) {
                    _accept_state_28 = 5;
                    _match_end_29 = _cursor_25;
                    if (_cursor_25 < _input_end_27) {
                      let _labelled_block_result$6;
                      _L$7: {
                        const _next_char_54 = view.str.charCodeAt(view.start + _cursor_25 | 0);
                        _cursor_25 = _cursor_25 + 1 | 0;
                        if (_next_char_54 < 35) {
                          if (_next_char_54 < 34) {
                            _labelled_block_result$6 = undefined;
                            break _L$7;
                          } else {
                            _labelled_block_result = undefined;
                            break _L$2;
                          }
                        } else {
                          if (_next_char_54 > 91) {
                            if (_next_char_54 < 93) {
                              _labelled_block_result = undefined;
                              break _L$2;
                            } else {
                              _labelled_block_result$6 = undefined;
                              break _L$7;
                            }
                          } else {
                            _labelled_block_result$6 = undefined;
                            break _L$7;
                          }
                        }
                      }
                      continue;
                    } else {
                      _labelled_block_result = undefined;
                      break _L$2;
                    }
                  }
                }
                _accept_state_28 = 3;
                _match_end_29 = _cursor_25;
                _labelled_block_result = undefined;
                break _L$2;
              }
              if (_cursor_25 < _input_end_27) {
                const _next_char_56 = view.str.charCodeAt(view.start + _cursor_25 | 0);
                _cursor_25 = _cursor_25 + 1 | 0;
                if (_next_char_56 < 65) {
                  if (_next_char_56 >= 48 && _next_char_56 <= 57) {
                    _labelled_block_result$2 = undefined;
                    break _L$3;
                  } else {
                    _labelled_block_result = undefined;
                    break _L$2;
                  }
                } else {
                  if (_next_char_56 > 70) {
                    if (_next_char_56 >= 97 && _next_char_56 <= 102) {
                      _labelled_block_result$2 = undefined;
                      break _L$3;
                    } else {
                      _labelled_block_result = undefined;
                      break _L$2;
                    }
                  } else {
                    _labelled_block_result$2 = undefined;
                    break _L$3;
                  }
                }
              } else {
                _labelled_block_result = undefined;
                break _L$2;
              }
            }
            _accept_state_28 = 6;
            _match_end_29 = _cursor_25;
            _labelled_block_result = undefined;
            break _L$2;
          }
          const _bind$2 = _accept_state_28;
          switch (_bind$2) {
            case 0: {
              break _L;
            }
            case 6: {
              const s = _M0MPC16string10StringView12unsafe__view(view, _start_26, _match_end_29);
              const rest = _M0MPC16string10StringView12unsafe__view(view, _match_end_29, _input_end_27);
              const end = at + (s.end - s.start | 0) | 0;
              _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit6escape);
              _tmp = end;
              _tmp$2 = rest;
              continue _L;
            }
            case 4: {
              const rest$2 = _M0MPC16string10StringView12unsafe__view(view, _match_end_29, _input_end_27);
              _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, at + 2 | 0, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit6escape);
              _tmp = at + 2 | 0;
              _tmp$2 = rest$2;
              const _p$2 = _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit3Lex13Interpolation__;
              _tmp$3 = new _M0DTPC14list4ListGRP48bobzhang17codemirror_2dlang6syntax7moonbit3LexE4More(_p$2, modes);
              continue _L;
            }
            case 3: {
              const s$2 = _M0MPC16string10StringView12unsafe__view(view, _start_26, _match_end_29);
              const rest$3 = _M0MPC16string10StringView12unsafe__view(view, _match_end_29, _input_end_27);
              const end$2 = at + (s$2.end - s$2.start | 0) | 0;
              _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end$2, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit6escape);
              _tmp = end$2;
              _tmp$2 = rest$3;
              continue _L;
            }
            case 1: {
              const rest$4 = _M0MPC16string10StringView12unsafe__view(view, _match_end_29, _input_end_27);
              _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, at + 1 | 0, _tag);
              _tmp = at + 1 | 0;
              _tmp$2 = rest$4;
              _tmp$3 = _tail;
              continue _L;
            }
            case 5: {
              const s$3 = _M0MPC16string10StringView12unsafe__view(view, _start_26, _match_end_29);
              const rest$5 = _M0MPC16string10StringView12unsafe__view(view, _match_end_29, _input_end_27);
              const end$3 = at + (s$3.end - s$3.start | 0) | 0;
              _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end$3, _tag);
              _tmp = end$3;
              _tmp$2 = rest$5;
              continue _L;
            }
            case 2: {
              const _bind$3 = _match_end_29 - _start_26 | 0;
              let c;
              switch (_bind$3) {
                case 1: {
                  c = view.str.charCodeAt(view.start + _start_26 | 0);
                  break;
                }
                case 2: {
                  c = (view.str.charCodeAt(view.start + _start_26 | 0) - 55296 << 10 | (view.str.charCodeAt(view.start + (_start_26 + 1 | 0) | 0) - 56320 | 0)) + 65536 | 0;
                  break;
                }
                default: {
                  c = $panic();
                }
              }
              const rest$6 = _M0MPC16string10StringView12unsafe__view(view, _match_end_29, _input_end_27);
              const _p$3 = c;
              const end$4 = at + (_p$3 <= 65535 ? 1 : 2) | 0;
              _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end$4, _tag);
              _tmp = end$4;
              _tmp$2 = rest$6;
              continue _L;
            }
            default: {
              $panic();
            }
          }
          break;
        }
        case 2: {
          let _cursor_112 = 0;
          const _input_end_114 = view.end - view.start | 0;
          const _start_113 = _cursor_112;
          let _accept_state_115 = -1;
          let _match_end_116 = -1;
          let _labelled_block_result$2;
          _L$3: {
            let _labelled_block_result$3;
            _L$4: {
              let _labelled_block_result$4;
              _L$5: {
                let _labelled_block_result$5;
                _L$6: {
                  if (_cursor_112 < _input_end_114) {
                    const _next_char_138 = view.str.charCodeAt(view.start + _cursor_112 | 0);
                    _cursor_112 = _cursor_112 + 1 | 0;
                    if (_next_char_138 < 55296) {
                      if (_next_char_138 === 92) {
                        _accept_state_115 = 1;
                        _match_end_116 = _cursor_112;
                        if (_cursor_112 < _input_end_114) {
                          const _next_char_136 = view.str.charCodeAt(view.start + _cursor_112 | 0);
                          _cursor_112 = _cursor_112 + 1 | 0;
                          if (_next_char_136 < 121) {
                            if (_next_char_136 < 117) {
                              if (_next_char_136 === 111) {
                                _accept_state_115 = 2;
                                _match_end_116 = _cursor_112;
                                if ((_cursor_112 + 2 | 0) < _input_end_114) {
                                  const _next_char_123 = view.str.charCodeAt(view.start + _cursor_112 | 0);
                                  _cursor_112 = _cursor_112 + 1 | 0;
                                  if (_next_char_123 >= 48 && _next_char_123 <= 51) {
                                    const _next_char_122 = view.str.charCodeAt(view.start + _cursor_112 | 0);
                                    _cursor_112 = _cursor_112 + 1 | 0;
                                    if (_next_char_122 >= 48 && _next_char_122 <= 55) {
                                      const _next_char_121 = view.str.charCodeAt(view.start + _cursor_112 | 0);
                                      _cursor_112 = _cursor_112 + 1 | 0;
                                      if (_next_char_121 >= 48 && _next_char_121 <= 55) {
                                        _labelled_block_result$3 = undefined;
                                        break _L$4;
                                      } else {
                                        _labelled_block_result$2 = undefined;
                                        break _L$3;
                                      }
                                    } else {
                                      _labelled_block_result$2 = undefined;
                                      break _L$3;
                                    }
                                  } else {
                                    _labelled_block_result$2 = undefined;
                                    break _L$3;
                                  }
                                } else {
                                  _labelled_block_result$2 = undefined;
                                  break _L$3;
                                }
                              } else {
                                _labelled_block_result$3 = undefined;
                                break _L$4;
                              }
                            } else {
                              if (_next_char_136 > 117) {
                                if (_next_char_136 < 120) {
                                  _labelled_block_result$3 = undefined;
                                  break _L$4;
                                } else {
                                  _accept_state_115 = 2;
                                  _match_end_116 = _cursor_112;
                                  if (_cursor_112 < _input_end_114) {
                                    const _next_char_134 = view.str.charCodeAt(view.start + _cursor_112 | 0);
                                    _cursor_112 = _cursor_112 + 1 | 0;
                                    if (_next_char_134 < 65) {
                                      if (_next_char_134 >= 48 && _next_char_134 <= 57) {
                                        _labelled_block_result$4 = undefined;
                                        break _L$5;
                                      } else {
                                        _labelled_block_result$2 = undefined;
                                        break _L$3;
                                      }
                                    } else {
                                      if (_next_char_134 > 70) {
                                        if (_next_char_134 >= 97 && _next_char_134 <= 102) {
                                          _labelled_block_result$4 = undefined;
                                          break _L$5;
                                        } else {
                                          _labelled_block_result$2 = undefined;
                                          break _L$3;
                                        }
                                      } else {
                                        _labelled_block_result$4 = undefined;
                                        break _L$5;
                                      }
                                    }
                                  } else {
                                    _labelled_block_result$2 = undefined;
                                    break _L$3;
                                  }
                                }
                              } else {
                                _accept_state_115 = 2;
                                _match_end_116 = _cursor_112;
                                if ((_cursor_112 + 1 | 0) < _input_end_114) {
                                  let _labelled_block_result$6;
                                  _L$7: {
                                    const _next_char_132 = view.str.charCodeAt(view.start + _cursor_112 | 0);
                                    _cursor_112 = _cursor_112 + 1 | 0;
                                    if (_next_char_132 < 71) {
                                      if (_next_char_132 < 58) {
                                        if (_next_char_132 < 48) {
                                          _labelled_block_result$2 = undefined;
                                          break _L$3;
                                        } else {
                                          _labelled_block_result$6 = undefined;
                                          break _L$7;
                                        }
                                      } else {
                                        if (_next_char_132 > 64) {
                                          _labelled_block_result$6 = undefined;
                                          break _L$7;
                                        } else {
                                          _labelled_block_result$2 = undefined;
                                          break _L$3;
                                        }
                                      }
                                    } else {
                                      if (_next_char_132 > 96) {
                                        if (_next_char_132 < 123) {
                                          if (_next_char_132 < 103) {
                                            _labelled_block_result$6 = undefined;
                                            break _L$7;
                                          } else {
                                            _labelled_block_result$2 = undefined;
                                            break _L$3;
                                          }
                                        } else {
                                          if (_next_char_132 > 123) {
                                            _labelled_block_result$2 = undefined;
                                            break _L$3;
                                          } else {
                                            let _labelled_block_result$7;
                                            _L$8: {
                                              const _next_char_130 = view.str.charCodeAt(view.start + _cursor_112 | 0);
                                              _cursor_112 = _cursor_112 + 1 | 0;
                                              if (_next_char_130 < 65) {
                                                if (_next_char_130 >= 48 && _next_char_130 <= 57) {
                                                  _labelled_block_result$7 = undefined;
                                                  break _L$8;
                                                } else {
                                                  _labelled_block_result$2 = undefined;
                                                  break _L$3;
                                                }
                                              } else {
                                                if (_next_char_130 > 70) {
                                                  if (_next_char_130 >= 97 && _next_char_130 <= 102) {
                                                    _labelled_block_result$7 = undefined;
                                                    break _L$8;
                                                  } else {
                                                    _labelled_block_result$2 = undefined;
                                                    break _L$3;
                                                  }
                                                } else {
                                                  _labelled_block_result$7 = undefined;
                                                  break _L$8;
                                                }
                                              }
                                            }
                                            while (true) {
                                              if (_cursor_112 < _input_end_114) {
                                                let _labelled_block_result$8;
                                                _L$9: {
                                                  const _next_char_128 = view.str.charCodeAt(view.start + _cursor_112 | 0);
                                                  _cursor_112 = _cursor_112 + 1 | 0;
                                                  if (_next_char_128 < 71) {
                                                    if (_next_char_128 < 58) {
                                                      if (_next_char_128 < 48) {
                                                        _labelled_block_result$2 = undefined;
                                                        break _L$3;
                                                      } else {
                                                        _labelled_block_result$8 = undefined;
                                                        break _L$9;
                                                      }
                                                    } else {
                                                      if (_next_char_128 > 64) {
                                                        _labelled_block_result$8 = undefined;
                                                        break _L$9;
                                                      } else {
                                                        _labelled_block_result$2 = undefined;
                                                        break _L$3;
                                                      }
                                                    }
                                                  } else {
                                                    if (_next_char_128 > 96) {
                                                      if (_next_char_128 < 125) {
                                                        if (_next_char_128 < 103) {
                                                          _labelled_block_result$8 = undefined;
                                                          break _L$9;
                                                        } else {
                                                          _labelled_block_result$2 = undefined;
                                                          break _L$3;
                                                        }
                                                      } else {
                                                        if (_next_char_128 > 125) {
                                                          _labelled_block_result$2 = undefined;
                                                          break _L$3;
                                                        } else {
                                                          _labelled_block_result$3 = undefined;
                                                          break _L$4;
                                                        }
                                                      }
                                                    } else {
                                                      _labelled_block_result$2 = undefined;
                                                      break _L$3;
                                                    }
                                                  }
                                                }
                                                continue;
                                              } else {
                                                _labelled_block_result$2 = undefined;
                                                break _L$3;
                                              }
                                            }
                                          }
                                        }
                                      } else {
                                        _labelled_block_result$2 = undefined;
                                        break _L$3;
                                      }
                                    }
                                  }
                                  if ((_cursor_112 + 1 | 0) < _input_end_114) {
                                    let _labelled_block_result$7;
                                    _L$8: {
                                      const _next_char_125 = view.str.charCodeAt(view.start + _cursor_112 | 0);
                                      _cursor_112 = _cursor_112 + 1 | 0;
                                      if (_next_char_125 < 65) {
                                        if (_next_char_125 >= 48 && _next_char_125 <= 57) {
                                          _labelled_block_result$7 = undefined;
                                          break _L$8;
                                        } else {
                                          _labelled_block_result$2 = undefined;
                                          break _L$3;
                                        }
                                      } else {
                                        if (_next_char_125 > 70) {
                                          if (_next_char_125 >= 97 && _next_char_125 <= 102) {
                                            _labelled_block_result$7 = undefined;
                                            break _L$8;
                                          } else {
                                            _labelled_block_result$2 = undefined;
                                            break _L$3;
                                          }
                                        } else {
                                          _labelled_block_result$7 = undefined;
                                          break _L$8;
                                        }
                                      }
                                    }
                                    const _next_char_124 = view.str.charCodeAt(view.start + _cursor_112 | 0);
                                    _cursor_112 = _cursor_112 + 1 | 0;
                                    if (_next_char_124 < 65) {
                                      if (_next_char_124 >= 48 && _next_char_124 <= 57) {
                                        _labelled_block_result$4 = undefined;
                                        break _L$5;
                                      } else {
                                        _labelled_block_result$2 = undefined;
                                        break _L$3;
                                      }
                                    } else {
                                      if (_next_char_124 > 70) {
                                        if (_next_char_124 >= 97 && _next_char_124 <= 102) {
                                          _labelled_block_result$4 = undefined;
                                          break _L$5;
                                        } else {
                                          _labelled_block_result$2 = undefined;
                                          break _L$3;
                                        }
                                      } else {
                                        _labelled_block_result$4 = undefined;
                                        break _L$5;
                                      }
                                    }
                                  } else {
                                    _labelled_block_result$2 = undefined;
                                    break _L$3;
                                  }
                                } else {
                                  _labelled_block_result$2 = undefined;
                                  break _L$3;
                                }
                              }
                            }
                          } else {
                            if (_next_char_136 > 122) {
                              if (_next_char_136 < 55296) {
                                if (_next_char_136 < 124) {
                                  _accept_state_115 = 3;
                                  _match_end_116 = _cursor_112;
                                  _labelled_block_result$2 = undefined;
                                  break _L$3;
                                } else {
                                  _labelled_block_result$3 = undefined;
                                  break _L$4;
                                }
                              } else {
                                if (_next_char_136 > 56319) {
                                  if (_next_char_136 < 57344) {
                                    _labelled_block_result$2 = undefined;
                                    break _L$3;
                                  } else {
                                    _labelled_block_result$3 = undefined;
                                    break _L$4;
                                  }
                                } else {
                                  if (_cursor_112 < _input_end_114) {
                                    const _next_char_135 = view.str.charCodeAt(view.start + _cursor_112 | 0);
                                    _cursor_112 = _cursor_112 + 1 | 0;
                                    if (_next_char_135 >= 56320 && _next_char_135 <= 57343) {
                                      _labelled_block_result$3 = undefined;
                                      break _L$4;
                                    } else {
                                      _labelled_block_result$2 = undefined;
                                      break _L$3;
                                    }
                                  } else {
                                    _labelled_block_result$2 = undefined;
                                    break _L$3;
                                  }
                                }
                              }
                            } else {
                              _labelled_block_result$3 = undefined;
                              break _L$4;
                            }
                          }
                        } else {
                          _labelled_block_result$2 = undefined;
                          break _L$3;
                        }
                      } else {
                        _labelled_block_result$5 = undefined;
                        break _L$6;
                      }
                    } else {
                      if (_next_char_138 > 56319) {
                        if (_next_char_138 < 57344) {
                          _labelled_block_result$2 = undefined;
                          break _L$3;
                        } else {
                          _labelled_block_result$5 = undefined;
                          break _L$6;
                        }
                      } else {
                        if (_cursor_112 < _input_end_114) {
                          const _next_char_137 = view.str.charCodeAt(view.start + _cursor_112 | 0);
                          _cursor_112 = _cursor_112 + 1 | 0;
                          if (_next_char_137 >= 56320 && _next_char_137 <= 57343) {
                            _labelled_block_result$5 = undefined;
                            break _L$6;
                          } else {
                            _labelled_block_result$2 = undefined;
                            break _L$3;
                          }
                        } else {
                          _labelled_block_result$2 = undefined;
                          break _L$3;
                        }
                      }
                    }
                  } else {
                    _accept_state_115 = 0;
                    _match_end_116 = _cursor_112;
                    _labelled_block_result$2 = undefined;
                    break _L$3;
                  }
                }
                while (true) {
                  _accept_state_115 = 4;
                  _match_end_116 = _cursor_112;
                  if (_cursor_112 < _input_end_114) {
                    let _labelled_block_result$6;
                    _L$7: {
                      const _next_char_140 = view.str.charCodeAt(view.start + _cursor_112 | 0);
                      _cursor_112 = _cursor_112 + 1 | 0;
                      if (_next_char_140 === 92) {
                        _labelled_block_result$2 = undefined;
                        break _L$3;
                      } else {
                        _labelled_block_result$6 = undefined;
                        break _L$7;
                      }
                    }
                    continue;
                  } else {
                    _labelled_block_result$2 = undefined;
                    break _L$3;
                  }
                }
              }
              if (_cursor_112 < _input_end_114) {
                const _next_char_142 = view.str.charCodeAt(view.start + _cursor_112 | 0);
                _cursor_112 = _cursor_112 + 1 | 0;
                if (_next_char_142 < 65) {
                  if (_next_char_142 >= 48 && _next_char_142 <= 57) {
                    _labelled_block_result$3 = undefined;
                    break _L$4;
                  } else {
                    _labelled_block_result$2 = undefined;
                    break _L$3;
                  }
                } else {
                  if (_next_char_142 > 70) {
                    if (_next_char_142 >= 97 && _next_char_142 <= 102) {
                      _labelled_block_result$3 = undefined;
                      break _L$4;
                    } else {
                      _labelled_block_result$2 = undefined;
                      break _L$3;
                    }
                  } else {
                    _labelled_block_result$3 = undefined;
                    break _L$4;
                  }
                }
              } else {
                _labelled_block_result$2 = undefined;
                break _L$3;
              }
            }
            _accept_state_115 = 2;
            _match_end_116 = _cursor_112;
            _labelled_block_result$2 = undefined;
            break _L$3;
          }
          const _bind$4 = _accept_state_115;
          switch (_bind$4) {
            case 0: {
              break _L;
            }
            case 3: {
              const rest$7 = _M0MPC16string10StringView12unsafe__view(view, _match_end_116, _input_end_114);
              _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, at + 2 | 0, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit6escape);
              _tmp = at + 2 | 0;
              _tmp$2 = rest$7;
              const _p$4 = _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit3Lex13Interpolation__;
              _tmp$3 = new _M0DTPC14list4ListGRP48bobzhang17codemirror_2dlang6syntax7moonbit3LexE4More(_p$4, modes);
              continue _L;
            }
            case 2: {
              const s$4 = _M0MPC16string10StringView12unsafe__view(view, _start_113, _match_end_116);
              const rest$8 = _M0MPC16string10StringView12unsafe__view(view, _match_end_116, _input_end_114);
              const end$5 = at + (s$4.end - s$4.start | 0) | 0;
              _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end$5, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit6escape);
              _tmp = end$5;
              _tmp$2 = rest$8;
              continue _L;
            }
            case 4: {
              const s$5 = _M0MPC16string10StringView12unsafe__view(view, _start_113, _match_end_116);
              const rest$9 = _M0MPC16string10StringView12unsafe__view(view, _match_end_116, _input_end_114);
              const end$6 = at + (s$5.end - s$5.start | 0) | 0;
              _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end$6, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit6string);
              _tmp = end$6;
              _tmp$2 = rest$9;
              continue _L;
            }
            case 1: {
              const _bind$5 = _match_end_116 - _start_113 | 0;
              let c$2;
              switch (_bind$5) {
                case 1: {
                  c$2 = view.str.charCodeAt(view.start + _start_113 | 0);
                  break;
                }
                case 2: {
                  c$2 = (view.str.charCodeAt(view.start + _start_113 | 0) - 55296 << 10 | (view.str.charCodeAt(view.start + (_start_113 + 1 | 0) | 0) - 56320 | 0)) + 65536 | 0;
                  break;
                }
                default: {
                  c$2 = $panic();
                }
              }
              const rest$10 = _M0MPC16string10StringView12unsafe__view(view, _match_end_116, _input_end_114);
              const _p$5 = c$2;
              const end$7 = at + (_p$5 <= 65535 ? 1 : 2) | 0;
              _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end$7, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit6string);
              _tmp = end$7;
              _tmp$2 = rest$10;
              continue _L;
            }
            default: {
              $panic();
            }
          }
          break;
        }
        default: {
          const _tail$2 = _More._1;
          let _cursor_225 = 0;
          const _input_end_227 = view.end - view.start | 0;
          const _start_226 = _cursor_225;
          let _accept_state_228 = -1;
          let _match_end_229 = -1;
          let _state_230 = 2773;
          let _labelled_block_result$3;
          _L$4: {
            let _start_226_match_end3;
            let s$6;
            _L$5: {
              let _start_226_match_end6;
              let s$7;
              _L$6: {
                let _start_226_match_end9;
                let s$8;
                _L$7: {
                  let _start_226_match_end10;
                  let s$9;
                  _L$8: {
                    let _start_226_match_end13;
                    let s$10;
                    _L$9: {
                      let _start_226_match_end14;
                      let s$11;
                      _L$10: {
                        let _start_226_match_end15;
                        let s$12;
                        _L$11: {
                          let _start_226_match_end19;
                          let _labelled_block_result$4;
                          _L$12: {
                            let _start_226_match_end22;
                            let c$3;
                            _L$13: {
                              while (true) {
                                if (_state_230 !== 4307) {
                                  if (_state_230 < 2773) {
                                    _accept_state_228 = _state_230;
                                    _match_end_229 = _cursor_225;
                                  }
                                  const _tmp$4 = _state_230;
                                  let _next_char_233;
                                  if (_cursor_225 < _input_end_227) {
                                    const _char_232 = view.str.charCodeAt(view.start + _cursor_225 | 0);
                                    _cursor_225 = _cursor_225 + 1 | 0;
                                    _next_char_233 = _char_232;
                                  } else {
                                    _next_char_233 = -1;
                                  }
                                  const _p$6 = _tmp$4 + (_next_char_233 < 126 ? (_next_char_233 < 69 ? (_next_char_233 < 45 ? (_next_char_233 < 34 ? (_next_char_233 < 11 ? (_next_char_233 < 9 ? (_next_char_233 < 0 ? 0 : 1) : _next_char_233 > 9 ? 1 : 2) : _next_char_233 > 12 ? (_next_char_233 < 32 ? 1 : _next_char_233 > 32 ? 3 : 2) : 2) : _next_char_233 > 34 ? (_next_char_233 < 40 ? (_next_char_233 < 37 ? (_next_char_233 < 36 ? 5 : 6) : _next_char_233 > 38 ? 7 : 3) : _next_char_233 > 41 ? (_next_char_233 < 43 ? 3 : _next_char_233 > 43 ? 8 : 9) : 8) : 4) : _next_char_233 > 45 ? (_next_char_233 < 60 ? (_next_char_233 < 50 ? (_next_char_233 < 48 ? (_next_char_233 < 47 ? 11 : 12) : _next_char_233 > 48 ? 14 : 13) : _next_char_233 > 55 ? (_next_char_233 < 58 ? 16 : _next_char_233 > 58 ? 8 : 17) : 15) : _next_char_233 > 60 ? (_next_char_233 < 64 ? (_next_char_233 < 62 ? 19 : _next_char_233 > 62 ? 3 : 20) : _next_char_233 > 64 ? (_next_char_233 < 66 ? 22 : _next_char_233 > 66 ? 22 : 23) : 21) : 18) : 10) : _next_char_233 > 69 ? (_next_char_233 < 96 ? (_next_char_233 < 85 ? (_next_char_233 < 78 ? (_next_char_233 < 76 ? (_next_char_233 < 71 ? 25 : 26) : _next_char_233 > 76 ? 26 : 27) : _next_char_233 > 78 ? (_next_char_233 < 80 ? 29 : _next_char_233 > 80 ? 26 : 30) : 28) : _next_char_233 > 85 ? (_next_char_233 < 92 ? (_next_char_233 < 89 ? (_next_char_233 < 88 ? 26 : 32) : _next_char_233 > 90 ? 33 : 26) : _next_char_233 > 92 ? (_next_char_233 < 94 ? 35 : _next_char_233 > 94 ? 36 : 3) : 34) : 31) : _next_char_233 > 96 ? (_next_char_233 < 113 ? (_next_char_233 < 102 ? (_next_char_233 < 99 ? (_next_char_233 < 98 ? 22 : 37) : _next_char_233 > 100 ? 38 : 22) : _next_char_233 > 102 ? (_next_char_233 < 111 ? 26 : _next_char_233 > 111 ? 30 : 29) : 22) : _next_char_233 > 113 ? (_next_char_233 < 121 ? (_next_char_233 < 115 ? 39 : _next_char_233 > 119 ? 32 : 26) : _next_char_233 > 122 ? (_next_char_233 < 124 ? 40 : _next_char_233 > 124 ? 42 : 41) : 26) : 26) : 1) : 24) : _next_char_233 > 126 ? (_next_char_233 < 12736 ? (_next_char_233 < 8288 ? (_next_char_233 < 5760 ? (_next_char_233 < 174 ? (_next_char_233 < 161 ? (_next_char_233 < 160 ? 1 : 2) : _next_char_233 > 172 ? 1 : 43) : _next_char_233 > 687 ? (_next_char_233 < 4352 ? 1 : _next_char_233 > 4607 ? 1 : 43) : 43) : _next_char_233 > 5760 ? (_next_char_233 < 8203 ? (_next_char_233 < 7936 ? (_next_char_233 < 7680 ? 1 : 43) : _next_char_233 > 8191 ? 2 : 1) : _next_char_233 > 8238 ? (_next_char_233 < 8240 ? 2 : _next_char_233 > 8286 ? 2 : 1) : 1) : 2) : _next_char_233 > 8303 ? (_next_char_233 < 8707 ? (_next_char_233 < 8594 ? (_next_char_233 < 8528 ? (_next_char_233 < 8352 ? 43 : 1) : _next_char_233 > 8591 ? 1 : 43) : _next_char_233 > 8594 ? (_next_char_233 < 8704 ? 1 : _next_char_233 > 8704 ? 1 : 44) : 44) : _next_char_233 > 8707 ? (_next_char_233 < 12272 ? (_next_char_233 < 11904 ? 1 : _next_char_233 > 12031 ? 1 : 43) : _next_char_233 > 12287 ? (_next_char_233 < 12289 ? 2 : _next_char_233 > 12543 ? 1 : 43) : 43) : 44) : 1) : _next_char_233 > 40959 ? (_next_char_233 < 56320 ? (_next_char_233 < 55418 ? (_next_char_233 < 55359 ? (_next_char_233 < 55296 ? (_next_char_233 < 44032 ? 1 : 43) : _next_char_233 > 55355 ? 46 : 45) : _next_char_233 > 55359 ? (_next_char_233 < 55401 ? 46 : _next_char_233 > 55401 ? 46 : 47) : 45) : _next_char_233 > 55418 ? (_next_char_233 < 55432 ? (_next_char_233 < 55423 ? (_next_char_233 < 55422 ? 45 : 49) : _next_char_233 > 55423 ? 46 : 45) : _next_char_233 > 55432 ? (_next_char_233 < 56128 ? 45 : _next_char_233 > 56128 ? 45 : 51) : 50) : 48) : _next_char_233 > 56575 ? (_next_char_233 < 63744 ? (_next_char_233 < 57088 ? (_next_char_233 < 56864 ? (_next_char_233 < 56816 ? 53 : 52) : _next_char_233 > 57055 ? 55 : 54) : _next_char_233 > 57263 ? (_next_char_233 < 57328 ? 56 : _next_char_233 > 57343 ? 1 : 57) : 54) : _next_char_233 > 64255 ? (_next_char_233 < 65072 ? (_next_char_233 < 65024 ? 1 : _next_char_233 > 65039 ? 1 : 43) : _next_char_233 > 65103 ? (_next_char_233 < 65279 ? 1 : _next_char_233 > 65279 ? 1 : 2) : 43) : 43) : 52) : 43) : 3) | 0;
                                  _state_230 = _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17lex__line_2einnerN25_2atransition__table__234S3519[_p$6];
                                  continue;
                                } else {
                                  break;
                                }
                              }
                              const _bind$6 = _accept_state_228;
                              switch (_bind$6) {
                                case 0: {
                                  break _L;
                                }
                                case 59: {
                                  const _tmp$4 = _match_end_229;
                                  const _bind$7 = _match_end_229 - _start_226 | 0;
                                  let _tmp$5;
                                  switch (_bind$7) {
                                    case 1: {
                                      _tmp$5 = view.str.charCodeAt(view.start + _start_226 | 0);
                                      break;
                                    }
                                    case 2: {
                                      _tmp$5 = (view.str.charCodeAt(view.start + _start_226 | 0) - 55296 << 10 | (view.str.charCodeAt(view.start + (_start_226 + 1 | 0) | 0) - 56320 | 0)) + 65536 | 0;
                                      break;
                                    }
                                    default: {
                                      _tmp$5 = $panic();
                                    }
                                  }
                                  _start_226_match_end22 = _tmp$4;
                                  c$3 = _tmp$5;
                                  break _L$13;
                                }
                                case 118: {
                                  const s$13 = _M0MPC16string10StringView12unsafe__view(view, _start_226, _match_end_229);
                                  const rest$11 = _M0MPC16string10StringView12unsafe__view(view, _match_end_229, _input_end_227);
                                  _tmp = at + (s$13.end - s$13.start | 0) | 0;
                                  _tmp$2 = rest$11;
                                  continue _L;
                                }
                                case 177: {
                                  _start_226_match_end15 = _match_end_229;
                                  s$12 = _M0MPC16string10StringView12unsafe__view(view, _start_226, _match_end_229);
                                  break _L$11;
                                }
                                case 236: {
                                  const s$14 = _M0MPC16string10StringView12unsafe__view(view, _start_226, _match_end_229);
                                  const rest$12 = _M0MPC16string10StringView12unsafe__view(view, _match_end_229, _input_end_227);
                                  const end$8 = at + (s$14.end - s$14.start | 0) | 0;
                                  const tag = _M0IPC16string10StringViewPB2Eq5equal(s$14, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17lex__line_2einnerN6recordS3524) ? _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit6regexp : _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit6string;
                                  _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end$8, tag);
                                  _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17lex__line_2einnerN6settleS3518(expect);
                                  _tmp = end$8;
                                  _tmp$2 = rest$12;
                                  const _p$6 = new _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit3Lex4Text(tag);
                                  _tmp$3 = new _M0DTPC14list4ListGRP48bobzhang17codemirror_2dlang6syntax7moonbit3LexE4More(_p$6, modes);
                                  continue _L;
                                }
                                case 295: {
                                  const _tmp$6 = _match_end_229;
                                  const _bind$8 = _match_end_229 - _start_226 | 0;
                                  let _tmp$7;
                                  switch (_bind$8) {
                                    case 1: {
                                      _tmp$7 = view.str.charCodeAt(view.start + _start_226 | 0);
                                      break;
                                    }
                                    case 2: {
                                      _tmp$7 = (view.str.charCodeAt(view.start + _start_226 | 0) - 55296 << 10 | (view.str.charCodeAt(view.start + (_start_226 + 1 | 0) | 0) - 56320 | 0)) + 65536 | 0;
                                      break;
                                    }
                                    default: {
                                      _tmp$7 = $panic();
                                    }
                                  }
                                  _start_226_match_end22 = _tmp$6;
                                  c$3 = _tmp$7;
                                  break _L$13;
                                }
                                case 354: {
                                  const _tmp$8 = _match_end_229;
                                  const _bind$9 = _match_end_229 - _start_226 | 0;
                                  let _tmp$9;
                                  switch (_bind$9) {
                                    case 1: {
                                      _tmp$9 = view.str.charCodeAt(view.start + _start_226 | 0);
                                      break;
                                    }
                                    case 2: {
                                      _tmp$9 = (view.str.charCodeAt(view.start + _start_226 | 0) - 55296 << 10 | (view.str.charCodeAt(view.start + (_start_226 + 1 | 0) | 0) - 56320 | 0)) + 65536 | 0;
                                      break;
                                    }
                                    default: {
                                      _tmp$9 = $panic();
                                    }
                                  }
                                  _start_226_match_end22 = _tmp$8;
                                  c$3 = _tmp$9;
                                  break _L$13;
                                }
                                case 413: {
                                  const _tmp$10 = _match_end_229;
                                  const _bind$10 = _match_end_229 - _start_226 | 0;
                                  let _tmp$11;
                                  switch (_bind$10) {
                                    case 1: {
                                      _tmp$11 = view.str.charCodeAt(view.start + _start_226 | 0);
                                      break;
                                    }
                                    case 2: {
                                      _tmp$11 = (view.str.charCodeAt(view.start + _start_226 | 0) - 55296 << 10 | (view.str.charCodeAt(view.start + (_start_226 + 1 | 0) | 0) - 56320 | 0)) + 65536 | 0;
                                      break;
                                    }
                                    default: {
                                      _tmp$11 = $panic();
                                    }
                                  }
                                  _start_226_match_end22 = _tmp$10;
                                  c$3 = _tmp$11;
                                  break _L$13;
                                }
                                case 472: {
                                  _labelled_block_result$4 = _match_end_229;
                                  break _L$12;
                                }
                                case 531: {
                                  _labelled_block_result$4 = _match_end_229;
                                  break _L$12;
                                }
                                case 590: {
                                  _start_226_match_end15 = _match_end_229;
                                  s$12 = _M0MPC16string10StringView12unsafe__view(view, _start_226, _match_end_229);
                                  break _L$11;
                                }
                                case 649: {
                                  _start_226_match_end9 = _match_end_229;
                                  s$8 = _M0MPC16string10StringView12unsafe__view(view, _start_226, _match_end_229);
                                  break _L$7;
                                }
                                case 708: {
                                  _start_226_match_end9 = _match_end_229;
                                  s$8 = _M0MPC16string10StringView12unsafe__view(view, _start_226, _match_end_229);
                                  break _L$7;
                                }
                                case 767: {
                                  const rest$13 = _M0MPC16string10StringView12unsafe__view(view, _match_end_229, _input_end_227);
                                  _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, at + 1 | 0, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit11punctuation);
                                  if (_M0IP016_24default__implPB2Eq10not__equalGRP48bobzhang17codemirror_2dlang6syntax7moonbit6ExpectE(expect.val, _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Expect12FunctionName__)) {
                                    _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17lex__line_2einnerN6settleS3518(expect);
                                  }
                                  _tmp = at + 1 | 0;
                                  _tmp$2 = rest$13;
                                  continue _L;
                                }
                                case 826: {
                                  _start_226_match_end15 = _match_end_229;
                                  s$12 = _M0MPC16string10StringView12unsafe__view(view, _start_226, _match_end_229);
                                  break _L$11;
                                }
                                case 885: {
                                  const _tmp$12 = _match_end_229;
                                  const _bind$11 = _match_end_229 - _start_226 | 0;
                                  let _tmp$13;
                                  switch (_bind$11) {
                                    case 1: {
                                      _tmp$13 = view.str.charCodeAt(view.start + _start_226 | 0);
                                      break;
                                    }
                                    case 2: {
                                      _tmp$13 = (view.str.charCodeAt(view.start + _start_226 | 0) - 55296 << 10 | (view.str.charCodeAt(view.start + (_start_226 + 1 | 0) | 0) - 56320 | 0)) + 65536 | 0;
                                      break;
                                    }
                                    default: {
                                      _tmp$13 = $panic();
                                    }
                                  }
                                  _start_226_match_end22 = _tmp$12;
                                  c$3 = _tmp$13;
                                  break _L$13;
                                }
                                case 944: {
                                  _start_226_match_end13 = _match_end_229;
                                  s$10 = _M0MPC16string10StringView12unsafe__view(view, _start_226, _match_end_229);
                                  break _L$9;
                                }
                                case 1003: {
                                  const rest$14 = _M0MPC16string10StringView12unsafe__view(view, _match_end_229, _input_end_227);
                                  _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, at + 1 | 0, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit11punctuation);
                                  const _bind$12 = expect.val;
                                  let _tmp$14;
                                  switch (_bind$12.$tag) {
                                    case 1: {
                                      _tmp$14 = _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17lex__line_2einnerN6constrS3525;
                                      break;
                                    }
                                    case 2: {
                                      const _Generics = _bind$12;
                                      const _n = _Generics._0;
                                      _tmp$14 = new _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Expect8Generics(_n + 1 | 0);
                                      break;
                                    }
                                    default: {
                                      _tmp$14 = _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Expect7Nothing__;
                                    }
                                  }
                                  expect.val = _tmp$14;
                                  _tmp = at + 1 | 0;
                                  _tmp$2 = rest$14;
                                  continue _L;
                                }
                                case 1062: {
                                  const rest$15 = _M0MPC16string10StringView12unsafe__view(view, _match_end_229, _input_end_227);
                                  _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, at + 1 | 0, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit11punctuation);
                                  const _bind$13 = expect.val;
                                  let _tmp$15;
                                  if (_bind$13.$tag === 2) {
                                    const _Generics$2 = _bind$13;
                                    const _x$2 = _Generics$2._0;
                                    if (_x$2 === 1) {
                                      _tmp$15 = _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Expect12FunctionName__;
                                    } else {
                                      _tmp$15 = new _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Expect8Generics(_x$2 - 1 | 0);
                                    }
                                  } else {
                                    _tmp$15 = _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Expect7Nothing__;
                                  }
                                  expect.val = _tmp$15;
                                  _tmp = at + 1 | 0;
                                  _tmp$2 = rest$15;
                                  continue _L;
                                }
                                case 1121: {
                                  _start_226_match_end13 = _match_end_229;
                                  s$10 = _M0MPC16string10StringView12unsafe__view(view, _start_226, _match_end_229);
                                  break _L$9;
                                }
                                case 1180: {
                                  _start_226_match_end13 = _match_end_229;
                                  s$10 = _M0MPC16string10StringView12unsafe__view(view, _start_226, _match_end_229);
                                  break _L$9;
                                }
                                case 1239: {
                                  const rest$16 = _M0MPC16string10StringView12unsafe__view(view, _match_end_229, _input_end_227);
                                  _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, at + 1 | 0, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit11punctuation);
                                  _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17lex__line_2einnerN6settleS3518(expect);
                                  _L$14: {
                                    _L$15: {
                                      switch (_x.$tag) {
                                        case 3: {
                                          break _L$15;
                                        }
                                        case 4: {
                                          break _L$15;
                                        }
                                      }
                                      break _L$14;
                                    }
                                    _tmp = at + 1 | 0;
                                    _tmp$2 = rest$16;
                                    const _p$7 = _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit3Lex18InterpolationBrace__;
                                    _tmp$3 = new _M0DTPC14list4ListGRP48bobzhang17codemirror_2dlang6syntax7moonbit3LexE4More(_p$7, modes);
                                    continue _L;
                                  }
                                  _tmp = at + 1 | 0;
                                  _tmp$2 = rest$16;
                                  continue _L;
                                }
                                case 1298: {
                                  const rest$17 = _M0MPC16string10StringView12unsafe__view(view, _match_end_229, _input_end_227);
                                  _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17lex__line_2einnerN6settleS3518(expect);
                                  if (_x.$tag === 3) {
                                    _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, at + 1 | 0, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit6escape);
                                    _tmp = at + 1 | 0;
                                    _tmp$2 = rest$17;
                                    _tmp$3 = _tail$2;
                                    continue _L;
                                  }
                                  _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, at + 1 | 0, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit11punctuation);
                                  if (_x.$tag === 4) {
                                    _tmp = at + 1 | 0;
                                    _tmp$2 = rest$17;
                                    _tmp$3 = _tail$2;
                                    continue _L;
                                  }
                                  _tmp = at + 1 | 0;
                                  _tmp$2 = rest$17;
                                  continue _L;
                                }
                                case 1357: {
                                  _start_226_match_end14 = _match_end_229;
                                  s$11 = _M0MPC16string10StringView12unsafe__view(view, _start_226, _match_end_229);
                                  break _L$10;
                                }
                                case 1416: {
                                  _start_226_match_end13 = _match_end_229;
                                  s$10 = _M0MPC16string10StringView12unsafe__view(view, _start_226, _match_end_229);
                                  break _L$9;
                                }
                                case 1475: {
                                  const s$15 = _M0MPC16string10StringView12unsafe__view(view, _start_226, _match_end_229);
                                  const rest$18 = _M0MPC16string10StringView12unsafe__view(view, _match_end_229, _input_end_227);
                                  const end$9 = at + (s$15.end - s$15.start | 0) | 0;
                                  _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end$9, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit6string);
                                  _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17lex__line_2einnerN6settleS3518(expect);
                                  _tmp = end$9;
                                  _tmp$2 = rest$18;
                                  continue _L;
                                }
                                case 1534: {
                                  const s$16 = _M0MPC16string10StringView12unsafe__view(view, _start_226, _match_end_229);
                                  const rest$19 = _M0MPC16string10StringView12unsafe__view(view, _match_end_229, _input_end_227);
                                  const end$10 = at + (s$16.end - s$16.start | 0) | 0;
                                  _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end$10, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit4meta);
                                  _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17lex__line_2einnerN6settleS3518(expect);
                                  _tmp = end$10;
                                  _tmp$2 = rest$19;
                                  continue _L;
                                }
                                case 1593: {
                                  _start_226_match_end15 = _match_end_229;
                                  s$12 = _M0MPC16string10StringView12unsafe__view(view, _start_226, _match_end_229);
                                  break _L$11;
                                }
                                case 1652: {
                                  _start_226_match_end10 = _match_end_229;
                                  s$9 = _M0MPC16string10StringView12unsafe__view(view, _start_226, _match_end_229);
                                  break _L$8;
                                }
                                case 1711: {
                                  _start_226_match_end9 = _match_end_229;
                                  s$8 = _M0MPC16string10StringView12unsafe__view(view, _start_226, _match_end_229);
                                  break _L$7;
                                }
                                case 1770: {
                                  _start_226_match_end9 = _match_end_229;
                                  s$8 = _M0MPC16string10StringView12unsafe__view(view, _start_226, _match_end_229);
                                  break _L$7;
                                }
                                case 1829: {
                                  _start_226_match_end10 = _match_end_229;
                                  s$9 = _M0MPC16string10StringView12unsafe__view(view, _start_226, _match_end_229);
                                  break _L$8;
                                }
                                case 1888: {
                                  _start_226_match_end10 = _match_end_229;
                                  s$9 = _M0MPC16string10StringView12unsafe__view(view, _start_226, _match_end_229);
                                  break _L$8;
                                }
                                case 1947: {
                                  _start_226_match_end9 = _match_end_229;
                                  s$8 = _M0MPC16string10StringView12unsafe__view(view, _start_226, _match_end_229);
                                  break _L$7;
                                }
                                case 2006: {
                                  _start_226_match_end10 = _match_end_229;
                                  s$9 = _M0MPC16string10StringView12unsafe__view(view, _start_226, _match_end_229);
                                  break _L$8;
                                }
                                case 2065: {
                                  _start_226_match_end9 = _match_end_229;
                                  s$8 = _M0MPC16string10StringView12unsafe__view(view, _start_226, _match_end_229);
                                  break _L$7;
                                }
                                case 2124: {
                                  _start_226_match_end9 = _match_end_229;
                                  s$8 = _M0MPC16string10StringView12unsafe__view(view, _start_226, _match_end_229);
                                  break _L$7;
                                }
                                case 2183: {
                                  _start_226_match_end3 = _match_end_229;
                                  s$6 = _M0MPC16string10StringView12unsafe__view(view, _start_226, _match_end_229);
                                  break _L$5;
                                }
                                case 2242: {
                                  _start_226_match_end3 = _match_end_229;
                                  s$6 = _M0MPC16string10StringView12unsafe__view(view, _start_226, _match_end_229);
                                  break _L$5;
                                }
                                case 2301: {
                                  const s$17 = _M0MPC16string10StringView12unsafe__view(view, _start_226, _match_end_229);
                                  const rest$20 = _M0MPC16string10StringView12unsafe__view(view, _match_end_229, _input_end_227);
                                  const end$11 = at + (s$17.end - s$17.start | 0) | 0;
                                  _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end$11, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit12doc__comment);
                                  _tmp = end$11;
                                  _tmp$2 = rest$20;
                                  continue _L;
                                }
                                case 2360: {
                                  _start_226_match_end14 = _match_end_229;
                                  s$11 = _M0MPC16string10StringView12unsafe__view(view, _start_226, _match_end_229);
                                  break _L$10;
                                }
                                case 2419: {
                                  const s$18 = _M0MPC16string10StringView12unsafe__view(view, _start_226, _match_end_229);
                                  const rest$21 = _M0MPC16string10StringView12unsafe__view(view, _match_end_229, _input_end_227);
                                  const end$12 = at + (s$18.end - s$18.start | 0) | 0;
                                  _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, at + 1 | 0, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit11punctuation);
                                  _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at + 1 | 0, end$12, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit6number);
                                  _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17lex__line_2einnerN6settleS3518(expect);
                                  _tmp = end$12;
                                  _tmp$2 = rest$21;
                                  continue _L;
                                }
                                case 2478: {
                                  _start_226_match_end14 = _match_end_229;
                                  s$11 = _M0MPC16string10StringView12unsafe__view(view, _start_226, _match_end_229);
                                  break _L$10;
                                }
                                case 2537: {
                                  const rest$22 = _M0MPC16string10StringView12unsafe__view(view, _match_end_229, _input_end_227);
                                  _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, at + 2 | 0, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit6string);
                                  _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17lex__line_2einnerN6settleS3518(expect);
                                  _tmp = at + 2 | 0;
                                  _tmp$2 = rest$22;
                                  const _p$7 = _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit3Lex13MultilineText__;
                                  _tmp$3 = new _M0DTPC14list4ListGRP48bobzhang17codemirror_2dlang6syntax7moonbit3LexE4More(_p$7, modes);
                                  continue _L;
                                }
                                case 2596: {
                                  _start_226_match_end6 = _match_end_229;
                                  s$7 = _M0MPC16string10StringView12unsafe__view(view, _start_226, _match_end_229);
                                  break _L$6;
                                }
                                case 2655: {
                                  const s$19 = _M0MPC16string10StringView12unsafe__view(view, _start_226, _match_end_229);
                                  const rest$23 = _M0MPC16string10StringView12unsafe__view(view, _match_end_229, _input_end_227);
                                  if (stop_at_raw) {
                                    raw = at;
                                    break _L;
                                  }
                                  const end$13 = at + (s$19.end - s$19.start | 0) | 0;
                                  _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end$13, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit6string);
                                  _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17lex__line_2einnerN6settleS3518(expect);
                                  _tmp = end$13;
                                  _tmp$2 = rest$23;
                                  continue _L;
                                }
                                case 2714: {
                                  _start_226_match_end6 = _match_end_229;
                                  s$7 = _M0MPC16string10StringView12unsafe__view(view, _start_226, _match_end_229);
                                  break _L$6;
                                }
                                default: {
                                  _labelled_block_result$3 = $panic();
                                  break _L$4;
                                }
                              }
                            }
                            const rest$11 = _M0MPC16string10StringView12unsafe__view(view, _start_226_match_end22, _input_end_227);
                            const _p$6 = c$3;
                            const end$8 = at + (_p$6 <= 65535 ? 1 : 2) | 0;
                            _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end$8, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit11punctuation);
                            _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17lex__line_2einnerN6settleS3518(expect);
                            _tmp = end$8;
                            _tmp$2 = rest$11;
                            continue _L;
                          }
                          _start_226_match_end19 = _labelled_block_result$4;
                          const rest$11 = _M0MPC16string10StringView12unsafe__view(view, _start_226_match_end19, _input_end_227);
                          _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, at + 1 | 0, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit11punctuation);
                          _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17lex__line_2einnerN6settleS3518(expect);
                          _tmp = at + 1 | 0;
                          _tmp$2 = rest$11;
                          continue _L;
                        }
                        const rest$11 = _M0MPC16string10StringView12unsafe__view(view, _start_226_match_end15, _input_end_227);
                        const end$8 = at + (s$12.end - s$12.start | 0) | 0;
                        _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end$8, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit8operator);
                        _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17lex__line_2einnerN6settleS3518(expect);
                        _tmp = end$8;
                        _tmp$2 = rest$11;
                        continue _L;
                      }
                      const rest$11 = _M0MPC16string10StringView12unsafe__view(view, _start_226_match_end14, _input_end_227);
                      const end$8 = at + (s$11.end - s$11.start | 0) | 0;
                      _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end$8, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit8operator);
                      _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17lex__line_2einnerN6settleS3518(expect);
                      _tmp = end$8;
                      _tmp$2 = rest$11;
                      continue _L;
                    }
                    const rest$11 = _M0MPC16string10StringView12unsafe__view(view, _start_226_match_end13, _input_end_227);
                    const end$8 = at + (s$10.end - s$10.start | 0) | 0;
                    let after_dot;
                    if (at > 0) {
                      let _tmp$4;
                      const _bind$6 = at - 1 | 0;
                      if (_bind$6 < 0 || _bind$6 >= (line.end - line.start | 0)) {
                        $panic();
                      }
                      if (line.str.charCodeAt(line.start + _bind$6 | 0) === 46) {
                        let _tmp$5;
                        if (at < 2) {
                          _tmp$5 = true;
                        } else {
                          const _bind$7 = at - 2 | 0;
                          if (_bind$7 < 0 || _bind$7 >= (line.end - line.start | 0)) {
                            $panic();
                          }
                          _tmp$5 = line.str.charCodeAt(line.start + _bind$7 | 0) !== 46;
                        }
                        _tmp$4 = _tmp$5;
                      } else {
                        _tmp$4 = false;
                      }
                      after_dot = _tmp$4;
                    } else {
                      after_dot = false;
                    }
                    if (!after_dot) {
                      const _bind$6 = _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit15keyword__expect(s$10);
                      if (_bind$6 === undefined) {
                      } else {
                        const _Some = _bind$6;
                        const _next = _Some;
                        if (_M0IPC16string10StringViewPB2Eq5equal(s$10, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17lex__line_2einnerN6recordS3522) && _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit8is__call(rest$11)) {
                          _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end$8, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit8function);
                          _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17lex__line_2einnerN6settleS3518(expect);
                        } else {
                          if (_M0IPC16string10StringViewPB2Eq5equal(s$10, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17lex__line_2einnerN6recordS3523) && _M0IP48bobzhang17codemirror_2dlang6syntax7moonbit6ExpectPB2Eq5equal(expect.val, _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Expect11BindingName__)) {
                            _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end$8, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit7keyword);
                          } else {
                            _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end$8, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit7keyword);
                            const _bind$7 = expect.val;
                            let _tmp$4;
                            if (_bind$7.$tag === 2) {
                              _tmp$4 = true;
                            } else {
                              _tmp$4 = false;
                            }
                            if (!_tmp$4) {
                              expect.val = _next;
                            }
                          }
                        }
                        _tmp = end$8;
                        _tmp$2 = rest$11;
                        continue _L;
                      }
                    }
                    _L$10: {
                      _L$11: {
                        const _bind$6 = expect.val;
                        switch (_bind$6.$tag) {
                          case 1: {
                            if (_M0FP48bobzhang17codemirror_2dlang6syntax7moonbit15is__capitalized(s$10)) {
                              _L$12: {
                                if ((rest$11.end - rest$11.start | 0) >= 2) {
                                  const _x$2 = rest$11.str.charCodeAt(rest$11.start);
                                  if (_x$2 === 58) {
                                    const _x$3 = rest$11.str.charCodeAt(rest$11.start + 1 | 0);
                                    if (_x$3 === 58) {
                                      _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end$8, _M0MPC16option6Option10unwrap__orGRP38bobzhang17codemirror_2dlang6syntax3TagE(_M0FP48bobzhang17codemirror_2dlang6syntax7moonbit7builtin(s$10), _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit6type__));
                                      _tmp = end$8;
                                      _tmp$2 = rest$11;
                                      continue _L;
                                    } else {
                                      break _L$12;
                                    }
                                  } else {
                                    break _L$12;
                                  }
                                } else {
                                  break _L$12;
                                }
                              }
                              break _L$11;
                            } else {
                              break _L$11;
                            }
                          }
                          case 3: {
                            _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end$8, _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3add(_M0FP48bobzhang17codemirror_2dlang6syntax7moonbit8variable, 0));
                            expect.val = _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Expect7Nothing__;
                            _tmp = end$8;
                            _tmp$2 = rest$11;
                            continue _L;
                          }
                          case 4: {
                            _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end$8, _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3add(_M0MP38bobzhang17codemirror_2dlang6syntax3Tag3add(_M0FP48bobzhang17codemirror_2dlang6syntax7moonbit8variable, 0), 3));
                            expect.val = _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Expect7Nothing__;
                            _tmp = end$8;
                            _tmp$2 = rest$11;
                            continue _L;
                          }
                          case 5: {
                            if (_M0FP48bobzhang17codemirror_2dlang6syntax7moonbit15is__capitalized(s$10)) {
                              _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end$8, _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3add(_M0FP48bobzhang17codemirror_2dlang6syntax7moonbit6type__, 0));
                              expect.val = _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Expect7Nothing__;
                              _tmp = end$8;
                              _tmp$2 = rest$11;
                              continue _L;
                            }
                            break;
                          }
                        }
                        break _L$10;
                      }
                      _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end$8, _M0MP38bobzhang17codemirror_2dlang6syntax3Tag3add(_M0FP48bobzhang17codemirror_2dlang6syntax7moonbit8function, 0));
                      expect.val = _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Expect7Nothing__;
                      _tmp = end$8;
                      _tmp$2 = rest$11;
                      continue _L;
                    }
                    _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17lex__line_2einnerN6settleS3518(expect);
                    if (!after_dot && (!_M0FP48bobzhang17codemirror_2dlang6syntax7moonbit15is__capitalized(s$10) && _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit12label__sigil(rest$11))) {
                      _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end$8 + 1 | 0, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit9attribute);
                      _tmp = end$8 + 1 | 0;
                      const _bind$6 = rest$11.str;
                      const _bind$7 = rest$11.start;
                      const _bind$8 = rest$11.end;
                      const _bind$9 = _M0MPC16string6String28unsafe__clamp__start__offset(_bind$6, _bind$7, _bind$8, 1);
                      _tmp$2 = new _M0TPC16string10StringView(_bind$6, _bind$9, _bind$8);
                      continue _L;
                    }
                    _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end$8, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit9reference(s$10, rest$11, after_dot));
                    _tmp = end$8;
                    _tmp$2 = rest$11;
                    continue _L;
                  }
                  const rest$11 = _M0MPC16string10StringView12unsafe__view(view, _start_226_match_end10, _input_end_227);
                  _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17lex__line_2einnerN6settleS3518(expect);
                  if (_M0MPC16string10StringView11has__suffix(s$9, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17lex__line_2einnerN6recordS3520) && _M0MPC16string10StringView11has__prefix(rest$11, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17lex__line_2einnerN6recordS3521)) {
                    const size = (s$9.end - s$9.start | 0) - 1 | 0;
                    _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, at + size | 0, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit6number);
                    _tmp = at + size | 0;
                    const _bind$6 = view.str;
                    const _bind$7 = view.start;
                    const _bind$8 = view.end;
                    const _bind$9 = _M0MPC16string6String28unsafe__clamp__start__offset(_bind$6, _bind$7, _bind$8, size);
                    _tmp$2 = new _M0TPC16string10StringView(_bind$6, _bind$9, _bind$8);
                    continue _L;
                  }
                  const end$8 = at + (s$9.end - s$9.start | 0) | 0;
                  _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end$8, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit6number);
                  _tmp = end$8;
                  _tmp$2 = rest$11;
                  continue _L;
                }
                const rest$11 = _M0MPC16string10StringView12unsafe__view(view, _start_226_match_end9, _input_end_227);
                const end$8 = at + (s$8.end - s$8.start | 0) | 0;
                _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end$8, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit6number);
                _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17lex__line_2einnerN6settleS3518(expect);
                _tmp = end$8;
                _tmp$2 = rest$11;
                continue _L;
              }
              const rest$11 = _M0MPC16string10StringView12unsafe__view(view, _start_226_match_end6, _input_end_227);
              const end$8 = at + (s$7.end - s$7.start | 0) | 0;
              _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end$8, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit4meta);
              _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17lex__line_2einnerN6settleS3518(expect);
              _tmp = end$8;
              _tmp$2 = rest$11;
              continue _L;
            }
            const rest$11 = _M0MPC16string10StringView12unsafe__view(view, _start_226_match_end3, _input_end_227);
            const end$8 = at + (s$6.end - s$6.start | 0) | 0;
            _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, at, end$8, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit7comment);
            const _bind$6 = _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit9directive(s$6);
            if (_bind$6 === undefined) {
            } else {
              const _Some = _bind$6;
              const _name = _Some;
              named = _name;
            }
            _tmp = end$8;
            _tmp$2 = rest$11;
            continue _L;
          }
        }
      }
    } else {
      break;
    }
    continue;
  }
  return { _0: named, _1: raw };
}
function _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit11raw__prefix(line) {
  const _bind$2 = _M0FP38bobzhang17codemirror_2dlang6syntax27leading__whitespace_2einner(line, 4);
  const _start = _bind$2._1;
  let _tmp;
  if ((_start + 1 | 0) < (line.end - line.start | 0)) {
    let _tmp$2;
    if (_start < 0 || _start >= (line.end - line.start | 0)) {
      $panic();
    }
    if (line.str.charCodeAt(line.start + _start | 0) === 35) {
      const _bind$3 = _start + 1 | 0;
      if (_bind$3 < 0 || _bind$3 >= (line.end - line.start | 0)) {
        $panic();
      }
      _tmp$2 = line.str.charCodeAt(line.start + _bind$3 | 0) === 124;
    } else {
      _tmp$2 = false;
    }
    _tmp = _tmp$2;
  } else {
    _tmp = false;
  }
  if (_tmp) {
    return _start + 2 | 0;
  } else {
    return undefined;
  }
}
function _M0MP48bobzhang17codemirror_2dlang6syntax7moonbit9Languages5embed(self, line, content, lang, inner, sink) {
  _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, content - 2 | 0, content, _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit6string);
  const _bind$2 = self.tokenizers;
  if (lang < 0 || lang >= _bind$2.len) {
    $panic();
  }
  const _tmp = _bind$2.buf[lang];
  const _bind$3 = line.str;
  const _bind$4 = line.start;
  const _bind$5 = line.end;
  const _bind$6 = _M0MPC16string6String28unsafe__clamp__start__offset(_bind$3, _bind$4, _bind$5, content);
  return _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink5embed(sink, content, _tmp, new _M0TPC16string10StringView(_bind$3, _bind$6, _bind$5), inner, (following) => _M0MPC16option6Option3mapGiRPC16string10StringViewE(_M0FP48bobzhang17codemirror_2dlang6syntax7moonbit11raw__prefix(following), (at) => {
    const _bind$7 = following.str;
    const _bind$8 = following.start;
    const _bind$9 = following.end;
    const _bind$10 = _M0MPC16string6String28unsafe__clamp__start__offset(_bind$7, _bind$8, _bind$9, at);
    return new _M0TPC16string10StringView(_bind$7, _bind$10, _bind$9);
  }));
}
function _M0MP48bobzhang17codemirror_2dlang6syntax7moonbit9Languages5index(self, name) {
  const _bind$2 = _M0MPB3Map3getGsiE(self.names, name);
  if (_bind$2 === undefined) {
  } else {
    const _Some = _bind$2;
    const _index = _Some;
    return _index;
  }
  const _func = self.resolve;
  const _bind$3 = _func(name);
  if (_bind$3 === undefined) {
    return -1;
  } else {
    const _Some = _bind$3;
    const _tokenizer = _Some;
    _M0MPC15array5Array4pushGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(self.tokenizers, _tokenizer);
    const index = self.tokenizers.len - 1 | 0;
    _M0MPB3Map3setGsiE(self.names, name, index);
    return index;
  }
}
function _M0MP48bobzhang17codemirror_2dlang6syntax7moonbit9Languages14tokenize__line(self, line, state, sink) {
  const _bind$2 = state.inject;
  let open;
  switch (_bind$2.$tag) {
    case 1: {
      const _Pending = _bind$2;
      const _lang = _Pending._0;
      const _bind$3 = self.tokenizers;
      if (_lang < 0 || _lang >= _bind$3.len) {
        $panic();
      }
      open = { _0: _lang, _1: _bind$3.buf[_lang].initial };
      break;
    }
    case 2: {
      const _Active = _bind$2;
      const _lang$2 = _Active._0;
      const _inner = _Active._1;
      open = { _0: _lang$2, _1: _inner };
      break;
    }
    default: {
      open = undefined;
    }
  }
  const _bind$4 = _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit11raw__prefix(line);
  if (_bind$4 === undefined) {
  } else {
    const _Some = _bind$4;
    const _content = _Some;
    if (open === undefined) {
    } else {
      const _Some$2 = open;
      const _x = _Some$2;
      const _lang$3 = _x._0;
      const _inner$2 = _x._1;
      return new _M0TP48bobzhang17codemirror_2dlang6syntax7moonbit5State(new _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Inject6Active(_lang$3, _M0MP48bobzhang17codemirror_2dlang6syntax7moonbit9Languages5embed(self, line, _content, _lang$3, _inner$2, sink)));
    }
  }
  const _bind$5 = state.inject;
  let _tmp;
  if (_bind$5.$tag === 1) {
    _tmp = true;
  } else {
    _tmp = false;
  }
  const _bind$6 = _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17lex__line_2einner(line, sink, _tmp);
  const _named = _bind$6._0;
  const _raw = _bind$6._1;
  if (_raw === undefined) {
  } else {
    const _Some = _raw;
    const _at = _Some;
    const _bind$7 = state.inject;
    if (_bind$7.$tag === 1) {
      const _Pending$2 = _bind$7;
      const _lang$3 = _Pending$2._0;
      const _bind$8 = self.tokenizers;
      if (_lang$3 < 0 || _lang$3 >= _bind$8.len) {
        $panic();
      }
      const inner = _bind$8.buf[_lang$3].initial;
      return new _M0TP48bobzhang17codemirror_2dlang6syntax7moonbit5State(new _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Inject6Active(_lang$3, _M0MP48bobzhang17codemirror_2dlang6syntax7moonbit9Languages5embed(self, line, _at + 2 | 0, _lang$3, inner, sink)));
    }
  }
  if (_named === undefined) {
    const _bind$7 = state.inject;
    switch (_bind$7.$tag) {
      case 1: {
        const _bind$8 = _M0MPC16string10StringView4trim(line, undefined);
        if ((_bind$8.end - _bind$8.start | 0) === 0) {
          return _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit5plain;
        } else {
          return state;
        }
      }
      case 2: {
        return _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit5plain;
      }
      default: {
        return state;
      }
    }
  } else {
    const _Some = _named;
    const _name = _Some;
    const lang = _M0MP48bobzhang17codemirror_2dlang6syntax7moonbit9Languages5index(self, _name);
    return new _M0TP48bobzhang17codemirror_2dlang6syntax7moonbit5State(lang >= 0 ? new _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Inject7Pending(lang) : _M0DTP48bobzhang17codemirror_2dlang6syntax7moonbit6Inject3Off__);
  }
}
function _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit4mode(resolve) {
  if (resolve === undefined) {
    return _M0MP38bobzhang17codemirror_2dlang6syntax4Mode13with__foldingGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateE(_M0MP38bobzhang17codemirror_2dlang6syntax4Mode19with__indent__rulesGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateE(_M0MP38bobzhang17codemirror_2dlang6syntax4Mode11new_2einnerGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateE("moonbit", _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit5plain, 0, (line, state, sink) => {
      _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit17lex__line_2einner(line, sink, false);
      return state;
    }), _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit5rules()), _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit7folding);
  } else {
    const _Some = resolve;
    const _resolve = _Some;
    const _bind$2 = [];
    const languages = new _M0TP48bobzhang17codemirror_2dlang6syntax7moonbit9Languages(_resolve, _M0MPB3Map3MapGsiE(new _M0TPB9ArrayViewGUsiEE(_bind$2, 0, 0), undefined), new _M0TPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax9TokenizerE([], 0));
    return _M0MP38bobzhang17codemirror_2dlang6syntax4Mode13with__foldingGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateE(_M0MP38bobzhang17codemirror_2dlang6syntax4Mode19with__indent__rulesGRP48bobzhang17codemirror_2dlang6syntax7moonbit5StateE(_M0MP38bobzhang17codemirror_2dlang6syntax4Mode11new_2einnerGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateE("moonbit", _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit5plain, 1, (line, state, sink) => _M0MP48bobzhang17codemirror_2dlang6syntax7moonbit9Languages14tokenize__line(languages, line, state, sink)), _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit5rules()), _M0FP48bobzhang17codemirror_2dlang6syntax7moonbit7folding);
  }
}
function _M0IP48bobzhang17codemirror_2dlang6syntax4yaml5BlockPB2Eq5equal(_x_140, _x_141) {
  switch (_x_140.$tag) {
    case 0: {
      if (_x_141.$tag === 0) {
        return true;
      } else {
        return false;
      }
    }
    case 1: {
      const _Scalar = _x_140;
      const _$42$x0_142 = _Scalar._0;
      if (_x_141.$tag === 1) {
        const _Scalar$2 = _x_141;
        const _$42$y0_143 = _Scalar$2._0;
        return _$42$x0_142 === _$42$y0_143;
      } else {
        return false;
      }
    }
    default: {
      const _Quoted = _x_140;
      const _$42$x0_144 = _Quoted._0;
      if (_x_141.$tag === 2) {
        const _Quoted$2 = _x_141;
        const _$42$y0_145 = _Quoted$2._0;
        return _$42$x0_144 === _$42$y0_145;
      } else {
        return false;
      }
    }
  }
}
function _M0IP48bobzhang17codemirror_2dlang6syntax4yaml5BlockPB4Hash13hash__combine(_x_132, _x_133) {
  switch (_x_132.$tag) {
    case 0: {
      _M0MPB6Hasher12combine__int(_x_133, 0);
      return;
    }
    case 1: {
      const _Scalar = _x_132;
      const _$42$arg_134 = _Scalar._0;
      _M0MPB6Hasher12combine__int(_x_133, 1);
      _M0IPC13int3IntPB4Hash13hash__combine(_$42$arg_134, _x_133);
      return;
    }
    default: {
      const _Quoted = _x_132;
      const _$42$arg_135 = _Quoted._0;
      _M0MPB6Hasher12combine__int(_x_133, 2);
      _M0IPC16uint166UInt16PB4Hash13hash__combine(_$42$arg_135, _x_133);
      return;
    }
  }
}
function _M0IP48bobzhang17codemirror_2dlang6syntax4yaml5StatePB2Eq5equal(_x_122, _x_123) {
  return _M0IP48bobzhang17codemirror_2dlang6syntax4yaml5BlockPB2Eq5equal(_x_122.block, _x_123.block) && _x_122.flow === _x_123.flow;
}
function _M0IP48bobzhang17codemirror_2dlang6syntax4yaml5StatePB4Hash13hash__combine(_x_118, _x_119) {
  _M0IP48bobzhang17codemirror_2dlang6syntax4yaml5BlockPB4Hash13hash__combine(_x_118.block, _x_119);
  _M0IPC13int3IntPB4Hash13hash__combine(_x_118.flow, _x_119);
}
function _M0FP48bobzhang17codemirror_2dlang6syntax4yaml16document__marker(text) {
  if ((text.end - text.start | 0) === 3) {
    const _x = text.str.charCodeAt(text.start);
    switch (_x) {
      case 45: {
        const _x$2 = text.str.charCodeAt(text.start + 1 | 0);
        if (_x$2 === 45) {
          const _x$3 = text.str.charCodeAt(text.start + 2 | 0);
          if (_x$3 === 45) {
            return true;
          } else {
            return false;
          }
        } else {
          return false;
        }
      }
      case 46: {
        const _x$3 = text.str.charCodeAt(text.start + 1 | 0);
        if (_x$3 === 46) {
          const _x$4 = text.str.charCodeAt(text.start + 2 | 0);
          if (_x$4 === 46) {
            return true;
          } else {
            return false;
          }
        } else {
          return false;
        }
      }
      default: {
        return false;
      }
    }
  } else {
    if ((text.end - text.start | 0) >= 4) {
      const _x = text.str.charCodeAt(text.start);
      switch (_x) {
        case 45: {
          const _x$2 = text.str.charCodeAt(text.start + 1 | 0);
          if (_x$2 === 45) {
            const _x$3 = text.str.charCodeAt(text.start + 2 | 0);
            if (_x$3 === 45) {
              const _x$4 = text.str.charCodeAt(text.start + 3 | 0);
              switch (_x$4) {
                case 32: {
                  return true;
                }
                case 9: {
                  return true;
                }
                default: {
                  return false;
                }
              }
            } else {
              return false;
            }
          } else {
            return false;
          }
        }
        case 46: {
          const _x$3 = text.str.charCodeAt(text.start + 1 | 0);
          if (_x$3 === 46) {
            const _x$4 = text.str.charCodeAt(text.start + 2 | 0);
            if (_x$4 === 46) {
              const _x$5 = text.str.charCodeAt(text.start + 3 | 0);
              switch (_x$5) {
                case 32: {
                  return true;
                }
                case 9: {
                  return true;
                }
                default: {
                  return false;
                }
              }
            } else {
              return false;
            }
          } else {
            return false;
          }
        }
        default: {
          return false;
        }
      }
    } else {
      return false;
    }
  }
}
function _M0FP48bobzhang17codemirror_2dlang6syntax4yaml9is__blank(text) {
  const _bind$2 = text.end - text.start | 0;
  let _tmp = 0;
  while (true) {
    const _ = _tmp;
    if (_ < _bind$2) {
      const c = text.str.charCodeAt(text.start + _ | 0);
      if (!(c === 32 || c === 9)) {
        return false;
      }
      _tmp = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return true;
}
function _M0FP48bobzhang17codemirror_2dlang6syntax4yaml15leading__spaces(text) {
  let i = 0;
  while (true) {
    let _tmp;
    if (i < (text.end - text.start | 0)) {
      const _bind$2 = i;
      if (_bind$2 < 0 || _bind$2 >= (text.end - text.start | 0)) {
        $panic();
      }
      _tmp = text.str.charCodeAt(text.start + _bind$2 | 0) === 32;
    } else {
      _tmp = false;
    }
    if (_tmp) {
      i = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return i;
}
function _M0FP48bobzhang17codemirror_2dlang6syntax4yaml10is__number(word) {
  let _cursor_3 = 0;
  const _input_end_5 = word.end - word.start | 0;
  let _accept_state_6 = -1;
  let _match_end_7 = -1;
  let _state_8 = 120;
  while (true) {
    if (_state_8 !== 680) {
      if (_state_8 < 120) {
        _accept_state_6 = _state_8;
        _match_end_7 = _cursor_3;
      }
      const _tmp = _state_8;
      let _next_char_11;
      if (_cursor_3 < _input_end_5) {
        const _char_10 = word.str.charCodeAt(word.start + _cursor_3 | 0);
        _cursor_3 = _cursor_3 + 1 | 0;
        _next_char_11 = _char_10;
      } else {
        _next_char_11 = -1;
      }
      const _p = _tmp + (_next_char_11 < 74 ? (_next_char_11 < 49 ? (_next_char_11 < 45 ? (_next_char_11 < 43 ? (_next_char_11 < 0 ? 0 : 19) : _next_char_11 > 43 ? 19 : 1) : _next_char_11 > 45 ? (_next_char_11 < 47 ? 2 : _next_char_11 > 47 ? 3 : 19) : 1) : _next_char_11 > 55 ? (_next_char_11 < 69 ? (_next_char_11 < 65 ? (_next_char_11 < 58 ? 5 : 19) : _next_char_11 > 65 ? 7 : 6) : _next_char_11 > 69 ? (_next_char_11 < 71 ? 9 : _next_char_11 > 72 ? 10 : 19) : 8) : 4) : _next_char_11 > 77 ? (_next_char_11 < 103 ? (_next_char_11 < 97 ? (_next_char_11 < 95 ? (_next_char_11 < 79 ? 11 : 19) : _next_char_11 > 95 ? 19 : 12) : _next_char_11 > 97 ? (_next_char_11 < 101 ? 7 : _next_char_11 > 101 ? 14 : 8) : 13) : _next_char_11 > 104 ? (_next_char_11 < 111 ? (_next_char_11 < 106 ? 15 : _next_char_11 > 109 ? 16 : 19) : _next_char_11 > 111 ? (_next_char_11 < 120 ? 19 : _next_char_11 > 120 ? 19 : 18) : 17) : 19) : 19) | 0;
      _state_8 = _M0FP48bobzhang17codemirror_2dlang6syntax4yaml10is__numberN24_2atransition__table__12S3893[_p];
      continue;
    } else {
      break;
    }
  }
  const _bind$2 = _accept_state_6;
  switch (_bind$2) {
    case 0: {
      return true;
    }
    case 20: {
      return true;
    }
    case 40: {
      return true;
    }
    case 60: {
      return true;
    }
    case 80: {
      return true;
    }
    case 100: {
      return true;
    }
    default: {
      return false;
    }
  }
}
function _M0FP48bobzhang17codemirror_2dlang6syntax4yaml11scalar__tag(word) {
  _L: {
    _L$2: {
      if ((word.end - word.start | 0) === 1) {
        const _x = word.str.charCodeAt(word.start);
        if (_x === 126) {
          break _L$2;
        } else {
          break _L;
        }
      } else {
        if ((word.end - word.start | 0) === 4) {
          const _x = word.str.charCodeAt(word.start);
          switch (_x) {
            case 110: {
              const _x$2 = word.str.charCodeAt(word.start + 1 | 0);
              if (_x$2 === 117) {
                const _x$3 = word.str.charCodeAt(word.start + 2 | 0);
                if (_x$3 === 108) {
                  const _x$4 = word.str.charCodeAt(word.start + 3 | 0);
                  if (_x$4 === 108) {
                    break _L$2;
                  } else {
                    break _L;
                  }
                } else {
                  break _L;
                }
              } else {
                break _L;
              }
            }
            case 78: {
              const _x$3 = word.str.charCodeAt(word.start + 1 | 0);
              switch (_x$3) {
                case 117: {
                  const _x$4 = word.str.charCodeAt(word.start + 2 | 0);
                  if (_x$4 === 108) {
                    const _x$5 = word.str.charCodeAt(word.start + 3 | 0);
                    if (_x$5 === 108) {
                      break _L$2;
                    } else {
                      break _L;
                    }
                  } else {
                    break _L;
                  }
                }
                case 85: {
                  const _x$5 = word.str.charCodeAt(word.start + 2 | 0);
                  if (_x$5 === 76) {
                    const _x$6 = word.str.charCodeAt(word.start + 3 | 0);
                    if (_x$6 === 76) {
                      break _L$2;
                    } else {
                      break _L;
                    }
                  } else {
                    break _L;
                  }
                }
                default: {
                  break _L;
                }
              }
            }
            case 116: {
              const _x$6 = word.str.charCodeAt(word.start + 1 | 0);
              if (_x$6 === 114) {
                const _x$7 = word.str.charCodeAt(word.start + 2 | 0);
                if (_x$7 === 117) {
                  const _x$8 = word.str.charCodeAt(word.start + 3 | 0);
                  if (_x$8 === 101) {
                    break _L$2;
                  } else {
                    break _L;
                  }
                } else {
                  break _L;
                }
              } else {
                break _L;
              }
            }
            case 84: {
              const _x$7 = word.str.charCodeAt(word.start + 1 | 0);
              switch (_x$7) {
                case 114: {
                  const _x$8 = word.str.charCodeAt(word.start + 2 | 0);
                  if (_x$8 === 117) {
                    const _x$9 = word.str.charCodeAt(word.start + 3 | 0);
                    if (_x$9 === 101) {
                      break _L$2;
                    } else {
                      break _L;
                    }
                  } else {
                    break _L;
                  }
                }
                case 82: {
                  const _x$9 = word.str.charCodeAt(word.start + 2 | 0);
                  if (_x$9 === 85) {
                    const _x$10 = word.str.charCodeAt(word.start + 3 | 0);
                    if (_x$10 === 69) {
                      break _L$2;
                    } else {
                      break _L;
                    }
                  } else {
                    break _L;
                  }
                }
                default: {
                  break _L;
                }
              }
            }
            default: {
              break _L;
            }
          }
        } else {
          if ((word.end - word.start | 0) === 5) {
            const _x = word.str.charCodeAt(word.start);
            switch (_x) {
              case 102: {
                const _x$2 = word.str.charCodeAt(word.start + 1 | 0);
                if (_x$2 === 97) {
                  const _x$3 = word.str.charCodeAt(word.start + 2 | 0);
                  if (_x$3 === 108) {
                    const _x$4 = word.str.charCodeAt(word.start + 3 | 0);
                    if (_x$4 === 115) {
                      const _x$5 = word.str.charCodeAt(word.start + 4 | 0);
                      if (_x$5 === 101) {
                        break _L$2;
                      } else {
                        break _L;
                      }
                    } else {
                      break _L;
                    }
                  } else {
                    break _L;
                  }
                } else {
                  break _L;
                }
              }
              case 70: {
                const _x$3 = word.str.charCodeAt(word.start + 1 | 0);
                switch (_x$3) {
                  case 97: {
                    const _x$4 = word.str.charCodeAt(word.start + 2 | 0);
                    if (_x$4 === 108) {
                      const _x$5 = word.str.charCodeAt(word.start + 3 | 0);
                      if (_x$5 === 115) {
                        const _x$6 = word.str.charCodeAt(word.start + 4 | 0);
                        if (_x$6 === 101) {
                          break _L$2;
                        } else {
                          break _L;
                        }
                      } else {
                        break _L;
                      }
                    } else {
                      break _L;
                    }
                  }
                  case 65: {
                    const _x$5 = word.str.charCodeAt(word.start + 2 | 0);
                    if (_x$5 === 76) {
                      const _x$6 = word.str.charCodeAt(word.start + 3 | 0);
                      if (_x$6 === 83) {
                        const _x$7 = word.str.charCodeAt(word.start + 4 | 0);
                        if (_x$7 === 69) {
                          break _L$2;
                        } else {
                          break _L;
                        }
                      } else {
                        break _L;
                      }
                    } else {
                      break _L;
                    }
                  }
                  default: {
                    break _L;
                  }
                }
              }
              default: {
                break _L;
              }
            }
          } else {
            if ((word.end - word.start | 0) === 3) {
              const _x = word.str.charCodeAt(word.start);
              switch (_x) {
                case 121: {
                  const _x$2 = word.str.charCodeAt(word.start + 1 | 0);
                  if (_x$2 === 101) {
                    const _x$3 = word.str.charCodeAt(word.start + 2 | 0);
                    if (_x$3 === 115) {
                      break _L$2;
                    } else {
                      break _L;
                    }
                  } else {
                    break _L;
                  }
                }
                case 89: {
                  const _x$3 = word.str.charCodeAt(word.start + 1 | 0);
                  switch (_x$3) {
                    case 101: {
                      const _x$4 = word.str.charCodeAt(word.start + 2 | 0);
                      if (_x$4 === 115) {
                        break _L$2;
                      } else {
                        break _L;
                      }
                    }
                    case 69: {
                      const _x$5 = word.str.charCodeAt(word.start + 2 | 0);
                      if (_x$5 === 83) {
                        break _L$2;
                      } else {
                        break _L;
                      }
                    }
                    default: {
                      break _L;
                    }
                  }
                }
                case 111: {
                  const _x$6 = word.str.charCodeAt(word.start + 1 | 0);
                  if (_x$6 === 102) {
                    const _x$7 = word.str.charCodeAt(word.start + 2 | 0);
                    if (_x$7 === 102) {
                      break _L$2;
                    } else {
                      break _L;
                    }
                  } else {
                    break _L;
                  }
                }
                case 79: {
                  const _x$7 = word.str.charCodeAt(word.start + 1 | 0);
                  switch (_x$7) {
                    case 102: {
                      const _x$8 = word.str.charCodeAt(word.start + 2 | 0);
                      if (_x$8 === 102) {
                        break _L$2;
                      } else {
                        break _L;
                      }
                    }
                    case 70: {
                      const _x$9 = word.str.charCodeAt(word.start + 2 | 0);
                      if (_x$9 === 70) {
                        break _L$2;
                      } else {
                        break _L;
                      }
                    }
                    default: {
                      break _L;
                    }
                  }
                }
                default: {
                  break _L;
                }
              }
            } else {
              if ((word.end - word.start | 0) === 2) {
                const _x = word.str.charCodeAt(word.start);
                switch (_x) {
                  case 110: {
                    const _x$2 = word.str.charCodeAt(word.start + 1 | 0);
                    if (_x$2 === 111) {
                      break _L$2;
                    } else {
                      break _L;
                    }
                  }
                  case 78: {
                    const _x$3 = word.str.charCodeAt(word.start + 1 | 0);
                    switch (_x$3) {
                      case 111: {
                        break _L$2;
                      }
                      case 79: {
                        break _L$2;
                      }
                      default: {
                        break _L;
                      }
                    }
                  }
                  case 111: {
                    const _x$4 = word.str.charCodeAt(word.start + 1 | 0);
                    if (_x$4 === 110) {
                      break _L$2;
                    } else {
                      break _L;
                    }
                  }
                  case 79: {
                    const _x$5 = word.str.charCodeAt(word.start + 1 | 0);
                    switch (_x$5) {
                      case 110: {
                        break _L$2;
                      }
                      case 78: {
                        break _L$2;
                      }
                      default: {
                        break _L;
                      }
                    }
                  }
                  default: {
                    break _L;
                  }
                }
              } else {
                break _L;
              }
            }
          }
        }
      }
    }
    return _M0FP48bobzhang17codemirror_2dlang6syntax4yaml7keyword;
  }
  return _M0FP48bobzhang17codemirror_2dlang6syntax4yaml10is__number(word) ? _M0FP48bobzhang17codemirror_2dlang6syntax4yaml6number : _M0FP48bobzhang17codemirror_2dlang6syntax4yaml6string;
}
function _M0FP48bobzhang17codemirror_2dlang6syntax4yaml9trim__end(text, start, end) {
  let end$2 = end;
  while (true) {
    let _tmp;
    if (end$2 > start) {
      const _bind$2 = end$2 - 1 | 0;
      if (_bind$2 < 0 || _bind$2 >= (text.end - text.start | 0)) {
        $panic();
      }
      const _p = text.str.charCodeAt(text.start + _bind$2 | 0);
      _tmp = _p === 32 || _p === 9;
    } else {
      _tmp = false;
    }
    if (_tmp) {
      end$2 = end$2 - 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return end$2;
}
function _M0FP48bobzhang17codemirror_2dlang6syntax4yaml19is__flow__indicator(c) {
  switch (c) {
    case 44: {
      return true;
    }
    case 91: {
      return true;
    }
    case 93: {
      return true;
    }
    case 123: {
      return true;
    }
    case 125: {
      return true;
    }
    default: {
      return false;
    }
  }
}
function _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line8char__at(self, i) {
  let _tmp;
  if (i >= 0) {
    const _bind$2 = self.text;
    _tmp = i < (_bind$2.end - _bind$2.start | 0);
  } else {
    _tmp = false;
  }
  if (_tmp) {
    const _bind$2 = self.text;
    if (i < 0 || i >= (_bind$2.end - _bind$2.start | 0)) {
      $panic();
    }
    return _bind$2.str.charCodeAt(_bind$2.start + i | 0);
  } else {
    return -1;
  }
}
function _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line8boundary(self, i) {
  const _bind$2 = _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line8char__at(self, i);
  if (_bind$2 === -1) {
    return true;
  } else {
    const _Some = _bind$2;
    const _c = _Some;
    return _c === 32 || _c === 9 || self.flow > 0 && _M0FP48bobzhang17codemirror_2dlang6syntax4yaml19is__flow__indicator(_c);
  }
}
function _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line4peek(self) {
  const _bind$2 = self.text;
  const _bind$3 = self.pos;
  if (_bind$3 < 0 || _bind$3 >= (_bind$2.end - _bind$2.start | 0)) {
    $panic();
  }
  return _bind$2.str.charCodeAt(_bind$2.start + _bind$3 | 0);
}
function _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line4push(self, start, end, tag) {
  _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(self.sink, start, end, tag);
  self.pos = end;
}
function _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line12skip__spaces(self) {
  while (true) {
    let _tmp;
    const _tmp$2 = self.pos;
    const _p = self.text;
    if (!(_tmp$2 >= (_p.end - _p.start | 0))) {
      const _p$2 = _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line4peek(self);
      _tmp = _p$2 === 32 || _p$2 === 9;
    } else {
      _tmp = false;
    }
    if (_tmp) {
      self.pos = self.pos + 1 | 0;
      continue;
    } else {
      return;
    }
  }
}
function _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line22key__indicator_2einner(self, adjacent) {
  const save = self.pos;
  _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line12skip__spaces(self);
  let _tmp;
  const _tmp$2 = self.pos;
  const _p = self.text;
  if (!(_tmp$2 >= (_p.end - _p.start | 0))) {
    _tmp = _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line4peek(self) === 58 && (adjacent || _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line8boundary(self, self.pos + 1 | 0));
  } else {
    _tmp = false;
  }
  if (_tmp) {
    _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line4push(self, self.pos, self.pos + 1 | 0, _M0FP48bobzhang17codemirror_2dlang6syntax4yaml11punctuation);
    return true;
  } else {
    self.pos = save;
    return false;
  }
}
function _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line10plain__end(self) {
  const _bind$2 = self.text;
  const n = _bind$2.end - _bind$2.start | 0;
  let i = self.pos;
  while (true) {
    if (i < n) {
      const _bind$3 = self.text;
      const _bind$4 = i;
      if (_bind$4 < 0 || _bind$4 >= (_bind$3.end - _bind$3.start | 0)) {
        $panic();
      }
      const c = _bind$3.str.charCodeAt(_bind$3.start + _bind$4 | 0);
      if (c === 58 && _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line8boundary(self, i + 1 | 0)) {
        break;
      }
      let _tmp;
      if (c === 35) {
        let _tmp$2;
        if (i > 0) {
          const _bind$5 = self.text;
          const _bind$6 = i - 1 | 0;
          if (_bind$6 < 0 || _bind$6 >= (_bind$5.end - _bind$5.start | 0)) {
            $panic();
          }
          const _p = _bind$5.str.charCodeAt(_bind$5.start + _bind$6 | 0);
          _tmp$2 = _p === 32 || _p === 9;
        } else {
          _tmp$2 = false;
        }
        _tmp = _tmp$2;
      } else {
        _tmp = false;
      }
      if (_tmp) {
        break;
      }
      if (self.flow > 0 && _M0FP48bobzhang17codemirror_2dlang6syntax4yaml19is__flow__indicator(c)) {
        break;
      }
      i = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return i;
}
function _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line10properties(self) {
  while (true) {
    _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line12skip__spaces(self);
    const _tmp = self.pos;
    const _p = self.text;
    if (!(_tmp >= (_p.end - _p.start | 0))) {
      _L: {
        _L$2: {
          let c;
          _L$3: {
            const _bind$2 = _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line4peek(self);
            switch (_bind$2) {
              case 35: {
                let _tmp$2;
                if (self.pos === 0) {
                  _tmp$2 = true;
                } else {
                  const _bind$3 = self.text;
                  const _bind$4 = self.pos - 1 | 0;
                  if (_bind$4 < 0 || _bind$4 >= (_bind$3.end - _bind$3.start | 0)) {
                    $panic();
                  }
                  const _p$2 = _bind$3.str.charCodeAt(_bind$3.start + _bind$4 | 0);
                  _tmp$2 = _p$2 === 32 || _p$2 === 9;
                }
                if (_tmp$2) {
                  const _tmp$3 = self.pos;
                  const _bind$3 = self.text;
                  _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line4push(self, _tmp$3, _bind$3.end - _bind$3.start | 0, _M0FP48bobzhang17codemirror_2dlang6syntax4yaml7comment);
                  return false;
                } else {
                  break _L$2;
                }
              }
              case 38: {
                c = _bind$2;
                break _L$3;
              }
              case 33: {
                c = _bind$2;
                break _L$3;
              }
              default: {
                break _L$2;
              }
            }
          }
          const start = self.pos;
          let end = start + 1 | 0;
          while (true) {
            if (!_M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line8boundary(self, end)) {
              end = end + 1 | 0;
              continue;
            } else {
              break;
            }
          }
          _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line4push(self, start, end, c === 38 ? _M0FP48bobzhang17codemirror_2dlang6syntax4yaml6anchor : _M0FP48bobzhang17codemirror_2dlang6syntax4yaml6type__);
          break _L;
        }
        return true;
      }
    } else {
      return false;
    }
    continue;
  }
}
function _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line7closing(self, quote, from) {
  const text = self.text;
  const n = text.end - text.start | 0;
  let i = from;
  while (true) {
    if (i < n) {
      const _bind$2 = i;
      if (_bind$2 < 0 || _bind$2 >= (text.end - text.start | 0)) {
        $panic();
      }
      const c = text.str.charCodeAt(text.start + _bind$2 | 0);
      if (c === quote) {
        let _tmp;
        if (quote === 39) {
          let _tmp$2;
          if ((i + 1 | 0) < n) {
            const _bind$3 = i + 1 | 0;
            if (_bind$3 < 0 || _bind$3 >= (text.end - text.start | 0)) {
              $panic();
            }
            _tmp$2 = text.str.charCodeAt(text.start + _bind$3 | 0) === 39;
          } else {
            _tmp$2 = false;
          }
          _tmp = _tmp$2;
        } else {
          _tmp = false;
        }
        if (_tmp) {
          i = i + 2 | 0;
          continue;
        }
        return i + 1 | 0;
      }
      i = i + (c === 92 && quote === 34 ? 2 : 1) | 0;
      continue;
    } else {
      break;
    }
  }
  return undefined;
}
function _M0FP48bobzhang17codemirror_2dlang6syntax4yaml11escape__end(text, at) {
  const n = text.end - text.start | 0;
  if ((at + 1 | 0) < n) {
    const _bind$2 = at + 1 | 0;
    if (_bind$2 < 0 || _bind$2 >= (text.end - text.start | 0)) {
      $panic();
    }
    const _bind$3 = text.str.charCodeAt(text.start + _bind$2 | 0);
    let digits;
    switch (_bind$3) {
      case 120: {
        digits = 2;
        break;
      }
      case 117: {
        digits = 4;
        break;
      }
      case 85: {
        digits = 8;
        break;
      }
      default: {
        return at + 2 | 0;
      }
    }
    let end = at + 2 | 0;
    while (true) {
      if (end < n) {
        if (end < ((at + 2 | 0) + digits | 0)) {
          _L: {
            const _bind$4 = end;
            if (_bind$4 < 0 || _bind$4 >= (text.end - text.start | 0)) {
              $panic();
            }
            const _bind$5 = text.str.charCodeAt(text.start + _bind$4 | 0);
            if (_bind$5 >= 48 && _bind$5 <= 57) {
              break _L;
            } else {
              if (_bind$5 >= 97 && _bind$5 <= 102) {
                break _L;
              } else {
                if (_bind$5 >= 65 && _bind$5 <= 70) {
                  break _L;
                } else {
                  break;
                }
              }
            }
          }
          end = end + 1 | 0;
          continue;
        } else {
          break;
        }
      } else {
        break;
      }
    }
    return end;
  } else {
    return n;
  }
}
function _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line20push__string_2einner(self, quote, start, end, opening) {
  const text = self.text;
  let run = start;
  let i = opening ? start + 1 | 0 : start;
  while (true) {
    if (i < end) {
      const _bind$2 = i;
      if (_bind$2 < 0 || _bind$2 >= (text.end - text.start | 0)) {
        $panic();
      }
      const c = text.str.charCodeAt(text.start + _bind$2 | 0);
      let escape_end;
      if (quote === 34 && c === 92) {
        const _p = _M0FP48bobzhang17codemirror_2dlang6syntax4yaml11escape__end(text, i);
        escape_end = _p < end ? _p : end;
      } else {
        let _tmp;
        if (quote === 39) {
          let _tmp$2;
          if (c === 39) {
            let _tmp$3;
            if ((i + 1 | 0) < end) {
              const _bind$3 = i + 1 | 0;
              if (_bind$3 < 0 || _bind$3 >= (text.end - text.start | 0)) {
                $panic();
              }
              _tmp$3 = text.str.charCodeAt(text.start + _bind$3 | 0) === 39;
            } else {
              _tmp$3 = false;
            }
            _tmp$2 = _tmp$3;
          } else {
            _tmp$2 = false;
          }
          _tmp = _tmp$2;
        } else {
          _tmp = false;
        }
        if (_tmp) {
          escape_end = i + 2 | 0;
        } else {
          escape_end = i + 1 | 0;
        }
      }
      if (escape_end > (i + 1 | 0)) {
        _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(self.sink, run, i, _M0FP48bobzhang17codemirror_2dlang6syntax4yaml6string);
        _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(self.sink, i, escape_end, _M0FP48bobzhang17codemirror_2dlang6syntax4yaml6escape);
        run = escape_end;
      }
      i = escape_end;
      continue;
    } else {
      break;
    }
  }
  _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(self.sink, run, end, _M0FP48bobzhang17codemirror_2dlang6syntax4yaml6string);
  self.pos = end;
}
function _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line6quoted(self, quote, start) {
  const _bind$2 = _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line7closing(self, quote, start + 1 | 0);
  if (_bind$2 === undefined) {
    const _bind$3 = self.text;
    _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line20push__string_2einner(self, quote, start, _bind$3.end - _bind$3.start | 0, true);
    return false;
  } else {
    const _Some = _bind$2;
    const _end = _Some;
    self.pos = _end;
    const save = self.pos;
    _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line12skip__spaces(self);
    let key;
    const _tmp = self.pos;
    const _p = self.text;
    if (!(_tmp >= (_p.end - _p.start | 0))) {
      key = _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line4peek(self) === 58 && (self.flow > 0 || _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line8boundary(self, self.pos + 1 | 0));
    } else {
      key = false;
    }
    self.pos = save;
    if (key) {
      _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line4push(self, start, _end, _M0FP48bobzhang17codemirror_2dlang6syntax4yaml8property);
    } else {
      _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line20push__string_2einner(self, quote, start, _end, true);
    }
    return true;
  }
}
function _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line4rest(self) {
  _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line12skip__spaces(self);
  let _tmp;
  const _tmp$2 = self.pos;
  const _p = self.text;
  if (!(_tmp$2 >= (_p.end - _p.start | 0))) {
    _tmp = _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line4peek(self) === 35;
  } else {
    _tmp = false;
  }
  if (_tmp) {
    const _tmp$3 = self.pos;
    const _bind$2 = self.text;
    _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line4push(self, _tmp$3, _bind$2.end - _bind$2.start | 0, _M0FP48bobzhang17codemirror_2dlang6syntax4yaml7comment);
    return;
  } else {
    return;
  }
}
function _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line5state(self, block) {
  return new _M0TP48bobzhang17codemirror_2dlang6syntax4yaml5State(block, self.flow);
}
function _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line11flow__items(self) {
  while (true) {
    if (_M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line10properties(self)) {
      const start = self.pos;
      _L: {
        _L$2: {
          let quote;
          _L$3: {
            _L$4: {
              _L$5: {
                _L$6: {
                  _L$7: {
                    _L$8: {
                      _L$9: {
                        _L$10: {
                          const _bind$2 = _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line4peek(self);
                          switch (_bind$2) {
                            case 91: {
                              break _L$10;
                            }
                            case 123: {
                              break _L$10;
                            }
                            case 93: {
                              break _L$8;
                            }
                            case 125: {
                              break _L$8;
                            }
                            case 44: {
                              _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line4push(self, start, start + 1 | 0, _M0FP48bobzhang17codemirror_2dlang6syntax4yaml11punctuation);
                              break;
                            }
                            case 58: {
                              if (_M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line8boundary(self, start + 1 | 0)) {
                                break _L$6;
                              } else {
                                break _L$2;
                              }
                            }
                            case 63: {
                              if (_M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line8boundary(self, start + 1 | 0)) {
                                break _L$6;
                              } else {
                                break _L$2;
                              }
                            }
                            case 42: {
                              let end = start + 1 | 0;
                              while (true) {
                                if (!_M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line8boundary(self, end)) {
                                  end = end + 1 | 0;
                                  continue;
                                } else {
                                  break;
                                }
                              }
                              _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line4push(self, start, end, _M0FP48bobzhang17codemirror_2dlang6syntax4yaml10alias__tag);
                              break;
                            }
                            case 34: {
                              quote = _bind$2;
                              break _L$4;
                            }
                            case 39: {
                              quote = _bind$2;
                              break _L$4;
                            }
                            default: {
                              break _L$2;
                            }
                          }
                          break _L$9;
                        }
                        self.flow = self.flow + 1 | 0;
                        _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line4push(self, start, start + 1 | 0, _M0FP48bobzhang17codemirror_2dlang6syntax4yaml11punctuation);
                      }
                      break _L$7;
                    }
                    if (self.flow > 0) {
                      self.flow = self.flow - 1 | 0;
                    }
                    _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line4push(self, start, start + 1 | 0, _M0FP48bobzhang17codemirror_2dlang6syntax4yaml11punctuation);
                    if (self.flow === 0) {
                      _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line4rest(self);
                      break;
                    }
                  }
                  break _L$5;
                }
                _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line4push(self, start, start + 1 | 0, _M0FP48bobzhang17codemirror_2dlang6syntax4yaml11punctuation);
              }
              break _L$3;
            }
            if (_M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line6quoted(self, quote, start)) {
              _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line22key__indicator_2einner(self, true);
            } else {
              return _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line5state(self, new _M0DTP48bobzhang17codemirror_2dlang6syntax4yaml5Block6Quoted(quote));
            }
          }
          break _L;
        }
        const end = _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line10plain__end(self);
        const trimmed = _M0FP48bobzhang17codemirror_2dlang6syntax4yaml9trim__end(self.text, start, end);
        let tag;
        if (_M0IPC16option6OptionPB2Eq5equalGkE(_M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line8char__at(self, end), _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line11flow__itemsN6constrS4052)) {
          tag = _M0FP48bobzhang17codemirror_2dlang6syntax4yaml8property;
        } else {
          const _bind$2 = self.text;
          const _bind$3 = _bind$2.str;
          const _bind$4 = _bind$2.start;
          const _bind$5 = _bind$2.end;
          const _bind$6 = _M0MPC16string6String28unsafe__clamp__start__offset(_bind$3, _bind$4, _bind$5, start);
          const _bind$7 = _M0MPC16string6String26unsafe__clamp__end__offset(_bind$3, _bind$4, _bind$6, _bind$5, trimmed);
          tag = _M0FP48bobzhang17codemirror_2dlang6syntax4yaml11scalar__tag(new _M0TPC16string10StringView(_bind$3, _bind$6, _bind$7));
        }
        _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line4push(self, start, trimmed, tag);
        self.pos = end === start ? start + 1 | 0 : end;
      }
    } else {
      break;
    }
    continue;
  }
  return _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line5state(self, _M0DTP48bobzhang17codemirror_2dlang6syntax4yaml5Block5Plain__);
}
function _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line12after__value(self) {
  if (self.flow > 0) {
    return _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line11flow__items(self);
  }
  _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line4rest(self);
  return _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line5state(self, _M0DTP48bobzhang17codemirror_2dlang6syntax4yaml5Block5Plain__);
}
function _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line4node(self) {
  _L: while (true) {
    if (_M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line10properties(self)) {
      const start = self.pos;
      let quote;
      _L$2: {
        _L$3: {
          _L$4: {
            _L$5: {
              _L$6: {
                _L$7: {
                  const _bind$2 = _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line4peek(self);
                  switch (_bind$2) {
                    case 124: {
                      break _L$7;
                    }
                    case 62: {
                      break _L$7;
                    }
                    case 91: {
                      break _L$5;
                    }
                    case 123: {
                      break _L$5;
                    }
                    case 42: {
                      let end = start + 1 | 0;
                      while (true) {
                        if (!_M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line8boundary(self, end)) {
                          end = end + 1 | 0;
                          continue;
                        } else {
                          break;
                        }
                      }
                      _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line4push(self, start, end, _M0FP48bobzhang17codemirror_2dlang6syntax4yaml10alias__tag);
                      break;
                    }
                    case 34: {
                      quote = _bind$2;
                      break _L$3;
                    }
                    case 39: {
                      quote = _bind$2;
                      break _L$3;
                    }
                    default: {
                      const end$2 = _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line10plain__end(self);
                      const trimmed = _M0FP48bobzhang17codemirror_2dlang6syntax4yaml9trim__end(self.text, start, end$2);
                      if (trimmed === start) {
                        _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line4push(self, start, start + 1 | 0, _M0FP48bobzhang17codemirror_2dlang6syntax4yaml11punctuation);
                        self.parent = start;
                        continue _L;
                      }
                      if (_M0IPC16option6OptionPB2Eq5equalGkE(_M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line8char__at(self, end$2), _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line4nodeN6constrS4075)) {
                        _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line4push(self, start, trimmed, _M0FP48bobzhang17codemirror_2dlang6syntax4yaml8property);
                        self.parent = start;
                        _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line22key__indicator_2einner(self, false);
                        continue _L;
                      }
                      const _bind$3 = self.text;
                      const _bind$4 = _bind$3.str;
                      const _bind$5 = _bind$3.start;
                      const _bind$6 = _bind$3.end;
                      const _bind$7 = _M0MPC16string6String28unsafe__clamp__start__offset(_bind$4, _bind$5, _bind$6, start);
                      const _bind$8 = _M0MPC16string6String26unsafe__clamp__end__offset(_bind$4, _bind$5, _bind$7, _bind$6, trimmed);
                      _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line4push(self, start, trimmed, _M0FP48bobzhang17codemirror_2dlang6syntax4yaml11scalar__tag(new _M0TPC16string10StringView(_bind$4, _bind$7, _bind$8)));
                    }
                  }
                  break _L$6;
                }
                let end = start + 1 | 0;
                while (true) {
                  _L$8: {
                    const _bind$2 = _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line8char__at(self, end);
                    if (_bind$2 === -1) {
                      break;
                    } else {
                      const _Some = _bind$2;
                      const _x = _Some;
                      if (_x >= 48 && _x <= 57) {
                        break _L$8;
                      } else {
                        if (_x === 43) {
                          break _L$8;
                        } else {
                          if (_x === 45) {
                            break _L$8;
                          } else {
                            break;
                          }
                        }
                      }
                    }
                  }
                  end = end + 1 | 0;
                  continue;
                }
                _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line4push(self, start, end, _M0FP48bobzhang17codemirror_2dlang6syntax4yaml11punctuation);
                _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line4rest(self);
                return _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line5state(self, new _M0DTP48bobzhang17codemirror_2dlang6syntax4yaml5Block6Scalar(self.parent));
              }
              break _L$4;
            }
            return _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line11flow__items(self);
          }
          break _L$2;
        }
        if (_M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line6quoted(self, quote, start)) {
          if (_M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line22key__indicator_2einner(self, self.flow > 0)) {
            self.parent = start;
            continue;
          }
          return _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line12after__value(self);
        } else {
          return _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line5state(self, new _M0DTP48bobzhang17codemirror_2dlang6syntax4yaml5Block6Quoted(quote));
        }
      }
      continue;
    } else {
      break;
    }
  }
  return _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line5state(self, _M0DTP48bobzhang17codemirror_2dlang6syntax4yaml5Block5Plain__);
}
function _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line12quoted__body(self, quote) {
  _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line12skip__spaces(self);
  const start = self.pos;
  const _bind$2 = _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line7closing(self, quote, start);
  if (_bind$2 === undefined) {
    const _bind$3 = self.text;
    _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line20push__string_2einner(self, quote, start, _bind$3.end - _bind$3.start | 0, false);
    return false;
  } else {
    const _Some = _bind$2;
    const _end = _Some;
    _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line20push__string_2einner(self, quote, start, _end, false);
    return true;
  }
}
function _M0FP48bobzhang17codemirror_2dlang6syntax4yaml14tokenize__line(text, state, sink) {
  const indent = _M0FP48bobzhang17codemirror_2dlang6syntax4yaml15leading__spaces(text);
  const line = new _M0TP48bobzhang17codemirror_2dlang6syntax4yaml4Line(text, sink, 0, state.flow, indent - 1 | 0);
  const _bind$2 = state.block;
  switch (_bind$2.$tag) {
    case 1: {
      const _Scalar = _bind$2;
      const _parent = _Scalar._0;
      if (_M0FP48bobzhang17codemirror_2dlang6syntax4yaml9is__blank(text)) {
        return state;
      }
      if (indent > _parent && !_M0FP48bobzhang17codemirror_2dlang6syntax4yaml16document__marker(text)) {
        _M0MP38bobzhang17codemirror_2dlang6syntax9TokenSink4push(sink, indent, text.end - text.start | 0, _M0FP48bobzhang17codemirror_2dlang6syntax4yaml6string);
        return state;
      }
      break;
    }
    case 2: {
      const _Quoted = _bind$2;
      const _quote = _Quoted._0;
      if (_M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line12quoted__body(line, _quote)) {
        return _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line12after__value(line);
      } else {
        return state;
      }
    }
  }
  if (line.flow > 0) {
    return _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line11flow__items(line);
  }
  line.pos = indent;
  const _tmp = line.pos;
  const _p = line.text;
  if (!(_tmp >= (_p.end - _p.start | 0))) {
    if (indent === 0 && _M0FP48bobzhang17codemirror_2dlang6syntax4yaml16document__marker(text)) {
      _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line4push(line, 0, 3, _M0FP48bobzhang17codemirror_2dlang6syntax4yaml4meta);
      line.parent = -1;
      return _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line4node(line);
    }
    let _tmp$2;
    if (indent === 0) {
      if (0 >= (text.end - text.start | 0)) {
        $panic();
      }
      _tmp$2 = text.str.charCodeAt(text.start) === 37;
    } else {
      _tmp$2 = false;
    }
    if (_tmp$2) {
      _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line4push(line, 0, text.end - text.start | 0, _M0FP48bobzhang17codemirror_2dlang6syntax4yaml4meta);
      return _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line5state(line, _M0DTP48bobzhang17codemirror_2dlang6syntax4yaml5Block5Plain__);
    }
    _L: while (true) {
      const _tmp$3 = line.pos;
      const _p$2 = line.text;
      if (!(_tmp$3 >= (_p$2.end - _p$2.start | 0))) {
        _L$2: {
          const _bind$3 = _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line4peek(line);
          switch (_bind$3) {
            case 45: {
              break _L$2;
            }
            case 63: {
              break _L$2;
            }
            case 58: {
              break _L$2;
            }
            default: {
              break _L;
            }
          }
        }
        if (_M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line8boundary(line, line.pos + 1 | 0)) {
          line.parent = line.pos;
          _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line4push(line, line.pos, line.pos + 1 | 0, _M0FP48bobzhang17codemirror_2dlang6syntax4yaml11punctuation);
          _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line12skip__spaces(line);
          continue;
        } else {
          break;
        }
      } else {
        break;
      }
    }
    return _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line4node(line);
  } else {
    return _M0MP48bobzhang17codemirror_2dlang6syntax4yaml4Line5state(line, _M0DTP48bobzhang17codemirror_2dlang6syntax4yaml5Block5Plain__);
  }
}
function _M0FP48bobzhang17codemirror_2dlang6syntax4yaml4mode() {
  return _M0MP38bobzhang17codemirror_2dlang6syntax4Mode13with__foldingGRP48bobzhang17codemirror_2dlang6syntax4yaml5StateE(_M0MP38bobzhang17codemirror_2dlang6syntax4Mode11new_2einnerGRP48bobzhang17codemirror_2dlang6syntax6mllike5StateE("yaml", new _M0TP48bobzhang17codemirror_2dlang6syntax4yaml5State(_M0DTP48bobzhang17codemirror_2dlang6syntax4yaml5Block5Plain__, 0), 0, _M0FP48bobzhang17codemirror_2dlang6syntax4yaml14tokenize__line), [_M0DTP38bobzhang17codemirror_2dlang6syntax8FoldRule11Indentation__, new _M0DTP38bobzhang17codemirror_2dlang6syntax8FoldRule12LineComments("#", undefined), _M0FP48bobzhang17codemirror_2dlang6syntax4yaml4modeN6constrS4120]);
}
function _M0FP219moonbit_2dcommunity29treesitter_2dlint_2dhighlight9highlight(language, text) {
  const result = new _M0TPB5ArrayGRPC14json4JsonE([], 0);
  const _bind$2 = _M0MPB3Map3getGsRP38bobzhang17codemirror_2dlang6syntax9TokenizerE(_M0FP219moonbit_2dcommunity29treesitter_2dlint_2dhighlight10tokenizers, language);
  if (_bind$2 === undefined) {
  } else {
    const _Some = _bind$2;
    const _tokenizer = _Some;
    const lines = _M0FP38bobzhang17codemirror_2dlang6syntax5lines(text);
    const _bind$3 = _M0MP38bobzhang17codemirror_2dlang6syntax9Tokenizer15tokenize__lines(_tokenizer, new _M0TPB9ArrayViewGRPC16string10StringViewE(lines.buf, 0, lines.len), 1, undefined);
    const _tokens = _bind$3._0;
    let offset = 0;
    const _bind$4 = lines.len;
    const _bind$5 = lines.buf;
    let _tmp = 0;
    while (true) {
      const i = _tmp;
      if (i < _bind$4) {
        const line = _bind$5[i];
        if (i < 0 || i >= _tokens.len) {
          $panic();
        }
        const _bind$6 = _tokens.buf[i];
        const _bind$7 = _bind$6.len;
        const _bind$8 = _bind$6.buf;
        let _tmp$2 = 0;
        while (true) {
          const _ = _tmp$2;
          if (_ < _bind$7) {
            const token = _bind$8[_];
            const _tmp$3 = _M0IPC13int3IntPC14json6ToJson8to__json(offset + token.start | 0);
            const _tmp$4 = _M0IPC13int3IntPC14json6ToJson8to__json(offset + token.end | 0);
            const _p = _M0MP38bobzhang17codemirror_2dlang6syntax9TokenType4name(_M0MP38bobzhang17codemirror_2dlang6syntax3Tag11token__type(token.tag));
            const _p$2 = new _M0TPB5ArrayGRPC14json4JsonE([_tmp$3, _tmp$4, new _M0DTPC14json4Json6String(_p)], 3);
            _M0MPC15array5Array4pushGRPB5ArrayGRP38bobzhang17codemirror_2dlang6syntax5TokenEE(result, new _M0DTPC14json4Json5Array(_p$2));
            _tmp$2 = _ + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        offset = offset + ((line.end - line.start | 0) + 1 | 0) | 0;
        _tmp = i + 1 | 0;
        continue;
      } else {
        break;
      }
    }
  }
  return _M0MPC14json4Json17stringify_2einner(new _M0DTPC14json4Json5Array(result), false, 0, undefined);
}
export { _M0FP219moonbit_2dcommunity29treesitter_2dlint_2dhighlight9highlight as highlight }
