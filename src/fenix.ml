(* WARNING: This API is not production ready *)
open Cohttp_lwt_unix

let fenix_uri = Uri.of_string "https://fenix.tecnico.ulisboa.pt"

(* Insert static headers here *)
let headers = Cohttp.Header.of_list []

let make_request meth path body_json =
  let open Lwt.Syntax in
  let uri = Uri.with_path fenix_uri ("/api/fenix/v1/" ^ path) in
  let body =
    match body_json with
    | `Null -> None
    | json -> Some (Cohttp_lwt.Body.of_string (Yojson.Safe.to_string json))
  in
  let* resp, body_obj = Client.call ~headers ?body meth uri in
  (* TODO: Handle errors correctly *)
  let+ body_str = Cohttp_lwt.Body.to_string body_obj in
  (resp, if body_str <> "" then Yojson.Safe.from_string body_str else `Null)

module Public = struct
  type rss_feed =
    { url : string
    ; description : string
    }
  [@@deriving show, yojson { strict = false }]

  type rss =
    { news : string
    ; events : string
    }
  [@@deriving show, yojson { strict = false }]

  type about =
    { institutionName : string
    ; institutionUrl : string
    ; rssFeeds : rss_feed list
    ; rss : rss
    ; currentAcademicTerm : string
    ; languages : string list
    ; language : string
    }
  [@@deriving show, yojson { strict = false }]

  let about () =
    let open Lwt.Syntax in
    let+ _, body = make_request `GET "/about" `Null in
    about_of_yojson body |> Result.get_ok
end

module Private = struct end
