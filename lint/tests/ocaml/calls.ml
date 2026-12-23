(* ruleid: hashtbl-create-unrandomized *)
let a = Hashtbl.create 16

(* ok: hashtbl-create-unrandomized *)
let b = Hashtbl.create ~random:true 16

(* ok: hashtbl-create-unrandomized *)
let c = Hashtbl.create ~random:false 16

let fail () =
  prerr_endline "échec";
  (* ruleid: exit-in-function *)
  exit 2

let succeed () =
  (* ok: exit-in-function *)
  exit 0

let main () =
  (* ok: exit-in-function *)
  exit 1

(* ok: exit-in-function *)
let () = exit 3
