let () =
    if Array.length Sys.argv != 1 then
        let filename = Sys.argv.(1) in
        let machine = Loader.load_machine filename in
  
        Printf.printf "Successfully loaded machine: %s\n" machine.name;
    else
        Printf.printf "usage: ft_turing [-h] jsonfile input\n";
