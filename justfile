_default:
    @just --list

check:
  nix flake check --no-build

build:
  nix flake check

update input:
  nix flake update {{input}}

switch:
  nh os switch .

static-analysis:
  statix check

dead-code-analysis:
  deadnix --fail

deploy target:
  deploy -s .#{{target}}

paper: (_paper "general") (_paper "maturita")

_paper name:
  mkdir -p ./papers/{{name}}/pdf
  typst compile --root ./papers/{{name}} ./papers/{{name}}/main.typ ./papers/{{name}}/pdf/main.pdf
  typst compile --root ./papers/{{name}} --format png --pages 1 --ppi 40 ./papers/{{name}}/main.typ ./papers/{{name}}/pdf/preview.png

paper-watch name="maturita":
  tinymist preview --open --root ./papers/{{name}} ./papers/{{name}}/main.typ

merge branch:
  git fetch origin {{branch}}
  git merge --squash origin/{{branch}}
  git commit --no-edit
  git push origin main


maturita message:
  git commit -m "[MATURITA - SPSE]: {{message}}"
