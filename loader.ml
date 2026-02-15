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
