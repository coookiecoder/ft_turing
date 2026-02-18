type action = LEFT | RIGHT

type transition = {
    read : string;
    to_state : string;
    write : string;
    action : action;
}

type machine = {
    name : string;
    alphabet : string list;
    blank : string;
    states : string list;
    initial : string;
    finals : string list;
    transitions : (string * transition list) list;
}

exception Invalid_description of string

let parse_action = function
    | "LEFT" -> LEFT
    | "RIGHT" -> RIGHT
    | other -> raise (Invalid_description ("Invalid action: " ^ other))

let parse_transition json =
    let open Yojson.Basic.Util in
    try
        {
            read = json |> member "read" |> to_string;
            to_state = json |> member "to_state" |> to_string;
            write = json |> member "write" |> to_string;
            action = json |> member "action" |> to_string |> parse_action;
        }
    with Type_error (msg, _) -> raise (Invalid_description ("Transition error: " ^ msg))

let parse_transitions json =
    let open Yojson.Basic.Util in
    try
        json |> to_assoc |> List.map (fun (state, trans_list) ->
            (state, trans_list |> to_list |> List.map parse_transition)
        )
    with Type_error (msg, _) -> raise (Invalid_description ("Transitions format error: " ^ msg))

let rec string_of_list (string_list:string list) =
    match string_list with
        | [] -> ""
        | [head] -> head
        | head :: tail -> head ^ " | " ^ string_of_list tail

let string_of_action (action:action) = match action with LEFT -> "LEFT" | RIGHT -> "RIGHT"

let rec string_of_sub_transition (transition: transition list) =
    match transition with
    | [] -> ""
    | [head] -> "[READ : " ^ head.read ^ "; TO STATE : " ^ head.to_state ^ " | WRITE : " ^ head.write ^ "; ACTION : " ^ (string_of_action head.action) ^ "]"
    | head :: tail -> "[READ : " ^ head.read ^ "; TO STATE : " ^ head.to_state ^ " | WRITE : " ^ head.write ^ "; ACTION : " ^ (string_of_action head.action) ^ "]\n" ^ (string_of_sub_transition tail)

let rec string_of_transitions (trans_list: (string * transition list) list) =
    match trans_list with
    | [] -> ""
    | (name, transition) :: tail -> "FROM : " ^ name ^ "\n" ^ (string_of_sub_transition transition) ^ "\n" ^ string_of_transitions tail

let print_machine machine =
    print_endline ("MACHINE NAME : " ^ machine.name);
    print_endline ("MACHINE ALPHABET : " ^ string_of_list machine.alphabet);
    print_endline ("MACHINE BLANK : " ^ machine.blank);
    print_endline ("MACHINE STATES : " ^ string_of_list machine.states);
    print_endline ("MACHINE INITIAL : " ^ machine.initial);
    print_endline ("MACHINE FINALS : " ^ string_of_list machine.finals);
    print_endline ("MACHINE TRANSITION : \n" ^ string_of_transitions machine.transitions);
    ()

let load_machine filename =
    try
        let json = Yojson.Basic.from_file filename in
        let open Yojson.Basic.Util in
        
        let name = json |> member "name" |> to_string in
        let alphabet = json |> member "alphabet" |> to_list |> List.map to_string in
        let blank = json |> member "blank" |> to_string in
        let states = json |> member "states" |> to_list |> List.map to_string in
        let initial = json |> member "initial" |> to_string in
        let finals = json |> member "finals" |> to_list |> List.map to_string in
        let transitions = json |> member "transitions" |> parse_transitions in

        { name; alphabet; blank; states; initial; finals; transitions }

    with
    | Sys_error msg -> Printf.eprintf "Error: Could not open file: %s\n" msg; exit 1
    | Yojson.Json_error msg -> Printf.eprintf "Error: JSON parsing failed: %s\n" msg; exit 1
    | Invalid_description msg -> Printf.eprintf "Error: Invalid machine description: %s\n" msg; exit 1
    | _ -> Printf.eprintf "Error: An unknown error occurred while loading the machine.\n"; exit 1


let validate_machine (m : machine) : (unit, string) result =
    let is_in list item = List.mem item list in

    if not (List.for_all (fun s -> String.length s = 1) m.alphabet) then Error "All alphabet characters must be of length 1."
    else if not (is_in m.alphabet m.blank) then Error "The blank character must be part of the alphabet."
    else if not (is_in m.states m.initial) then Error "Initial state is not in the states list."
    else if not (List.for_all (is_in m.states) m.finals) then Error "Some final states are not defined in the states list."
    else
        let check_transition (state_name, trans_list) =
            if not (is_in m.states state_name) then
                Error (Printf.sprintf "Transitions defined for unknown state: %s" state_name)
            else
                let check_single t =
                    if not (is_in m.alphabet t.read) then
                        Error (Printf.sprintf "Transition reads character not in alphabet: %s" t.read)
                    else if not (is_in m.alphabet t.write) then
                        Error (Printf.sprintf "Transition writes character not in alphabet: %s" t.write)
                    else if not (is_in m.states t.to_state) then
                        Error (Printf.sprintf "Transition goes to unknown state: %s" t.to_state)
                    else
                        Ok ()
                in

                let rec validate_list = function
                    | [] -> Ok ()
                    | h :: t -> (match check_single h with Ok () -> validate_list t | err -> err)
                in
                validate_list trans_list
            in

        let rec check_all_transitions = function
            | [] -> Ok ()
            | h :: t -> (match check_transition h with Ok () -> check_all_transitions t | err -> err)
        in
        check_all_transitions m.transitions

let validate_input (input : string) (blank : string) = if String.contains input blank.[0] then Error "The blank character must not be part of the input." else Ok ()