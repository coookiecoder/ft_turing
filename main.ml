let print_help (exit_code:int) =
    print_endline "
    usage: ft_turing [-h] jsonfile input

    positional arguments:
        jsonfile            json description of the machine
        input               input of the machine

    optional arguments:
        -h, --help          show this help message and exit";
    exit exit_code

let () =
    let argc = Array.length Sys.argv in
    if argc > 1 && (Sys.argv.(1) = "--help" || Sys.argv.(1) = "-h") then print_help 0
    else if argc = 3 then
        let filename = Sys.argv.(1) in
        let machine = Loader.load_machine filename in
        match Loader.validate_machine machine with Error msg -> print_endline msg; exit 1 | Ok () -> print_endline "Machine is valid !";

        Loader.print_machine machine;

        let input = Sys.argv.(2) in
        match Loader.validate_input input machine.blank with Error msg -> print_endline msg; exit 1 | Ok () -> print_endline "Machine is valid !";

        Machine.run machine input;
        exit 0
    else
        print_help 1