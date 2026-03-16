let () =
  let about = Lwt_main.run @@ Fenix.Public.about () in
  Fmt.pr "%a@." Fenix.Public.pp_about about
