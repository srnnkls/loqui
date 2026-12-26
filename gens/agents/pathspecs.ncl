let pathspecs = fun pages exclude =>
  (pages |> std.array.map (fun page => "':(glob)%{page}'"))
  @ (exclude |> std.array.map (fun page => "':(exclude,glob)%{page}'"))
  |> std.string.join " "
in
{
  include pathspecs,
  # Links and repeats cross pages, so one staged page has its whole set linted. Without `-r`, GNU
  # xargs runs the lint on no page, which reads the whole directory.
  on_all = fun lint pages exclude => "git ls-files -z -- %{pathspecs pages exclude} | xargs -0 -r %{lint}",
}
