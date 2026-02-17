FROM ocaml/opam:debian-ocaml-5.1

RUN opam update

WORKDIR /home/opam/app

COPY --chown=opam:opam . .
RUN make deps

RUN eval $(opam env) && make

ENTRYPOINT ["./ft_turing"]

CMD ["--help"]