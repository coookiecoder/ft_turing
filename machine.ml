type tape = {
    left: char list;
    current: char;
    right: char list;
    blank: char;
}

let print_tape (t : tape) =
  let left_str = t.left |> List.rev |> List.to_seq |> String.of_seq in
  let right_str = t.right |> List.to_seq |> String.of_seq in

  Printf.printf "Tape: [%s<%c>%s]" left_str t.current right_str

let init_tape str blank =
    let char_list = str |> String.to_seq |> List.of_seq in
    match char_list with
        | [] -> { left = []; current = blank; right = []; blank }
        | head :: tail -> { left = []; current = head; right = tail; blank }

type direction = Left | Right | Stay

let move (dir:direction) (tape:tape) =
    match dir with
    | Stay -> tape
    | Left -> (match tape.left with [] -> { tape with left = []; current = tape.blank; right = tape.current :: tape.right } | head :: tail -> { tape with left = tail; current = head; right = tape.current :: tape.right })
    | Right -> (match tape.right with [] -> { tape with left = tape.current :: tape.left; current = tape.blank; right = [] } | head :: tail -> { tape with left = tape.current :: tape.left; current = head; right = tail })

let rec step (m : Loader.machine) (t : tape) (curr_state : string) =
    if List.mem curr_state m.finals then begin
        print_tape t;
        print_endline "\nMachine Halted: Accept"
    end else
        match List.assoc_opt curr_state m.transitions with
        | None -> print_endline "Machine Halted: Reject (No transitions)"
        | Some trans_list ->
            let current_symbol = String.make 1 t.current in
            match List.find_opt (fun tr -> tr.Loader.read = current_symbol) trans_list with
            | None -> print_endline "Machine Halted: Reject (Invalid symbol)"
            | Some tr ->
                let new_tape = { t with current = tr.Loader.write.[0] } in
                let dir = match tr.Loader.action with LEFT -> Left | RIGHT -> Right in
                let moved_tape = move dir new_tape in

                print_tape t;
                print_endline ("(" ^ curr_state ^ ", " ^ tr.Loader.read ^ ") -> (" ^ tr.Loader.to_state ^ ", " ^ tr.Loader.write ^ ", " ^ (Loader.string_of_action tr.Loader.action) ^ ")");


                step m moved_tape tr.Loader.to_state

let run (machine:Loader.machine) (input:string) =
    let initial_tape = init_tape input machine.blank.[0] in
    step machine initial_tape machine.initial