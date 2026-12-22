(* ruleid: append-singleton *)
let a = [1] @ rest

(* ruleid: append-singleton *)
let b = [(x, y)] @ (f z)

(* ok: append-singleton *)
let c = [1; 2] @ rest

let d x =
  (* ruleid: compare-with-bool *)
  if (x = true) then 1
  (* ruleid: compare-with-bool *)
  else if true = x then 2
  (* ok: compare-with-bool *)
  else if x then 3 else 4

let e f =
  (* ruleid: ignored-exception *)
  try f () with
  | Not_found -> print_endline "none"
  | _ -> ()

let g f =
  (* ok: ignored-exception *)
  try f () with Not_found -> ()
